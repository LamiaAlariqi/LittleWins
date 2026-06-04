import 'package:equatable/equatable.dart';
import '../../models/english_model.dart';

abstract class EnglishState extends Equatable {
  const EnglishState();

  @override
  List<Object> get props => [];
}

class EnglishInitial extends EnglishState {}

class EnglishLoading extends EnglishState {}

class EnglishLoaded extends EnglishState {
  final List<EnglishModel> englishLessons;

  const EnglishLoaded(this.englishLessons);

  @override
  List<Object> get props => [englishLessons];
}

class EnglishError extends EnglishState {
  final String message;

  const EnglishError(this.message);

  @override
  List<Object> get props => [message];
}
