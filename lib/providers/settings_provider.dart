import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/settings.dart';

class SettingsProvider with ChangeNotifier {
  SettingsModel? _settings;

  SettingsModel get settings {
    if (_settings == null) {
      final box = DatabaseService.settingsBox;
      _settings = box.get('app_settings') ?? SettingsModel(
        username: 'admin',
        password: '123',
        isFingerprintEnabled: false,
        isDarkMode: false,
        language: 'ar',
      );
    }
    return _settings!;
  }

  bool get isDarkMode => settings.isDarkMode;
  String get language => settings.language;
  bool get isFingerprintEnabled => settings.isFingerprintEnabled;

  Future<void> updateDarkMode(bool value) async {
    final updated = settings.copyWith(isDarkMode: value);
    await DatabaseService.settingsBox.put('app_settings', updated);
    _settings = updated;
    notifyListeners();
  }

  Future<void> updateLanguage(String value) async {
    final updated = settings.copyWith(language: value);
    await DatabaseService.settingsBox.put('app_settings', updated);
    _settings = updated;
    notifyListeners();
  }

  Future<void> updateFingerprint(bool value) async {
    final updated = settings.copyWith(isFingerprintEnabled: value);
    await DatabaseService.settingsBox.put('app_settings', updated);
    _settings = updated;
    notifyListeners();
  }

  Future<void> updatePassword(String newPassword) async {
    final updated = settings.copyWith(password: newPassword);
    await DatabaseService.settingsBox.put('app_settings', updated);
    _settings = updated;
    notifyListeners();
  }
  
  // Re-read settings from database (useful after database restore)
  void refresh() {
    _settings = null;
    notifyListeners();
  }
}
