import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 9)
class Reminder extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime dateTime;

  @HiveField(3)
  final bool isCompleted;

  @HiveField(4, defaultValue: 'none')
  final String recurrence;

  const Reminder({
    required this.id,
    required this.title,
    required this.dateTime,
    this.isCompleted = false,
    this.recurrence = 'none',
  });

  Reminder copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    bool? isCompleted,
    String? recurrence,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      recurrence: recurrence ?? this.recurrence,
    );
  }

  @override
  List<Object?> get props => [id, title, dateTime, isCompleted, recurrence];
}
