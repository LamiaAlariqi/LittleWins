// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HealthModelAdapter extends TypeAdapter<HealthModel> {
  @override
  final int typeId = 11;

  @override
  HealthModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HealthModel(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      sleepHours: fields[2] as double,
      waterLiters: fields[7] == null ? 0.0 : fields[7] as double,
      didExercise: fields[4] as bool,
      walkedAfterMeals: fields[5] as bool,
      mealsHealthiness: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, HealthModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.sleepHours)
      ..writeByte(7)
      ..write(obj.waterLiters)
      ..writeByte(4)
      ..write(obj.didExercise)
      ..writeByte(5)
      ..write(obj.walkedAfterMeals)
      ..writeByte(6)
      ..write(obj.mealsHealthiness);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HealthModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
