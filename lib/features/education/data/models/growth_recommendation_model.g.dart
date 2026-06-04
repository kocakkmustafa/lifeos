// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'growth_recommendation_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GrowthRecommendationModelAdapter
    extends TypeAdapter<GrowthRecommendationModel> {
  @override
  final typeId = 32;

  @override
  GrowthRecommendationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GrowthRecommendationModel()
      ..id = fields[0] as String
      ..type = fields[1] as String
      ..title = fields[2] as String
      ..description = fields[3] as String
      ..sourceName = fields[4] as String
      ..url = fields[5] as String
      ..reasonTag = fields[6] as String
      ..relatedSkill = fields[7] as String
      ..estimatedMinutes = (fields[8] as num).toInt()
      ..difficulty = fields[9] as String
      ..createdAt = fields[10] as DateTime
      ..isSaved = fields[11] as bool
      ..isDone = fields[12] as bool;
  }

  @override
  void write(BinaryWriter writer, GrowthRecommendationModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.sourceName)
      ..writeByte(5)
      ..write(obj.url)
      ..writeByte(6)
      ..write(obj.reasonTag)
      ..writeByte(7)
      ..write(obj.relatedSkill)
      ..writeByte(8)
      ..write(obj.estimatedMinutes)
      ..writeByte(9)
      ..write(obj.difficulty)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.isSaved)
      ..writeByte(12)
      ..write(obj.isDone);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrowthRecommendationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
