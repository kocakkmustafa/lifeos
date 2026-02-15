// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'life_pillar_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LifePillarModelAdapter extends TypeAdapter<LifePillarModel> {
  @override
  final int typeId = 200;

  @override
  LifePillarModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LifePillarModel(
      id: fields[0] as String,
      name: fields[1] as String,
      score: fields[2] as double,
      relatedGoalIds: (fields[3] as List).cast<String>(),
      description: fields[4] as String,
      colorValue: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, LifePillarModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.score)
      ..writeByte(3)
      ..write(obj.relatedGoalIds)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.colorValue);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LifePillarModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
