import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HealthToggleCard extends StatelessWidget {
  final String title;
  final bool value;
  final IconData icon;
  final Color iconColor;
  final Function(bool) onChanged;

  const HealthToggleCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(16.r),
      child: Card(
        elevation: 2,
        color: value ? iconColor.withValues(alpha: 0.1) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: value ? iconColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: value ? iconColor : Colors.grey, size: 36.sp),
              SizedBox(height: 8.h),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: value ? iconColor : Colors.grey,
                ),
              ),
              SizedBox(height: 4.h),
              Icon(
                value ? Icons.check_circle : Icons.circle_outlined,
                color: value ? iconColor : Colors.grey,
                size: 20.sp,
              )
            ],
          ),
        ),
      ),
    );
  }
}
