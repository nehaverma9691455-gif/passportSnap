import 'dart:io';
import 'dart:typed_data';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:path_provider/path_provider.dart';

class SegmentationResult {
  final List<double> mask;
  final int width;
  final int height;
  const SegmentationResult({required this.mask, required this.width, required this.height});
}

class SegmentationService {
  static SelfieSegmenter? _segmenter;

  static SelfieSegmenter _getSegmenter() {
    _segmenter ??= SelfieSegmenter(
      mode: SegmenterMode.single,
      enableRawSizeMask: true,
    );
    return _segmenter!;
  }

  /// Runs ML Kit selfie segmentation on [jpegBytes].
  /// Uses InputImage.fromFilePath — ML Kit decodes JPEG natively.
  static Future<SegmentationResult> segment(Uint8List jpegBytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/passport_snap_input.jpg');
    await file.writeAsBytes(jpegBytes);

    final inputImage = InputImage.fromFilePath(file.path);
    final mask = await _getSegmenter().processImage(inputImage);

    if (await file.exists()) await file.delete();
    if (mask == null) throw Exception('ML Kit returned null — ensure photo has a visible person');

    return SegmentationResult(mask: mask.confidences, width: mask.width, height: mask.height);
  }

  static Future<void> dispose() async {
    await _segmenter?.close();
    _segmenter = null;
  }
}
