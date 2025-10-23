// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generated_code_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GeneratedCodeModelAdapter extends TypeAdapter<GeneratedCodeModel> {
  @override
  final int typeId = 1;

  @override
  GeneratedCodeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GeneratedCodeModel(
      id: fields[0] as String,
      content: fields[1] as String,
      type: fields[2] as String,
      timestamp: fields[3] as DateTime,
      imagePath: fields[4] as String?,
      parameters: (fields[5] as Map?)?.cast<String, dynamic>(),
      isQRCode: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, GeneratedCodeModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.imagePath)
      ..writeByte(5)
      ..write(obj.parameters)
      ..writeByte(6)
      ..write(obj.isQRCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeneratedCodeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
