import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../constants/app_constants.dart';

class ImageUtils {
  /// Applies a segmentation confidence mask to an image.
  /// Returns PNG bytes with transparent background where person is NOT present.
  ///
  /// Run via compute() to avoid blocking the UI thread:
  ///   final result = await compute(_applyMaskIsolate, params);
  static Uint8List applySegmentationMask(MaskParams params) {
    final img.Image? original = img.decodeImage(params.originalBytes);
    if (original == null) throw Exception('Could not decode image');

    final int origW = original.width;
    final int origH = original.height;

    // Resize mask to match original image dimensions using nearest-neighbor
    final List<double> resized = _resizeMask(
      params.mask, params.maskWidth, params.maskHeight, origW, origH,
    );

    // Apply mask: set alpha=0 where confidence < threshold
    final img.Image result = img.Image(
      width: origW,
      height: origH,
      numChannels: 4,
    );

    for (int y = 0; y < origH; y++) {
      for (int x = 0; x < origW; x++) {
        final double confidence = resized[y * origW + x];
        if (confidence >= AppConstants.segmentationThreshold) {
          final img.Pixel src = original.getPixel(x, y);
          result.setPixelRgba(x, y, src.r.toInt(), src.g.toInt(), src.b.toInt(), 255);
        } else {
          result.setPixelRgba(x, y, 0, 0, 0, 0);
        }
      }
    }

    return Uint8List.fromList(img.encodePng(result));
  }

  /// Applies a solid color background behind the segmented subject.
  static Uint8List applyColorBackground(BgColorParams params) {
    final img.Image? masked = img.decodeImage(params.maskedPngBytes);
    if (masked == null) throw Exception('Could not decode masked PNG');

    final int r = (params.colorArgb >> 16) & 0xFF;
    final int g = (params.colorArgb >> 8) & 0xFF;
    final int b = params.colorArgb & 0xFF;

    final img.Image bg = img.Image(
      width: masked.width, height: masked.height, numChannels: 4,
    );
    img.fill(bg, color: img.ColorRgba8(r, g, b, 255));
    img.compositeImage(bg, masked);

    return Uint8List.fromList(img.encodeJpg(bg, quality: 95));
  }

  /// Returns PNG bytes with transparent background (no composite).
  static Uint8List applyTransparentBackground(Uint8List maskedPngBytes) {
    return maskedPngBytes;
  }

