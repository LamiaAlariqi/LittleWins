import 'package:hive/hive.dart';

part 'reading_model.g.dart';

@HiveType(typeId: 3)
class ReadingModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String bookTitle;

  @HiveField(2)
  int pagesRead;

  @HiveField(3)
  int totalPages;

  @HiveField(4)
  DateTime date;

  @HiveField(5, defaultValue: false)
  bool isFinished;

  @HiveField(6, defaultValue: 0)
  int rating;

  @HiveField(7, defaultValue: '')
  String notes;

  ReadingModel({
    required this.id,
    required this.bookTitle,
    required this.pagesRead,
    required this.totalPages,
    required this.date,
    this.isFinished = false,
    this.rating = 0,
    this.notes = '',
  });
}
