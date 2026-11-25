import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/task_model.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  static const String _boxName = 'tasksBox';
  final _uuid = const Uuid();

  TaskCubit() : super(TaskInitial());

  Future<void> loadTasks() async {
    emit(TaskLoading());
    try {
      final box = Hive.box<TaskModel>(_boxName);

      // 1. Generate recurring tasks first
      bool addedNew = await _generateRecurringTasks(box.values.toList());
      if (addedNew) {
        // If we added new tasks, the box contents have changed
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final tasksAsList = box.values.toList();
      
      // Cleanup existing duplicates for uncompleted daily tasks
      final uncompletedRecurring = tasksAsList.where((t) => t.recurrence == 'daily' && !t.isCompleted).toList();
      final Map<String, List<TaskModel>> groupedRecurring = {};
      for (var t in uncompletedRecurring) {
        groupedRecurring.putIfAbsent(t.title, () => []).add(t);
      }
      for (var group in groupedRecurring.values) {
        if (group.length > 1) {
          // Keep the oldest one (so it stays red/overdue) and delete the newer duplicates
          group.sort((a, b) => a.date.compareTo(b.date));
          for (int i = 1; i < group.length; i++) {
            await box.delete(group[i].id);
            tasksAsList.remove(group[i]); // Remove from current list too
          }
        }
      }
      final activeTasks = tasksAsList.where((task) {
        final taskDate = DateTime(
          task.date.year,
          task.date.month,
          task.date.day,
        );
        // Show pending tasks ALWAYS (including overdue)
        if (!task.isCompleted) return true;
        
        // If completed, ONLY show if it was created/completed today (or this week for weekly tasks)
        if (task.isCompleted) {
          if (task.recurrence == 'weekly') {
            final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
            return !taskDate.isBefore(startOfWeek);
          }
          return !taskDate.isBefore(today);
        }
        // Old completed tasks are hidden from TaskScreen, but kept in DB for StatsScreen
        return false;
      }).toList();

      activeTasks.sort((a, b) => b.date.compareTo(a.date));
      emit(TaskLoaded(activeTasks));
    } catch (e) {
      emit(TaskError('Failed to load tasks: $e'));
    }
  }

  Future<bool> _generateRecurringTasks(List<TaskModel> allTasks) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool addedNew = false;

    final dailyTemplates = <String, TaskModel>{};

    for (var task in allTasks) {
      if (task.recurrence == 'daily') {
        if (!dailyTemplates.containsKey(task.title) ||
            task.date.isAfter(dailyTemplates[task.title]!.date)) {
          dailyTemplates[task.title] = task;
        }
      }
    }

    final box = Hive.box<TaskModel>(_boxName);

    for (var template in dailyTemplates.values) {
      bool hasUncompleted = allTasks.any(
        (t) =>
            t.title == template.title &&
            t.recurrence == 'daily' &&
            !t.isCompleted,
      );

      bool existsToday = allTasks.any(
        (t) =>
            t.title == template.title &&
            t.recurrence == 'daily' &&
            t.date.year == today.year &&
            t.date.month == today.month &&
            t.date.day == today.day,
      );

      if (!existsToday && !hasUncompleted && template.date.isBefore(today)) {
        final newId = _uuid.v4();
        final newTask = TaskModel(
          id: newId,
          title: template.title,
          isCompleted: false,
          date: today,
          isFamilyTime: template.isFamilyTime,
          recurrence: 'daily',
          parentId: template.parentId.isEmpty ? template.id : template.parentId,
        );
        await box.put(newTask.id, newTask);
        addedNew = true;
      }
    }



    return addedNew;
  }

  Future<void> addTask({
    required String title,
    required bool isFamilyTime,
    String recurrence = 'none',
    DateTime? date,
  }) async {
    try {
      final box = Hive.box<TaskModel>(_boxName);
      final id = _uuid.v4();
      final task = TaskModel(
        id: id,
        title: title,
        isCompleted: false,
        date: date ?? DateTime.now(),
        isFamilyTime: isFamilyTime,
        recurrence: recurrence,
        parentId: id,
      );
      await box.put(task.id, task);
      loadTasks();
    } catch (e) {
      print(e);
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      final box = Hive.box<TaskModel>(_boxName);
      await box.put(task.id, task);
      loadTasks();
    } catch (e) {
      print(e);
    }
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    task.isCompleted = !task.isCompleted;
    await updateTask(task);
  }

  Future<void> deleteTask(String id) async {
    try {
      final box = Hive.box<TaskModel>(_boxName);
      final task = box.get(id);

      // If deleting a daily recurring task, stop past completed records from
      // regenerating it while preserving historical completion counts for stats.
      if (task != null && task.recurrence == 'daily') {
        final relatedTasks = box.values.where((t) {
          if (t.id == id || t.recurrence != 'daily') return false;
          final sameParent = task.parentId.isNotEmpty &&
              t.parentId.isNotEmpty &&
              t.parentId == task.parentId;
          return sameParent || t.title == task.title;
        }).toList();

        for (final related in relatedTasks) {
          if (!related.isCompleted) {
            await box.delete(related.id);
          } else {
            related.recurrence = 'none';
            await box.put(related.id, related);
          }
        }
      }

      await box.delete(id);
      await loadTasks();
    } catch (e) {
      print(e);
    }
  }
}
