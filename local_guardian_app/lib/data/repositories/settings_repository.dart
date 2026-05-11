import 'package:hive/hive.dart';

class SettingsRepository {
  static const String _boxName = 'settings';
  
  static const String _keyNotificationsEnabled = 'notifications_enabled';
  static const String _keyPrivacyMode = 'privacy_mode';
  static const String _keyAutoSync = 'auto_sync';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyLanguage = 'language';
  static const String _keyOnboardingComplete = 'onboarding_complete';

  Future<Box> get _box async => Hive.openBox(_boxName);

  Future<Map<String, dynamic>> getSettings() async {
    final box = await _box;
    return {
      'notificationsEnabled': box.get(_keyNotificationsEnabled, defaultValue: true),
      'privacyMode': box.get(_keyPrivacyMode, defaultValue: true),
      'autoSync': box.get(_keyAutoSync, defaultValue: true),
      'darkMode': box.get(_keyDarkMode, defaultValue: false),
      'language': box.get(_keyLanguage, defaultValue: 'zh_CN'),
      'onboardingComplete': box.get(_keyOnboardingComplete, defaultValue: false),
    };
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final box = await _box;
    await box.put(_keyNotificationsEnabled, value);
  }

  Future<void> setPrivacyMode(bool value) async {
    final box = await _box;
    await box.put(_keyPrivacyMode, value);
  }

  Future<void> setAutoSync(bool value) async {
    final box = await _box;
    await box.put(_keyAutoSync, value);
  }

  Future<void> setDarkMode(bool value) async {
    final box = await _box;
    await box.put(_keyDarkMode, value);
  }

  Future<void> setLanguage(String languageCode) async {
    final box = await _box;
    await box.put(_keyLanguage, languageCode);
  }

  Future<void> setOnboardingComplete(bool value) async {
    final box = await _box;
    await box.put(_keyOnboardingComplete, value);
  }

  Future<bool> getNotificationsEnabled() async {
    final box = await _box;
    return box.get(_keyNotificationsEnabled, defaultValue: true);
  }

  Future<bool> getPrivacyMode() async {
    final box = await _box;
    return box.get(_keyPrivacyMode, defaultValue: true);
  }

  Future<bool> getAutoSync() async {
    final box = await _box;
    return box.get(_keyAutoSync, defaultValue: true);
  }

  Future<bool> getDarkMode() async {
    final box = await _box;
    return box.get(_keyDarkMode, defaultValue: false);
  }

  Future<bool> isOnboardingComplete() async {
    final box = await _box;
    return box.get(_keyOnboardingComplete, defaultValue: false);
  }

  Future<void> clearAllData() async {
    final box = await _box;
    await box.clear();
  }
}
