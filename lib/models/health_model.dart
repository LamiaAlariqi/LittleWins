import 'package:hive/hive.dart';

part 'health_model.g.dart';

@HiveType(typeId: 11)
class HealthModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double sleepHours;

  @HiveField(7, defaultValue: 0.0)
  double waterLiters;

  @HiveField(4)
  bool didExercise;

  @HiveField(5)
  bool walkedAfterMeals;

  @HiveField(6)
  String mealsHealthiness; // 'صحية', 'متوسطة', 'غير صحية'

  HealthModel({
    required this.id,
    required this.date,
    this.sleepHours = 0.0,
    this.waterLiters = 0.0,
    this.didExercise = false,
    this.walkedAfterMeals = false,
    this.mealsHealthiness = 'متوسطة',
  });
}
