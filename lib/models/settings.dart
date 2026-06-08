import 'package:hive/hive.dart';

part 'settings.g.dart';

@HiveType(typeId: 5)
class SettingsModel extends HiveObject {
  @HiveField(0)
  final String username;

  @HiveField(1)
  final String password;

  @HiveField(2)
  final bool isFingerprintEnabled;

  @HiveField(3)
  final bool isDarkMode;

  @HiveField(4)
  final String language; // 'ar' (العربية) or 'en' (الإنجليزية)

  SettingsModel({
    required this.username,
    required this.password,
    required this.isFingerprintEnabled,
    required this.isDarkMode,
    required this.language,
  });

  SettingsModel copyWith({
    String? username,
    String? password,
    bool? isFingerprintEnabled,
    bool? isDarkMode,
    String? language,
  }) {
    return SettingsModel(
      username: username ?? this.username,
      password: password ?? this.password,
      isFingerprintEnabled: isFingerprintEnabled ?? this.isFingerprintEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
    );
  }
}
