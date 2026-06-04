import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthLocked());

  Future<void> checkLockStatus() async {
    emit(AuthLocked());
  }

  Future<void> unlockWithPin(String enteredText) async {
    if (enteredText == 'lam') {
      emit(AuthUnlocked());
    } else {
      emit(const AuthError('كلمة السر خاطئة! أدخل عبارة المرور الصحيحة.'));
    }
  }

  Future<void> lockVault() async {
    emit(AuthLocked());
  }

  Future<void> setPin(String _) async {}
}
