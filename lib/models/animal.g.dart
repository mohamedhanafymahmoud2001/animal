// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'animal.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AnimalModelAdapter extends TypeAdapter<AnimalModel> {
  @override
  final int typeId = 0;

  @override
  AnimalModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AnimalModel(
      id: fields[0] as String,
      nameOrNumber: fields[1] as String,
      category: fields[2] as String,
      type: fields[3] as String,
      ageMonths: fields[4] as int,
      gender: fields[5] as String,
      color: fields[6] as String,
      healthStatus: fields[7] as String,
      price: fields[8] as double,
      addedDate: fields[9] as DateTime,
      imagePath: fields[10] as String?,
      penName: fields[11] as String,
      notes: fields[12] as String,
      isSold: fields[13] as bool,
      isDead: fields[14] as bool,
      isSlaughtered: fields[15] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AnimalModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nameOrNumber)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.ageMonths)
      ..writeByte(5)
      ..write(obj.gender)
      ..writeByte(6)
      ..write(obj.color)
      ..writeByte(7)
      ..write(obj.healthStatus)
      ..writeByte(8)
      ..write(obj.price)
      ..writeByte(9)
      ..write(obj.addedDate)
      ..writeByte(10)
      ..write(obj.imagePath)
      ..writeByte(11)
      ..write(obj.penName)
      ..writeByte(12)
      ..write(obj.notes)
      ..writeByte(13)
      ..write(obj.isSold)
      ..writeByte(14)
      ..write(obj.isDead)
      ..writeByte(15)
      ..write(obj.isSlaughtered);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnimalModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
