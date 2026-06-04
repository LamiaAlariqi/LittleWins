import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/family_model.dart';
import 'family_state.dart';

class FamilyCubit extends Cubit<FamilyState> {
  static const String _boxName = 'familyBox';
  final _uuid = const Uuid();

  FamilyCubit() : super(FamilyInitial());

  Future<void> loadActivities() async {
    emit(FamilyLoading());
    try {
      final box = Hive.box<FamilyModel>(_boxName);
      final activities = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(FamilyLoaded(activities));
    } catch (e) {
      emit(FamilyError('Failed to load family activities: $e'));
    }
  }

  Future<void> addActivity({
    required String name,
    required int duration,
    required int rating,
    DateTime? date,
  }) async {
    try {
      final box = Hive.box<FamilyModel>(_boxName);
      final activity = FamilyModel(
        id: _uuid.v4(),
        activityName: name,
        durationMinutes: duration,
        rating: rating,
        date: date ?? DateTime.now(),
      );
      await box.put(activity.id, activity);
      loadActivities();
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteActivity(String id) async {
    try {
      final box = Hive.box<FamilyModel>(_boxName);
      await box.delete(id);
      loadActivities();
    } catch (e) {
      print(e);
    }
  }
}
