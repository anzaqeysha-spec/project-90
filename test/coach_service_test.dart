import 'package:flutter_test/flutter_test.dart';
import 'package:project_90/data/coach_service.dart';
import 'package:project_90/models/daily_plan.dart';
import 'package:project_90/models/day_log.dart';
import 'package:project_90/models/enums.dart';
import 'package:project_90/models/reflection.dart';

DailyPlan _plan({bool running = false, int phase = 1}) => DailyPlan(
      day: 10,
      date: DateTime(2026, 7, 16),
      week: 2,
      phase: phase,
      weekday: 'Kamis',
      exercise: running ? 'Walk-jog' : 'Strength',
      durationMin: 30,
      notes: '',
      isRunning: running,
      juz: 3,
      book: 1,
      market: false,
      fuel: false,
      special: '',
    );

CoachContext _ctx(DayLog log, {int streak = 0, int kept = 0, double? lost}) => CoachContext(
      plan: _plan(),
      today: log,
      streak: streak,
      daysRemaining: 80,
      weightDeltaToday: null,
      weightLostTotal: lost,
      keptPromises: kept,
    );

void main() {
  const coach = CoachService();

  test('progress is framed as promises, never percentages', () {
    expect(coach.promisesLine(28), contains('28 promises'));
    expect(coach.promisesLine(28).toLowerCase(), isNot(contains('%')));
    expect(coach.promisesLine(0), isNotEmpty);
  });

  test('every prompt yields a concise, non-shaming reply', () {
    final ctx = _ctx(DayLog.empty(10));
    for (final p in coach.prompts()) {
      final reply = coach.reply(p.intent, ctx);
      expect(reply, isNotEmpty);
      expect(reply.toLowerCase(), isNot(contains('lazy')));
      expect(reply.toLowerCase(), isNot(contains('failure yet')));
    }
  });

  test('skipped run is reframed, not scolded', () {
    final line = coach.runLine(completed: false, plan: _plan(running: true));
    expect(line.toLowerCase(), contains('tomorrow'));
  });

  test('weight-up insight points to the trend', () {
    final line = coach.weightInsight(lostTotal: 0, deltaToday: 0.6, weeklyDelta: null);
    expect(line.toLowerCase(), contains('trend'));
  });

  test('low reflection is met with support', () {
    final line = coach.reflectionResponse(
        const Reflection(energy: 1, mood: 2, motivation: 1, challenge: 'exhausted'));
    expect(line, isNotEmpty);
  });

  test('winning the whole day is acknowledged', () {
    var log = DayLog.empty(10);
    for (final t in TaskType.values) {
      log = log.setTask(t, true);
    }
    final line = coach.homeLine(_ctx(log));
    expect(line, isNotEmpty);
  });
}
