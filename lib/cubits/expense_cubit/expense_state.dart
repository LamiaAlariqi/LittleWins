import 'package:equatable/equatable.dart';
import '../../models/expense_model.dart';

abstract class ExpenseState extends Equatable {
  const ExpenseState();

  @override
  List<Object?> get props => [];
}

class ExpenseInitial extends ExpenseState {}

class ExpenseLoading extends ExpenseState {}

class ExpenseLoaded extends ExpenseState {
  final List<ExpenseModel> expenses;
  final double currentMonthTotal;
  final double monthlyIncome;

  const ExpenseLoaded(
    this.expenses,
    this.currentMonthTotal, {
    this.monthlyIncome = 0.0,
  });

  @override
  List<Object?> get props => [expenses, currentMonthTotal, monthlyIncome];
}

class ExpenseError extends ExpenseState {
  final String message;
  const ExpenseError(this.message);
  @override
  List<Object?> get props => [message];
}
