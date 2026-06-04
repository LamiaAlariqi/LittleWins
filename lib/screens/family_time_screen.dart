import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/family_cubit/family_cubit.dart';
import '../cubits/family_cubit/family_state.dart';

class FamilyTimeScreen extends StatelessWidget {
  const FamilyTimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('وقت العائلة ')),
      body: BlocBuilder<FamilyCubit, FamilyState>(
        builder: (context, state) {
          if (state is FamilyLoaded) {
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0.w),
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddActivityDialog(context),
                    icon: Icon(Icons.add),
                    label: Text('تسجيل نشاط عائلي'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ),
                Expanded(
                  child: state.familyActivities.isEmpty
                      ? Center(child: Text('لا يوجد سجل لنشاطات العائلة بعد.'))
                      : ListView.builder(
                          itemCount: state.familyActivities.length,
                          itemBuilder: (context, index) {
                            final activity = state.familyActivities[index];
                            return Card(
                              margin: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Icon(Icons.family_restroom),
                                ),
                                title: Text(
                                  activity.activityName,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'المدة: ${activity.durationMinutes} دقيقة',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${activity.rating} ⭐',
                                      style: TextStyle(fontSize: 16.sp),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        context
                                            .read<FamilyCubit>()
                                            .deleteActivity(activity.id);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  void _showAddActivityDialog(BuildContext context) {
    final nameController = TextEditingController();
    final durationController = TextEditingController();
    int rating = 5;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setState) => AlertDialog(
          title: Text('نشاط جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'نوع النشاط (مثال: مشاهدة فيلم)',
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'المدة (بالدقائق)',
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'كيف تقيم هذا الوقت؟',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Slider(
                value: rating.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: rating.toString(),
                onChanged: (val) => setState(() => rating = val.toInt()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final duration = int.tryParse(durationController.text) ?? 30;
                if (nameController.text.isNotEmpty) {
                  context.read<FamilyCubit>().addActivity(
                    name: nameController.text,
                    duration: duration,
                    rating: rating,
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }
}
