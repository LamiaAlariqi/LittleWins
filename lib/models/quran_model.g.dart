// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuranModelAdapter extends TypeAdapter<QuranModel> {
  @override
  final int typeId = 7;

  @override
  QuranModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuranModel(
      id: fields[0] as String,
      wirdsRead: fields[1] as int,
      withTafsir: fields[2] as bool,
      date: fields[3] as DateTime,
      surahName: fields[4] == null ? '' : fields[4] as String,
      stoppedAtPage: fields[5] == null ? 0 : fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, QuranModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.wirdsRead)
      ..writeByte(2)
      ..write(obj.withTafsir)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.surahName)
      ..writeByte(5)
      ..write(obj.stoppedAtPage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuranModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
