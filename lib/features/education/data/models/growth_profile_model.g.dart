// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'growth_profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GrowthProfileModelAdapter extends TypeAdapter<GrowthProfileModel> {
  @override
  final typeId = 30;

  @override
  GrowthProfileModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GrowthProfileModel()
      ..careerGoal = fields[0] as String
      ..interests = (fields[1] as List).cast<String>()
      ..skillLevel = fields[2] as String
      ..timeHorizonMonths = (fields[3] as num).toInt()
      ..learningPreference = fields[4] as String
      ..preferredStudyHours = (fields[5] as List).cast<int>()
      ..focusIntensity = fields[6] as String
      ..lastUpdated = fields[7] as DateTime;
  }

  @override
  void write(BinaryWriter writer, GrowthProfileModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.careerGoal)
      ..writeByte(1)
      ..write(obj.interests)
      ..writeByte(2)
      ..write(obj.skillLevel)
      ..writeByte(3)
      ..write(obj.timeHorizonMonths)
      ..writeByte(4)
      ..write(obj.learningPreference)
      ..writeByte(5)
      ..write(obj.preferredStudyHours)
      ..writeByte(6)
      ..write(obj.focusIntensity)
      ..writeByte(7)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrowthProfileModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
