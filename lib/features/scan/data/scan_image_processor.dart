import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart' show Rect, Size;

/// Normalized `[0..1]` document crop rectangle applied before OCR so users can
/// crop to one line at a time and crop out patient or doctor names.
class ScanCropRect {
  const ScanCropRect({
    this.left = 0.05,
    this.top = 0.10,
    this.right = 0.95,
    this.bottom = 0.90,
  });

  static const ScanCropRect full = ScanCropRect(
    left: 0.0,
    top: 0.0,
    right: 1.0,
    bottom: 1.0,
  );

  final double left;
  final double top;
  final double right;
  final double bottom;

  ScanCropRect copyWith({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    final double l = (left ?? this.left).clamp(0.0, 0.85);
    final double t = (top ?? this.top).clamp(0.0, 0.85);
    final double r = (right ?? this.right).clamp(l + 0.12, 1.0);
    final double b = (bottom ?? this.bottom).clamp(t + 0.10, 1.0);
    return ScanCropRect(left: l, top: t, right: r, bottom: b);
  }

  Rect toPixelRect(int width, int height) {
    final double x1 = (left.clamp(0.0, 1.0) * width).floorToDouble();
    final double y1 = (top.clamp(0.0, 1.0) * height).floorToDouble();
    final double x2 = (right.clamp(0.0, 1.0) * width).ceilToDouble();
    final double y2 = (bottom.clamp(0.0, 1.0) * height).ceilToDouble();
    return Rect.fromLTRB(x1, y1, math.max(x1 + 1, x2), math.max(y1 + 1, y2));
  }
}

/// Decoded in-memory RGBA camera frame (never written to disk).
class ScanRawFrame {
  const ScanRawFrame({
    required this.width,
    required this.height,
    required this.rgbaBytes,
  });

  final int width;
  final int height;
  final Uint8List rgbaBytes;

  void wipe() {
    rgbaBytes.fillRange(0, rgbaBytes.length, 0);
  }
}

/// Cropped, flattened, preprocessed image kept purely in memory alongside its
/// decoded [ui.Image] so line snippets can be extracted without disk I/O.
class ProcessedScanImage {
  const ProcessedScanImage({
    required this.width,
    required this.height,
    required this.pngBytes,
    required this.uiImage,
  });

  final int width;
  final int height;
  final Uint8List pngBytes;
  final ui.Image uiImage;

  Size get size => Size(width.toDouble(), height.toDouble());

  void dispose() {
    uiImage.dispose();
    pngBytes.fillRange(0, pngBytes.length, 0);
  }
}

/// Pure in-memory image conversion, crop/flatten, preprocessing (grayscale,
/// contrast, deskew), and line-snippet extraction (Spec §3.28, Phase 9).
///
/// Guarantees: zero file writes, zero network calls, and zero logging of pixels.
class ScanImageProcessor {
  const ScanImageProcessor._();

  /// Decodes a live [CameraImage] (`BGRA8888` on iOS or `YUV_420_888`/`NV21`
  /// on Android) directly into RGBA bytes in memory and applies
  /// [sensorOrientation] (`0`, `90`, `180`, `270`).
  static ScanRawFrame? frameFromCameraImage(
    CameraImage image, {
    required int sensorOrientation,
  }) {
    if (image.planes.isEmpty || image.width <= 0 || image.height <= 0) {
      return null;
    }

    Uint8List? rgba;
    if (image.planes.length == 1) {
      // BGRA8888 (iOS) or RGBA single-plane.
      final Plane p = image.planes.first;
      final int w = image.width;
      final int h = image.height;
      final Uint8List out = Uint8List(w * h * 4);
      final Uint8List src = p.bytes;
      final int stride = p.bytesPerRow;
      for (int y = 0; y < h; y++) {
        final int rowOff = y * stride;
        final int dstRow = y * w * 4;
        for (int x = 0; x < w; x++) {
          final int s = rowOff + x * 4;
          if (s + 3 >= src.length) break;
          final int d = dstRow + x * 4;
          out[d] = src[s + 2]; // R
          out[d + 1] = src[s + 1]; // G
          out[d + 2] = src[s]; // B
          out[d + 3] = 255;
        }
      }
      rgba = out;
    } else if (image.planes.length >= 2) {
      // YUV_420_888 / NV21
      rgba = _yuvToRgba(image);
    }

    if (rgba == null) return null;
    return rotateRgba(
      rgba,
      width: image.width,
      height: image.height,
      degreesClockwise: sensorOrientation,
    );
  }

