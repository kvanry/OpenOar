import 'package:equatable/equatable.dart';
import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';

/// Aggregated metrics for a single calendar day on the dashboard chart.
class DailyWorkoutSummary extends Equatable {
  const DailyWorkoutSummary({
    required this.day,
    required this.distanceMeters,
    required this.calories,
    required this.durationMinutes,
  });

  final DateTime day;
  final int distanceMeters;
  final int calories;
  final int durationMinutes;

  @override
  List<Object?> get props => [day, distanceMeters, calories, durationMinutes];
}

/// Complete dashboard state snapshot for an active rower profile.
class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.recentSessions,
    required this.todaysPlans,
    required this.goals,
  });

  final List<WorkoutSession> recentSessions;
  final List<DailyPlanItem> todaysPlans;
  final List<RowingGoal> goals;

  int get totalDistanceMeters =>
      recentSessions.fold<int>(0, (sum, s) => sum + s.distanceMeters);

  int get totalCalories =>
      recentSessions.fold<int>(0, (sum, s) => sum + s.calories);

  int get totalDurationMinutes =>
      recentSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds) ~/ 60;

  /// Aggregates [recentSessions] into daily buckets over the last [days] days
  /// ending at [referenceDate] (defaults to today).
  List<DailyWorkoutSummary> buildDailySeries({
    int days = 7,
    DateTime? referenceDate,
  }) {
    final anchor = referenceDate ?? DateTime.now();
    final today = DateTime(anchor.year, anchor.month, anchor.day);

    final buckets = <DateTime, _MutableDayBucket>{};
    for (int i = days - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      buckets[day] = _MutableDayBucket();
    }

    for (final session in recentSessions) {
      final sessionDay = DateTime(
        session.performedAt.year,
        session.performedAt.month,
        session.performedAt.day,
      );
      final bucket = buckets[sessionDay];
      if (bucket != null) {
        bucket.distanceMeters += session.distanceMeters;
        bucket.calories += session.calories;
        bucket.durationSeconds += session.durationSeconds;
      }
    }

    return buckets.entries
        .map(
          (entry) => DailyWorkoutSummary(
            day: entry.key,
            distanceMeters: entry.value.distanceMeters,
            calories: entry.value.calories,
            durationMinutes: (entry.value.durationSeconds / 60).round(),
          ),
        )
        .toList(growable: false);
  }

  DashboardSnapshot copyWith({
    List<WorkoutSession>? recentSessions,
    List<DailyPlanItem>? todaysPlans,
    List<RowingGoal>? goals,
  }) {
    return DashboardSnapshot(
      recentSessions: recentSessions ?? this.recentSessions,
      todaysPlans: todaysPlans ?? this.todaysPlans,
      goals: goals ?? this.goals,
    );
  }

  @override
  List<Object?> get props => [recentSessions, todaysPlans, goals];
}

class _MutableDayBucket {
  int distanceMeters = 0;
  int calories = 0;
  int durationSeconds = 0;
}
