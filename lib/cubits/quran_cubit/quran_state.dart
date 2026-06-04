import 'package:equatable/equatable.dart';
import '../../models/quran_model.dart';

abstract class QuranState extends Equatable {
  const QuranState();

  @override
  List<Object> get props => [];
}

class QuranInitial extends QuranState {}

class QuranLoading extends QuranState {}

class QuranLoaded extends QuranState {
  final List<QuranModel> quranLogs;

  const QuranLoaded(this.quranLogs);

  @override
  List<Object> get props => [quranLogs];
}

class QuranError extends QuranState {
  final String message;

  const QuranError(this.message);

  @override
  List<Object> get props => [message];
}
