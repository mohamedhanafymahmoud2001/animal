// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pen.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PenModelAdapter extends TypeAdapter<PenModel> {
  @override
  final int typeId = 1;

  @override
  PenModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PenModel(
      id: fields[0] as String,
      name: fields[1] as String,
      type: fields[2] as String,
      maxCapacity: fields[3] as int,
      currentCount: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PenModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.maxCapacity)
      ..writeByte(4)
      ..write(obj.currentCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PenModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
