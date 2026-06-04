import 'package:equatable/equatable.dart';
import '../../models/reading_model.dart';

abstract class ReadingState extends Equatable {
  const ReadingState();

  @override
  List<Object?> get props => [];
}

class ReadingInitial extends ReadingState {}

class ReadingLoading extends ReadingState {}

class ReadingLoaded extends ReadingState {
  final List<ReadingModel> readings;
  const ReadingLoaded(this.readings);
  @override
  List<Object?> get props => [readings];
}

class ReadingError extends ReadingState {
  final String message;
  const ReadingError(this.message);
  @override
  List<Object?> get props => [message];
}
