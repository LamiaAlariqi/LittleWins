import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../models/achievement.dart';
import '../../services/hive_service.dart';
import 'achievement_state.dart';

class AchievementCubit extends Cubit<AchievementState> {
  final _uuid = const Uuid();

  AchievementCubit() : super(AchievementInitial());

  Future<void> loadAchievements() async {
    emit(AchievementLoading());
    try {
      final all = HiveService.getAllAchievements();
      final badges = all.where((a) => a.category == 'Badge').toList();
      final timeline = all.where((a) => a.category != 'Badge').toList();
      emit(AchievementLoaded(badges: badges, timeline: timeline));
    } catch (e) {
      emit(AchievementError('Failed to load achievements: $e'));
    }
  }

  Future<void> addAchievement({
    required String title,
    String category = 'Timeline',
    double? value,
  }) async {
    try {
      final achievement = Achievement(
        id: _uuid.v4(),
        title: title,
        category: category,
        value: value,
        date: DateTime.now(),
      );
      await HiveService.addAchievement(achievement);
      loadAchievements();
    } catch (e) {
      // Handle error
    }
  }
}
