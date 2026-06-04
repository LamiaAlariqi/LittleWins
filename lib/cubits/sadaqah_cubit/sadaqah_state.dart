import '../../models/sadaqah_model.dart';

abstract class SadaqahState {}

class SadaqahLoading extends SadaqahState {}

class SadaqahLoaded extends SadaqahState {
  final List<SadaqahModel> sadaqahs;
  final double currentMonthTotal;

  SadaqahLoaded(this.sadaqahs, this.currentMonthTotal);
}
