import 'package:permission_handler/permission_handler.dart';

class PermissionUtils {
  static Future<bool> requestCamera() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> requestGallery() async {
    // permission_handler maps Permission.photos to READ_MEDIA_IMAGES on API 33+
    // and READ_EXTERNAL_STORAGE on older versions automatically
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  static Future<bool> isCameraPermanentlyDenied() async {
    return await Permission.camera.isPermanentlyDenied;
  }

  static Future<void> openSettings() async {
    await openAppSettings();
  }
}
