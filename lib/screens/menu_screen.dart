import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'family_time_screen.dart';
import 'achievements_screen.dart';
import 'stats_screen.dart';
import 'english_screen.dart';
import 'reminders_screen.dart';
import 'sadaqah_screen.dart';
import 'health_screen.dart';
import 'vault_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('المزيد')),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.notifications_active, color: Colors.pinkAccent),
            title: Text(
              'التنبيهات والمواعيد',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RemindersScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.family_restroom, color: Colors.orange),
            title: Text(
              'وقت العائلة',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FamilyTimeScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.lightbulb, color: Colors.purple),
            title: Text(
              'المهارات',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EnglishScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.military_tech, color: Colors.amber),
            title: Text(
              'الإنجازات',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AchievementsScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.analytics, color: Colors.blueAccent),
            title: Text(
              'الإحصائيات والملخص',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.spa, color: Colors.teal),
            title: Text(
              '  الصدقات',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SadaqahScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.favorite, color: Colors.redAccent),
            title: Text('الصحة', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HealthScreen()),
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            tileColor: Theme.of(context).cardColor,
            leading: Icon(Icons.lock, color: Colors.blueGrey),
            title: Text(
              'الخزنة (كلمات السر)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VaultScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
