import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit/auth_cubit.dart';
import '../cubits/auth_cubit/auth_state.dart';

class AuthWrapper extends StatelessWidget {
  final Widget child;
  final String title;

  const AuthWrapper({super.key, required this.child, required this.title});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthLocked || state is AuthError) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: _buildLockScreen(context, state),
          );
        } else if (state is AuthUnlocked) {
          return child;
        }
        return Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  Widget _buildLockScreen(BuildContext context, AuthState state) {
    final TextEditingController pinController = TextEditingController();

    return Padding(
      padding: EdgeInsets.all(32.0.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 80, color: Colors.grey),
          SizedBox(height: 24.h),
          Text(
            'الرجاء إدخال كلمة المرور',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18.sp),
          ),
          SizedBox(height: 24.h),
          if (state is AuthError)
            Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Text(state.message, style: TextStyle(color: Colors.red)),
            ),
          TextField(
            controller: pinController,
            obscureText: true,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(hintText: 'كلمة المرور...'),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () {
              final pin = pinController.text;
              if (pin.isNotEmpty) {
                context.read<AuthCubit>().unlockWithPin(pin);
              }
            },
            child: Text('فتح'),
          ),
        ],
      ),
    );
  }
}
