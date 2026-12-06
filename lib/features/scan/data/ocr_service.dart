import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, WriteBuffer, defaultTargetPlatform;
import 'package:flutter/material.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Abstracts on-device OCR so widget and unit tests run without native ML Kit.
abstract class OcrGateway {
  Future<String> recognizeCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  );

  Future<void> close();
}

/// Pure in-memory ML Kit text recognizer (`google_mlkit_text_recognition`).
///
/// Never writes camera frames to disk and never transmits images off-device.
class MlKitOcrGateway implements OcrGateway {
  MlKitOcrGateway()
    : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  @override
  Future<String> recognizeCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  ) async {
    final InputImage? input = _toInputImage(image, rotation);
    if (input == null) return '';
    final RecognizedText recognized = await _recognizer.processImage(input);
    return recognized.text;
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
