import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/home_cubit/home_cubit.dart';
import '../cubits/home_cubit/home_state.dart';
import '../widgets/common/summary_card.dart';
import '../widgets/common/quote_card.dart';
import 'health_screen.dart';
import 'tasks_screen.dart';
import 'journal_reading_screen.dart';
import 'expenses_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LittleWins')),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HomeLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<HomeCubit>().loadDailySummary();
              },
              child: ListView(
                padding: EdgeInsets.all(16.w),
                children: [
                  QuoteCard(quote: state.quoteOfTheDay),
                  SizedBox(height: 20.h),
                  Text(
                    'ملخص اليوم',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildSummaryGrid(context, state),
                ],
              ),
            );
          } else if (state is HomeError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildSummaryGrid(BuildContext context, HomeLoaded state) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: [
        SummaryCard(
          title: 'المهام',
          value: '${state.completedTasksCount}/${state.pendingTasksCount + state.completedTasksCount}',
          icon: Icons.check_circle,
          color: Colors.green,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TasksScreen()),
          ),
        ),
        SummaryCard(
          title: 'القراءة',
          value: '${state.pagesReadToday} صفحة',
          icon: Icons.menu_book,
          color: Colors.blue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const JournalReadingScreen()),
          ),
        ),
        SummaryCard(
          title: 'المصروفات',
          value: state.expensesToday.toStringAsFixed(2),
          icon: Icons.account_balance_wallet,
          color: Colors.redAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ExpensesScreen()),
          ),
        ),
        SummaryCard(
          title: 'الصحة',
          value: 'سجل الصحة',
          icon: Icons.favorite,
          color: Colors.redAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HealthScreen()),
          ),
        ),
      ],
    );
  }
}
