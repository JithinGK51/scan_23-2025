import 'package:hive_flutter/hive_flutter.dart';
import '../models/app_settings_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/themes/app_theme.dart';

class SettingsRepository {
  late Box<AppSettingsModel> _settingsBox;
  static const String _settingsKey = 'app_settings';

  Future<void> initialize() async {
    _settingsBox = Hive.box<AppSettingsModel>(AppConstants.settingsBoxName);

    // Initialize with default settings if not exists
    if (!_settingsBox.containsKey(_settingsKey)) {
      await saveSettings(AppSettingsModel());
    }
  }

  // Get current settings
  AppSettingsModel getSettings() {
    return _settingsBox.get(_settingsKey) ?? AppSettingsModel();
  }

  // Save settings
  Future<void> saveSettings(AppSettingsModel settings) async {
    await _settingsBox.put(_settingsKey, settings);
  }

  // Update theme mode
  Future<void> updateThemeMode(AppThemeMode themeMode) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(themeMode: themeMode);
    await saveSettings(updatedSettings);
  }

  // Update auto save setting
  Future<void> updateAutoSaveToHistory(bool autoSave) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      autoSaveToHistory: autoSave,
    );
    await saveSettings(updatedSettings);
  }

  // Update auto flash setting
  Future<void> updateAutoFlashOnLowLight(bool autoFlash) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      autoFlashOnLowLight: autoFlash,
    );
    await saveSettings(updatedSettings);
  }

  // Update batch scan mode
  Future<void> updateBatchScanMode(bool batchMode) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(batchScanMode: batchMode);
    await saveSettings(updatedSettings);
  }

  // Update vibration setting
  Future<void> updateVibrationEnabled(bool vibration) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      vibrationEnabled: vibration,
    );
    await saveSettings(updatedSettings);
  }

  // Update sound setting
  Future<void> updateSoundEnabled(bool sound) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(soundEnabled: sound);
    await saveSettings(updatedSettings);
  }

  // Update scan sensitivity
  Future<void> updateScanSensitivity(double sensitivity) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      scanSensitivity: sensitivity,
    );
    await saveSettings(updatedSettings);
  }

  // Update show scan frame setting
  Future<void> updateShowScanFrame(bool showFrame) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(showScanFrame: showFrame);
    await saveSettings(updatedSettings);
  }

  // Update show laser animation setting
  Future<void> updateShowLaserAnimation(bool showLaser) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      showLaserAnimation: showLaser,
    );
    await saveSettings(updatedSettings);
  }

  // Update language
  Future<void> updateLanguage(String language) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(language: language);
    await saveSettings(updatedSettings);
  }

  // Mark first launch as completed
  Future<void> markFirstLaunchCompleted() async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(firstLaunch: false);
    await saveSettings(updatedSettings);
  }

  // Update last export date
  Future<void> updateLastExportDate(DateTime date) async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(lastExportDate: date);
    await saveSettings(updatedSettings);
  }

  // Increment total scans
  Future<void> incrementTotalScans() async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      totalScans: currentSettings.totalScans + 1,
    );
    await saveSettings(updatedSettings);
  }

  // Increment total generated
  Future<void> incrementTotalGenerated() async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      totalGenerated: currentSettings.totalGenerated + 1,
    );
    await saveSettings(updatedSettings);
  }

  // Reset statistics
  Future<void> resetStatistics() async {
    final currentSettings = getSettings();
    final updatedSettings = currentSettings.copyWith(
      totalScans: 0,
      totalGenerated: 0,
    );
    await saveSettings(updatedSettings);
  }

  // Get specific setting values
  AppThemeMode getThemeMode() => getSettings().themeMode;
  bool getAutoSaveToHistory() => getSettings().autoSaveToHistory;
  bool getAutoFlashOnLowLight() => getSettings().autoFlashOnLowLight;
  bool getBatchScanMode() => getSettings().batchScanMode;
  bool getVibrationEnabled() => getSettings().vibrationEnabled;
  bool getSoundEnabled() => getSettings().soundEnabled;
  double getScanSensitivity() => getSettings().scanSensitivity;
  bool getShowScanFrame() => getSettings().showScanFrame;
  bool getShowLaserAnimation() => getSettings().showLaserAnimation;
  String getLanguage() => getSettings().language;
  bool getFirstLaunch() => getSettings().firstLaunch;
  DateTime? getLastExportDate() => getSettings().lastExportDate;
  int getTotalScans() => getSettings().totalScans;
  int getTotalGenerated() => getSettings().totalGenerated;

  // Export settings to JSON
  Map<String, dynamic> exportSettings() {
    return getSettings().toJson();
  }

  // Import settings from JSON
  Future<void> importSettings(Map<String, dynamic> json) async {
    final settings = AppSettingsModel.fromJson(json);
    await saveSettings(settings);
  }

  // Reset to default settings
  Future<void> resetToDefaults() async {
    await saveSettings(AppSettingsModel());
  }

  // Check if settings exist
  bool hasSettings() {
    return _settingsBox.containsKey(_settingsKey);
  }

  // Get settings version (for migration purposes)
  String getSettingsVersion() {
    return '1.0.0'; // Update this when settings structure changes
  }
}
