import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;

  UserProvider() {
    loadUser();
  }

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      
      if (userJson != null) {
        _user = User.fromJson(json.decode(userJson));
      } else {
        // Create default user if none exists
        _user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'Productivity Hero',
          email: 'user@example.com',
          joinDate: DateTime.now(),
        );
        await _saveUser();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveUser() async {
    if (_user == null) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', json.encode(_user!.toJson()));
    } catch (e) {
      debugPrint('Error saving user: $e');
    }
  }

  Future<void> updateUser(User updatedUser) async {
    _user = updatedUser;
    notifyListeners();
    await _saveUser();
  }

  Future<void> addExperience(int points) async {
    if (_user == null) return;

    final oldLevel = _user!.level;
    int newLevel = oldLevel;
    int newExperience = _user!.experience + points;

    // Each level costs level * 100 XP; carry the remainder into the next one.
    while (newExperience >= newLevel * 100) {
      newExperience -= newLevel * 100;
      newLevel++;
    }

    _user = _user!.copyWith(
      experience: newExperience,
      totalPoints: _user!.totalPoints + points,
      level: newLevel,
    );
    notifyListeners();
    await _saveUser();

    // Update the user first, then award achievements: awarding one rewrites
    // `_user`, so doing it before would be overwritten by the level update.
    // Check every level crossed so a multi-level jump can't skip a milestone.
    for (var reached = oldLevel + 1; reached <= newLevel; reached++) {
      await _checkAndAddAchievement(AchievementType.level, reached);
    }
  }

  Future<void> updateStreak() async {
    if (_user == null) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActive = _user!.lastActiveDate;

    if (lastActive == null) {
      // First time user
      _user = _user!.copyWith(
        streakDays: 1,
        lastActiveDate: today,
      );
    } else {
      final lastActiveDay = DateTime(lastActive.year, lastActive.month, lastActive.day);
      final daysDifference = today.difference(lastActiveDay).inDays;

      if (daysDifference == 1) {
        // Consecutive day
        final newStreak = _user!.streakDays + 1;
        _user = _user!.copyWith(
          streakDays: newStreak,
          lastActiveDate: today,
        );

        // Check for streak achievements
        if (newStreak == 7 || newStreak == 30 || newStreak == 100) {
          await _checkAndAddAchievement(AchievementType.streak, newStreak);
        }
      } else if (daysDifference > 1) {
        // Streak broken
        _user = _user!.copyWith(
          streakDays: 1,
          lastActiveDate: today,
        );
      }
      // If daysDifference == 0, it's the same day, no change needed
    }

    notifyListeners();
    await _saveUser();
  }

  Future<void> incrementCategoryStats(String category) async {
    if (_user == null) return;

    final currentStats = Map<String, int>.from(_user!.categoryStats);
    currentStats[category] = (currentStats[category] ?? 0) + 1;

    _user = _user!.copyWith(categoryStats: currentStats);

    // Check for category achievements
    if (currentStats[category] == 10 || currentStats[category] == 50) {
      await _checkAndAddAchievement(AchievementType.category, currentStats[category]!);
    }

    notifyListeners();
    await _saveUser();
  }

  Future<void> _checkAndAddAchievement(AchievementType type, int value) async {
    if (_user == null) return;

    String achievementId = '';
    String title = '';
    String description = '';
    String iconName = '';
    int pointsReward = 0;

    switch (type) {
      case AchievementType.firstGoal:
        achievementId = 'first_goal';
        title = 'First Steps';
        description = 'Completed your first goal!';
        iconName = 'flag';
        pointsReward = 50;
        break;
      case AchievementType.level:
        if (value == 5) {
          achievementId = 'level_5';
          title = 'Rising Star';
          description = 'Reached level 5!';
          iconName = 'star';
          pointsReward = 100;
        } else if (value == 10) {
          achievementId = 'level_10';
          title = 'Productivity Master';
          description = 'Reached level 10!';
          iconName = 'crown';
          pointsReward = 200;
        }
        break;
      case AchievementType.streak:
        if (value == 7) {
          achievementId = 'streak_7';
          title = 'Week Warrior';
          description = '7 day streak!';
          iconName = 'fire';
          pointsReward = 75;
        } else if (value == 30) {
          achievementId = 'streak_30';
          title = 'Month Master';
          description = '30 day streak!';
          iconName = 'fire';
          pointsReward = 300;
        }
        break;
      case AchievementType.category:
        if (value == 10) {
          achievementId = 'category_10';
          title = 'Category Champion';
          description = '10 goals in one category!';
          iconName = 'trophy';
          pointsReward = 100;
        }
        break;
      default:
        return;
    }

    if (achievementId.isNotEmpty && 
        !_user!.achievements.any((a) => a.id == achievementId)) {
      final achievement = Achievement(
        id: achievementId,
        title: title,
        description: description,
        iconName: iconName,
        pointsReward: pointsReward,
        unlockedAt: DateTime.now(),
        type: type,
      );

      final achievements = List<Achievement>.from(_user!.achievements);
      achievements.add(achievement);

      _user = _user!.copyWith(
        achievements: achievements,
        totalPoints: _user!.totalPoints + pointsReward,
      );

      notifyListeners();
      await _saveUser();
    }
  }

  Future<void> addFirstGoalAchievement() async {
    await _checkAndAddAchievement(AchievementType.firstGoal, 1);
  }

  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      await prefs.remove('goals'); // Clear goals data too
      
      // Reset to default user
      _user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Productivity Hero',
        email: 'user@example.com',
        joinDate: DateTime.now(),
      );
      
      await _saveUser();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing user data: $e');
    }
  }
}
