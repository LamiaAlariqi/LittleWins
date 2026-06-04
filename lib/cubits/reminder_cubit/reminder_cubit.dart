import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/reminder_model.dart';
import '../../services/hive_service.dart';
import '../../services/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'reminder_state.dart';

class ReminderCubit extends Cubit<ReminderState> {
  final NotificationService _notificationService;

  ReminderCubit({NotificationService? notificationService})
    : _notificationService = notificationService ?? NotificationService(),
      super(ReminderInitial());

  void loadReminders() {
    emit(ReminderLoading());
    try {
      final box = Hive.box<Reminder>(HiveService.remindersBox);
      final reminders = box.values.toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      emit(ReminderLoaded(reminders));
    } catch (e) {
      emit(ReminderError('فشل في تحميل التنبيهات: $e'));
    }
  }

  Future<void> addReminder({
    required String title,
    required DateTime dateTime,
    String recurrence = 'none',
  }) async {
    try {
      final box = Hive.box<Reminder>(HiveService.remindersBox);
      final id = const Uuid().v4();
      final numericId = id.hashCode.abs();

      DateTime adjustedDateTime = dateTime;
      if (adjustedDateTime.isBefore(DateTime.now()) && recurrence != 'none') {
        if (recurrence == 'daily') {
          while (adjustedDateTime.isBefore(DateTime.now())) {
            adjustedDateTime = adjustedDateTime.add(const Duration(days: 1));
          }
        } else if (recurrence == 'weekly') {
          while (adjustedDateTime.isBefore(DateTime.now())) {
            adjustedDateTime = adjustedDateTime.add(const Duration(days: 7));
          }
        }
      }

      final reminder = Reminder(id: id, title: title, dateTime: adjustedDateTime, recurrence: recurrence);

      await box.put(id, reminder);

      // Schedule notification
      if (adjustedDateTime.isAfter(DateTime.now()) || recurrence != 'none') {
        DateTimeComponents? components;
        if (recurrence == 'daily') {
          components = DateTimeComponents.time;
        } else if (recurrence == 'weekly') {
          components = DateTimeComponents.dayOfWeekAndTime;
        }

        await _notificationService.scheduleNotification(
          id: numericId,
          title: 'تنبيه: $title',
          body: 'حان الآن وقت $title',
          scheduledDate: adjustedDateTime,
          matchDateTimeComponents: components,
        );
      }

      loadReminders();
    } catch (e) {
      emit(ReminderError('فشل في إضافة التنبيه: $e'));
      loadReminders();
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      final box = Hive.box<Reminder>(HiveService.remindersBox);
      final reminder = box.get(id);

      if (reminder != null) {
        await _notificationService.cancelNotification(id.hashCode.abs());
        await box.delete(id);
      }

      loadReminders();
    } catch (e) {
      emit(ReminderError('فشل في حذف التنبيه: $e'));
      loadReminders();
    }
  }
}
