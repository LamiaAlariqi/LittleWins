import 'package:hive/hive.dart';

part 'quran_model.g.dart';

@HiveType(typeId: 7)
class QuranModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  int wirdsRead;

  @HiveField(2)
  bool withTafsir;

  @HiveField(3)
  DateTime date;

  @HiveField(4, defaultValue: '')
  String surahName;

  @HiveField(5, defaultValue: 0)
  int stoppedAtPage;

  QuranModel({
    required this.id,
    required this.wirdsRead,
    required this.withTafsir,
    required this.date,
    this.surahName = '',
    this.stoppedAtPage = 0,
  });
}
