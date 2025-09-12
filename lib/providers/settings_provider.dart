import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _darkMode = false;
  Color _accentColor = const Color(0xFF6366F1);
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  TimeOfDay _quietHoursStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietHoursEnd = const TimeOfDay(hour: 7, minute: 0);
  int _workDuration = 25;
  int _shortBreakDuration = 5;
  int _longBreakDuration = 15;
  bool _autoStartBreaks = false;
  bool _analyticsEnabled = true;
  bool _crashReportsEnabled = true;

  // Getters
  bool get darkMode => _darkMode;
  Color get accentColor => _accentColor;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  TimeOfDay get quietHoursStart => _quietHoursStart;
  TimeOfDay get quietHoursEnd => _quietHoursEnd;
  int get workDuration => _workDuration;
  int get shortBreakDuration => _shortBreakDuration;
  int get longBreakDuration => _longBreakDuration;
  bool get autoStartBreaks => _autoStartBreaks;
  bool get analyticsEnabled => _analyticsEnabled;
  bool get crashReportsEnabled => _crashReportsEnabled;

  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      _workDuration = prefs.getInt('work_duration') ?? 25;
      _shortBreakDuration = prefs.getInt('short_break_duration') ?? 5;
      _longBreakDuration = prefs.getInt('long_break_duration') ?? 15;
      _autoStartBreaks = prefs.getBool('auto_start_breaks') ?? false;
      _analyticsEnabled = prefs.getBool('analytics_enabled') ?? true;
      _crashReportsEnabled = prefs.getBool('crash_reports_enabled') ?? true;
      
      // Load quiet hours
      final quietStartHour = prefs.getInt('quiet_hours_start_hour') ?? 22;
      final quietStartMinute = prefs.getInt('quiet_hours_start_minute') ?? 0;
      final quietEndHour = prefs.getInt('quiet_hours_end_hour') ?? 7;
      final quietEndMinute = prefs.getInt('quiet_hours_end_minute') ?? 0;
      
      _quietHoursStart = TimeOfDay(hour: quietStartHour, minute: quietStartMinute);
      _quietHoursEnd = TimeOfDay(hour: quietEndHour, minute: quietEndMinute);
      
      // Load accent color
      final colorValue = prefs.getInt('accent_color') ?? 0xFF6366F1;
      _accentColor = Color(colorValue);
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setBool('dark_mode', _darkMode);
      await prefs.setBool('notifications_enabled', _notificationsEnabled);
      await prefs.setBool('sound_enabled', _soundEnabled);
      await prefs.setBool('vibration_enabled', _vibrationEnabled);
      await prefs.setInt('work_duration', _workDuration);
      await prefs.setInt('short_break_duration', _shortBreakDuration);
      await prefs.setInt('long_break_duration', _longBreakDuration);
      await prefs.setBool('auto_start_breaks', _autoStartBreaks);
      await prefs.setBool('analytics_enabled', _analyticsEnabled);
      await prefs.setBool('crash_reports_enabled', _crashReportsEnabled);
      
      // Save quiet hours
      await prefs.setInt('quiet_hours_start_hour', _quietHoursStart.hour);
      await prefs.setInt('quiet_hours_start_minute', _quietHoursStart.minute);
      await prefs.setInt('quiet_hours_end_hour', _quietHoursEnd.hour);
      await prefs.setInt('quiet_hours_end_minute', _quietHoursEnd.minute);
      
      // Save accent color
      await prefs.setInt('accent_color', _accentColor.value);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  // Setters
  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setAccentColor(Color color) async {
    _accentColor = color;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setVibrationEnabled(bool value) async {
    _vibrationEnabled = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setQuietHours(TimeOfDay start, TimeOfDay end) async {
    _quietHoursStart = start;
    _quietHoursEnd = end;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setWorkDuration(int minutes) async {
    _workDuration = minutes;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setShortBreakDuration(int minutes) async {
    _shortBreakDuration = minutes;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setLongBreakDuration(int minutes) async {
    _longBreakDuration = minutes;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setAutoStartBreaks(bool value) async {
    _autoStartBreaks = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setAnalyticsEnabled(bool value) async {
    _analyticsEnabled = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setCrashReportsEnabled(bool value) async {
    _crashReportsEnabled = value;
    notifyListeners();
    await _saveSettings();
  }

  ThemeData getLightTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _accentColor,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
    );
  }

  ThemeData getDarkTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _accentColor,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
    );
  }
}
