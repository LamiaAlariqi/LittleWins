import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/health_cubit/health_cubit.dart';
import '../cubits/health_cubit/health_state.dart';
import '../theme/app_theme.dart';
import '../widgets/health/water_card.dart';
import '../widgets/health/sleep_card.dart';
import '../widgets/health/health_toggle_card.dart';
import '../widgets/health/meals_card.dart';
import '../widgets/health/weekly_report_widget.dart';
import '../utils/health_utils.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الصحة', style: TextStyle(fontSize: 20.sp)),
      ),
      body: BlocBuilder<HealthCubit, HealthState>(
        builder: (context, state) {
          if (state is HealthLoaded) {
            final health = state.todayHealth;
            final dailyScore = HealthUtils.calculateDailyScore(health);
            final dailySummary = HealthUtils.getDailySummary(health);

            return SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Daily Summary Card
                  Card(
                    elevation: 4,
                    shadowColor: AppTheme.primaryColor.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.primaryColor.withValues(alpha: 0.8), AppTheme.accentColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'خلاصة اليوم 🌟',
                                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  '$dailyScore%',
                                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            dailySummary,
                            style: TextStyle(fontSize: 14.sp, height: 1.6, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  
                  // Dashboard Grid
                  Row(
                    children: [
                      Expanded(child: WaterCard(liters: health.waterLiters)),
                      SizedBox(width: 8.w),
                      Expanded(child: SleepCard(hours: health.sleepHours)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: HealthToggleCard(
                          title: 'تمرين رياضي',
                          value: health.didExercise,
                          icon: Icons.fitness_center,
                          iconColor: Colors.orangeAccent,
                          onChanged: (val) => context.read<HealthCubit>().updateHealth(didExercise: val),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: HealthToggleCard(
                          title: 'مشي بعد الأكل',
                          value: health.walkedAfterMeals,
                          icon: Icons.directions_walk,
                          iconColor: Colors.tealAccent,
                          onChanged: (val) => context.read<HealthCubit>().updateHealth(walkedAfterMeals: val),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  MealsCard(currentHealthiness: health.mealsHealthiness),
                  SizedBox(height: 32.h),

                  // Weekly Report Section
                  Text(
                    'التقرير الأسبوعي',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  WeeklyReportWidget(weeklyData: state.weeklyHealth),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.amber;
    return Colors.redAccent;
  }
}
