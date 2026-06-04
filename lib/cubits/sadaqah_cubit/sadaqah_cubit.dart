import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/sadaqah_model.dart';
import '../../services/hive_service.dart';
import 'sadaqah_state.dart';

class SadaqahCubit extends Cubit<SadaqahState> {
  SadaqahCubit() : super(SadaqahLoading()) {
    loadSadaqahs();
  }

  void loadSadaqahs() {
    final box = Hive.box<SadaqahModel>(HiveService.sadaqahBox);
    final sadaqahs = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final now = DateTime.now();
    double currentMonthTotal = 0;

    for (var s in sadaqahs) {
      if (s.date.year == now.year && s.date.month == now.month) {
        currentMonthTotal += s.amount;
      }
    }

    emit(SadaqahLoaded(sadaqahs, currentMonthTotal));
  }

  Future<void> addSadaqah({
    required double amount,
    required String direction,
    required String intention,
  }) async {
    final box = Hive.box<SadaqahModel>(HiveService.sadaqahBox);
    final newSadaqah = SadaqahModel(
      id: const Uuid().v4(),
      amount: amount,
      direction: direction,
      intention: intention,
      date: DateTime.now(),
    );
    await box.put(newSadaqah.id, newSadaqah);
    loadSadaqahs();
  }

  Future<void> deleteSadaqah(String id) async {
    final box = Hive.box<SadaqahModel>(HiveService.sadaqahBox);
    await box.delete(id);
    loadSadaqahs();
  }
}
