// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'strategic_goal_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StrategicGoalAdapter extends TypeAdapter<StrategicGoal> {
  @override
  final int typeId = 203;

  @override
  StrategicGoal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StrategicGoal(
      id: fields[0] as String,
      title: fields[1] as String,
      domain: fields[2] as String,
      description: fields[3] as String,
      subGoalIds: (fields[4] as List).cast<String>(),
      progressType: fields[5] as String,
      progress: fields[6] as double,
      deadline: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, StrategicGoal obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.domain)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.subGoalIds)
      ..writeByte(5)
      ..write(obj.progressType)
      ..writeByte(6)
      ..write(obj.progress)
      ..writeByte(7)
      ..write(obj.deadline);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StrategicGoalAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
