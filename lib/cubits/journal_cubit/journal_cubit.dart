import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/journal_model.dart';
import 'journal_state.dart';

class JournalCubit extends Cubit<JournalState> {
  static const String _boxName = 'journalsBox';
  final _uuid = const Uuid();

  JournalCubit() : super(JournalInitial());

  Future<void> loadJournals() async {
    emit(JournalLoading());
    try {
      final box = Hive.box<JournalModel>(_boxName);
      final journals = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(JournalLoaded(journals));
    } catch (e) {
      emit(JournalError('Failed to load journals: $e'));
    }
  }

  Future<void> saveJournal({
    String? id,
    required String content,
    required int moodRating,
    DateTime? date,
  }) async {
    try {
      final box = Hive.box<JournalModel>(_boxName);
      final journalId = id ?? _uuid.v4();
      final journal = JournalModel(
        id: journalId,
        content: content,
        moodRating: moodRating,
        date: date ?? DateTime.now(),
      );
      await box.put(journal.id, journal);
      loadJournals();
    } catch (e) {
      print(e);
    }
  }
}
