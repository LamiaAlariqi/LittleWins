import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/english_cubit/english_cubit.dart';
import '../cubits/english_cubit/english_state.dart';
import '../theme/app_theme.dart';

class EnglishScreen extends StatelessWidget {
  const EnglishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سجل المهارات ')),
      body: BlocBuilder<EnglishCubit, EnglishState>(
        builder: (context, state) {
          if (state is EnglishLoaded) {
            return Padding(
              padding: EdgeInsets.all(16.0.w),
              child: Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showAddActivityDialog(context),
                    icon: Icon(Icons.add),
                    label: Text('تسجيل إنجاز (استماع، بودكاست، قراءة..)'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'قم بتسجيل أي ممارسة أو دراسة للمهارات لتتبع تقدمك.',
                    style: TextStyle(color: Colors.grey, fontSize: 13.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: state.englishLessons.isEmpty
                        ? Center(child: Text('لم تقم بتسجيل أي أنشطة بعد.'))
                        : ListView.builder(
                            itemCount: state.englishLessons.length,
                            itemBuilder: (context, index) {
                              final lesson = state.englishLessons[index];
                              return Card(
                                margin: EdgeInsets.only(bottom: 12.h),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.purple,
                                    child: Icon(
                                      Icons.language,
                                      color: AppTheme.textColor,
                                    ),
                                  ),
                                  title: Text(
                                    lesson.activity,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'التاريخ: ${lesson.date.day}/${lesson.date.month}/${lesson.date.year}',
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => context
                                        .read<EnglishCubit>()
                                        .deleteLesson(lesson.id),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          }
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  void _showAddActivityDialog(BuildContext context) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('إضافة نشاط / ممارسة'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: 'ماذا أنجزت اليوم؟ (مثال: Shadowing)',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                context.read<EnglishCubit>().addActivity(
                  titleController.text.trim(),
                );
                Navigator.pop(ctx);
              }
            },
            child: Text('حفظ الإنجاز'),
          ),
        ],
      ),
    );
  }
}
