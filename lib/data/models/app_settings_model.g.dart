// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsModelAdapter extends TypeAdapter<AppSettingsModel> {
  @override
  final int typeId = 2;

  @override
  AppSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettingsModel(
      themeMode: fields[0] as AppThemeMode,
      autoSaveToHistory: fields[1] as bool,
      autoFlashOnLowLight: fields[2] as bool,
      batchScanMode: fields[3] as bool,
      vibrationEnabled: fields[4] as bool,
      soundEnabled: fields[5] as bool,
      scanSensitivity: fields[6] as double,
      showScanFrame: fields[7] as bool,
      showLaserAnimation: fields[8] as bool,
      language: fields[9] as String,
      firstLaunch: fields[10] as bool,
      lastExportDate: fields[11] as DateTime?,
      totalScans: fields[12] as int,
      totalGenerated: fields[13] as int,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettingsModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.themeMode)
      ..writeByte(1)
      ..write(obj.autoSaveToHistory)
      ..writeByte(2)
      ..write(obj.autoFlashOnLowLight)
      ..writeByte(3)
      ..write(obj.batchScanMode)
      ..writeByte(4)
      ..write(obj.vibrationEnabled)
      ..writeByte(5)
      ..write(obj.soundEnabled)
      ..writeByte(6)
      ..write(obj.scanSensitivity)
      ..writeByte(7)
      ..write(obj.showScanFrame)
      ..writeByte(8)
      ..write(obj.showLaserAnimation)
      ..writeByte(9)
      ..write(obj.language)
      ..writeByte(10)
      ..write(obj.firstLaunch)
      ..writeByte(11)
      ..write(obj.lastExportDate)
      ..writeByte(12)
      ..write(obj.totalScans)
      ..writeByte(13)
      ..write(obj.totalGenerated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
