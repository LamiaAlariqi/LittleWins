import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/reading_model.dart';
import 'reading_state.dart';

class ReadingCubit extends Cubit<ReadingState> {
  static const String _boxName = 'readingsBox';
  final _uuid = const Uuid();

  ReadingCubit() : super(ReadingInitial());

  Future<void> loadReadings() async {
    emit(ReadingLoading());
    try {
      final box = Hive.box<ReadingModel>(_boxName);
      final readings = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(ReadingLoaded(readings));
    } catch (e) {
      emit(ReadingError('Failed to load readings: $e'));
    }
  }

  Future<void> logReading({
    required String bookTitle,
    required int pagesRead,
    required int totalPages,
    String notes = '',
    DateTime? date,
  }) async {
    try {
      final box = Hive.box<ReadingModel>(_boxName);
      final reading = ReadingModel(
        id: _uuid.v4(),
        bookTitle: bookTitle,
        pagesRead: pagesRead,
        totalPages: totalPages,
        notes: notes,
        date: date ?? DateTime.now(),
      );
      await box.put(reading.id, reading);
      loadReadings();
    } catch (e) {
      print(e);
    }
  }

  Future<void> renameBook(String oldTitle, String newTitle) async {
    try {
      final box = Hive.box<ReadingModel>(_boxName);
      for (var reading in box.values) {
        if (reading.bookTitle.trim() == oldTitle.trim()) {
          reading.bookTitle = newTitle.trim();
          await box.put(reading.id, reading);
        }
      }
      loadReadings();
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteBook(String bookTitle) async {
    try {
      final box = Hive.box<ReadingModel>(_boxName);
      final idsToDelete = box.values
          .where((r) => r.bookTitle.trim() == bookTitle.trim())
          .map((r) => r.id)
          .toList();

      for (var id in idsToDelete) {
        await box.delete(id);
      }
      loadReadings();
    } catch (e) {
      print(e);
    }
  }
}
