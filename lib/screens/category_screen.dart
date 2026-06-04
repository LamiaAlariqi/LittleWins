import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:lamialog/models/achievement.dart';
import 'package:lamialog/services/hive_service.dart';
import 'package:intl/intl.dart';
import 'package:lamialog/theme/app_theme.dart';
import '../theme/app_theme.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryName;
  final Color categoryColor;

  const CategoryScreen({
    super.key,
    required this.categoryName,
    required this.categoryColor,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late List<Achievement> _achievements;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  void _loadAchievements() {
    final all = HiveService.getAllAchievements();
    _achievements = all
        .where((a) => a.category == widget.categoryName)
        .toList();
  }

  void _showImageDialog(String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Image.file(File(imagePath), fit: BoxFit.contain),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [widget.categoryColor.withAlpha(200), Colors.transparent],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.primaryDark, AppTheme.primaryColor],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: _achievements.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: EdgeInsets.all(20.w),
                  itemCount: _achievements.length,
                  itemBuilder: (context, index) {
                    final achievement = _achievements[index];
                    return _buildAchievementCard(achievement);
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 80,
            color: widget.categoryColor.withAlpha(100),
          ),
          SizedBox(height: 16.h),
          Text(
            'No achievements here yet',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
          ),
          SizedBox(height: 8.h),
          Text(
            'Add something you are proud of!',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(200),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: widget.categoryColor.withAlpha(50), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    achievement.title,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: AppTheme.textColor),
                  ),
                ),
                if (achievement.value != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: widget.categoryColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: widget.categoryColor.withAlpha(100),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${achievement.value}',
                      style: TextStyle(
                        color: widget.categoryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  DateFormat('MMMM d, yyyy').format(achievement.date),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (achievement.imagePath != null) ...[
              SizedBox(height: 16.h),
              InkWell(
                onTap: () => _showImageDialog(achievement.imagePath!),
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    image: DecorationImage(
                      image: FileImage(File(achievement.imagePath!)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
