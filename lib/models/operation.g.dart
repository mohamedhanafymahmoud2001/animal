// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyOperationModelAdapter extends TypeAdapter<DailyOperationModel> {
  @override
  final int typeId = 4;

  @override
  DailyOperationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyOperationModel(
      id: fields[0] as String,
      type: fields[1] as String,
      date: fields[2] as DateTime,
      animalId: fields[3] as String?,
      penId: fields[4] as String?,
      details: fields[5] as String,
      cost: fields[6] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, DailyOperationModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.animalId)
      ..writeByte(4)
      ..write(obj.penId)
      ..writeByte(5)
      ..write(obj.details)
      ..writeByte(6)
      ..write(obj.cost);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyOperationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
