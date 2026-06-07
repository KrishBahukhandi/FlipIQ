import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';

/// Holds all user preferences, persisted to SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  late SharedPreferences _prefs;

  bool _isDarkMode = false;
  int _themeColorIndex = 0;
  bool _quizTimerEnabled = false;
  int _timerDuration = AppConstants.defaultTimerDuration;
  bool _shuffleDefault = true;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _darkModeUnlocked = false;

  // Getters
  bool get isDarkMode => _isDarkMode;
  int get themeColorIndex => _themeColorIndex;
  bool get quizTimerEnabled => _quizTimerEnabled;
  int get timerDuration => _timerDuration;
  bool get shuffleDefault => _shuffleDefault;
  bool get reminderEnabled => _reminderEnabled;
  TimeOfDay get reminderTime => _reminderTime;
  bool get darkModeUnlocked => _darkModeUnlocked;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  Color get primaryColor => AppColors.themeColor(_themeColorIndex);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _isDarkMode = _prefs.getBool(AppConstants.keyIsDarkMode) ?? false;
    _themeColorIndex = _prefs.getInt(AppConstants.keyThemeColorIndex) ?? 0;
    _quizTimerEnabled =
        _prefs.getBool(AppConstants.keyQuizTimerEnabled) ?? false;
    _timerDuration = _prefs.getInt(AppConstants.keyTimerDuration) ??
        AppConstants.defaultTimerDuration;
    _shuffleDefault = _prefs.getBool(AppConstants.keyShuffleDefault) ?? true;
    _reminderEnabled = _prefs.getBool(AppConstants.keyReminderEnabled) ?? false;
    _darkModeUnlocked =
        _prefs.getBool(AppConstants.keyDarkModeUnlocked) ?? false;

    final timeStr = _prefs.getString(AppConstants.keyReminderTime);
    if (timeStr != null && timeStr.contains(':')) {
      final parts = timeStr.split(':');
      _reminderTime = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 20,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (!_darkModeUnlocked) return; // gated behind rewarded ad
    _isDarkMode = value;
    await _prefs.setBool(AppConstants.keyIsDarkMode, value);
    notifyListeners();
  }

  /// Called after the user watches the rewarded ad. Unlocks dark mode for good.
  Future<void> unlockDarkMode() async {
    _darkModeUnlocked = true;
    _isDarkMode = true;
    await _prefs.setBool(AppConstants.keyDarkModeUnlocked, true);
    await _prefs.setBool(AppConstants.keyIsDarkMode, true);
    notifyListeners();
  }

  Future<void> setThemeColorIndex(int index) async {
    _themeColorIndex = index;
    await _prefs.setInt(AppConstants.keyThemeColorIndex, index);
    notifyListeners();
  }

  Future<void> setQuizTimerEnabled(bool value) async {
    _quizTimerEnabled = value;
    await _prefs.setBool(AppConstants.keyQuizTimerEnabled, value);
    notifyListeners();
  }

  Future<void> setTimerDuration(int seconds) async {
    _timerDuration = seconds;
    await _prefs.setInt(AppConstants.keyTimerDuration, seconds);
    notifyListeners();
  }

  Future<void> setShuffleDefault(bool value) async {
    _shuffleDefault = value;
    await _prefs.setBool(AppConstants.keyShuffleDefault, value);
    notifyListeners();
  }

  Future<void> setReminderEnabled(bool value) async {
    _reminderEnabled = value;
    await _prefs.setBool(AppConstants.keyReminderEnabled, value);
    if (value) {
      await NotificationService.instance.requestPermissions();
      await NotificationService.instance
          .scheduleDailyReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      await NotificationService.instance.cancelReminder();
    }
    notifyListeners();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderTime = time;
    await _prefs.setString(
      AppConstants.keyReminderTime,
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}',
    );
    if (_reminderEnabled) {
      await NotificationService.instance
          .scheduleDailyReminder(time.hour, time.minute);
    }
    notifyListeners();
  }
}
