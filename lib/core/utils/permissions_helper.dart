import 'package:permission_handler/permission_handler.dart';

class PermissionsHelper {
  // Camera Permission
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> isCameraPermissionGranted() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  // Storage Permissions
  static Future<bool> requestStoragePermission() async {
    if (await Permission.storage.isGranted) {
      return true;
    }

    final status = await Permission.storage.request();
    return status.isGranted;
  }

  static Future<bool> requestPhotosPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  static Future<bool> isStoragePermissionGranted() async {
    final storageStatus = await Permission.storage.status;
    final photosStatus = await Permission.photos.status;
    return storageStatus.isGranted || photosStatus.isGranted;
  }

  // Vibration Permission (Android only)
  static Future<bool> requestVibrationPermission() async {
    // Vibration doesn't require permission on most platforms
    return true;
  }

  static Future<bool> isVibrationPermissionGranted() async {
    // Vibration doesn't require permission on most platforms
    return true;
  }

  // All Required Permissions
  static Future<Map<String, bool>> requestAllPermissions() async {
    final results = <String, bool>{};

    results['camera'] = await requestCameraPermission();
    results['storage'] = await requestStoragePermission();
    results['photos'] = await requestPhotosPermission();
    results['vibration'] = await requestVibrationPermission();

    return results;
  }

  static Future<Map<String, bool>> checkAllPermissions() async {
    final results = <String, bool>{};

    results['camera'] = await isCameraPermissionGranted();
    results['storage'] = await isStoragePermissionGranted();
    results['vibration'] = await isVibrationPermissionGranted();

    return results;
  }

  // Permission Status Messages
  static String getPermissionStatusMessage(String permission, bool isGranted) {
    switch (permission) {
      case 'camera':
        return isGranted
            ? 'Camera permission granted'
            : 'Camera permission denied - required for scanning';
      case 'storage':
        return isGranted
            ? 'Storage permission granted'
            : 'Storage permission denied - required for saving codes';
      case 'photos':
        return isGranted
            ? 'Photos permission granted'
            : 'Photos permission denied - required for saving to gallery';
      case 'vibration':
        return isGranted
            ? 'Vibration permission granted'
            : 'Vibration permission denied - haptic feedback disabled';
      default:
        return isGranted ? 'Permission granted' : 'Permission denied';
    }
  }

  // Open App Settings
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  // Check if we should show permission rationale
  static Future<bool> shouldShowRequestRationale(String permission) async {
    switch (permission) {
      case 'camera':
        return await Permission.camera.shouldShowRequestRationale;
      case 'storage':
        return await Permission.storage.shouldShowRequestRationale;
      case 'photos':
        return await Permission.photos.shouldShowRequestRationale;
      case 'vibration':
        return false; // Vibration doesn't require permission
      default:
        return false;
    }
  }
}
