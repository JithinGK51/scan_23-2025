import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/permissions_helper.dart';

class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();

  StorageService._();

  // Get app documents directory
  Future<Directory> getAppDocumentsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final appDir = Directory(
      '${directory.path}/${AppConstants.downloadsFolder}',
    );

    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }

    return appDir;
  }

  // Get downloads directory
  Future<Directory> getDownloadsDirectory() async {
    final directory = await getDownloadsDirectory();
    final appDir = Directory(
      '${directory.path}/${AppConstants.downloadsFolder}',
    );

    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }

    return appDir;
  }

  // Save image to gallery
  Future<String?> saveImageToGallery({
    required Uint8List imageBytes,
    required String fileName,
    int quality = 100,
  }) async {
    try {
      // Check storage permission
      final hasPermission = await PermissionsHelper.requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      // Save to gallery
      final result = await ImageGallerySaver.saveImage(
        imageBytes,
        name: fileName,
        quality: quality,
      );

      if (result['isSuccess'] == true) {
        return result['filePath'];
      }

      return null;
    } catch (e) {
      debugPrint('Error saving image to gallery: $e');
      return null;
    }
  }

  // Save image to app directory
  Future<String?> saveImageToAppDirectory({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      final appDir = await getAppDocumentsDirectory();
      final file = File('${appDir.path}/$fileName');

      await file.writeAsBytes(imageBytes);
      return file.path;
    } catch (e) {
      debugPrint('Error saving image to app directory: $e');
      return null;
    }
  }

  // Save image to downloads
  Future<String?> saveImageToDownloads({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      final downloadsDir = await getDownloadsDirectory();
      final file = File('${downloadsDir.path}/$fileName');

      await file.writeAsBytes(imageBytes);
      return file.path;
    } catch (e) {
      debugPrint('Error saving image to downloads: $e');
      return null;
    }
  }

  // Save QR code image
  Future<String?> saveQRCodeImage({
    required Uint8List imageBytes,
    String? customName,
  }) async {
    final fileName =
        customName ??
        '${AppConstants.qrCodePrefix}${DateTime.now().millisecondsSinceEpoch}.png';

    return await saveImageToGallery(imageBytes: imageBytes, fileName: fileName);
  }

  // Save barcode image
  Future<String?> saveBarcodeImage({
    required Uint8List imageBytes,
    String? customName,
  }) async {
    final fileName =
        customName ??
        '${AppConstants.barcodePrefix}${DateTime.now().millisecondsSinceEpoch}.png';

    return await saveImageToGallery(imageBytes: imageBytes, fileName: fileName);
  }

  // Get file size
  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      debugPrint('Error getting file size: $e');
      return 0;
    }
  }

  // Check if file exists
  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      debugPrint('Error checking file existence: $e');
      return false;
    }
  }

  // Delete file
  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error deleting file: $e');
      return false;
    }
  }

  // Get app directory size
  Future<int> getAppDirectorySize() async {
    try {
      final appDir = await getAppDocumentsDirectory();
      int totalSize = 0;

      await for (final entity in appDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }

      return totalSize;
    } catch (e) {
      debugPrint('Error getting app directory size: $e');
      return 0;
    }
  }

  // Clean old files
  Future<int> cleanOldFiles({int daysOld = 30}) async {
    try {
      final appDir = await getAppDocumentsDirectory();
      final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
      int deletedCount = 0;

      await for (final entity in appDir.list(recursive: true)) {
        if (entity is File) {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffDate)) {
            await entity.delete();
            deletedCount++;
          }
        }
      }

      return deletedCount;
    } catch (e) {
      debugPrint('Error cleaning old files: $e');
      return 0;
    }
  }

  // Get all saved images
  Future<List<File>> getAllSavedImages() async {
    try {
      final appDir = await getAppDocumentsDirectory();
      final List<File> images = [];

      await for (final entity in appDir.list(recursive: true)) {
        if (entity is File && _isImageFile(entity.path)) {
          images.add(entity);
        }
      }

      return images;
    } catch (e) {
      debugPrint('Error getting saved images: $e');
      return [];
    }
  }

  // Check if file is an image
  bool _isImageFile(String path) {
    final extension = path.toLowerCase().split('.').last;
    return ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp'].contains(extension);
  }

  // Get storage info
  Future<Map<String, dynamic>> getStorageInfo() async {
    try {
      final appDir = await getAppDocumentsDirectory();
      final appSize = await getAppDirectorySize();
      final imageCount = (await getAllSavedImages()).length;

      return {
        'appDirectory': appDir.path,
        'appSize': appSize,
        'imageCount': imageCount,
        'exists': await appDir.exists(),
      };
    } catch (e) {
      debugPrint('Error getting storage info: $e');
      return {
        'appDirectory': '',
        'appSize': 0,
        'imageCount': 0,
        'exists': false,
      };
    }
  }

  // Create backup directory
  Future<Directory> createBackupDirectory() async {
    try {
      final appDir = await getAppDocumentsDirectory();
      final backupDir = Directory('${appDir.path}/backup');

      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      return backupDir;
    } catch (e) {
      debugPrint('Error creating backup directory: $e');
      rethrow;
    }
  }

  // Export data to file
  Future<String?> exportDataToFile({
    required String data,
    required String fileName,
    String extension = 'txt',
  }) async {
    try {
      final appDir = await getAppDocumentsDirectory();
      final file = File('${appDir.path}/$fileName.$extension');

      await file.writeAsString(data);
      return file.path;
    } catch (e) {
      debugPrint('Error exporting data to file: $e');
      return null;
    }
  }

  // Import data from file
  Future<String?> importDataFromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsString();
      }
      return null;
    } catch (e) {
      debugPrint('Error importing data from file: $e');
      return null;
    }
  }

  // Format file size
  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  // Check available storage space
  Future<int> getAvailableStorageSpace() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      await directory.stat();
      // This is a simplified implementation
      // In a real app, you might use platform-specific APIs
      return 1024 * 1024 * 1024; // 1GB default
    } catch (e) {
      debugPrint('Error getting available storage space: $e');
      return 0;
    }
  }
}
