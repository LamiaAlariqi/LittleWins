import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/health_cubit/health_cubit.dart';

class MealsCard extends StatelessWidget {
  final String currentHealthiness;

  const MealsCard({super.key, required this.currentHealthiness});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.restaurant, color: Colors.pinkAccent),
                SizedBox(width: 8.w),
                Text(
                  'جودة الوجبات اليوم',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMealOption(
                  context,
                  'صحية',
                  '🥗',
                  currentHealthiness,
                  Colors.green,
                ),
                _buildMealOption(
                  context,
                  'متوسطة',
                  '🍲',
                  currentHealthiness,
                  Colors.amber,
                ),
                _buildMealOption(
                  context,
                  'غير صحية',
                  '🍔',
                  currentHealthiness,
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealOption(
    BuildContext context,
    String dbValue,
    String emoji,
    String current,
    Color color,
  ) {
    // Note: old value in DB was '50%' instead of 'متوسطة' in some parts of code, 
    // but health_model.dart says 'متوسطة'. We use 'متوسطة' or '50%' interchangeably if needed,
    // but the DB default is 'متوسطة'. We will stick to dbValue.
    bool isSelected = dbValue == current || (dbValue == 'متوسطة' && current == '50%');
    return GestureDetector(
      onTap: () {
        context.read<HealthCubit>().updateHealth(mealsHealthiness: dbValue);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 24.sp)),
            SizedBox(height: 4.h),
            Text(
              dbValue,
              style: TextStyle(
                color: isSelected ? color : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
