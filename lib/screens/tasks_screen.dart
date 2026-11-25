import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit/task_cubit.dart';
import '../cubits/task_cubit/task_state.dart';
import '../cubits/home_cubit/home_cubit.dart';
import '../theme/app_theme.dart';
import '../models/task_model.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        if (state is TaskLoaded) {
          final tasks = state.tasks;

          final general = tasks.where((t) => t.recurrence == 'none' || t.recurrence == null).toList();
          final daily = tasks.where((t) => t.recurrence == 'daily').toList();
          final weekly = tasks.where((t) => t.recurrence == 'weekly').toList();

          final generalPending = general.where((t) => !t.isCompleted).length;
          final dailyPending = daily.where((t) => !t.isCompleted).length;
          final weeklyPending = weekly.where((t) => !t.isCompleted).length;

          return Scaffold(
            appBar: AppBar(
              title: Text('مهامي', style: TextStyle(fontSize: 20.sp)),
              bottom: TabBar(
                controller: _tabController,
                indicatorWeight: 3,
                labelPadding: EdgeInsets.symmetric(horizontal: 4.w),
                tabs: [
                  Tab(text: generalPending > 0 ? 'مهام اليوم ($generalPending)' : 'مهام اليوم'),
                  Tab(text: dailyPending > 0 ? 'عادات يومية ($dailyPending)' : 'عادات يومية'),
                  Tab(text: weeklyPending > 0 ? 'مهام الأسبوع ($weeklyPending)' : 'مهام الأسبوع'),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _showAddTaskDialog(context),
              backgroundColor: AppTheme.accentColor,
              child: Icon(Icons.add, color: AppTheme.textColor),
            ),
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildTaskList(context, general, isGeneralTab: true),
                _buildTaskList(context, daily),
                _buildTaskList(context, weekly),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text('مهامي', style: TextStyle(fontSize: 20.sp))),
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildTaskList(BuildContext context, List<TaskModel> tasks, {bool isGeneralTab = false}) {
    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    final pendingTasks = tasks.where((t) => !t.isCompleted).toList();
    final completedTasks = tasks.where((t) => t.isCompleted).toList();
    final double progress = completedTasks.length / tasks.length;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الإنجاز', style: TextStyle(fontSize: 14.sp, color: Colors.blueGrey)),
                  Text('${(progress * 100).toInt()}%', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[300],
                  color: progress == 1.0 ? Colors.green : Colors.blueAccent,
                  minHeight: 8.h,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.only(bottom: 80.h),
            children: [
              ...pendingTasks.map((t) => _buildTaskItem(context, t, isGeneralTab: isGeneralTab)),
              if (completedTasks.isNotEmpty && pendingTasks.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey[300])),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Text(
                          'المكتملة',
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey[300])),
                    ],
                  ),
                ),
              ...completedTasks.map((t) => _buildTaskItem(context, t, isGeneralTab: isGeneralTab)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskItem(BuildContext context, TaskModel task, {required bool isGeneralTab}) {
    final now = DateTime.now();
    // Overdue is specifically for 'General/One-time Tasks' if they exceed 24 hours
    final isOverdue = isGeneralTab && !task.isCompleted && now.difference(task.date).inHours >= 24;

    return Dismissible(
      key: Key(task.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        child: Icon(Icons.delete, color: AppTheme.textColor),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 20.w),
        child: Icon(Icons.delete, color: AppTheme.textColor),
      ),
      confirmDismiss: (_) => _showDeleteConfirmDialog(context, task),
      onDismissed: (_) => _performDelete(context, task),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: Colors.green,
          onChanged: (bool? value) {
            context.read<TaskCubit>().toggleTaskCompletion(task);
            context.read<HomeCubit>().loadDailySummary();
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: isOverdue ? Colors.red : null,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: isOverdue
            ? Text(
                'متأخرة',
                style: TextStyle(fontSize: 12.sp, color: Colors.redAccent),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.edit,
                color: isOverdue ? Colors.red : Colors.blueGrey,
              ),
              tooltip: 'تعديل',
              onPressed: () => _showEditTaskDialog(context, task),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
              tooltip: 'حذف',
              onPressed: () => _confirmAndDeleteTask(context, task),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmDialog(BuildContext context, TaskModel task) async {
    final isDaily = task.recurrence == 'daily';
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isDaily ? 'حذف العادة اليومية' : 'حذف المهمة'),
        content: Text(
          isDaily
              ? 'هل أنت متأكد من حذف "${task.title}"؟ لن تتكرر هذه المهمة يومياً بعد الآن.'
              : 'هل أنت متأكد من حذف "${task.title}"؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _confirmAndDeleteTask(BuildContext context, TaskModel task) async {
    final taskCubit = context.read<TaskCubit>();
    final homeCubit = context.read<HomeCubit>();
    final confirmed = await _showDeleteConfirmDialog(context, task);
    if (confirmed) {
      await taskCubit.deleteTask(task.id);
      await homeCubit.loadDailySummary();
    }
  }

  Future<void> _performDelete(BuildContext context, TaskModel task) async {
    await context.read<TaskCubit>().deleteTask(task.id);
    if (!context.mounted) return;
    await context.read<HomeCubit>().loadDailySummary();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 80.w, color: Colors.green.withValues(alpha: 0.5)),
          SizedBox(height: 16.h),
          Text(
            'لا توجد مهام حالياً!',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.blueGrey),
          ),
          SizedBox(height: 8.h),
          Text(
            'استمتع بيومك أو أضف مهام جديدة',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final controller = TextEditingController();
    String selectedRecurrence = 'none';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('إضافة مهمة جديدة'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: 'اسم المهمة'),
                  autofocus: true,
                ),
                SizedBox(height: 10.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedRecurrence,
                  items: const [
                    DropdownMenuItem(value: 'none', child: Text('مهمة لليوم')),
                    DropdownMenuItem(value: 'daily', child: Text('عادة يومية')),
                    DropdownMenuItem(value: 'weekly', child: Text('مهمة أسبوعية')),
                  ],
                  onChanged: (val) {
                    setState(() {
                      selectedRecurrence = val!;
                    });
                  },
                  decoration: const InputDecoration(labelText: 'نوع المهمة'),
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
                  if (controller.text.isNotEmpty) {
                    context.read<TaskCubit>().addTask(
                      title: controller.text,
                      isFamilyTime: false,
                      recurrence: selectedRecurrence,
                    );
                    context.read<HomeCubit>().loadDailySummary();
                  }
                  Navigator.pop(ctx);
                },
                child: Text('إضافة', style: TextStyle(fontSize: 16.sp)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, TaskModel task) {
    final controller = TextEditingController(text: task.title);
    String selectedRecurrence = task.recurrence ?? 'none';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('تعديل المهمة'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: 'اسم المهمة'),
                  autofocus: true,
                ),
                SizedBox(height: 10.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedRecurrence,
                  items: const [
                    DropdownMenuItem(value: 'none', child: Text('مهمة لليوم')),
                    DropdownMenuItem(value: 'daily', child: Text('عادة يومية')),
                    DropdownMenuItem(value: 'weekly', child: Text('مهمة أسبوعية')),
                  ],
                  onChanged: (val) {
                    setState(() {
                      selectedRecurrence = val!;
                    });
                  },
                  decoration: const InputDecoration(labelText: 'نوع المهمة'),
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
                  if (controller.text.isNotEmpty) {
                    final updatedTask = task;
                    updatedTask.title = controller.text;
                    updatedTask.recurrence = selectedRecurrence;
                    context.read<TaskCubit>().updateTask(updatedTask);
                    context.read<HomeCubit>().loadDailySummary();
                  }
                  Navigator.pop(ctx);
                },
                child: Text('تحديث'),
              ),
            ],
          );
        },
      ),
    );
  }
}
