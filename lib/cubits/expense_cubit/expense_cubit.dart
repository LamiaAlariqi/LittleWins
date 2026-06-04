import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/expense_model.dart';
import 'expense_state.dart';

class ExpenseCubit extends Cubit<ExpenseState> {
  final _uuid = const Uuid();

  ExpenseCubit() : super(ExpenseInitial());

  String _getBoxName(DateTime date) {
    return 'Expenses_${DateFormat('yyyy_MM').format(date)}';
  }

  Future<void> loadExpenses({DateTime? focusDate}) async {
    emit(ExpenseLoading());
    try {
      final date = focusDate ?? DateTime.now();
      final boxName = _getBoxName(date);

      Box<ExpenseModel> box;
      if (Hive.isBoxOpen(boxName)) {
        box = Hive.box<ExpenseModel>(boxName);
      } else {
        box = await Hive.openBox<ExpenseModel>(boxName);
      }

      final expenses = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      final total = expenses.fold(0.0, (sum, item) => sum + item.amount);

      final settingsBox = Hive.box('settingsBox');
      final incomeKey = 'income_${DateFormat('yyyy_MM').format(date)}';
      final double income = settingsBox.get(incomeKey, defaultValue: 0.0);

      emit(ExpenseLoaded(expenses, total, monthlyIncome: income));
    } catch (e) {
      emit(ExpenseError('Failed to load expenses: $e'));
    }
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    DateTime? date,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final boxName = _getBoxName(targetDate);

      Box<ExpenseModel> box;
      if (Hive.isBoxOpen(boxName)) {
        box = Hive.box<ExpenseModel>(boxName);
      } else {
        box = await Hive.openBox<ExpenseModel>(boxName);
      }

      final expense = ExpenseModel(
        id: _uuid.v4(),
        title: title,
        amount: amount,
        category: category,
        date: targetDate,
      );
      await box.put(expense.id, expense);

      if (state is ExpenseLoaded) {
        loadExpenses();
      } else {
        loadExpenses(focusDate: targetDate);
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    try {
      final targetDate = expense.date;
      final boxName = _getBoxName(targetDate);

      Box<ExpenseModel> box;
      if (Hive.isBoxOpen(boxName)) {
        box = Hive.box<ExpenseModel>(boxName);
      } else {
        box = await Hive.openBox<ExpenseModel>(boxName);
      }

      if (expense.box != null && expense.box!.name != boxName) {
        await expense.delete();
      }

      await box.put(expense.id, expense);
      loadExpenses(focusDate: targetDate);
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteExpense(String id, DateTime date) async {
    try {
      final boxName = _getBoxName(date);
      if (Hive.isBoxOpen(boxName)) {
        final box = Hive.box<ExpenseModel>(boxName);
        await box.delete(id);
        loadExpenses(focusDate: date);
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> setMonthlyIncome(double income, {DateTime? date}) async {
    try {
      final targetDate = date ?? DateTime.now();
      final settingsBox = Hive.box('settingsBox');
      final incomeKey = 'income_${DateFormat('yyyy_MM').format(targetDate)}';
      await settingsBox.put(incomeKey, income);

      loadExpenses(focusDate: targetDate);
    } catch (e) {
      // Handle error
    }
  }
}
