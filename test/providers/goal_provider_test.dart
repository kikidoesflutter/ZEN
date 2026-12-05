import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zen/models/goal.dart';
import 'package:zen/providers/goal_provider.dart';

Goal _goal(String id) => Goal(
      id: id,
      title: 'Goal $id',
      description: '',
      createdAt: DateTime(2026, 1, 1),
      category: GoalCategory.work,
      priority: GoalPriority.medium,
    );

String _dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('one unreadable saved goal does not hide the others', () async {
    SharedPreferences.setMockInitialValues({
      'goals': [
        json.encode(_goal('good').toJson()),
        'this is not json',
        json.encode({'id': 'missing-fields'}),
      ],
    });

    final provider = GoalProvider();
    await provider.loadGoals();

    expect(provider.goals.map((g) => g.id), ['good']);
  });

  test('goals persist across provider instances', () async {
    final provider = GoalProvider();
    await provider.loadGoals();
    await provider.addGoal(_goal('a'));

    final reloaded = GoalProvider();
    await reloaded.loadGoals();

    expect(reloaded.goals.map((g) => g.id), ['a']);
  });

  group('updateGoalProgress', () {
    test('reaching 100 completes the goal and records a completion', () async {
      final provider = GoalProvider();
      await provider.loadGoals();
      await provider.addGoal(_goal('a'));

      await provider.updateGoalProgress('a', 100);

      final goal = provider.goals.single;
      expect(goal.isCompleted, isTrue);
      expect(goal.completedSessions, hasLength(1));
      expect(
        provider.getGoalsCompletedOn(_dateKey(DateTime.now())).map((g) => g.id),
        ['a'],
      );
    });

    test('setting 100 again does not add a second completion', () async {
      final provider = GoalProvider();
      await provider.loadGoals();
      await provider.addGoal(_goal('a'));

      await provider.updateGoalProgress('a', 100);
      await provider.updateGoalProgress('a', 100);

      expect(provider.goals.single.completedSessions, hasLength(1));
    });

    test('dropping below 100 reopens the goal and clamps progress', () async {
      final provider = GoalProvider();
      await provider.loadGoals();
      await provider.addGoal(_goal('a'));
      await provider.updateGoalProgress('a', 100);

      await provider.updateGoalProgress('a', 50);
      expect(provider.goals.single.isCompleted, isFalse);
      expect(provider.goals.single.progress, 50);

      await provider.updateGoalProgress('a', 250);
      expect(provider.goals.single.progress, 100);
    });
  });

  test('toggleGoalCompletion records a completion only when completing',
      () async {
    final provider = GoalProvider();
    await provider.loadGoals();
    await provider.addGoal(_goal('a'));

    await provider.toggleGoalCompletion('a');
    expect(provider.goals.single.isCompleted, isTrue);
    expect(provider.goals.single.progress, 100);
    expect(provider.goals.single.completedSessions, hasLength(1));

    await provider.toggleGoalCompletion('a');
    expect(provider.goals.single.isCompleted, isFalse);
    expect(provider.goals.single.completedSessions, hasLength(1));
  });
}
