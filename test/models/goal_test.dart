import 'package:flutter_test/flutter_test.dart';
import 'package:zen/models/goal.dart';

Map<String, dynamic> _json({String category = 'work', String priority = 'high'}) {
  return {
    'id': '1',
    'title': 'Write tests',
    'description': 'desc',
    'createdAt': DateTime(2026, 1, 1).toIso8601String(),
    'category': category,
    'priority': priority,
  };
}

void main() {
  group('Goal JSON', () {
    test('round-trips through toJson/fromJson', () {
      final goal = Goal(
        id: '1',
        title: 'Read',
        description: 'A book',
        createdAt: DateTime(2026, 1, 1),
        deadline: DateTime(2026, 2, 1),
        category: GoalCategory.learning,
        priority: GoalPriority.urgent,
        progress: 40,
        subTasks: ['ch1'],
        completedSessions: [DateTime(2026, 1, 2)],
      );

      final copy = Goal.fromJson(goal.toJson());

      expect(copy.id, goal.id);
      expect(copy.category, GoalCategory.learning);
      expect(copy.priority, GoalPriority.urgent);
      expect(copy.deadline, goal.deadline);
      expect(copy.progress, 40);
      expect(copy.subTasks, ['ch1']);
      expect(copy.completedSessions, [DateTime(2026, 1, 2)]);
    });

    test('unknown category/priority fall back instead of throwing', () {
      final goal = Goal.fromJson(_json(category: 'gone', priority: 'gone'));

      expect(goal.category, GoalCategory.other);
      expect(goal.priority, GoalPriority.medium);
    });
  });

  group('Goal.copyWith', () {
    test('keeps the deadline by default and can clear it', () {
      final goal = Goal.fromJson({
        ..._json(),
        'deadline': DateTime(2026, 3, 1).toIso8601String(),
      });

      expect(goal.copyWith(title: 'New').deadline, goal.deadline);
      expect(goal.copyWith(clearDeadline: true).deadline, isNull);
    });
  });
}
