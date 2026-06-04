import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 1)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  bool isFamilyTime;

  @HiveField(5, defaultValue: 'none')
  String recurrence;

  @HiveField(6, defaultValue: '')
  String parentId;

  TaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.date,
    this.isFamilyTime = false,
    this.recurrence = 'none',
    this.parentId = '',
  });
}
