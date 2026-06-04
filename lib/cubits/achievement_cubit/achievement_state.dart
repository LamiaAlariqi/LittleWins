import 'package:equatable/equatable.dart';
import '../../models/achievement.dart';

abstract class AchievementState extends Equatable {
  const AchievementState();
  @override
  List<Object?> get props => [];
}

class AchievementInitial extends AchievementState {}

class AchievementLoading extends AchievementState {}

class AchievementLoaded extends AchievementState {
  final List<Achievement> badges;
  final List<Achievement> timeline;
  const AchievementLoaded({required this.badges, required this.timeline});
  @override
  List<Object?> get props => [badges, timeline];
}

class AchievementError extends AchievementState {
  final String message;
  const AchievementError(this.message);
  @override
  List<Object?> get props => [message];
}
