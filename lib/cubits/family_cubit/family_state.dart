import 'package:equatable/equatable.dart';
import '../../models/family_model.dart';

abstract class FamilyState extends Equatable {
  const FamilyState();
  @override
  List<Object?> get props => [];
}

class FamilyInitial extends FamilyState {}

class FamilyLoading extends FamilyState {}

class FamilyLoaded extends FamilyState {
  final List<FamilyModel> familyActivities;
  const FamilyLoaded(this.familyActivities);
  @override
  List<Object?> get props => [familyActivities];
}

class FamilyError extends FamilyState {
  final String message;
  const FamilyError(this.message);
  @override
  List<Object?> get props => [message];
}
