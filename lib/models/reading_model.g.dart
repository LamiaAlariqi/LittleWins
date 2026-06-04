// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReadingModelAdapter extends TypeAdapter<ReadingModel> {
  @override
  final int typeId = 3;

  @override
  ReadingModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReadingModel(
      id: fields[0] as String,
      bookTitle: fields[1] as String,
      pagesRead: fields[2] as int,
      totalPages: fields[3] as int,
      date: fields[4] as DateTime,
      isFinished: fields[5] == null ? false : fields[5] as bool,
      rating: fields[6] == null ? 0 : fields[6] as int,
      notes: fields[7] == null ? '' : fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ReadingModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.bookTitle)
      ..writeByte(2)
      ..write(obj.pagesRead)
      ..writeByte(3)
      ..write(obj.totalPages)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.isFinished)
      ..writeByte(6)
      ..write(obj.rating)
      ..writeByte(7)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
