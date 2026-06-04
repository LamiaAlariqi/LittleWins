// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sadaqah_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SadaqahModelAdapter extends TypeAdapter<SadaqahModel> {
  @override
  final int typeId = 10;

  @override
  SadaqahModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SadaqahModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      direction: fields[2] as String,
      intention: fields[3] as String,
      date: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SadaqahModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.direction)
      ..writeByte(3)
      ..write(obj.intention)
      ..writeByte(4)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SadaqahModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
