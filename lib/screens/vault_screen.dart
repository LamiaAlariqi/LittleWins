import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/password_model.dart';
import '../theme/app_theme.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الخزنة', style: TextStyle(fontSize: 20.sp)),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            child: TextField(
              onChanged: (val) => setState(() => searchQuery = val),
              decoration: InputDecoration(
                hintText: 'ابحث عن اسم الموقع أو المستخدم...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 0),
                fillColor: AppTheme.surfaceColor.withValues(alpha: 0.5),
              ),
            ),
          ),
          
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<PasswordModel>('passwordsBox').listenable(),
              builder: (context, Box<PasswordModel> box, _) {
                final allPasswords = box.values.toList()
                  ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));

                final filteredPasswords = allPasswords.where((pwd) {
                  final q = searchQuery.toLowerCase();
                  return pwd.title.toLowerCase().contains(q) ||
                         pwd.username.toLowerCase().contains(q);
                }).toList();

                if (filteredPasswords.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, size: 64.sp, color: Colors.grey.withValues(alpha: 0.3)),
                        SizedBox(height: 16.h),
                        Text(
                          searchQuery.isEmpty ? 'لا توجد كلمات سر محفوظة' : 'لم يتم العثور على نتائج',
                          style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredPasswords.length,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemBuilder: (context, index) {
                    return PasswordCard(
                      passwordModel: filteredPasswords[index],
                      onDelete: () => box.delete(filteredPasswords[index].id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPasswordBottomSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة رمز'),
      ),
    );
  }

  void _showAddPasswordBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddPasswordBottomSheet(),
    );
  }
}

class PasswordCard extends StatefulWidget {
  final PasswordModel passwordModel;
  final VoidCallback onDelete;

  const PasswordCard({
    super.key,
    required this.passwordModel,
    required this.onDelete,
  });

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  bool isVisible = false;

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ $label بنجاح!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _getAvatarColor(String title) {
    if (title.isEmpty) return Colors.grey;
    final int hash = title.codeUnitAt(0);
    final colors = [
      Colors.blueAccent,
      Colors.redAccent,
      Colors.green,
      Colors.orange,
      Colors.purpleAccent,
      Colors.teal,
      Colors.pinkAccent,
    ];
    return colors[hash % colors.length];
  }

  IconData _getSmartIcon(String title) {
    final t = title.toLowerCase();
    if (t.contains('google')) return Icons.g_mobiledata;
    if (t.contains('facebook')) return Icons.facebook;
    if (t.contains('apple')) return Icons.apple;
    if (t.contains('mail') || t.contains('gmail')) return Icons.mail;
    if (t.contains('bank')) return Icons.account_balance;
    if (t.contains('wifi')) return Icons.wifi;
    return Icons.lock; // Default
  }

  @override
  Widget build(BuildContext context) {
    final pwd = widget.passwordModel;
    final avatarColor = _getAvatarColor(pwd.title);
    final firstLetter = pwd.title.isNotEmpty ? pwd.title.substring(0, 1).toUpperCase() : '?';

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: avatarColor.withValues(alpha: 0.2),
                  child: Text(
                    firstLetter,
                    style: TextStyle(color: avatarColor, fontWeight: FontWeight.bold, fontSize: 18.sp),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pwd.title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4.h),
                      Text(pwd.username, style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('حذف الرمز'),
                        content: const Text('هل أنت متأكد من حذف كلمة السر هذه؟'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(c);
                              widget.onDelete();
                            },
                            child: const Text('حذف', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      isVisible ? pwd.password : '••••••••••••',
                      style: TextStyle(
                        fontSize: isVisible ? 16.sp : 20.sp,
                        letterSpacing: isVisible ? 1 : 4,
                        fontFamily: isVisible ? null : 'monospace',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                IconButton(
                  icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility),
                  color: Colors.grey,
                  onPressed: () => setState(() => isVisible = !isVisible),
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  color: AppTheme.accentColor,
                  onPressed: () => _copyToClipboard(context, pwd.password, 'كلمة المرور'),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            InkWell(
              onTap: () => _copyToClipboard(context, pwd.username, 'اسم المستخدم'),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                    SizedBox(width: 4.w),
                    Text('نسخ اسم المستخدم', style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddPasswordBottomSheet extends StatefulWidget {
  const AddPasswordBottomSheet({super.key});

  @override
  State<AddPasswordBottomSheet> createState() => _AddPasswordBottomSheetState();
}

class _AddPasswordBottomSheetState extends State<AddPasswordBottomSheet> {
  final _titleController = TextEditingController();
  final _userController = TextEditingController();
  final _passController = TextEditingController();

  void _generatePassword() {
    const chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890!@#\$%^&*()_+';
    final rnd = Random();
    final String password = String.fromCharCodes(
      Iterable.generate(12, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
    );
    _passController.text = password;
  }

  void _save() {
    if (_titleController.text.isEmpty || _passController.text.isEmpty) return;
    
    final box = Hive.box<PasswordModel>('passwordsBox');
    final id = const Uuid().v4();
    box.put(
      id,
      PasswordModel(
        id: id,
        title: _titleController.text,
        username: _userController.text,
        password: _passController.text,
        dateAdded: DateTime.now(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24.h,
        left: 24.w,
        right: 24.w,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إضافة رمز جديد', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 24.h),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'الموقع/التطبيق (مثال: Google)'),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: _userController,
              decoration: const InputDecoration(labelText: 'اسم المستخدم أو البريد'),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: _passController,
              decoration: InputDecoration(
                labelText: 'كلمة السر',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.auto_awesome, color: Colors.amber),
                  onPressed: _generatePassword,
                  tooltip: 'توليد كلمة سر قوية',
                ),
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16.h)),
                child: const Text('حفظ في الخزنة'),
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}
