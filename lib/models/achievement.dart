import 'package:hive/hive.dart';

part 'achievement.g.dart';

@HiveType(typeId: 0)
class Achievement extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String category;

  @HiveField(2)
  String title;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String? imagePath;

  @HiveField(5)
  double? value;

  Achievement({
    required this.id,
    required this.category,
    required this.title,
    required this.date,
    this.imagePath,
    this.value,
  });
}
