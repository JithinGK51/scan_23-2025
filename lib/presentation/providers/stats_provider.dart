import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/scan_repository.dart';
import '../../data/repositories/settings_repository.dart';

final statsProvider = Provider<StatsNotifier>((ref) {
  final scanRepository = ref.read(scanRepositoryProvider);
  final settingsRepository = ref.read(settingsRepositoryProvider);
  return StatsNotifier(scanRepository, settingsRepository);
});

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepository();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class StatsNotifier {
  final ScanRepository _scanRepository;
  final SettingsRepository _settingsRepository;

  StatsNotifier(this._scanRepository, this._settingsRepository);

  // Get all statistics
  Map<String, dynamic> getAllStatistics() {
    final scanStats = _scanRepository.getStatistics();
    final settings = _settingsRepository.getSettings();

    return {
      'totalScans': scanStats['total'] ?? 0,
      'scannedCodes': scanStats['scanned'] ?? 0,
      'generatedCodes': scanStats['generated'] ?? 0,
      'urlCodes': scanStats['url'] ?? 0,
      'textCodes': scanStats['text'] ?? 0,
      'wifiCodes': scanStats['wifi'] ?? 0,
      'contactCodes': scanStats['contact'] ?? 0,
      'phoneCodes': scanStats['phone'] ?? 0,
      'emailCodes': scanStats['email'] ?? 0,
      'totalScansFromSettings': settings.totalScans,
      'totalGeneratedFromSettings': settings.totalGenerated,
      'lastExportDate': settings.lastExportDate,
    };
  }

  // Get scan statistics
  Map<String, int> getScanStatistics() {
    return _scanRepository.getStatistics();
  }

  // Get most scanned type
  String getMostScannedType() {
    final stats = _scanRepository.getStatistics();
    final typeStats = {
      'url': stats['url'] ?? 0,
      'text': stats['text'] ?? 0,
      'wifi': stats['wifi'] ?? 0,
      'contact': stats['contact'] ?? 0,
      'phone': stats['phone'] ?? 0,
      'email': stats['email'] ?? 0,
    };

    if (typeStats.values.every((count) => count == 0)) {
      return 'None';
    }

    final maxEntry = typeStats.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    return maxEntry.key;
  }

  // Get QR vs Barcode ratio
  Map<String, int> getQRBarcodeRatio() {
    final stats = _scanRepository.getStatistics();
    final qrCount =
        (stats['url'] ?? 0) +
        (stats['text'] ?? 0) +
        (stats['wifi'] ?? 0) +
        (stats['contact'] ?? 0) +
        (stats['phone'] ?? 0) +
        (stats['email'] ?? 0);
    final barcodeCount = stats['total'] ?? 0 - qrCount;

    return {'qr': qrCount, 'barcode': barcodeCount};
  }

  // Get category breakdown
  Map<String, int> getCategoryBreakdown() {
    final stats = _scanRepository.getStatistics();
    return {
      'Scanned': stats['scanned'] ?? 0,
      'Generated': stats['generated'] ?? 0,
    };
  }

  // Get type breakdown
  Map<String, int> getTypeBreakdown() {
    final stats = _scanRepository.getStatistics();
    return {
      'URL': stats['url'] ?? 0,
      'Text': stats['text'] ?? 0,
      'WiFi': stats['wifi'] ?? 0,
      'Contact': stats['contact'] ?? 0,
      'Phone': stats['phone'] ?? 0,
      'Email': stats['email'] ?? 0,
    };
  }

  // Get recent activity (last 7 days)
  Map<String, int> getRecentActivity() {
    final now = DateTime.now();
    final last7Days = <String, int>{};

    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final dayName = _getDayName(date.weekday);
      last7Days[dayName] = 0; // This would need actual implementation
    }

    return last7Days;
  }

  // Get scan frequency
  Map<String, int> getScanFrequency() {
    final history = _scanRepository.getAllHistory();
    final frequency = <String, int>{};

    for (final item in history) {
      final hour = item.timestamp.hour;
      final timeSlot = _getTimeSlot(hour);
      frequency[timeSlot] = (frequency[timeSlot] ?? 0) + 1;
    }

    return frequency;
  }

  // Get top scanned items
  List<Map<String, dynamic>> getTopScannedItems({int limit = 5}) {
    final history = _scanRepository.getAllHistory();
    final itemCounts = <String, int>{};

    for (final item in history) {
      final key = '${item.type}:${item.content}';
      itemCounts[key] = (itemCounts[key] ?? 0) + 1;
    }

    final sortedItems =
        itemCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return sortedItems.take(limit).map((entry) {
      final parts = entry.key.split(':');
      return {
        'type': parts[0],
        'content': parts.length > 1 ? parts[1] : '',
        'count': entry.value,
      };
    }).toList();
  }

  // Get scan trends
  Map<String, List<int>> getScanTrends() {
    final history = _scanRepository.getAllHistory();
    final trends = <String, List<int>>{
      'total': List.filled(7, 0),
      'scanned': List.filled(7, 0),
      'generated': List.filled(7, 0),
    };

    final now = DateTime.now();
    for (final item in history) {
      final daysAgo = now.difference(item.timestamp).inDays;
      if (daysAgo < 7) {
        final index = 6 - daysAgo;
        trends['total']![index]++;
        if (item.isGenerated) {
          trends['generated']![index]++;
        } else {
          trends['scanned']![index]++;
        }
      }
    }

    return trends;
  }

  // Get export statistics
  Map<String, dynamic> getExportStatistics() {
    final settings = _settingsRepository.getSettings();
    return {
      'lastExportDate': settings.lastExportDate,
      'totalExports': settings.lastExportDate != null ? 1 : 0,
      'hasExported': settings.lastExportDate != null,
    };
  }

  // Get performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    final stats = _scanRepository.getStatistics();
    final total = stats['total'] ?? 0;

    if (total == 0) {
      return {
        'averageScansPerDay': 0.0,
        'mostActiveHour': 'N/A',
        'scanSuccessRate': 0.0,
      };
    }

    final history = _scanRepository.getAllHistory();
    final firstScan =
        history.isNotEmpty ? history.last.timestamp : DateTime.now();
    final daysSinceFirst = DateTime.now().difference(firstScan).inDays + 1;
    final averageScansPerDay = total / daysSinceFirst;

    final frequency = getScanFrequency();
    final mostActiveHour =
        frequency.isNotEmpty
            ? frequency.entries.reduce((a, b) => a.value > b.value ? a : b).key
            : 'N/A';

    return {
      'averageScansPerDay': averageScansPerDay,
      'mostActiveHour': mostActiveHour,
      'scanSuccessRate': 100.0, // This would need actual implementation
    };
  }

  // Helper methods
  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getTimeSlot(int hour) {
    if (hour >= 6 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 18) return 'Afternoon';
    if (hour >= 18 && hour < 22) return 'Evening';
    return 'Night';
  }

  // Get summary statistics
  Map<String, dynamic> getSummaryStatistics() {
    final allStats = getAllStatistics();
    final performance = getPerformanceMetrics();

    return {
      'totalScans': allStats['totalScans'],
      'mostScannedType': getMostScannedType(),
      'averageScansPerDay': performance['averageScansPerDay'],
      'mostActiveHour': performance['mostActiveHour'],
      'qrBarcodeRatio': getQRBarcodeRatio(),
      'lastExportDate': allStats['lastExportDate'],
    };
  }
}
