import 'package:hive/hive.dart';

part 'family_model.g.dart';

@HiveType(typeId: 6)
class FamilyModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String activityName;

  @HiveField(2)
  int durationMinutes;

  @HiveField(3)
  int rating;

  @HiveField(4)
  DateTime date;

  FamilyModel({
    required this.id,
    required this.activityName,
    required this.durationMinutes,
    required this.rating,
    required this.date,
  });
}
