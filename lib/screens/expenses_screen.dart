import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/expense_cubit/expense_cubit.dart';
import '../cubits/expense_cubit/expense_state.dart';
import '../cubits/home_cubit/home_cubit.dart';
import '../theme/app_theme.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('المصروفات', style: TextStyle(fontSize: 20.sp)),
      ),
      body: BlocBuilder<ExpenseCubit, ExpenseState>(
        builder: (context, state) {
          if (state is ExpenseLoaded) {
            return Column(
              children: [
                _buildTotalCard(context, state),
                Padding(
                  padding: EdgeInsets.all(16.0.w),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'السجل',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: state.expenses.isEmpty
                      ? Center(child: Text('لا يوجد مصروفات بعد'))
                      : ListView.builder(
                          itemCount: state.expenses.length,
                          itemBuilder: (context, index) {
                            final expense = state.expenses[index];
                            return Card(
                              margin: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.redAccent,
                                  child: Icon(
                                    Icons.money_off,
                                    color: AppTheme.textColor,
                                  ),
                                ),
                                title: Text(expense.title),
                                subtitle: Text(
                                  '${expense.date.day}/${expense.date.month}/${expense.date.year} - ${expense.category}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '-${expense.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.redAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: Colors.blueGrey,
                                      ),
                                      onPressed: () => _showEditExpenseDialog(
                                        context,
                                        expense,
                                      ),
                                    ),
                                  ],
                                ),
                                onLongPress: () => context
                                    .read<ExpenseCubit>()
                                    .deleteExpense(expense.id, expense.date),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseDialog(context),
        backgroundColor: Colors.redAccent,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildTotalCard(BuildContext context, ExpenseLoaded state) {
    final double income = state.monthlyIncome;
    final double total = state.currentMonthTotal;
    final double remaining = income - total;
    final double progress = income > 0 ? (total / income).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.redAccent, Colors.orangeAccent],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الدخل الشهري',
                    style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        income > 0 ? income.toStringAsFixed(2) : 'لم يُحدد',
                        style: TextStyle(
                          color: AppTheme.textColor,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.white70, size: 20),
                        onPressed: () => _showSetIncomeDialog(context, income),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'المصروفات',
                    style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    total.toStringAsFixed(2),
                    style: TextStyle(
                      color: AppTheme.textColor,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 24.h),
          Column(
            children: [
              Text(
                'المبلغ المتبقي',
                style: TextStyle(color: Colors.white70, fontSize: 16.sp),
              ),
              SizedBox(height: 8.h),
              Text(
                income > 0 ? remaining.toStringAsFixed(2) : '---',
                style: TextStyle(
                  color: AppTheme.textColor,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (income > 0) ...[
            SizedBox(height: 16.h),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              color: progress > 0.9 ? Colors.red[900] : Colors.greenAccent,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            SizedBox(height: 8.h),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'استُهلك ${(progress * 100).toStringAsFixed(1)}%',
                style: TextStyle(color: Colors.white, fontSize: 12.sp),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSetIncomeDialog(BuildContext context, double currentIncome) {
    final incomeController = TextEditingController(
      text: currentIncome > 0 ? currentIncome.toStringAsFixed(0) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تحديد الدخل الشهري'),
        content: TextField(
          controller: incomeController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'الدخل الشهري'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              String amountStr = incomeController.text;
              const arabicNumbers = [
                '٠',
                '١',
                '٢',
                '٣',
                '٤',
                '٥',
                '٦',
                '٧',
                '٨',
                '٩',
              ];
              const englishNumbers = [
                '0',
                '1',
                '2',
                '3',
                '4',
                '5',
                '6',
                '7',
                '8',
                '9',
              ];
              for (int i = 0; i < arabicNumbers.length; i++) {
                amountStr = amountStr.replaceAll(
                  arabicNumbers[i],
                  englishNumbers[i],
                );
              }

              final income = double.tryParse(amountStr.trim()) ?? 0.0;
              if (income >= 0) {
                context.read<ExpenseCubit>().setMonthlyIncome(income);
                Navigator.pop(ctx);
              }
            },
            child: Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String category = 'عام';
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setState) => AlertDialog(
          title: Text('إضافة مصروف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'الوصف (مثال: قهوة)',
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'المبلغ'),
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                value: category,
                items: ['عام', 'طعام', 'فواتير', 'تسوق', 'عائلة'].map((
                  String val,
                ) {
                  return DropdownMenuItem<String>(value: val, child: Text(val));
                }).toList(),
                onChanged: (val) => setState(() => category = val!),
                decoration: const InputDecoration(labelText: 'التصنيف'),
              ),
              SizedBox(height: 12.h),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('التاريخ: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null && pickedDate != selectedDate) {
                    setState(() {
                      selectedDate = pickedDate;
                    });
                  }
                },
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
                String amountStr = amountController.text;
                const arabicNumbers = [
                  '٠',
                  '١',
                  '٢',
                  '٣',
                  '٤',
                  '٥',
                  '٦',
                  '٧',
                  '٨',
                  '٩',
                ];
                const englishNumbers = [
                  '0',
                  '1',
                  '2',
                  '3',
                  '4',
                  '5',
                  '6',
                  '7',
                  '8',
                  '9',
                ];
                for (int i = 0; i < arabicNumbers.length; i++) {
                  amountStr = amountStr.replaceAll(
                    arabicNumbers[i],
                    englishNumbers[i],
                  );
                }

                final amount = double.tryParse(amountStr.trim()) ?? 0.0;
                if (titleController.text.trim().isNotEmpty && amount > 0) {
                  context.read<ExpenseCubit>().addExpense(
                    title: titleController.text.trim(),
                    amount: amount,
                    category: category,
                    date: selectedDate,
                  );
                  context.read<HomeCubit>().loadDailySummary();
                  Navigator.pop(ctx);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'الرجاء التأكد من إدخال الوصف والمبلغ بشكل صحيح',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditExpenseDialog(BuildContext context, expense) {
    final titleController = TextEditingController(text: expense.title);
    final amountController = TextEditingController(
      text: expense.amount.toString(),
    );
    String category = expense.category;
    DateTime selectedDate = expense.date;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setState) => AlertDialog(
          title: Text('تعديل مصروف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'الوصف (مثال: قهوة)',
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'المبلغ'),
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                value: category,
                items: ['عام', 'طعام', 'فواتير', 'تسوق', 'عائلة'].map((
                  String val,
                ) {
                  return DropdownMenuItem<String>(value: val, child: Text(val));
                }).toList(),
                onChanged: (val) => setState(() => category = val!),
                decoration: const InputDecoration(labelText: 'التصنيف'),
              ),
              SizedBox(height: 12.h),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('التاريخ: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null && pickedDate != selectedDate) {
                    setState(() {
                      selectedDate = pickedDate;
                    });
                  }
                },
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
                String amountStr = amountController.text;
                const arabicNumbers = [
                  '٠',
                  '١',
                  '٢',
                  '٣',
                  '٤',
                  '٥',
                  '٦',
                  '٧',
                  '٨',
                  '٩',
                ];
                const englishNumbers = [
                  '0',
                  '1',
                  '2',
                  '3',
                  '4',
                  '5',
                  '6',
                  '7',
                  '8',
                  '9',
                ];
                for (int i = 0; i < arabicNumbers.length; i++) {
                  amountStr = amountStr.replaceAll(
                    arabicNumbers[i],
                    englishNumbers[i],
                  );
                }

                final amount = double.tryParse(amountStr.trim()) ?? 0.0;
                if (titleController.text.trim().isNotEmpty && amount > 0) {
                  final updatedExpense = expense;
                  updatedExpense.title = titleController.text.trim();
                  updatedExpense.amount = amount;
                  updatedExpense.category = category;
                  updatedExpense.date = selectedDate;

                  context.read<ExpenseCubit>().updateExpense(updatedExpense);
                  context.read<HomeCubit>().loadDailySummary();
                  Navigator.pop(ctx);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'الرجاء التأكد من إدخال الوصف والمبلغ بشكل صحيح',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text('تحديث'),
            ),
          ],
        ),
      ),
    );
  }
}
