import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/english_model.dart';
import 'english_state.dart';

class EnglishCubit extends Cubit<EnglishState> {
  static const String boxName = 'englishBox';

  EnglishCubit() : super(EnglishInitial());

  void loadLessons() {
    try {
      emit(EnglishLoading());
      final box = Hive.box<EnglishModel>(boxName);
      final sortedLessons = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      emit(EnglishLoaded(sortedLessons));
    } catch (e) {
      emit(EnglishError(e.toString()));
    }
  }

  void addActivity(String activity) {
    try {
      final box = Hive.box<EnglishModel>(boxName);
      final id = const Uuid().v4();
      final newLesson = EnglishModel(
        id: id,
        activity: activity,
        date: DateTime.now(),
      );

      box.put(id, newLesson);
      loadLessons();
    } catch (e) {
      emit(EnglishError(e.toString()));
    }
  }

  void deleteLesson(String id) {
    try {
      final box = Hive.box<EnglishModel>(boxName);
      box.delete(id);
      loadLessons();
    } catch (e) {
      emit(EnglishError(e.toString()));
    }
  }
}

//  الفريد عالمياً". وظيفة هذه المكتبة هي توليد "نص عشوائي مشفر" نستخدمه كـ (ID) أو هوية مميزة لكل مهمة أو إنجاز يتم إضافته (مثال: 123e4567-e89b-12d3...).
// لكن لماذا اخترنا v4 تحديداً؟ مكتبة Uuid توفر عدة خيارات (أو إصدارات Versions) لتوليد هذا الرقم، ومن أشهرها:
// v1: يقوم بتوليد الـ ID بناءً على وقت الجهاز الحالي + رقم الشبكة (MAC Address).
// v4: يقوم بتوليد الـ ID بناءً على "عشوائية رياضية مطلقة" (Random Numbers).
