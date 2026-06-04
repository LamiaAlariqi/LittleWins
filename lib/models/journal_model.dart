import 'package:hive/hive.dart';

part 'journal_model.g.dart';

@HiveType(typeId: 4)
class JournalModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String content;

  @HiveField(2)
  int moodRating;

  @HiveField(3)
  DateTime date;

  JournalModel({
    required this.id,
    required this.content,
    required this.moodRating,
    required this.date,
  });
}
