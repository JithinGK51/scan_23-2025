import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/models/app_settings_model.dart';
import '../../core/themes/app_theme.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsModel>((ref) {
      final repository = ref.read(settingsRepositoryProvider);
      return SettingsNotifier(repository);
    });

class SettingsNotifier extends StateNotifier<AppSettingsModel> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(AppSettingsModel()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await _repository.initialize();
    state = _repository.getSettings();
  }

  // Update theme mode
  Future<void> updateThemeMode(AppThemeMode themeMode) async {
    await _repository.updateThemeMode(themeMode);
    state = _repository.getSettings();
  }

  // Update auto save to history
  Future<void> updateAutoSaveToHistory(bool autoSave) async {
    await _repository.updateAutoSaveToHistory(autoSave);
    state = _repository.getSettings();
  }

  // Update auto flash on low light
  Future<void> updateAutoFlashOnLowLight(bool autoFlash) async {
    await _repository.updateAutoFlashOnLowLight(autoFlash);
    state = _repository.getSettings();
  }

  // Update batch scan mode
  Future<void> updateBatchScanMode(bool batchMode) async {
    await _repository.updateBatchScanMode(batchMode);
    state = _repository.getSettings();
  }

  // Update vibration enabled
  Future<void> updateVibrationEnabled(bool vibration) async {
    await _repository.updateVibrationEnabled(vibration);
    state = _repository.getSettings();
  }

  // Update sound enabled
  Future<void> updateSoundEnabled(bool sound) async {
    await _repository.updateSoundEnabled(sound);
    state = _repository.getSettings();
  }

  // Update scan sensitivity
  Future<void> updateScanSensitivity(double sensitivity) async {
    await _repository.updateScanSensitivity(sensitivity);
    state = _repository.getSettings();
  }

  // Update show scan frame
  Future<void> updateShowScanFrame(bool showFrame) async {
    await _repository.updateShowScanFrame(showFrame);
    state = _repository.getSettings();
  }

  // Update show laser animation
  Future<void> updateShowLaserAnimation(bool showLaser) async {
    await _repository.updateShowLaserAnimation(showLaser);
    state = _repository.getSettings();
  }

  // Update language
  Future<void> updateLanguage(String language) async {
    await _repository.updateLanguage(language);
    state = _repository.getSettings();
  }

  // Mark first launch as completed
  Future<void> markFirstLaunchCompleted() async {
    await _repository.markFirstLaunchCompleted();
    state = _repository.getSettings();
  }

  // Update last export date
  Future<void> updateLastExportDate(DateTime date) async {
    await _repository.updateLastExportDate(date);
    state = _repository.getSettings();
  }

  // Increment total scans
  Future<void> incrementTotalScans() async {
    await _repository.incrementTotalScans();
    state = _repository.getSettings();
  }

  // Increment total generated
  Future<void> incrementTotalGenerated() async {
    await _repository.incrementTotalGenerated();
    state = _repository.getSettings();
  }

  // Reset statistics
  Future<void> resetStatistics() async {
    await _repository.resetStatistics();
    state = _repository.getSettings();
  }

  // Export settings
  Map<String, dynamic> exportSettings() {
    return _repository.exportSettings();
  }

  // Import settings
  Future<void> importSettings(Map<String, dynamic> json) async {
    await _repository.importSettings(json);
    state = _repository.getSettings();
  }

  // Reset to defaults
  Future<void> resetToDefaults() async {
    await _repository.resetToDefaults();
    state = _repository.getSettings();
  }

  // Get specific setting values
  AppThemeMode getThemeMode() => _repository.getThemeMode();
  bool getAutoSaveToHistory() => _repository.getAutoSaveToHistory();
  bool getAutoFlashOnLowLight() => _repository.getAutoFlashOnLowLight();
  bool getBatchScanMode() => _repository.getBatchScanMode();
  bool getVibrationEnabled() => _repository.getVibrationEnabled();
  bool getSoundEnabled() => _repository.getSoundEnabled();
  double getScanSensitivity() => _repository.getScanSensitivity();
  bool getShowScanFrame() => _repository.getShowScanFrame();
  bool getShowLaserAnimation() => _repository.getShowLaserAnimation();
  String getLanguage() => _repository.getLanguage();
  bool getFirstLaunch() => _repository.getFirstLaunch();
  DateTime? getLastExportDate() => _repository.getLastExportDate();
  int getTotalScans() => _repository.getTotalScans();
  int getTotalGenerated() => _repository.getTotalGenerated();

  // Check if settings exist
  bool hasSettings() {
    return _repository.hasSettings();
  }

  // Get settings version
  String getSettingsVersion() {
    return _repository.getSettingsVersion();
  }

  // Refresh settings
  Future<void> refresh() async {
    state = _repository.getSettings();
  }
}
