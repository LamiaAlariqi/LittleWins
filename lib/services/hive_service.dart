import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/achievement.dart';
import '../models/task_model.dart';
import '../models/expense_model.dart';
import '../models/reading_model.dart';
import '../models/journal_model.dart';
import '../models/password_model.dart';
import '../models/family_model.dart';
import '../models/quran_model.dart';
import '../models/english_model.dart';
import '../models/reminder_model.dart';
import '../models/sadaqah_model.dart';
import '../models/health_model.dart';

class HiveService {
  static const String settingsBox = 'settingsBox';
  static const String achievementsBox = 'achievementsBox';
  static const String tasksBox = 'tasksBox';
  static const String readingsBox = 'readingsBox';
  static const String journalsBox = 'journalsBox';
  static const String passwordsBox = 'passwordsBox';
  static const String familyBox = 'familyBox';
  static const String quranBox = 'quranBox';
  static const String englishBox = 'englishBox';
  static const String remindersBox = 'remindersBox';
  static const String sadaqahBox = 'sadaqahBox';
  static const String healthBox = 'healthBox';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    if (!Hive.isAdapterRegistered(0))
      Hive.registerAdapter(AchievementAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(2))
      Hive.registerAdapter(ExpenseModelAdapter());
    if (!Hive.isAdapterRegistered(3))
      Hive.registerAdapter(ReadingModelAdapter());
    if (!Hive.isAdapterRegistered(4))
      Hive.registerAdapter(JournalModelAdapter());
    if (!Hive.isAdapterRegistered(5))
      Hive.registerAdapter(PasswordModelAdapter());
    if (!Hive.isAdapterRegistered(6))
      Hive.registerAdapter(FamilyModelAdapter());
    if (!Hive.isAdapterRegistered(7)) Hive.registerAdapter(QuranModelAdapter());
    if (!Hive.isAdapterRegistered(8))
      Hive.registerAdapter(EnglishModelAdapter());
    if (!Hive.isAdapterRegistered(9)) Hive.registerAdapter(ReminderAdapter());
    if (!Hive.isAdapterRegistered(10))
      Hive.registerAdapter(SadaqahModelAdapter());
    if (!Hive.isAdapterRegistered(11))
      Hive.registerAdapter(HealthModelAdapter());

    // Open Static Boxes
    await Hive.openBox<Achievement>(achievementsBox);
    await Hive.openBox<TaskModel>(tasksBox);
    await Hive.openBox<ReadingModel>(readingsBox);
    await Hive.openBox<JournalModel>(journalsBox);
    await Hive.openBox<PasswordModel>(passwordsBox);
    await Hive.openBox<FamilyModel>(familyBox);
    await Hive.openBox<QuranModel>(quranBox);
    await Hive.openBox<EnglishModel>(englishBox);
    await Hive.openBox<Reminder>(remindersBox);
    await Hive.openBox<SadaqahModel>(sadaqahBox);
    await Hive.openBox<HealthModel>(healthBox);
    await Hive.openBox(settingsBox); // Dynamic box for simple key-value pairs

    // Open current month's expenses box by default
    final currentMonthBoxName =
        'Expenses_${DateFormat('yyyy_MM').format(DateTime.now())}';
    await Hive.openBox<ExpenseModel>(currentMonthBoxName);
  }

  static Box<Achievement> getBox() {
    return Hive.box<Achievement>(achievementsBox);
  }

  static Future<void> addAchievement(Achievement achievement) async {
    final box = getBox();
    await box.put(achievement.id, achievement);
  }

  static Future<void> updateAchievement(Achievement achievement) async {
    final box = getBox();
    await box.put(achievement.id, achievement);
  }

  static Future<void> deleteAchievement(String id) async {
    final box = getBox();
    await box.delete(id);
  }

  static List<Achievement> getAllAchievements() {
    final box = getBox();
    return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}
