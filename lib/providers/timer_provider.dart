import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TimerProvider extends ChangeNotifier {
  Timer? _timer;
  int _remainingSeconds = 25 * 60; // 25 minutes default
  bool _isRunning = false;
  bool _isPaused = false;
  TimerType _currentType = TimerType.work;
  int _completedPomodoros = 0;
  int _totalFocusTime = 0; // in seconds
  DateTime? _sessionStartTime;
  List<FocusSession> _sessionHistory = [];
  
  // Settings
  int _workDuration = 25; // minutes
  int _shortBreakDuration = 5; // minutes
  int _longBreakDuration = 15; // minutes
  bool _autoStartBreaks = false;

  // Getters
  Timer? get timer => _timer;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  TimerType get currentType => _currentType;
  int get completedPomodoros => _completedPomodoros;
  int get totalFocusTime => _totalFocusTime;
  DateTime? get sessionStartTime => _sessionStartTime;
  List<FocusSession> get sessionHistory => List.unmodifiable(_sessionHistory);
  
  // Settings getters
  int get workDuration => _workDuration;
  int get shortBreakDuration => _shortBreakDuration;
  int get longBreakDuration => _longBreakDuration;
  bool get autoStartBreaks => _autoStartBreaks;

  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    final totalSeconds = _getTimerDuration(_currentType);
    return 1.0 - (_remainingSeconds / totalSeconds);
  }

  int _getTimerDuration(TimerType type) {
    switch (type) {
      case TimerType.work:
        return _workDuration * 60; // minutes
      case TimerType.shortBreak:
        return _shortBreakDuration * 60;  // minutes
      case TimerType.longBreak:
        return _longBreakDuration * 60; // minutes
    }
  }

  void startTimer() {
    if (!_isRunning) {
      if (_remainingSeconds <= 0) {
        _resetTimer();
      }
      _sessionStartTime = DateTime.now();
      _isRunning = true;
      _isPaused = false;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      notifyListeners();
    }
  }

  void _tick() {
    if (_remainingSeconds > 0) {
      _remainingSeconds--;
      notifyListeners();
    } else {
      _completeTimer();
    }
  }

  void pauseTimer() {
    if (_isRunning) {
      _timer?.cancel();
      _isRunning = false;
      _isPaused = true;
      
      // Record the session up to this point
      if (_sessionStartTime != null) {
        final now = DateTime.now();
        final duration = now.difference(_sessionStartTime!);
        _addFocusSession(duration, now);
        _sessionStartTime = null;
      }
      
      notifyListeners();
    }
  }

  void stopTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;
    _remainingSeconds = _getTimerDuration(_currentType);
    _sessionStartTime = null;
    notifyListeners();
  }

  void _completeTimer() {
    _timer?.cancel();
    _isRunning = false;
    
    // Record the completed session
    if (_sessionStartTime != null) {
      final now = DateTime.now();
      final duration = now.difference(_sessionStartTime!);
      _addFocusSession(duration, now);
      _sessionStartTime = null;
    }
    
    if (_currentType == TimerType.work) {
      _completedPomodoros++;
      _totalFocusTime += _getTimerDuration(TimerType.work);
      
      // Auto-start break if enabled
      if (_autoStartBreaks) {
        _switchToBreak();
        return;
      }
    }

    // Leave a fresh timer ready; otherwise the next Start would see 0 seconds
    // left and immediately "complete" again.
    _isPaused = false;
    _resetTimer();
    notifyListeners();
  }

  void _switchToBreak() {
    _currentType = _completedPomodoros % 4 == 0 
        ? TimerType.longBreak 
        : TimerType.shortBreak;
    _resetTimer();
    startTimer();
  }
  
  void _resetTimer() {
    _remainingSeconds = _getTimerDuration(_currentType);
  }

  void switchToWork() {
    stopTimer();
    _switchToTimer(TimerType.work);
    notifyListeners();
  }

  void switchToShortBreak() {
    stopTimer();
    _switchToTimer(TimerType.shortBreak);
    notifyListeners();
  }

  void switchToLongBreak() {
    stopTimer();
    _switchToTimer(TimerType.longBreak);
    notifyListeners();
  }

  void resetSession() {
    stopTimer();
    _completedPomodoros = 0;
    _totalFocusTime = 0;
    _switchToTimer(TimerType.work);
    notifyListeners();
  }

  void setCustomTime(int minutes) {
    if (!_isRunning) {
      _remainingSeconds = minutes * 60;
      notifyListeners();
    }
  }

  void setWorkDuration(int minutes) {
    _workDuration = minutes;
    if (_currentType == TimerType.work) {
      _remainingSeconds = _getTimerDuration(_currentType);
    }
    notifyListeners();
  }

  void setShortBreakDuration(int minutes) {
    _shortBreakDuration = minutes;
    if (_currentType == TimerType.shortBreak) {
      _remainingSeconds = _getTimerDuration(_currentType);
    }
    notifyListeners();
  }

  void setLongBreakDuration(int minutes) {
    _longBreakDuration = minutes;
    if (_currentType == TimerType.longBreak) {
      _remainingSeconds = _getTimerDuration(_currentType);
    }
    notifyListeners();
  }

  void setAutoStartBreaks(bool enabled) {
    _autoStartBreaks = enabled;
    notifyListeners();
  }

  void _switchToTimer(TimerType type) {
    _currentType = type;
    _remainingSeconds = _getTimerDuration(type);
    _sessionStartTime = null;
  }

  // Load saved sessions from SharedPreferences
  Future<void> loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = prefs.getStringList('focus_sessions') ?? [];
      _sessionHistory = sessionsJson
          .map((json) => FocusSession.fromJson(json))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading sessions: $e');
    }
  }

  // Save sessions to SharedPreferences
  Future<void> _saveSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = _sessionHistory
          .map((session) => session.toJson())
          .toList();
      await prefs.setStringList('focus_sessions', sessionsJson);
    } catch (e) {
      debugPrint('Error saving sessions: $e');
    }
  }

  // Add a new focus session
  void _addFocusSession(Duration duration, DateTime date) {
    final session = FocusSession(
      duration: duration,
      date: date,
      type: _currentType,
    );
    
    _sessionHistory.add(session);
    _saveSessions();
    notifyListeners();
  }

  // Get focus sessions for a specific date
  List<FocusSession> getSessionsForDate(DateTime date) {
    return _sessionHistory.where((session) {
      return session.date.year == date.year &&
             session.date.month == date.month &&
             session.date.day == date.day;
    }).toList();
  }

  // Get focus time for the last N days
  Map<DateTime, Duration> getFocusTimeForLastDays(int days) {
    final now = DateTime.now();
    final result = <DateTime, Duration>{};
    
    for (var i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      result[date] = _focusDurationOn(date);
    }
    
    return result;
  }

  // Get total focus time for the current day
  Duration getTodayFocusTime() => _focusDurationOn(DateTime.now());

  // Focus time only counts work sessions, not breaks.
  Duration _focusDurationOn(DateTime date) {
    return getSessionsForDate(date)
        .where((session) => session.type == TimerType.work)
        .fold<Duration>(
          Duration.zero,
          (sum, session) => sum + session.duration,
        );
  }

  // Clear all session history
  Future<void> clearSessionHistory() async {
    _sessionHistory.clear();
    await _saveSessions();
    notifyListeners();
  }

  // Statistics
  String get todayFocusTime {
    final today = getTodayFocusTime();
    final hours = today.inHours;
    final minutes = today.inMinutes.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  Map<String, dynamic> getSessionStats() {
    return {
      'completedPomodoros': _completedPomodoros,
      'totalFocusTime': _totalFocusTime,
      'averageSessionLength': _completedPomodoros > 0 
          ? _totalFocusTime / _completedPomodoros 
          : 0,
    };
  }

  // Bulk operations for data import/export
  Future<void> setStats(Map<String, dynamic> statsData) async {
    try {
      _completedPomodoros = statsData['completedPomodoros'] ?? 0;
      _totalFocusTime = statsData['totalFocusTime'] ?? 0;
      
      if (statsData['sessionHistory'] != null) {
        _sessionHistory = (statsData['sessionHistory'] as List)
            .map((sessionData) => FocusSession.fromJson(jsonEncode(sessionData)))
            .toList();
        await _saveSessions();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting stats: $e');
    }
  }

  Map<String, dynamic> exportStats() {
    return {
      'completedPomodoros': _completedPomodoros,
      'totalFocusTime': _totalFocusTime,
      'sessionHistory': _sessionHistory.map((session) => jsonDecode(session.toJson())).toList(),
    };
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class FocusSession {
  final Duration duration;
  final DateTime date;
  final TimerType type;

  FocusSession({
    required this.duration,
    required this.date,
    required this.type,
  });

  String get durationFormatted {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String toJson() {
    return jsonEncode({
      'duration': duration.inSeconds,
      'date': date.toIso8601String(),
      'type': type.name,
    });
  }

  factory FocusSession.fromJson(String json) {
    final map = Map<String, dynamic>.from(
      Map.castFrom<dynamic, dynamic, String, dynamic>(
        jsonDecode(json),
      ),
    );
    
    return FocusSession(
      duration: Duration(seconds: map['duration'] as int),
      date: DateTime.parse(map['date'] as String),
      // Accept both the new ('work') and the legacy ('TimerType.work') form.
      type: TimerType.values.firstWhere(
        (e) => e.name == map['type'] || e.toString() == map['type'],
        orElse: () => TimerType.work,
      ),
    );
  }
}

enum TimerType {
  work,
  shortBreak,
  longBreak,
}

extension TimerTypeExtension on TimerType {
  String get displayName {
    switch (this) {
      case TimerType.work:
        return 'Focus Time';
      case TimerType.shortBreak:
        return 'Short Break';
      case TimerType.longBreak:
        return 'Long Break';
    }
  }

  Color get color {
    switch (this) {
      case TimerType.work:
        return Colors.red;
      case TimerType.shortBreak:
        return Colors.green;
      case TimerType.longBreak:
        return Colors.blue;
    }
  }
}
