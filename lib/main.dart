import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'services/hive_service.dart';
import 'theme/app_theme.dart';
import 'screens/main_layout.dart';
import 'services/notification_service.dart';
import 'cubits/home_cubit/home_cubit.dart';
import 'cubits/expense_cubit/expense_cubit.dart';
import 'cubits/reading_cubit/reading_cubit.dart';
import 'cubits/journal_cubit/journal_cubit.dart';
import 'cubits/task_cubit/task_cubit.dart';
import 'cubits/auth_cubit/auth_cubit.dart';
import 'cubits/family_cubit/family_cubit.dart';
import 'cubits/achievement_cubit/achievement_cubit.dart';
import 'cubits/quran_cubit/quran_cubit.dart';
import 'cubits/english_cubit/english_cubit.dart';
import 'cubits/reminder_cubit/reminder_cubit.dart';
import 'cubits/sadaqah_cubit/sadaqah_cubit.dart';
import 'cubits/health_cubit/health_cubit.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:timezone/data/latest.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await NotificationService().init();
  tz.initializeTimeZones();
  runApp(const LamiaLogApp());
}

class LamiaLogApp extends StatelessWidget {
  const LamiaLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeCubit()..loadDailySummary()),
        BlocProvider(create: (_) => TaskCubit()..loadTasks()),
        BlocProvider(create: (_) => ExpenseCubit()..loadExpenses()),
        BlocProvider(create: (_) => ReadingCubit()..loadReadings()),
        BlocProvider(create: (_) => JournalCubit()..loadJournals()),
        BlocProvider(create: (_) => AuthCubit()..checkLockStatus()),
        BlocProvider(create: (_) => FamilyCubit()..loadActivities()),
        BlocProvider(create: (_) => AchievementCubit()..loadAchievements()),
        BlocProvider(create: (_) => QuranCubit()..loadQuranLogs()),
        BlocProvider(create: (_) => EnglishCubit()..loadLessons()),
        BlocProvider(create: (_) => ReminderCubit()..loadReminders()),
        BlocProvider(create: (_) => SadaqahCubit()..loadSadaqahs()),
        BlocProvider(create: (_) => HealthCubit()..loadTodayHealth()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812), // Standard design size
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'LittleWins',
            theme: AppTheme.premiumTheme,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ar', 'SA')],
            locale: const Locale('ar', 'SA'),
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(
                    1.0,
                  ), // Standard font size
                ),
                child: child!,
              );
            },
            home: const MainLayout(),
          );
        },
      ),
    );
  }
}
