import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lamialog/cubits/home_cubit/home_cubit.dart';
import 'package:lamialog/cubits/task_cubit/task_cubit.dart';
import 'package:lamialog/cubits/task_cubit/task_state.dart';
import 'package:lamialog/models/reading_model.dart';
import 'package:lamialog/models/task_model.dart';
import 'package:lamialog/screens/tasks_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('lamialog_task_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ReadingModelAdapter());
    }
    await Hive.openBox<TaskModel>('tasksBox');
    await Hive.openBox<ReadingModel>('readingsBox');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Hive.box<TaskModel>('tasksBox').clear();
    await Hive.box<ReadingModel>('readingsBox').clear();
  });

  tearDownAll(() {
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  group('TaskCubit.deleteTask', () {
    test('deletes a daily task permanently without regenerating from past history', () async {
      final box = Hive.box<TaskModel>('tasksBox');
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final today = DateTime.now();

      final pastCompleted = TaskModel(
        id: 'daily-1-past',
        title: 'شرب الماء',
        isCompleted: true,
        date: yesterday,
        recurrence: 'daily',
        parentId: 'daily-1-past',
      );
      final todayPending = TaskModel(
        id: 'daily-1-today',
        title: 'شرب الماء',
        isCompleted: false,
        date: today,
        recurrence: 'daily',
        parentId: 'daily-1-past',
      );

      await box.put(pastCompleted.id, pastCompleted);
      await box.put(todayPending.id, todayPending);

      final cubit = TaskCubit();
      await cubit.loadTasks();
      expect((cubit.state as TaskLoaded).tasks.length, 1);

      await cubit.deleteTask(todayPending.id);

      final loaded = cubit.state as TaskLoaded;
      expect(loaded.tasks, isEmpty);

      final preserved = box.get(pastCompleted.id);
      expect(preserved, isNotNull);
      expect(preserved!.isCompleted, isTrue);
      expect(preserved.recurrence, 'none');

      await cubit.close();
    });

    test('deletes a one-time task normally', () async {
      final cubit = TaskCubit();
      await cubit.addTask(title: 'مهمة عادية', isFamilyTime: false);
      await cubit.loadTasks();

      final loadedBefore = cubit.state as TaskLoaded;
      expect(loadedBefore.tasks.length, 1);

      await cubit.deleteTask(loadedBefore.tasks.first.id);

      final loadedAfter = cubit.state as TaskLoaded;
      expect(loadedAfter.tasks, isEmpty);
      await cubit.close();
    });
  });

  group('TasksScreen delete button', () {
    testWidgets('shows delete button and deletes daily habit after confirmation', (tester) async {
      late TaskCubit taskCubit;
      late HomeCubit homeCubit;

      await tester.runAsync(() async {
        final box = Hive.box<TaskModel>('tasksBox');
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        await box.put(
          'habit-old',
          TaskModel(
            id: 'habit-old',
            title: 'أذكار الصباح',
            isCompleted: true,
            date: yesterday,
            recurrence: 'daily',
            parentId: 'habit-old',
          ),
        );

        taskCubit = TaskCubit();
        homeCubit = HomeCubit();
        await taskCubit.loadTasks();
      });

      addTearDown(() async {
        await taskCubit.close();
        await homeCubit.close();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<TaskCubit>.value(value: taskCubit),
            BlocProvider<HomeCubit>.value(value: homeCubit),
          ],
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => const MaterialApp(
              home: TasksScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to 'عادات يومية' tab
      await tester.tap(find.textContaining('عادات يومية'));
      await tester.pumpAndSettle();

      expect(find.text('أذكار الصباح'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('حذف العادة اليومية'), findsOneWidget);

      await tester.tap(find.text('حذف'));
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
      await tester.pumpAndSettle();

      expect((taskCubit.state as TaskLoaded).tasks, isEmpty);
      expect(find.text('أذكار الصباح'), findsNothing);
    });
  });
}
