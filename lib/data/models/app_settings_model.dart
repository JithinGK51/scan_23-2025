import 'package:hive/hive.dart';
import '../../core/themes/app_theme.dart';

part 'app_settings_model.g.dart';

@HiveType(typeId: 2)
class AppSettingsModel extends HiveObject {
  @HiveField(0)
  final AppThemeMode themeMode;

  @HiveField(1)
  final bool autoSaveToHistory;

  @HiveField(2)
  final bool autoFlashOnLowLight;

  @HiveField(3)
  final bool batchScanMode;

  @HiveField(4)
  final bool vibrationEnabled;

  @HiveField(5)
  final bool soundEnabled;

  @HiveField(6)
  final double scanSensitivity;

  @HiveField(7)
  final bool showScanFrame;

  @HiveField(8)
  final bool showLaserAnimation;

  @HiveField(9)
  final String language;

  @HiveField(10)
  final bool firstLaunch;

  @HiveField(11)
  final DateTime? lastExportDate;

  @HiveField(12)
  final int totalScans;

  @HiveField(13)
  final int totalGenerated;

  AppSettingsModel({
    this.themeMode = AppThemeMode.system,
    this.autoSaveToHistory = true,
    this.autoFlashOnLowLight = false,
    this.batchScanMode = false,
    this.vibrationEnabled = true,
    this.soundEnabled = true,
    this.scanSensitivity = 0.5,
    this.showScanFrame = true,
    this.showLaserAnimation = true,
    this.language = 'en',
    this.firstLaunch = true,
    this.lastExportDate,
    this.totalScans = 0,
    this.totalGenerated = 0,
  });

  AppSettingsModel copyWith({
    AppThemeMode? themeMode,
    bool? autoSaveToHistory,
    bool? autoFlashOnLowLight,
    bool? batchScanMode,
    bool? vibrationEnabled,
    bool? soundEnabled,
    double? scanSensitivity,
    bool? showScanFrame,
    bool? showLaserAnimation,
    String? language,
    bool? firstLaunch,
    DateTime? lastExportDate,
    int? totalScans,
    int? totalGenerated,
  }) {
    return AppSettingsModel(
      themeMode: themeMode ?? this.themeMode,
      autoSaveToHistory: autoSaveToHistory ?? this.autoSaveToHistory,
      autoFlashOnLowLight: autoFlashOnLowLight ?? this.autoFlashOnLowLight,
      batchScanMode: batchScanMode ?? this.batchScanMode,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      scanSensitivity: scanSensitivity ?? this.scanSensitivity,
      showScanFrame: showScanFrame ?? this.showScanFrame,
      showLaserAnimation: showLaserAnimation ?? this.showLaserAnimation,
      language: language ?? this.language,
      firstLaunch: firstLaunch ?? this.firstLaunch,
      lastExportDate: lastExportDate ?? this.lastExportDate,
      totalScans: totalScans ?? this.totalScans,
      totalGenerated: totalGenerated ?? this.totalGenerated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'autoSaveToHistory': autoSaveToHistory,
      'autoFlashOnLowLight': autoFlashOnLowLight,
      'batchScanMode': batchScanMode,
      'vibrationEnabled': vibrationEnabled,
      'soundEnabled': soundEnabled,
      'scanSensitivity': scanSensitivity,
      'showScanFrame': showScanFrame,
      'showLaserAnimation': showLaserAnimation,
      'language': language,
      'firstLaunch': firstLaunch,
      'lastExportDate': lastExportDate?.toIso8601String(),
      'totalScans': totalScans,
      'totalGenerated': totalGenerated,
    };
  }

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      themeMode: AppThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => AppThemeMode.system,
      ),
      autoSaveToHistory: json['autoSaveToHistory'] ?? true,
      autoFlashOnLowLight: json['autoFlashOnLowLight'] ?? false,
      batchScanMode: json['batchScanMode'] ?? false,
      vibrationEnabled: json['vibrationEnabled'] ?? true,
      soundEnabled: json['soundEnabled'] ?? true,
      scanSensitivity: (json['scanSensitivity'] ?? 0.5).toDouble(),
      showScanFrame: json['showScanFrame'] ?? true,
      showLaserAnimation: json['showLaserAnimation'] ?? true,
      language: json['language'] ?? 'en',
      firstLaunch: json['firstLaunch'] ?? true,
      lastExportDate:
          json['lastExportDate'] != null
              ? DateTime.parse(json['lastExportDate'])
              : null,
      totalScans: json['totalScans'] ?? 0,
      totalGenerated: json['totalGenerated'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'AppSettingsModel(themeMode: $themeMode, autoSaveToHistory: $autoSaveToHistory, autoFlashOnLowLight: $autoFlashOnLowLight, batchScanMode: $batchScanMode, vibrationEnabled: $vibrationEnabled, soundEnabled: $soundEnabled, scanSensitivity: $scanSensitivity, showScanFrame: $showScanFrame, showLaserAnimation: $showLaserAnimation, language: $language, firstLaunch: $firstLaunch, totalScans: $totalScans, totalGenerated: $totalGenerated)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettingsModel &&
        other.themeMode == themeMode &&
        other.autoSaveToHistory == autoSaveToHistory &&
        other.autoFlashOnLowLight == autoFlashOnLowLight &&
        other.batchScanMode == batchScanMode &&
        other.vibrationEnabled == vibrationEnabled &&
        other.soundEnabled == soundEnabled &&
        other.scanSensitivity == scanSensitivity &&
        other.showScanFrame == showScanFrame &&
        other.showLaserAnimation == showLaserAnimation &&
        other.language == language &&
        other.firstLaunch == firstLaunch &&
        other.totalScans == totalScans &&
        other.totalGenerated == totalGenerated;
  }

  @override
  int get hashCode {
    return Object.hash(
      themeMode,
      autoSaveToHistory,
      autoFlashOnLowLight,
      batchScanMode,
      vibrationEnabled,
      soundEnabled,
      scanSensitivity,
      showScanFrame,
      showLaserAnimation,
      language,
      firstLaunch,
      totalScans,
      totalGenerated,
    );
  }
}
