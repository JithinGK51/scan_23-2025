import 'package:hive_flutter/hive_flutter.dart';
import '../models/scan_history_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/code_parser.dart';

class ScanRepository {
  late Box<ScanHistoryModel> _historyBox;

  Future<void> initialize() async {
    _historyBox = Hive.box<ScanHistoryModel>(AppConstants.historyBoxName);
  }

  // Add scanned code to history
  Future<void> addScannedCode({
    required String content,
    required CodeType codeType,
    Map<String, String>? metadata,
  }) async {
    final scanHistory = ScanHistoryModel.fromScannedCode(
      content: content,
      codeType: codeType,
      metadata: metadata,
    );

    await _historyBox.put(scanHistory.id, scanHistory);
  }

  // Add generated code to history
  Future<void> addGeneratedCode({
    required String content,
    required String type,
    String? imagePath,
  }) async {
    final generatedCode = ScanHistoryModel.fromGeneratedCode(
      content: content,
      type: type,
      imagePath: imagePath,
    );

    await _historyBox.put(generatedCode.id, generatedCode);
  }

  // Get all scan history
  List<ScanHistoryModel> getAllHistory() {
    return _historyBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Get history by category
  List<ScanHistoryModel> getHistoryByCategory(String category) {
    return _historyBox.values
        .where((item) => item.category == category)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Get scanned codes only
  List<ScanHistoryModel> getScannedCodes() {
    return _historyBox.values.where((item) => !item.isGenerated).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Get generated codes only
  List<ScanHistoryModel> getGeneratedCodes() {
    return _historyBox.values.where((item) => item.isGenerated).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Get history by type
  List<ScanHistoryModel> getHistoryByType(String type) {
    return _historyBox.values.where((item) => item.type == type).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Search history
  List<ScanHistoryModel> searchHistory(String query) {
    final lowercaseQuery = query.toLowerCase();
    return _historyBox.values
        .where(
          (item) =>
              item.content.toLowerCase().contains(lowercaseQuery) ||
              item.type.toLowerCase().contains(lowercaseQuery),
        )
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Delete specific item
  Future<void> deleteItem(String id) async {
    await _historyBox.delete(id);
  }

  // Delete all history
  Future<void> clearAllHistory() async {
    await _historyBox.clear();
  }

  // Delete history by category
  Future<void> clearHistoryByCategory(String category) async {
    final itemsToDelete =
        _historyBox.values
            .where((item) => item.category == category)
            .map((item) => item.id)
            .toList();

    for (final id in itemsToDelete) {
      await _historyBox.delete(id);
    }
  }

  // Get statistics
  Map<String, int> getStatistics() {
    final allItems = _historyBox.values.toList();

    return {
      'total': allItems.length,
      'scanned': allItems.where((item) => !item.isGenerated).length,
      'generated': allItems.where((item) => item.isGenerated).length,
      'url': allItems.where((item) => item.type == 'url').length,
      'text': allItems.where((item) => item.type == 'text').length,
      'wifi': allItems.where((item) => item.type == 'wifi').length,
      'contact': allItems.where((item) => item.type == 'contact').length,
      'phone': allItems.where((item) => item.type == 'phone').length,
      'email': allItems.where((item) => item.type == 'email').length,
    };
  }

  // Get recent items
  List<ScanHistoryModel> getRecentItems({int limit = 10}) {
    return _historyBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp))
      ..take(limit);
  }

  // Get items by date range
  List<ScanHistoryModel> getItemsByDateRange(DateTime start, DateTime end) {
    return _historyBox.values
        .where(
          (item) =>
              item.timestamp.isAfter(start) && item.timestamp.isBefore(end),
        )
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Export to CSV format
  String exportToCSV() {
    final items = getAllHistory();
    final csvBuffer = StringBuffer();

    // Add header
    csvBuffer.writeln(AppConstants.csvHeader);

    // Add data rows
    for (final item in items) {
      csvBuffer.writeln(
        '${item.type},'
        '${item.content.replaceAll(',', ';')},'
        '${item.timestamp.toIso8601String()},'
        '${item.category}',
      );
    }

    return csvBuffer.toString();
  }

  // Get item by ID
  ScanHistoryModel? getItemById(String id) {
    return _historyBox.get(id);
  }

  // Update item
  Future<void> updateItem(ScanHistoryModel item) async {
    await _historyBox.put(item.id, item);
  }

  // Get count by type
  int getCountByType(String type) {
    return _historyBox.values.where((item) => item.type == type).length;
  }

  // Get count by category
  int getCountByCategory(String category) {
    return _historyBox.values.where((item) => item.category == category).length;
  }
}
