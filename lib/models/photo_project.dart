import 'dart:typed_data';
import 'id_format.dart';

enum BackgroundMode { solid, gradient, transparent }

class PhotoProject {
  final Uint8List originalBytes;

  Uint8List? maskedPngBytes;
  Uint8List? finalBytes;

  BackgroundMode backgroundMode;
  int solidColorArgb;
  int gradientTopArgb;
  int gradientBottomArgb;

  IdFormat? selectedFormat;

  PhotoProject({
    required this.originalBytes,
    this.backgroundMode = BackgroundMode.solid,
    this.solidColorArgb = 0xFFFFFFFF,
    this.gradientTopArgb = 0xFF1a1a2e,
    this.gradientBottomArgb = 0xFF16213e,
  });
}
