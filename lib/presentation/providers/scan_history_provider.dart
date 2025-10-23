import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/scan_repository.dart';
import '../../data/models/scan_history_model.dart';
import '../../core/utils/code_parser.dart';

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepository();
});

final scanHistoryProvider =
    StateNotifierProvider<ScanHistoryNotifier, List<ScanHistoryModel>>((ref) {
      final repository = ref.read(scanRepositoryProvider);
      return ScanHistoryNotifier(repository);
    });

final scanHistoryFilterProvider = StateProvider<String>((ref) => 'All');

final scanHistorySearchProvider = StateProvider<String>((ref) => '');

class ScanHistoryNotifier extends StateNotifier<List<ScanHistoryModel>> {
  final ScanRepository _repository;

  ScanHistoryNotifier(this._repository) : super([]) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    await _repository.initialize();
    state = _repository.getAllHistory();
  }

  // Add scanned code
  Future<void> addScannedCode({
    required String content,
    required CodeType codeType,
    Map<String, String>? metadata,
  }) async {
    await _repository.addScannedCode(
      content: content,
      codeType: codeType,
      metadata: metadata,
    );
    await _loadHistory();
  }

  // Add generated code
  Future<void> addGeneratedCode({
    required String content,
    required String type,
    String? imagePath,
  }) async {
    await _repository.addGeneratedCode(
      content: content,
      type: type,
      imagePath: imagePath,
    );
    await _loadHistory();
  }

  // Delete item
  Future<void> deleteItem(String id) async {
    await _repository.deleteItem(id);
    await _loadHistory();
  }

  // Clear all history
  Future<void> clearAllHistory() async {
    await _repository.clearAllHistory();
    state = [];
  }

  // Clear history by category
  Future<void> clearHistoryByCategory(String category) async {
    await _repository.clearHistoryByCategory(category);
    await _loadHistory();
  }

  // Get filtered history
  List<ScanHistoryModel> getFilteredHistory(String filter, String search) {
    List<ScanHistoryModel> filtered = state;

    // Apply category filter
    if (filter != 'All') {
      filtered = filtered.where((item) => item.category == filter).toList();
    }

    // Apply search filter
    if (search.isNotEmpty) {
      final lowercaseSearch = search.toLowerCase();
      filtered =
          filtered
              .where(
                (item) =>
                    item.content.toLowerCase().contains(lowercaseSearch) ||
                    item.type.toLowerCase().contains(lowercaseSearch),
              )
              .toList();
    }

    return filtered;
  }

  // Get history by category
  List<ScanHistoryModel> getHistoryByCategory(String category) {
    return _repository.getHistoryByCategory(category);
  }

  // Get scanned codes
  List<ScanHistoryModel> getScannedCodes() {
    return _repository.getScannedCodes();
  }

  // Get generated codes
  List<ScanHistoryModel> getGeneratedCodes() {
    return _repository.getGeneratedCodes();
  }

  // Get recent items
  List<ScanHistoryModel> getRecentItems({int limit = 10}) {
    return _repository.getRecentItems(limit: limit);
  }

  // Get statistics
  Map<String, int> getStatistics() {
    return _repository.getStatistics();
  }

  // Search history
  List<ScanHistoryModel> searchHistory(String query) {
    return _repository.searchHistory(query);
  }

  // Get item by ID
  ScanHistoryModel? getItemById(String id) {
    return _repository.getItemById(id);
  }

  // Update item
  Future<void> updateItem(ScanHistoryModel item) async {
    await _repository.updateItem(item);
    await _loadHistory();
  }

  // Export to CSV
  String exportToCSV() {
    return _repository.exportToCSV();
  }

  // Get count by type
  int getCountByType(String type) {
    return _repository.getCountByType(type);
  }

  // Get count by category
  int getCountByCategory(String category) {
    return _repository.getCountByCategory(category);
  }

  // Refresh history
  Future<void> refresh() async {
    await _loadHistory();
  }
}
