import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/sadaqah_cubit/sadaqah_cubit.dart';
import '../cubits/sadaqah_cubit/sadaqah_state.dart';
import '../theme/app_theme.dart';

class SadaqahScreen extends StatelessWidget {
  const SadaqahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('بستان العطاء (الصدقات)')),
      body: BlocBuilder<SadaqahCubit, SadaqahState>(
        builder: (context, state) {
          if (state is SadaqahLoaded) {
            return Column(
              children: [
                _buildTotalCard(context, state.currentMonthTotal),
                Padding(
                  padding: EdgeInsets.all(16.0.w),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'سجل العطاء',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: state.sadaqahs.isEmpty
                      ? Center(
                          child: Text(
                            'لم تسجلي أي صدقات هذا الشهر بعد!\nرب ريال سبق ألف ريال.',
                            textAlign: TextAlign.center,
                            style: TextStyle(height: 1.5),
                          ),
                        )
                      : ListView.builder(
                          itemCount: state.sadaqahs.length,
                          itemBuilder: (context, index) {
                            final sadaqah = state.sadaqahs[index];
                            return Card(
                              margin: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.teal,
                                  child: Icon(
                                    Icons.spa,
                                    color: AppTheme.textColor,
                                  ),
                                ),
                                title: Text(
                                  sadaqah.direction,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 4.h),
                                    Text('النية: ${sadaqah.intention}'),
                                    SizedBox(height: 4.h),
                                    Text(
                                      '${sadaqah.date.day}/${sadaqah.date.month}/${sadaqah.date.year}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '+${sadaqah.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.tealAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () => context
                                          .read<SadaqahCubit>()
                                          .deleteSadaqah(sadaqah.id),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSadaqahDialog(context),
        backgroundColor: Colors.teal,
        icon: Icon(Icons.add),
        label: Text('إضافة سقيا/صدقة'),
      ),
    );
  }

  Widget _buildTotalCard(BuildContext context, double total) {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade400, Colors.teal.shade700],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'حصادك للشهر الحالي',
            style: TextStyle(color: AppTheme.textColor, fontSize: 16.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            total.toStringAsFixed(2),
            style: TextStyle(
              color: AppTheme.textColor,
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSadaqahDialog(BuildContext context) {
    final directionController = TextEditingController();
    final intentionController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسجيل عطاء جديد 🌱'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: directionController,
                decoration: const InputDecoration(
                  hintText: 'الوجهة (مثال: منصة إحسان، يتيم، سقي ماء)',
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: intentionController,
                decoration: const InputDecoration(
                  hintText: 'النية (عن والدتي، شفاء مرض، إلخ)',
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'المبلغ',
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: TextStyle(fontSize: 14.sp)),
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
              final direction = directionController.text.trim();
              final intention = intentionController.text.trim();

              if (direction.isNotEmpty && amount > 0) {
                context.read<SadaqahCubit>().addSadaqah(
                  amount: amount,
                  direction: direction,
                  intention: intention.isEmpty ? 'خالصة لوجه الله' : intention,
                );
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'الرجاء التأكد من إدخال الوجهة والمبلغ بشكل صحيح',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text('حفظ', style: TextStyle(fontSize: 14.sp)),
          ),
        ],
      ),
    );
  }
}
