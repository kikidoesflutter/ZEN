import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zen/providers/timer_provider.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a finished work timer is reset and counted exactly once',
      (tester) async {
    final timer = TimerProvider()..setWorkDuration(1);

    timer.startTimer();
    await tester.pump(const Duration(seconds: 61));

    expect(timer.isRunning, isFalse);
    expect(timer.completedPomodoros, 1);
    // Reset to the full duration rather than stuck at 00:00.
    expect(timer.remainingSeconds, 60);

    // Starting again must run a full interval, not complete immediately.
    timer.startTimer();
    await tester.pump(const Duration(seconds: 5));
    expect(timer.isRunning, isTrue);
    expect(timer.completedPomodoros, 1);
    expect(timer.remainingSeconds, 55);

    timer.stopTimer();
  });

  testWidgets('focus time ignores break sessions', (tester) async {
    final timer = TimerProvider()
      ..setWorkDuration(1)
      ..setShortBreakDuration(1);

    timer.startTimer();
    await tester.pump(const Duration(seconds: 61)); // work session recorded

    timer.switchToShortBreak();
    timer.startTimer();
    await tester.pump(const Duration(seconds: 61)); // break session recorded

    expect(timer.sessionHistory, hasLength(2));
    expect(timer.sessionHistory.last.type, TimerType.shortBreak);
    expect(
      timer.getTodayFocusTime(),
      timer.sessionHistory.first.duration,
    );
  });

  group('FocusSession JSON', () {
    test('round-trips', () {
      final session = FocusSession(
        duration: const Duration(minutes: 25),
        date: DateTime(2026, 1, 1, 9),
        type: TimerType.longBreak,
      );

      final copy = FocusSession.fromJson(session.toJson());

      expect(copy.duration, session.duration);
      expect(copy.date, session.date);
      expect(copy.type, TimerType.longBreak);
    });

    test('still reads the legacy "TimerType.x" format', () {
      final copy = FocusSession.fromJson(
        '{"duration":60,"date":"2026-01-01T09:00:00.000","type":"TimerType.shortBreak"}',
      );

      expect(copy.type, TimerType.shortBreak);
    });
  });
}
