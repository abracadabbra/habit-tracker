import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  int _reminderHour = 9;
  int _reminderMinute = 0;
  String _language = 'zh';

  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;
  String get language => _language;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _storage.loadSettings();
    _isDarkMode = settings['isDarkMode'] ?? false;
    _notificationsEnabled = settings['notificationsEnabled'] ?? true;
    _reminderHour = settings['reminderHour'] ?? 9;
    _reminderMinute = settings['reminderMinute'] ?? 0;
    _language = settings['language'] ?? 'zh';
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    await _storage.saveSettings({
      'isDarkMode': _isDarkMode,
      'notificationsEnabled': _notificationsEnabled,
      'reminderHour': _reminderHour,
      'reminderMinute': _reminderMinute,
      'language': _language,
    });
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _saveSettings();
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    _saveSettings();
    notifyListeners();
  }

  void setNotifications(bool value) {
    _notificationsEnabled = value;
    _saveSettings();
    notifyListeners();
  }

  void setReminderTime(int hour, int minute) {
    _reminderHour = hour;
    _reminderMinute = minute;
    _saveSettings();
    notifyListeners();
  }
}
