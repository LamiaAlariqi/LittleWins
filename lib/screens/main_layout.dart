import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'expenses_screen.dart';
import 'journal_reading_screen.dart';
import 'tasks_screen.dart';
import 'menu_screen.dart';
import 'package:upgrader/upgrader.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const TasksScreen(),
    const ExpensesScreen(),
    const JournalReadingScreen(),
    const MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return UpgradeAlert(
      upgrader: Upgrader(
        languageCode: 'ar',
        messages: UpgraderMessages(code: 'ar'),
        durationUntilAlertAgain: const Duration(days: 1),
      ),
      child: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).primaryColor,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_circle_outline),
              label: 'المهام',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet),
              label: 'المصروفات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book),
              label: 'اليوميات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view),
              label: 'المزيد',
            ),
          ],
        ),
      ),
    );
  }
}
