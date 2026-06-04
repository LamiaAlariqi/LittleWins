import 'package:equatable/equatable.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final String quoteOfTheDay;
  final int pendingTasksCount;
  final int completedTasksCount;
  final int pagesReadToday;
  final double expensesToday;

  const HomeLoaded({
    required this.quoteOfTheDay,
    required this.pendingTasksCount,
    required this.completedTasksCount,
    required this.pagesReadToday,
    required this.expensesToday,
  });

  @override
  List<Object?> get props => [
    quoteOfTheDay,
    pendingTasksCount,
    completedTasksCount,
    pagesReadToday,
    expensesToday,
  ];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object?> get props => [message];
}
