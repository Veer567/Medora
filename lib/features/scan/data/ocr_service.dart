import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, WriteBuffer, defaultTargetPlatform;
import 'package:flutter/material.dart' show Rect, Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Recognized single line returned in memory from on-device OCR.
class OcrTextLine {
  const OcrTextLine({
    required this.text,
    this.boundingBox,
    this.confidence,
    this.angle,
  });

  final String text;
  final Rect? boundingBox;

  /// Populated on Android when ML Kit exposes line confidence; null on iOS.
  final double? confidence;
  final double? angle;
}

class OcrRecognitionResult {
  const OcrRecognitionResult({required this.fullText, required this.lines});

  static const OcrRecognitionResult empty = OcrRecognitionResult(
    fullText: '',
    lines: <OcrTextLine>[],
  );

  final String fullText;
  final List<OcrTextLine> lines;
}

/// Abstracts on-device OCR so widget and unit tests run without native ML Kit.
abstract class OcrGateway {
  Future<OcrRecognitionResult> recognizeCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  );

  Future<OcrRecognitionResult> recognizeBgraBytes({
    required Uint8List bgraBytes,
    required int width,
    required int height,
  });

  Future<void> close();
}

/// Pure in-memory ML Kit text recognizer (`google_mlkit_text_recognition`).
///
/// Never writes frames to disk, never transmits images off-device, and never
/// logs recognized text or pixel buffers.
class MlKitOcrGateway implements OcrGateway {
  MlKitOcrGateway()
    : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  @override
  Future<OcrRecognitionResult> recognizeCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  ) async {
    final InputImage? input = _toInputImage(image, rotation);
    if (input == null) return OcrRecognitionResult.empty;
    final RecognizedText recognized = await _recognizer.processImage(input);
    return _extractResult(recognized);
  }

  @override
  Future<OcrRecognitionResult> recognizeBgraBytes({
    required Uint8List bgraBytes,
    required int width,
    required int height,
  }) async {
    if (width <= 0 || height <= 0 || bgraBytes.isEmpty) {
      return OcrRecognitionResult.empty;
    }
    final InputImage input = InputImage.fromBytes(
      bytes: bgraBytes,
      metadata: InputImageMetadata(
        size: Size(width.toDouble(), height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.bgra8888,
        bytesPerRow: width * 4,
      ),
    );
    final RecognizedText recognized = await _recognizer.processImage(input);
    return _extractResult(recognized);
  }

  OcrRecognitionResult _extractResult(RecognizedText recognized) {
    final List<OcrTextLine> lines = <OcrTextLine>[];
    for (final TextBlock block in recognized.blocks) {
      for (final TextLine line in block.lines) {
        final String trimmed = line.text.trim();
        if (trimmed.isEmpty) continue;
        lines.add(
          OcrTextLine(
            text: trimmed,
            boundingBox: line.boundingBox,
            confidence: line.confidence,
            angle: line.angle,
          ),
        );
      }
    }
    lines.sort((OcrTextLine a, OcrTextLine b) {
      final double ay = a.boundingBox?.top ?? 0.0;
      final double by = b.boundingBox?.top ?? 0.0;
      return ay.compareTo(by);
    });
    return OcrRecognitionResult(fullText: recognized.text, lines: lines);
  }

  InputImage? _toInputImage(CameraImage image, InputImageRotation rotation) {
    final Object? rawFormat = image.format.raw;
    if (rawFormat is! int) return null;
    final InputImageFormat? format = InputImageFormatValue.fromRawValue(
      rawFormat,
    );
    if (format == null) return null;

    if (defaultTargetPlatform == TargetPlatform.android &&
        format != InputImageFormat.nv21 &&
        format != InputImageFormat.yuv_420_888) {
      return null;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        format != InputImageFormat.bgra8888) {
      return null;
    }
    if (image.planes.isEmpty) return null;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final Uint8List bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format == InputImageFormat.yuv_420_888
            ? InputImageFormat.nv21
            : format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  @override
  Future<void> close() => _recognizer.close();
}

final ocrGatewayProvider = Provider<OcrGateway>((Ref ref) {
  final MlKitOcrGateway gateway = MlKitOcrGateway();
  ref.onDispose(() => gateway.close());
  return gateway;
});
