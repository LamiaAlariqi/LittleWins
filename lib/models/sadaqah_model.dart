import 'package:hive/hive.dart';

part 'sadaqah_model.g.dart';

@HiveType(typeId: 10)
class SadaqahModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String direction;

  @HiveField(3)
  String intention;

  @HiveField(4)
  DateTime date;

  SadaqahModel({
    required this.id,
    required this.amount,
    required this.direction,
    required this.intention,
    required this.date,
  });
}
