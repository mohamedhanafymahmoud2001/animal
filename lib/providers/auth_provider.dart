import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'settings_provider.dart';

class AuthProvider with ChangeNotifier {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isAuthenticated = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String username, String password, SettingsProvider settingsProv) async {
    _errorMessage = null;
    final savedUsername = settingsProv.settings.username;
    final savedPassword = settingsProv.settings.password;

    if (username.trim() == savedUsername && password == savedPassword) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'اسم المستخدم أو كلمة المرور غير صحيحة';
      notifyListeners();
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics(SettingsProvider settingsProv) async {
    _errorMessage = null;

    if (!settingsProv.isFingerprintEnabled) {
      _errorMessage = 'البصمة غير مفعّلة في الإعدادات';
      notifyListeners();
      return false;
    }

    try {
      final bool canCheck = await _localAuth.canCheckBiometrics;
      final bool canAuthenticate = canCheck || await _localAuth.isDeviceSupported();

      if (!canAuthenticate) {
        _errorMessage = 'البصمة غير مدعومة على هذا الجهاز';
        notifyListeners();
        return false;
      }

      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'يرجى تسجيل الدخول باستخدام البصمة',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (didAuthenticate) {
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'فشلت عملية التحقق بالبصمة';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء استخدام البصمة: $e';
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
