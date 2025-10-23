import 'dart:convert';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/scan_history_model.dart';
import '../models/app_settings_model.dart';
import '../repositories/scan_repository.dart';
import '../repositories/settings_repository.dart';
import '../../core/constants/app_constants.dart';
import 'storage_service.dart';

class ExportService {
  final ScanRepository _scanRepository;
  final SettingsRepository _settingsRepository;
  final StorageService _storageService;

  ExportService({
    required ScanRepository scanRepository,
    required SettingsRepository settingsRepository,
    required StorageService storageService,
  }) : _scanRepository = scanRepository,
       _settingsRepository = settingsRepository,
       _storageService = storageService;

  // Export scan history to CSV
  Future<String?> exportHistoryToCSV() async {
    try {
      final csvData = _scanRepository.exportToCSV();
      final fileName = 'ProScanner_History_${_getTimestamp()}.csv';

      final filePath = await _storageService.exportDataToFile(
        data: csvData,
        fileName: fileName,
        extension: 'csv',
      );

      return filePath;
    } catch (e) {
      print('Error exporting history to CSV: $e');
      return null;
    }
  }

  // Export scan history to JSON
  Future<String?> exportHistoryToJSON() async {
    try {
      final history = _scanRepository.getAllHistory();
      final jsonData = {
        'exportDate': DateTime.now().toIso8601String(),
        'appName': AppConstants.appName,
        'appVersion': AppConstants.appVersion,
        'totalItems': history.length,
        'items': history.map((item) => item.toJson()).toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
      final fileName = 'ProScanner_History_${_getTimestamp()}.json';

      final filePath = await _storageService.exportDataToFile(
        data: jsonString,
        fileName: fileName,
        extension: 'json',
      );

      return filePath;
    } catch (e) {
      print('Error exporting history to JSON: $e');
      return null;
    }
  }

  // Export settings to JSON
  Future<String?> exportSettingsToJSON() async {
    try {
      final settings = _settingsRepository.getSettings();
      final jsonData = {
        'exportDate': DateTime.now().toIso8601String(),
        'appName': AppConstants.appName,
        'appVersion': AppConstants.appVersion,
        'settings': settings.toJson(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
      final fileName = 'ProScanner_Settings_${_getTimestamp()}.json';

      final filePath = await _storageService.exportDataToFile(
        data: jsonString,
        fileName: fileName,
        extension: 'json',
      );

      return filePath;
    } catch (e) {
      print('Error exporting settings to JSON: $e');
      return null;
    }
  }

  // Export complete app data
  Future<String?> exportCompleteData() async {
    try {
      final history = _scanRepository.getAllHistory();
      final settings = _settingsRepository.getSettings();
      final statistics = _scanRepository.getStatistics();

      final completeData = {
        'exportDate': DateTime.now().toIso8601String(),
        'appName': AppConstants.appName,
        'appVersion': AppConstants.appVersion,
        'statistics': statistics,
        'settings': settings.toJson(),
        'history': history.map((item) => item.toJson()).toList(),
      };

      final jsonString = const JsonEncoder.withIndent(
        '  ',
      ).convert(completeData);
      final fileName = 'ProScanner_Complete_${_getTimestamp()}.json';

      final filePath = await _storageService.exportDataToFile(
        data: jsonString,
        fileName: fileName,
        extension: 'json',
      );

      return filePath;
    } catch (e) {
      print('Error exporting complete data: $e');
      return null;
    }
  }

  // Share CSV file
  Future<bool> shareCSVFile() async {
    try {
      final filePath = await exportHistoryToCSV();
      if (filePath == null) return false;

      final file = File(filePath);
      if (await file.exists()) {
        await Share.shareXFiles([XFile(filePath)]);
        return true;
      }
      return false;
    } catch (e) {
      print('Error sharing CSV file: $e');
      return false;
    }
  }

  // Share JSON file
  Future<bool> shareJSONFile() async {
    try {
      final filePath = await exportHistoryToJSON();
      if (filePath == null) return false;

      final file = File(filePath);
      if (await file.exists()) {
        await Share.shareXFiles([XFile(filePath)]);
        return true;
      }
      return false;
    } catch (e) {
      print('Error sharing JSON file: $e');
      return false;
    }
  }

  // Share complete data file
  Future<bool> shareCompleteDataFile() async {
    try {
      final filePath = await exportCompleteData();
      if (filePath == null) return false;

      final file = File(filePath);
      if (await file.exists()) {
        await Share.shareXFiles([XFile(filePath)]);
        return true;
      }
      return false;
    } catch (e) {
      print('Error sharing complete data file: $e');
      return false;
    }
  }

  // Export statistics to CSV
  Future<String?> exportStatisticsToCSV() async {
    try {
      final statistics = _scanRepository.getStatistics();
      final settings = _settingsRepository.getSettings();

      final csvBuffer = StringBuffer();
      csvBuffer.writeln('Statistic,Value');
      csvBuffer.writeln('Total Scans,${statistics['total']}');
      csvBuffer.writeln('Scanned Codes,${statistics['scanned']}');
      csvBuffer.writeln('Generated Codes,${statistics['generated']}');
      csvBuffer.writeln('URL Codes,${statistics['url']}');
      csvBuffer.writeln('Text Codes,${statistics['text']}');
      csvBuffer.writeln('WiFi Codes,${statistics['wifi']}');
      csvBuffer.writeln('Contact Codes,${statistics['contact']}');
      csvBuffer.writeln('Phone Codes,${statistics['phone']}');
      csvBuffer.writeln('Email Codes,${statistics['email']}');
      csvBuffer.writeln('Total Scans (Settings),${settings.totalScans}');
      csvBuffer.writeln(
        'Total Generated (Settings),${settings.totalGenerated}',
      );
      csvBuffer.writeln('Export Date,${DateTime.now().toIso8601String()}');

      final fileName = 'ProScanner_Statistics_${_getTimestamp()}.csv';

      final filePath = await _storageService.exportDataToFile(
        data: csvBuffer.toString(),
        fileName: fileName,
        extension: 'csv',
      );

      return filePath;
    } catch (e) {
      print('Error exporting statistics to CSV: $e');
      return null;
    }
  }

  // Export by date range
  Future<String?> exportHistoryByDateRange(DateTime start, DateTime end) async {
    try {
      final history = _scanRepository.getItemsByDateRange(start, end);
      final jsonData = {
        'exportDate': DateTime.now().toIso8601String(),
        'dateRange': {
          'start': start.toIso8601String(),
          'end': end.toIso8601String(),
        },
        'appName': AppConstants.appName,
        'appVersion': AppConstants.appVersion,
        'totalItems': history.length,
        'items': history.map((item) => item.toJson()).toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
      final fileName =
          'ProScanner_History_${_getDateString(start)}_to_${_getDateString(end)}.json';

      final filePath = await _storageService.exportDataToFile(
        data: jsonString,
        fileName: fileName,
        extension: 'json',
      );

      return filePath;
    } catch (e) {
      print('Error exporting history by date range: $e');
      return null;
    }
  }

  // Export by category
  Future<String?> exportHistoryByCategory(String category) async {
    try {
      final history = _scanRepository.getHistoryByCategory(category);
      final jsonData = {
        'exportDate': DateTime.now().toIso8601String(),
        'category': category,
        'appName': AppConstants.appName,
        'appVersion': AppConstants.appVersion,
        'totalItems': history.length,
        'items': history.map((item) => item.toJson()).toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
      final fileName = 'ProScanner_${category}_${_getTimestamp()}.json';

      final filePath = await _storageService.exportDataToFile(
        data: jsonString,
        fileName: fileName,
        extension: 'json',
      );

      return filePath;
    } catch (e) {
      print('Error exporting history by category: $e');
      return null;
    }
  }

  // Get export options
  List<Map<String, dynamic>> getExportOptions() {
    return [
      {
        'name': 'CSV Format',
        'description': 'Export scan history in CSV format',
        'extension': 'csv',
        'type': 'history',
      },
      {
        'name': 'JSON Format',
        'description': 'Export scan history in JSON format',
        'extension': 'json',
        'type': 'history',
      },
      {
        'name': 'Complete Data',
        'description': 'Export all app data including settings',
        'extension': 'json',
        'type': 'complete',
      },
      {
        'name': 'Statistics',
        'description': 'Export statistics in CSV format',
        'extension': 'csv',
        'type': 'statistics',
      },
    ];
  }

  // Get timestamp string
  String _getTimestamp() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
  }

  // Get date string
  String _getDateString(DateTime date) {
    return '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  }

  // Validate export data
  bool validateExportData(Map<String, dynamic> data) {
    try {
      // Check required fields
      if (!data.containsKey('exportDate') ||
          !data.containsKey('appName') ||
          !data.containsKey('appVersion')) {
        return false;
      }

      // Check if it's a valid date
      DateTime.parse(data['exportDate']);

      return true;
    } catch (e) {
      print('Error validating export data: $e');
      return false;
    }
  }

  // Get export file info
  Future<Map<String, dynamic>> getExportFileInfo(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final stat = await file.stat();
        return {
          'path': filePath,
          'size': stat.size,
          'modified': stat.modified,
          'exists': true,
        };
      }
      return {'path': filePath, 'size': 0, 'modified': null, 'exists': false};
    } catch (e) {
      print('Error getting export file info: $e');
      return {'path': filePath, 'size': 0, 'modified': null, 'exists': false};
    }
  }
}
