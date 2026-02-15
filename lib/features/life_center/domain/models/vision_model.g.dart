// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vision_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VisionModelAdapter extends TypeAdapter<VisionModel> {
  @override
  final int typeId = 201;

  @override
  VisionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VisionModel(
      id: fields[0] as String,
      horizonYears: fields[1] as int,
      title: fields[2] as String,
      description: fields[3] as String,
      checkpoints: (fields[4] as List).cast<VisionCheckpoint>(),
    );
  }

  @override
  void write(BinaryWriter writer, VisionModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.horizonYears)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.checkpoints);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class VisionCheckpointAdapter extends TypeAdapter<VisionCheckpoint> {
  @override
  final int typeId = 202;

  @override
  VisionCheckpoint read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VisionCheckpoint(
      id: fields[0] as String,
      title: fields[1] as String,
      isCompleted: fields[2] as bool,
      dueDate: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, VisionCheckpoint obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.isCompleted)
      ..writeByte(3)
      ..write(obj.dueDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionCheckpointAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
