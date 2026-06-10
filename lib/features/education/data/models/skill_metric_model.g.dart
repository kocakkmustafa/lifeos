// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_metric_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SkillMetricModelAdapter extends TypeAdapter<SkillMetricModel> {
  @override
  final typeId = 31;

  @override
  SkillMetricModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SkillMetricModel()
      ..skillName = fields[0] as String
      ..score = (fields[1] as num).toDouble()
      ..trendDirection = fields[2] as String
      ..lastUpdated = fields[3] as DateTime;
  }

  @override
  void write(BinaryWriter writer, SkillMetricModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.skillName)
      ..writeByte(1)
      ..write(obj.score)
      ..writeByte(2)
      ..write(obj.trendDirection)
      ..writeByte(3)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillMetricModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
