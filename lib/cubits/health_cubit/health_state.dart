import 'package:equatable/equatable.dart';
import '../../models/health_model.dart';

abstract class HealthState extends Equatable {
  const HealthState();

  @override
  List<Object?> get props => [];
}

class HealthInitial extends HealthState {}

class HealthLoading extends HealthState {}

class HealthLoaded extends HealthState {
  final HealthModel todayHealth;
  final List<HealthModel> weeklyHealth;

  const HealthLoaded(this.todayHealth, this.weeklyHealth);

  @override
  List<Object?> get props => [todayHealth, weeklyHealth];
}

class HealthError extends HealthState {
  final String message;
  const HealthError(this.message);

  @override
  List<Object?> get props => [message];
}
