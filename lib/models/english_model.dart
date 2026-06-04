import 'package:hive/hive.dart';

part 'english_model.g.dart';

@HiveType(typeId: 8)
class EnglishModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String activity;

  @HiveField(2)
  DateTime date;

  EnglishModel({required this.id, required this.activity, required this.date});
}