  static Uint8List _yuvToRgba(CameraImage image) {
    final int w = image.width;
    final int h = image.height;
    final Plane yPlane = image.planes[0];
    final Plane uPlane = image.planes[1];
    final Plane? vPlane = image.planes.length > 2 ? image.planes[2] : null;
    final int yStride = yPlane.bytesPerRow;
    final int uvStride = uPlane.bytesPerRow;
    final int uvPixelStride = uPlane.bytesPerPixel ?? 1;

    final Uint8List out = Uint8List(w * h * 4);
    for (int y = 0; y < h; y++) {
      final int yRow = y * yStride;
      final int uvRow = (y >> 1) * uvStride;
      for (int x = 0; x < w; x++) {
        final int yVal = yPlane.bytes[yRow + x];
        final int uvIdx = uvRow + (x >> 1) * uvPixelStride;
        final int uVal;
        final int vVal;
        if (vPlane != null) {
          uVal = uPlane.bytes[uvIdx];
          final int vIdx =
              (y >> 1) * vPlane.bytesPerRow +
              (x >> 1) * (vPlane.bytesPerPixel ?? 1);
          vVal = vPlane.bytes[vIdx];
        } else {
          // NV21 interleaved VU
          vVal = uPlane.bytes[uvIdx];
          uVal = uPlane.bytes[math.min(uvIdx + 1, uPlane.bytes.length - 1)];
        }

        final int c = yVal - 16;
        final int d = uVal - 128;
        final int e = vVal - 128;
        final int r = ((298 * c + 409 * e + 128) >> 8).clamp(0, 255);
        final int g = ((298 * c - 100 * d - 208 * e + 128) >> 8).clamp(0, 255);
        final int b = ((298 * c + 516 * d + 128) >> 8).clamp(0, 255);

        final int outIdx = (y * w + x) * 4;
        out[outIdx] = r;
        out[outIdx + 1] = g;
        out[outIdx + 2] = b;
        out[outIdx + 3] = 255;
      }
    }
    return out;
  }

