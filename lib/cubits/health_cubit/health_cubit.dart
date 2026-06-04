import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/health_model.dart';
import '../../services/hive_service.dart';
import 'health_state.dart';

class HealthCubit extends Cubit<HealthState> {
  final _uuid = const Uuid();

  HealthCubit() : super(HealthInitial());

  Box<HealthModel> get _box => Hive.box<HealthModel>(HiveService.healthBox);

  Future<void> loadTodayHealth() async {
    emit(HealthLoading());
    try {
      final today = DateTime.now();
      HealthModel? todayRecord;

      for (var record in _box.values) {
        if (record.date.year == today.year &&
            record.date.month == today.month &&
            record.date.day == today.day) {
          todayRecord = record;
          break;
        }
      }

      if (todayRecord == null) {
        todayRecord = HealthModel(
          id: _uuid.v4(),
          date: today,
        );
        await _box.put(todayRecord.id, todayRecord);
      }

      // Load weekly stats
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      final weeklyData = _box.values
          .where((record) => record.date.isAfter(weekAgo))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      emit(HealthLoaded(todayRecord, weeklyData));
    } catch (e) {
      emit(HealthError('Failed to load health data: $e'));
    }
  }

  Future<void> updateHealth({
    double? sleepHours,
    double? waterLiters,
    bool? didExercise,
    bool? walkedAfterMeals,
    String? mealsHealthiness,
  }) async {
    if (state is HealthLoaded) {
      final currentState = state as HealthLoaded;
      final currentRecord = currentState.todayHealth;

      currentRecord.sleepHours = sleepHours ?? currentRecord.sleepHours;
      currentRecord.waterLiters = waterLiters ?? currentRecord.waterLiters;
      currentRecord.didExercise = didExercise ?? currentRecord.didExercise;
      currentRecord.walkedAfterMeals = walkedAfterMeals ?? currentRecord.walkedAfterMeals;
      currentRecord.mealsHealthiness = mealsHealthiness ?? currentRecord.mealsHealthiness;

      await currentRecord.save();

      // Refresh both today and weekly data
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      final weeklyData = _box.values
          .where((record) => record.date.isAfter(weekAgo))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      emit(HealthLoading());
      emit(HealthLoaded(currentRecord, weeklyData));
    }
  }
}