  /// Applies a vertical gradient background.
  static Uint8List applyGradientBackground(GradientBgParams params) {
    final img.Image? masked = img.decodeImage(params.maskedPngBytes);
    if (masked == null) throw Exception('Could not decode masked PNG');

    final img.Image bg = img.Image(
      width: masked.width, height: masked.height, numChannels: 4,
    );

    final int r1 = (params.topArgb >> 16) & 0xFF;
    final int g1 = (params.topArgb >> 8) & 0xFF;
    final int b1 = params.topArgb & 0xFF;
    final int r2 = (params.bottomArgb >> 16) & 0xFF;
    final int g2 = (params.bottomArgb >> 8) & 0xFF;
    final int b2 = params.bottomArgb & 0xFF;

    for (int y = 0; y < bg.height; y++) {
      final double t = y / bg.height;
      final int r = _lerp(r1, r2, t);
      final int g = _lerp(g1, g2, t);
      final int b = _lerp(b1, b2, t);
      for (int x = 0; x < bg.width; x++) {
        bg.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    img.compositeImage(bg, masked);
    return Uint8List.fromList(img.encodeJpg(bg, quality: 95));
  }

  /// Center-crops and resizes to ID format aspect ratio.
  static Uint8List cropToIdFormat(CropParams params) {
    img.Image? src = img.decodeImage(params.bytes);
    if (src == null) throw Exception('Could not decode image');

    final double targetAspect = params.widthMm / params.heightMm;
    final double srcAspect = src.width / src.height;

    int cropW, cropH;
    if (srcAspect > targetAspect) {
      cropH = src.height;
      cropW = (src.height * targetAspect).round();
    } else {
      cropW = src.width;
      cropH = (src.width / targetAspect).round();
    }

    final int offsetX = (src.width - cropW) ~/ 2;
    final int offsetY = (src.height - cropH) ~/ 2;

    final img.Image cropped = img.copyCrop(
      src, x: offsetX, y: offsetY, width: cropW, height: cropH,
    );

    const int outputPx = 1200;
    int outW, outH;
    if (params.widthMm > params.heightMm) {
      outW = outputPx;
      outH = (outputPx / targetAspect).round();
    } else {
      outH = outputPx;
      outW = (outputPx * targetAspect).round();
    }

    final img.Image resized = img.copyResize(cropped, width: outW, height: outH);
    return Uint8List.fromList(img.encodeJpg(resized, quality: 97));
  }

  /// Builds an A4 print sheet (2480×3508 px @ 300 DPI) with 2×3 photo grid.
  static Uint8List buildPrintSheet(Uint8List photoBytes) {
    final img.Image? photo = img.decodeImage(photoBytes);
    if (photo == null) throw Exception('Could not decode photo');

    const int a4W = 2480;
    const int a4H = 3508;
    const int margin = 60;
    const int gap = 30;
    const int columns = 3;
    const int rows = 2;

    final int cellW = (a4W - 2 * margin - (columns - 1) * gap) ~/ columns;
    final int cellH = (a4H - 2 * margin - (rows - 1) * gap) ~/ rows;

    final img.Image sheet = img.Image(width: a4W, height: a4H, numChannels: 4);
    img.fill(sheet, color: img.ColorRgba8(255, 255, 255, 255));

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < columns; col++) {
        final img.Image cell = img.copyResize(photo, width: cellW, height: cellH);
        final int dx = margin + col * (cellW + gap);
        final int dy = margin + row * (cellH + gap);
        img.compositeImage(sheet, cell, dstX: dx, dstY: dy);
      }
    }

    return Uint8List.fromList(img.encodeJpg(sheet, quality: 95));
  }

  /// Downscales an image so its longer dimension does not exceed [maxDim].
  /// Returns original bytes if already within limit.
  static Uint8List downscaleIfNeeded(Uint8List bytes, {int maxDim = AppConstants.mlKitMaxDimension}) {
    final img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;
    if (decoded.width <= maxDim && decoded.height <= maxDim) return bytes;

    final img.Image resized = decoded.width > decoded.height
        ? img.copyResize(decoded, width: maxDim)
        : img.copyResize(decoded, height: maxDim);

    return Uint8List.fromList(img.encodeJpg(resized, quality: 92));
  }

  // --- Helpers ---

  static List<double> _resizeMask(
    List<double> src, int srcW, int srcH, int dstW, int dstH,
  ) {
    final List<double> dst = List<double>.filled(dstW * dstH, 0.0);
    final double scaleX = srcW / dstW;
    final double scaleY = srcH / dstH;
    for (int y = 0; y < dstH; y++) {
      for (int x = 0; x < dstW; x++) {
        final int sx = (x * scaleX).floor().clamp(0, srcW - 1);
        final int sy = (y * scaleY).floor().clamp(0, srcH - 1);
        dst[y * dstW + x] = src[sy * srcW + sx];
      }
    }
    return dst;
  }

  static int _lerp(int a, int b, double t) => (a + (b - a) * t).round().clamp(0, 255);
}

// Parameter classes for use with compute()

class MaskParams {
  final Uint8List originalBytes;
  final List<double> mask;
  final int maskWidth;
  final int maskHeight;
  const MaskParams({
    required this.originalBytes,
    required this.mask,
    required this.maskWidth,
    required this.maskHeight,
  });
}

class BgColorParams {
  final Uint8List maskedPngBytes;
  final int colorArgb;
  const BgColorParams({required this.maskedPngBytes, required this.colorArgb});
}

class GradientBgParams {
  final Uint8List maskedPngBytes;
  final int topArgb;
  final int bottomArgb;
  const GradientBgParams({
    required this.maskedPngBytes,
    required this.topArgb,
    required this.bottomArgb,
  });
}

class CropParams {
  final Uint8List bytes;
  final double widthMm;
  final double heightMm;
  const CropParams({required this.bytes, required this.widthMm, required this.heightMm});
}
