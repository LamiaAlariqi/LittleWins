import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/task_model.dart';
import '../../models/expense_model.dart';
import '../../models/reading_model.dart';
import 'home_state.dart';
import 'package:intl/intl.dart';
import '../../utils/quotes.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  Future<String> _fetchQuoteOfTheDay() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todayKey =
          'quote_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}';

      if (prefs.containsKey(todayKey)) {
        return prefs.getString(todayKey)!;
      }

      // Select quote based on the day of the year to rotate pseudo-randomly
      final int dayOfYear = int.parse(DateFormat('D').format(DateTime.now()));
      final quoteIndex = dayOfYear % ArabicQuotes.quotes.length;
      final fullQuote = ArabicQuotes.quotes[quoteIndex];

      await prefs.setString(todayKey, fullQuote);
      return fullQuote;
    } catch (_) {
      return '"قليل دائم خير من كثير منقطع."\n- حديث شريف';
    }
  }

  Future<void> loadDailySummary() async {
    emit(HomeLoading());
    try {
      final now = DateTime.now();
      final String quote = await _fetchQuoteOfTheDay();

      final tasksBox = Hive.box<TaskModel>('tasksBox');
      final todayTasks = tasksBox.values.where(
        (t) =>
            t.date.year == now.year &&
            t.date.month == now.month &&
            t.date.day == now.day,
      );
      final pendingCount = todayTasks.where((t) => !t.isCompleted).length;
      final completedCount = todayTasks.where((t) => t.isCompleted).length;

      final expenseBoxName = 'Expenses_${DateFormat('yyyy_MM').format(now)}';
      double todayExpenses = 0.0;
      if (Hive.isBoxOpen(expenseBoxName)) {
        final expensesBox = Hive.box<ExpenseModel>(expenseBoxName);
        todayExpenses = expensesBox.values
            .where(
              (e) =>
                  e.date.year == now.year &&
                  e.date.month == now.month &&
                  e.date.day == now.day,
            )
            .fold(0.0, (sum, item) => sum + item.amount);
      }

      final readingsBox = Hive.box<ReadingModel>('readingsBox');
      final todayReadings = readingsBox.values.where(
        (r) =>
            r.date.year == now.year &&
            r.date.month == now.month &&
            r.date.day == now.day,
      );
      final pagesRead = todayReadings.fold(
        0,
        (sum, item) => sum + item.pagesRead,
      );

      emit(
        HomeLoaded(
          quoteOfTheDay: quote,
          pendingTasksCount: pendingCount,
          completedTasksCount: completedCount,
          pagesReadToday: pagesRead,
          expensesToday: todayExpenses,
        ),
      );
    } catch (e) {
      emit(HomeError('Failed to load home summary: $e'));
    }
  }
}
