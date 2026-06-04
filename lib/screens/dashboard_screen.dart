import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:lamialog/screens/category_screen.dart';
import 'package:lamialog/screens/add_achievement_screen.dart';
import 'package:lamialog/theme/app_theme.dart';
import 'package:lamialog/screens/reminders_screen.dart';
import '../theme/app_theme.dart';

class CategoryItem {
  final String title;
  final IconData icon;
  final Color color;
  final String description;

  CategoryItem(this.title, this.icon, this.color, this.description);
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static final List<CategoryItem> categories = [
    CategoryItem('Projects', Icons.code, AppTheme.catProjects, 'Code & Builds'),
    CategoryItem(
      'University',
      Icons.school,
      AppTheme.catUniversity,
      'Academic milestones',
    ),
    CategoryItem(
      'Freelance',
      Icons.work,
      AppTheme.catFreelance,
      'Client work & Income',
    ),
    CategoryItem(
      'Achievements',
      Icons.star,
      AppTheme.catAchievements,
      'Personal wins',
    ),
    CategoryItem(
      'Hobbies',
      Icons.palette,
      AppTheme.catHobbies,
      'Fun & Creativity',
    ),
    CategoryItem(
      'Health',
      Icons.favorite,
      AppTheme.catHealth,
      'Fitness & Well-being',
    ),
    CategoryItem(
      'Reminders',
      Icons.notifications_active,
      Color(0xFFE91E63), // Pink color for reminders
      'Alerts & Appointments',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        padding: EdgeInsets.only(top: 40.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.primaryDark, AppTheme.primaryColor],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, Lamia!',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                SizedBox(height: 8.h),
                Text(
                  'What are you proud of today?',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: 32.h),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.only(bottom: 80.h),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _buildPremiumCategoryCard(context, category);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddAchievementScreen(),
            ),
          );
        },
        icon: Icon(Icons.add),
        label: Text('Add Log'),
      ),
    );
  }

  Widget _buildPremiumCategoryCard(
    BuildContext context,
    CategoryItem category,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(200),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppTheme.textColor.withAlpha(20), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24.r),
          onTap: () {
            if (category.title == 'Reminders') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RemindersScreen(),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryScreen(
                    categoryName: category.title,
                    categoryColor: category.color,
                  ),
                ),
              );
            }
          },
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        category.color.withAlpha(200),
                        category.color.withAlpha(100),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: category.color.withAlpha(50),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    category.icon,
                    size: 28,
                    color: AppTheme.textColor,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.textColor,
                        letterSpacing: 0.5,
                        fontSize: 18.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      category.description,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
