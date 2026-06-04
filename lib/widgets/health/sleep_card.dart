import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/health_cubit/health_cubit.dart';
import '../../theme/app_theme.dart';

class SleepCard extends StatelessWidget {
  final double hours;

  const SleepCard({super.key, required this.hours});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bedtime, color: Colors.indigoAccent, size: 36.sp),
            SizedBox(height: 8.h),
            Text('النوم (ساعة)', style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
            SizedBox(height: 4.h),
            Text(hours.toStringAsFixed(1), style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  onTap: () {
                    if (hours >= 0.5) context.read<HealthCubit>().updateHealth(sleepHours: hours - 0.5);
                    else if (hours > 0) context.read<HealthCubit>().updateHealth(sleepHours: 0);
                  },
                  child: Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent.withValues(alpha:0.1)),
                    child: Icon(Icons.remove, color: Colors.redAccent, size: 20.sp),
                  ),
                ),
                InkWell(
                  onTap: () {
                    context.read<HealthCubit>().updateHealth(sleepHours: hours + 0.5);
                  },
                  child: Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.indigoAccent.withValues(alpha:0.1)),
                    child: Icon(Icons.add, color: Colors.indigoAccent, size: 20.sp),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
