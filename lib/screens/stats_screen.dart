import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../models/reading_model.dart';
import '../models/family_model.dart';
import '../models/quran_model.dart';
import '../models/expense_model.dart';
import '../models/english_model.dart';
import '../models/health_model.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  bool _isLoading = true;
  int _tasksCompleted = 0;
  int _tasksUncompleted = 0;
  int _totalTasks = 0;
  int _pagesRead = 0;
  int _familyMinutes = 0;
  int _quranWirds = 0;
  int _englishReviewed = 0;
  double _totalExpenses = 0.0;
  double _totalWaterLiters = 0.0;
  double _avgSleepHours = 0.0;
  int _exerciseDays = 0;

  @override
  void initState() {
    super.initState();
    _computeStats();
  }

  Future<void> _computeStats() async {
    setState(() => _isLoading = true);

    final tasksBox = Hive.box<TaskModel>('tasksBox');
    final monthTasks = tasksBox.values.where(
      (t) =>
          t.date.year == _selectedMonth.year &&
          t.date.month == _selectedMonth.month,
    );

    _totalTasks = monthTasks.length;
    _tasksCompleted = monthTasks.where((t) => t.isCompleted).length;
    _tasksUncompleted = monthTasks.where((t) => !t.isCompleted).length;

    final readingsBox = Hive.box<ReadingModel>('readingsBox');
    _pagesRead = readingsBox.values
        .where(
          (t) =>
              t.date.year == _selectedMonth.year &&
              t.date.month == _selectedMonth.month,
        )
        .fold(0, (sum, item) => sum + item.pagesRead);

    final familyBox = Hive.box<FamilyModel>('familyBox');
    _familyMinutes = familyBox.values
        .where(
          (t) =>
              t.date.year == _selectedMonth.year &&
              t.date.month == _selectedMonth.month,
        )
        .fold(0, (sum, item) => sum + item.durationMinutes);

    final quranBox = Hive.box<QuranModel>('quranBox');
    _quranWirds = quranBox.values
        .where(
          (t) =>
              t.date.year == _selectedMonth.year &&
              t.date.month == _selectedMonth.month,
        )
        .fold(0, (sum, item) => sum + item.wirdsRead);

    final englishBox = Hive.box<EnglishModel>('englishBox');
    _englishReviewed = englishBox.values
        .where(
          (t) =>
              t.date.year == _selectedMonth.year &&
              t.date.month == _selectedMonth.month,
        )
        .length;

    final expenseBoxName =
        'Expenses_${DateFormat('yyyy_MM').format(_selectedMonth)}';
    Box<ExpenseModel>? expenseBox;
    if (Hive.isBoxOpen(expenseBoxName)) {
      expenseBox = Hive.box<ExpenseModel>(expenseBoxName);
    } else {
      expenseBox = await Hive.openBox<ExpenseModel>(expenseBoxName);
    }

    _totalExpenses = expenseBox.values.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );

    final healthBox = Hive.box<HealthModel>('healthBox');
    final monthHealth = healthBox.values.where(
      (t) =>
          t.date.year == _selectedMonth.year &&
          t.date.month == _selectedMonth.month,
    );

    _totalWaterLiters = monthHealth.fold(
      0.0,
      (sum, item) => sum + item.waterLiters,
    );
    double totalSleep = monthHealth.fold(
      0.0,
      (sum, item) => sum + item.sleepHours,
    );
    _avgSleepHours = monthHealth.isNotEmpty
        ? (totalSleep / monthHealth.length)
        : 0.0;
    _exerciseDays = monthHealth.where((t) => t.didExercise).length;

    setState(() => _isLoading = false);
  }

  void _previousMonth() {
    setState(() {
      if (_selectedMonth.month == 1) {
        _selectedMonth = DateTime(_selectedMonth.year - 1, 12);
      } else {
        _selectedMonth = DateTime(
          _selectedMonth.year,
          _selectedMonth.month - 1,
        );
      }
    });
    _computeStats();
  }

  void _nextMonth() {
    final now = DateTime.now();
    if (_selectedMonth.year == now.year && _selectedMonth.month == now.month)
      return;

    setState(() {
      if (_selectedMonth.month == 12) {
        _selectedMonth = DateTime(_selectedMonth.year + 1, 1);
      } else {
        _selectedMonth = DateTime(
          _selectedMonth.year,
          _selectedMonth.month + 1,
        );
      }
    });
    _computeStats();
  }

  String get _motivationalText {
    if (_totalTasks == 0) return "لا توجد مهام هذا الشهر. ابدأ الآن!";
    final percentage = _tasksCompleted / _totalTasks;
    if (percentage == 1.0) return "أداء مثالي! لقد أنجزت جميع مهامك 🌟";
    if (percentage >= 0.8) return "أداء رائع جداً! استمر يا بطل 🔥";
    if (percentage >= 0.5) return "أداء جيد! يمكنك تقديم الأفضل 💪";
    return "لا تستسلم! البدايات دائماً صعبة، نظم وقتك أكثر ⏳";
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth =
        _selectedMonth.year == now.year && _selectedMonth.month == now.month;

    return Scaffold(
      appBar: AppBar(title: Text('التقارير الشهرية 📊')),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
            color: Theme.of(context).primaryColor.withAlpha(25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_right, size: 32),
                  onPressed: _previousMonth,
                  tooltip: 'الشهر السابق',
                ),
                Text(
                  '${_selectedMonth.year} / ${_selectedMonth.month.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_left, size: 32),
                  onPressed: isCurrentMonth ? null : _nextMonth,
                  tooltip: 'الشهر التالي',
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView(
                    padding: EdgeInsets.all(16.w),
                    children: [
                      if (_totalTasks > 0) ...[
                        SizedBox(
                          height: 200.h,
                          child: PieChart(
                            PieChartData(
                              sections: [
                                PieChartSectionData(
                                  color: Colors.green,
                                  value: _tasksCompleted.toDouble(),
                                  title:
                                      '${(_tasksCompleted / _totalTasks * 100).toStringAsFixed(0)}%',
                                  radius: 50.r,
                                  titleStyle: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                PieChartSectionData(
                                  color: Colors.redAccent,
                                  value: _tasksUncompleted.toDouble(),
                                  title:
                                      '${(_tasksUncompleted / _totalTasks * 100).toStringAsFixed(0)}%',
                                  radius: 50.r,
                                  titleStyle: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                              sectionsSpace: 2,
                              centerSpaceRadius: 40.r,
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildLegendIndicator(Colors.green, 'منجزة'),
                            SizedBox(width: 20.w),
                            _buildLegendIndicator(
                              Colors.redAccent,
                              'غير منجزة',
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                      ],
                      Container(
                        padding: EdgeInsets.all(16.w),
                        margin: EdgeInsets.only(bottom: 20.h),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          _motivationalText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      _buildStatCard(
                        'المهام المنجزة',
                        '$_tasksCompleted من $_totalTasks',
                        Icons.check_circle,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'صفحات القراءة',
                        '$_pagesRead صفحة',
                        Icons.menu_book,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'الوقت العائلي',
                        '$_familyMinutes دقيقة',
                        Icons.family_restroom,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'إنجاز القرآن الكريم',
                        '$_quranWirds ورد / صفحة',
                        Icons.auto_stories,
                        Colors.teal,
                      ),
                      _buildStatCard(
                        'تطوير المهارات',
                        '$_englishReviewed موضوع',
                        Icons.lightbulb,
                        Colors.purple,
                      ),
                      _buildStatCard(
                        'إجمالي المصروفات',
                        _totalExpenses.toStringAsFixed(2),
                        Icons.monetization_on,
                        Colors.redAccent,
                      ),
                      _buildStatCard(
                        'متوسط ساعات النوم',
                        '${_avgSleepHours.toStringAsFixed(1)} ساعة/يوم',
                        Icons.bedtime,
                        Colors.indigoAccent,
                      ),
                      _buildStatCard(
                        'الماء المشروب',
                        '${_totalWaterLiters.toStringAsFixed(2)} لتر',
                        Icons.water_drop,
                        Colors.blueAccent,
                      ),
                      _buildStatCard(
                        'أيام الرياضة',
                        '$_exerciseDays يوم',
                        Icons.fitness_center,
                        Colors.orangeAccent,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(50),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
            color: Colors.blueGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildLegendIndicator(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 16.w,
          height: 16.w,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
