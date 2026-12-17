import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';

void main() {
  group('DashboardSnapshot', () {
    test('aggregates multiple sessions on the same day into 7-day series', () {
      final ref = DateTime(2026, 12, 17, 15, 0);
      final snapshot = DashboardSnapshot(
        recentSessions: [
          WorkoutSession(
            id: '1',
            performedAt: DateTime(2026, 12, 17, 7, 0),
            distanceMeters: 2000,
            calories: 140,
            durationSeconds: 480,
            averageSplitSeconds: 120,
            averageSpm: 24,
            workoutType: WorkoutType.freeRow,
          ),
          WorkoutSession(
            id: '2',
            performedAt: DateTime(2026, 12, 17, 18, 0),
            distanceMeters: 3000,
            calories: 220,
            durationSeconds: 720,
            averageSplitSeconds: 120,
            averageSpm: 26,
            workoutType: WorkoutType.game,
          ),
          WorkoutSession(
            id: '3',
            performedAt: DateTime(2026, 12, 15, 9, 0),
            distanceMeters: 5000,
            calories: 350,
            durationSeconds: 1200,
            averageSplitSeconds: 120,
            averageSpm: 25,
            workoutType: WorkoutType.pulse,
          ),
        ],
        todaysPlans: const [],
        goals: const [],
      );

      final series = snapshot.buildDailySeries(days: 7, referenceDate: ref);
      expect(series, hasLength(7));
      expect(series.first.day, DateTime(2026, 12, 11));
      expect(series.last.day, DateTime(2026, 12, 17));
      expect(series.last.distanceMeters, 5000);
      expect(series.last.calories, 360);
      expect(series.last.durationMinutes, 20);
      expect(series[4].distanceMeters, 5000);
    });
  });

  group('RowingGoal', () {
    test('clamps progress between 0.0 and 1.0', () {
      const goal = RowingGoal(
        id: 'g1',
        title: 'Meters',
        targetValue: 1000,
        currentValue: 1500,
        metric: GoalMetric.meters,
      );

      expect(goal.progress, 1.0);
    });
  });
}
