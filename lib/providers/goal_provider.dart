import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/goal.dart';

class GoalProvider extends ChangeNotifier {
  List<Goal> _goals = [];
  bool _isLoading = false;

  List<Goal> get goals => _goals;
  bool get isLoading => _isLoading;

  List<Goal> get activeGoals => _goals.where((goal) => !goal.isCompleted).toList();
  List<Goal> get completedGoals => _goals.where((goal) => goal.isCompleted).toList();
  
  List<Goal> get todayGoals {
    final today = DateTime.now();
    return _goals.where((goal) {
      if (goal.deadline == null) return false;
      return goal.deadline!.year == today.year &&
             goal.deadline!.month == today.month &&
             goal.deadline!.day == today.day;
    }).toList();
  }

  List<Goal> get urgentGoals {
    final now = DateTime.now();
    return _goals.where((goal) {
      if (goal.isCompleted || goal.deadline == null) return false;
      final daysUntilDeadline = goal.deadline!.difference(now).inDays;
      return daysUntilDeadline <= 3 && daysUntilDeadline >= 0;
    }).toList();
  }

  int get completionRate {
    if (_goals.isEmpty) return 0;
    final completedCount = completedGoals.length;
    return ((completedCount / _goals.length) * 100).round();
  }

  GoalProvider() {
    loadGoals();
  }

  Future<void> loadGoals() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = prefs.getStringList('goals') ?? [];
      
      // Parse entries one by one so a single unreadable record cannot hide
      // (and later overwrite) every other goal.
      final loaded = <Goal>[];
      for (final goalString in goalsJson) {
        try {
          loaded.add(Goal.fromJson(json.decode(goalString)));
        } catch (e) {
          debugPrint('Skipping unreadable goal: $e');
        }
      }
      _goals = loaded;
    } catch (e) {
      debugPrint('Error loading goals: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = _goals
          .map((goal) => json.encode(goal.toJson()))
          .toList();
      
      await prefs.setStringList('goals', goalsJson);
    } catch (e) {
      debugPrint('Error saving goals: $e');
    }
  }

  Future<void> addGoal(Goal goal) async {
    _goals.add(goal);
    notifyListeners();
    await _saveGoals();
  }

  Future<void> updateGoal(Goal updatedGoal) async {
    final index = _goals.indexWhere((goal) => goal.id == updatedGoal.id);
    if (index != -1) {
      _goals[index] = updatedGoal;
      notifyListeners();
      await _saveGoals();
    }
  }

  Future<void> deleteGoal(String goalId) async {
    _goals.removeWhere((goal) => goal.id == goalId);
    notifyListeners();
    await _saveGoals();
  }

  Future<void> toggleGoalCompletion(String goalId) async {
    final goalIndex = _goals.indexWhere((goal) => goal.id == goalId);
    if (goalIndex != -1) {
      final goal = _goals[goalIndex];
      final updatedGoal = goal.copyWith(
        isCompleted: !goal.isCompleted,
        progress: !goal.isCompleted ? 100 : goal.progress,
      );
      
      if (!goal.isCompleted) {
        // Add completion session
        final sessions = List<DateTime>.from(updatedGoal.completedSessions);
        sessions.add(DateTime.now());
        _goals[goalIndex] = updatedGoal.copyWith(completedSessions: sessions);
      } else {
        _goals[goalIndex] = updatedGoal;
      }
      
      notifyListeners();
      await _saveGoals();
    }
  }

  Future<void> updateGoalProgress(String goalId, int progress) async {
    final goalIndex = _goals.indexWhere((goal) => goal.id == goalId);
    if (goalIndex != -1) {
      final current = _goals[goalIndex];
      final completesNow = progress >= 100 && !current.isCompleted;
      final sessions = List<DateTime>.from(current.completedSessions);
      if (completesNow) {
        // Record the completion so analytics can see it.
        sessions.add(DateTime.now());
      }

      _goals[goalIndex] = current.copyWith(
        progress: progress.clamp(0, 100),
        isCompleted: progress >= 100,
        completedSessions: sessions,
      );
      notifyListeners();
      await _saveGoals();
    }
  }

  List<Goal> getGoalsByCategory(GoalCategory category) {
    return _goals.where((goal) => goal.category == category).toList();
  }

  List<Goal> getGoalsByPriority(GoalPriority priority) {
    return _goals.where((goal) => goal.priority == priority).toList();
  }

  // Get goals completed on a specific date (YYYY-MM-DD format)
  List<Goal> getGoalsCompletedOn(String dateString) {
    return _goals.where((goal) {
      if (!goal.isCompleted || goal.completedSessions.isEmpty) return false;
      
      // Get the most recent completion date
      final lastCompletedDate = goal.completedSessions.last;
      final formattedDate = '${lastCompletedDate.year}-${lastCompletedDate.month.toString().padLeft(2, '0')}-${lastCompletedDate.day.toString().padLeft(2, '0')}';
      return formattedDate == dateString;
    }).toList();
  }

  // Get completion stats for the last 7 days
  Map<String, int> getWeeklyProgress() {
    final now = DateTime.now();
    final weekData = <String, int>{};
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      weekData[dateKey] = getGoalsCompletedOn(dateKey).length;
    }
    
    return weekData;
  }

  // Get category statistics
  Map<GoalCategory, int> getCategoryStats() {
    final stats = <GoalCategory, int>{};
    
    for (final goal in completedGoals) {
      stats.update(
        goal.category,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    
    return stats;
  }

  // Bulk operations for data import/export
  Future<void> setGoals(List<dynamic> goalsData) async {
    try {
      _goals = goalsData
          .map((goalData) => Goal.fromJson(Map<String, dynamic>.from(goalData)))
          .toList();
      notifyListeners();
      await _saveGoals();
    } catch (e) {
      debugPrint('Error setting goals: $e');
    }
  }

  Future<void> clearAllGoals() async {
    _goals.clear();
    notifyListeners();
    await _saveGoals();
  }

  List<Map<String, dynamic>> exportGoals() {
    return _goals.map((goal) => goal.toJson()).toList();
  }
}
