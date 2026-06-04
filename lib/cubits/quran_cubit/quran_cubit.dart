import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/quran_model.dart';
import 'quran_state.dart';

class QuranCubit extends Cubit<QuranState> {
  static const String boxName = 'quranBox';

  QuranCubit() : super(QuranInitial());

  void loadQuranLogs() {
    try {
      emit(QuranLoading());
      final box = Hive.box<QuranModel>(boxName);
      final logs = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(QuranLoaded(logs));
    } catch (e) {
      emit(QuranError(e.toString()));
    }
  }

  void addQuranLog({
    required int wirdsRead,
    required bool withTafsir,
    String surahName = '',
    int stoppedAtPage = 0,
  }) {
    try {
      final box = Hive.box<QuranModel>(boxName);
      final id = const Uuid().v4();
      final newLog = QuranModel(
        id: id,
        wirdsRead: wirdsRead,
        withTafsir: withTafsir,
        date: DateTime.now(),
        surahName: surahName,
        stoppedAtPage: stoppedAtPage,
      );

      box.put(id, newLog);
      loadQuranLogs();
    } catch (e) {
      emit(QuranError(e.toString()));
    }
  }

  void deleteQuranLog(String id) {
    try {
      final box = Hive.box<QuranModel>(boxName);
      box.delete(id);
      loadQuranLogs();
    } catch (e) {
      emit(QuranError(e.toString()));
    }
  }
}
