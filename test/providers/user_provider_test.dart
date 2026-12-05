import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zen/models/user.dart';
import 'package:zen/providers/user_provider.dart';

Future<UserProvider> _freshProvider() async {
  SharedPreferences.setMockInitialValues({});
  final provider = UserProvider();
  await provider.loadUser();
  return provider;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('addExperience', () {
    test('adds XP without levelling up below the threshold', () async {
      final provider = await _freshProvider();

      await provider.addExperience(50);

      expect(provider.user!.level, 1);
      expect(provider.user!.experience, 50);
      expect(provider.user!.totalPoints, 50);
    });

    test('carries leftover XP over when levelling up', () async {
      final provider = await _freshProvider();

      await provider.addExperience(150); // 100 for level 1, 50 left

      expect(provider.user!.level, 2);
      expect(provider.user!.experience, 50);
    });

    test('a large gain crosses several levels using each level\'s cost',
        () async {
      final provider = await _freshProvider();

      // Level 1 costs 100, level 2 costs 200, level 3 costs 300.
      await provider.addExperience(650);

      expect(provider.user!.level, 4);
      expect(provider.user!.experience, 50);
    });

    test('reaching level 5 keeps the achievement and its bonus points',
        () async {
      final provider = await _freshProvider();

      // 100 + 200 + 300 + 400 = 1000 XP to reach level 5.
      await provider.addExperience(1000);

      final user = provider.user!;
      expect(user.level, 5);
      expect(user.achievements.map((a) => a.id), contains('level_5'));
      // 1000 earned + 100 reward for "Rising Star".
      expect(user.totalPoints, 1100);
    });

    test('jumping past level 5 still unlocks the level 5 achievement',
        () async {
      final provider = await _freshProvider();

      await provider.addExperience(1500); // lands on level 6

      expect(provider.user!.level, 6);
      expect(provider.user!.achievements.map((a) => a.id), contains('level_5'));
    });
  });

  test('unknown achievement type in saved data falls back to special', () {
    final achievement = Achievement.fromJson({
      'id': 'x',
      'title': 't',
      'description': 'd',
      'iconName': 'star',
      'pointsReward': 10,
      'unlockedAt': DateTime(2026, 1, 1).toIso8601String(),
      'type': 'from-a-future-version',
    });

    expect(achievement.type, AchievementType.special);
  });
}
