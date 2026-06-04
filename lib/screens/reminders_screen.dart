import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubits/reminder_cubit/reminder_cubit.dart';
import '../cubits/reminder_cubit/reminder_state.dart';
import '../theme/app_theme.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('التنبيهات والمواعيد'),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          child: BlocBuilder<ReminderCubit, ReminderState>(
            builder: (context, state) {
              if (state is ReminderLoading) {
                return Center(child: CircularProgressIndicator());
              } else if (state is ReminderError) {
                return Center(
                  child: Text(
                    state.message,
                    style: TextStyle(color: Colors.red),
                  ),
                );
              } else if (state is ReminderLoaded) {
                final reminders = state.reminders;
                if (reminders.isEmpty) {
                  return Center(
                    child: Text(
                      'لا توجد تنبيهات حالية',
                      style: TextStyle(
                        color: AppTheme.textColor,
                        fontSize: 18.sp,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: reminders.length,
                  itemBuilder: (context, index) {
                    final reminder = reminders[index];
                    final DateFormat formatter = DateFormat(
                      'yyyy/MM/dd – hh:mm a',
                    );
                    final isPast = reminder.recurrence == 'none' && reminder.dateTime.isBefore(DateTime.now());

                    return Container(
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withAlpha(200),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppTheme.textColor.withAlpha(isPast ? 10 : 30),
                          width: 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 10.h,
                        ),
                        title: Text(
                          reminder.title,
                          style: TextStyle(
                            color: isPast
                                ? AppTheme.textColor
                                : AppTheme.textColor,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            decoration: isPast
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            Text(
                              formatter.format(reminder.dateTime),
                              style: TextStyle(
                                color: isPast ? AppTheme.textColor : AppTheme.textColor,
                              ),
                            ),
                            if (reminder.recurrence != 'none') ...[
                              SizedBox(width: 8.w),
                              Icon(
                                reminder.recurrence == 'daily' ? Icons.repeat : Icons.repeat_one,
                                size: 14.sp,
                                color: AppTheme.accentColor,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                reminder.recurrence == 'daily' ? 'يومياً' : 'أسبوعياً',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppTheme.accentColor,
                                ),
                              ),
                            ]
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () {
                            context.read<ReminderCubit>().deleteReminder(
                              reminder.id,
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              }
              return SizedBox();
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accentColor,
        child: Icon(Icons.add, color: AppTheme.primaryDark),
        onPressed: () {
          _showAddReminderDialog(context);
        },
      ),
    );
  }

  void _showAddReminderDialog(BuildContext context) {
    final titleController = TextEditingController();
    final dialogNow = DateTime.now();
    DateTime selectedDate = DateTime(dialogNow.year, dialogNow.month, dialogNow.day);
    TimeOfDay selectedTime = TimeOfDay.now();
    String selectedRecurrence = 'none';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24.w,
                right: 24.w,
                top: 24.h,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryDark,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'إضافة تنبيه جديد',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.textColor,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  TextField(
                    controller: titleController,
                    style: TextStyle(color: AppTheme.textColor),
                    decoration: InputDecoration(
                      hintText: 'اسم التنبيه أو موعد مهم...',
                      hintStyle: TextStyle(
                        color: AppTheme.textColor.withAlpha(100),
                      ),
                      filled: true,
                      fillColor: AppTheme.primaryColor.withAlpha(100),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final now = DateTime.now();
                            final today = DateTime(now.year, now.month, now.day);
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: today,
                              lastDate: today.add(
                                const Duration(days: 365),
                              ),
                            );
                            if (date != null) {
                              setState(() => selectedDate = date);
                            }
                          },
                          icon: Icon(Icons.calendar_today),
                          label: Text(
                            DateFormat('yyyy/MM/dd').format(selectedDate),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: AppTheme.textColor,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: selectedTime,
                            );
                            if (time != null) {
                              setState(() => selectedTime = time);
                            }
                          },
                          icon: Icon(Icons.access_time),
                          label: Text(selectedTime.format(context)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: AppTheme.textColor,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  DropdownButtonFormField<String>(
                    value: selectedRecurrence,
                    items: const [
                      DropdownMenuItem(value: 'none', child: Text('بدون تكرار (مرة واحدة)')),
                      DropdownMenuItem(value: 'daily', child: Text('يومياً في نفس الوقت')),
                      DropdownMenuItem(value: 'weekly', child: Text('أسبوعياً في نفس اليوم')),
                    ],
                    onChanged: (val) {
                      setState(() {
                        selectedRecurrence = val!;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'التكرار',
                      labelStyle: TextStyle(color: AppTheme.textColor),
                      filled: true,
                      fillColor: AppTheme.primaryColor.withAlpha(100),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: AppTheme.primaryDark,
                    style: TextStyle(color: AppTheme.textColor),
                  ),
                  SizedBox(height: 24.h),
                  ElevatedButton(
                    onPressed: () {
                      if (titleController.text.trim().isEmpty) return;

                      final finalDateTime = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        selectedTime.hour,
                        selectedTime.minute,
                      );

                      if (finalDateTime.isBefore(DateTime.now()) && selectedRecurrence == 'none') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('الرجاء اختيار وقت في المستقبل'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                        return;
                      }

                      context.read<ReminderCubit>().addReminder(
                        title: titleController.text.trim(),
                        dateTime: finalDateTime,
                        recurrence: selectedRecurrence,
                      );

                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      foregroundColor: AppTheme.primaryDark,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Text(
                      'حفظ التنبيه',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