  static ScanRawFrame rotateRgba(
    Uint8List rgba, {
    required int width,
    required int height,
    required int degreesClockwise,
  }) {
    final int deg = ((degreesClockwise % 360) + 360) % 360;
    if (deg == 0) {
      return ScanRawFrame(width: width, height: height, rgbaBytes: rgba);
    }
    final int outW = (deg == 90 || deg == 270) ? height : width;
    final int outH = (deg == 90 || deg == 270) ? width : height;
    final Uint8List out = Uint8List(outW * outH * 4);
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int nx;
        final int ny;
        switch (deg) {
          case 90:
            nx = height - 1 - y;
            ny = x;
            break;
          case 180:
            nx = width - 1 - x;
            ny = height - 1 - y;
            break;
          case 270:
            nx = y;
            ny = width - 1 - x;
            break;
          default:
            nx = x;
            ny = y;
        }
        final int src = (y * width + x) * 4;
        final int dst = (ny * outW + nx) * 4;
        out[dst] = rgba[src];
        out[dst + 1] = rgba[src + 1];
        out[dst + 2] = rgba[src + 2];
        out[dst + 3] = rgba[src + 3];
      }
    }
    return ScanRawFrame(width: outW, height: outH, rgbaBytes: out);
  }

  static Future<ui.Image> decodeRgba(ScanRawFrame frame) {
    final Completer<ui.Image> c = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      frame.rgbaBytes,
      frame.width,
      frame.height,
      ui.PixelFormat.rgba8888,
      c.complete,
    );
    return c.future;
  }

  /// Crops to [cropRect], applies optional deskew rotation [deskewDegrees],
  /// converts to high-contrast grayscale (flattening shadows) and returns an
  /// in-memory PNG + [ui.Image].
  static Future<ProcessedScanImage> preprocessRgba(
    ScanRawFrame frame, {
    ScanCropRect cropRect = const ScanCropRect(),
    bool grayscaleEnhance = true,
    double contrast = 1.45,
    double deskewDegrees = 0.0,
  }) async {
    final ui.Image source = await decodeRgba(frame);
    try {
      final Rect srcRect = cropRect.toPixelRect(frame.width, frame.height);
      final int targetW = math.max(1, srcRect.width.round());
      final int targetH = math.max(1, srcRect.height.round());
      final Rect dstRect = Rect.fromLTWH(
        0,
        0,
        targetW.toDouble(),
        targetH.toDouble(),
      );

      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final ui.Canvas canvas = ui.Canvas(recorder, dstRect);

      if (deskewDegrees.abs() > 0.1) {
        canvas.translate(targetW / 2.0, targetH / 2.0);
        canvas.rotate(-deskewDegrees * math.pi / 180.0);
        canvas.translate(-targetW / 2.0, -targetH / 2.0);
      }

      final ui.Paint paint = ui.Paint()..filterQuality = ui.FilterQuality.high;
      if (grayscaleEnhance) {
        paint.colorFilter = ui.ColorFilter.matrix(
          _grayscaleContrastMatrix(contrast),
        );
      }
      canvas.drawImageRect(source, srcRect, dstRect, paint);

      final ui.Picture picture = recorder.endRecording();
      final ui.Image processed = await picture.toImage(targetW, targetH);
      picture.dispose();

      final ByteData? byteData = await processed.toByteData(
        format: ui.ImageByteFormat.png,
      );
      final Uint8List png = byteData?.buffer.asUint8List() ?? Uint8List(0);
      return ProcessedScanImage(
        width: targetW,
        height: targetH,
        pngBytes: png,
        uiImage: processed,
      );
    } finally {
      source.dispose();
    }
  }

  /// Extracts a padded rectangular PNG snippet around [lineBounds] directly from
  /// [fullImage] in memory so the Review screen displays the real handwritten
  /// or printed strip line beside the parsed result.
  static Future<Uint8List?> extractLineSnippetPng(
    ui.Image fullImage,
    Rect lineBounds, {
    double pad = 8.0,
  }) async {
    final double w = fullImage.width.toDouble();
    final double h = fullImage.height.toDouble();
    final Rect clamped = Rect.fromLTRB(
      (lineBounds.left - pad).clamp(0.0, math.max(0.0, w - 1)),
      (lineBounds.top - pad).clamp(0.0, math.max(0.0, h - 1)),
      (lineBounds.right + pad).clamp(1.0, w),
      (lineBounds.bottom + pad).clamp(1.0, h),
    );
    if (clamped.width < 2 || clamped.height < 2) {
      return null;
    }

    final int outW = clamped.width.round().clamp(1, 1200);
    final int outH = clamped.height.round().clamp(1, 400);
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(
      recorder,
      Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
    );
    canvas.drawImageRect(
      fullImage,
      clamped,
      Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    final ui.Picture pic = recorder.endRecording();
    final ui.Image cropped = await pic.toImage(outW, outH);
    pic.dispose();
    try {
      final ByteData? bytes = await cropped.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return bytes?.buffer.asUint8List();
    } finally {
      cropped.dispose();
    }
  }

  static List<double> _grayscaleContrastMatrix(double c) {
    final double t = 128.0 * (1.0 - c);
    // ITU-R BT.601 luminance weights scaled by contrast factor [c].
    const double r = 0.299;
    const double g = 0.587;
    const double b = 0.114;
    return <double>[
      r * c,
      g * c,
      b * c,
      0,
      t,
      r * c,
      g * c,
      b * c,
      0,
      t,
      r * c,
      g * c,
      b * c,
      0,
      t,
      0,
      0,
      0,
      1,
      0,
    ];
  }
}
