// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_trait_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CharacterTraitAdapter extends TypeAdapter<CharacterTrait> {
  @override
  final int typeId = 204;

  @override
  CharacterTrait read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CharacterTrait(
      id: fields[0] as String,
      name: fields[1] as String,
      level: fields[2] as int,
      isCompleted: fields[3] as bool,
      status: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CharacterTrait obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CharacterTraitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
