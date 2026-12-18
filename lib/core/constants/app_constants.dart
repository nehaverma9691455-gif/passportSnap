abstract class AppConstants {
  // ML Kit segmentation: pixels with confidence >= threshold are foreground (person)
  static const double segmentationThreshold = 0.5;

  // Downscale large images before ML Kit for performance (max dimension in px)
  static const int mlKitMaxDimension = 1024;

  // Checkerboard tile size (px) for transparency visualisation
  static const int checkerTile = 20;

  // Preview resolution for instant background color feedback (px, shorter side)
  static const int previewSize = 320;
}
