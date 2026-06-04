import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubits/achievement_cubit/achievement_cubit.dart';
import '../cubits/achievement_cubit/achievement_state.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سجل الإنجازات ')),
      body: BlocBuilder<AchievementCubit, AchievementState>(
        builder: (context, state) {
          if (state is AchievementLoaded) {
            final timeline = state.timeline;
            if (timeline.isEmpty)
              return Center(child: Text('لا توجد إنجازات بعد في سجلك.'));
            return ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: timeline.length,
              itemBuilder: (context, index) {
                final item = timeline[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 8,
                            backgroundColor: Colors.blueAccent,
                          ),
                          if (index != timeline.length - 1)
                            Container(
                              width: 2,
                              height: 60,
                              color: Colors.blueAccent.withAlpha(100),
                            ),
                        ],
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('yyyy-MM-dd HH:mm').format(item.date),
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => _showAddAchievementDialog(context),
      ),
    );
  }

  void _showAddAchievementDialog(BuildContext context) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسجيل إنجاز جديد'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'وصف الإنجاز'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                context.read<AchievementCubit>().addAchievement(
                  title: titleController.text,
                  category: 'Timeline',
                );
              }
              Navigator.pop(ctx);
            },
            child: Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
