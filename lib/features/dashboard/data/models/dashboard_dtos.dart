import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';

/// Firestore/JSON DTO for [WorkoutSession].
abstract final class WorkoutSessionDto {
  static Map<String, Object?> toMap(WorkoutSession session) {
    return <String, Object?>{
      'performedAt': session.performedAt.toIso8601String(),
      'distanceMeters': session.distanceMeters,
      'calories': session.calories,
      'durationSeconds': session.durationSeconds,
      'averageSplitSeconds': session.averageSplitSeconds,
      'averageSpm': session.averageSpm,
      'workoutType': session.workoutType.name,
    };
  }

  static WorkoutSession fromMap(String id, Map<String, dynamic> map) {
    return WorkoutSession(
      id: id,
      performedAt: DateTime.tryParse(map['performedAt'] as String? ?? '') ??
          DateTime.now(),
      distanceMeters: (map['distanceMeters'] as num?)?.toInt() ?? 0,
      calories: (map['calories'] as num?)?.toInt() ?? 0,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      averageSplitSeconds:
          (map['averageSplitSeconds'] as num?)?.toDouble() ?? 120.0,
      averageSpm: (map['averageSpm'] as num?)?.toInt() ?? 24,
      workoutType: WorkoutType.values.firstWhere(
        (type) => type.name == map['workoutType'],
        orElse: () => WorkoutType.freeRow,
      ),
    );
  }
}

/// Firestore/JSON DTO for [RowingGoal].
abstract final class RowingGoalDto {
  static Map<String, Object?> toMap(RowingGoal goal) {
    return <String, Object?>{
      'title': goal.title,
      'targetValue': goal.targetValue,
      'currentValue': goal.currentValue,
      'metric': goal.metric.name,
      'isCompleted': goal.isCompleted,
      'dueDate': goal.dueDate?.toIso8601String(),
    };
  }

  static RowingGoal fromMap(String id, Map<String, dynamic> map) {
    final dueRaw = map['dueDate'] as String?;
    return RowingGoal(
      id: id,
      title: map['title'] as String? ?? '',
      targetValue: (map['targetValue'] as num?)?.toInt() ?? 0,
      currentValue: (map['currentValue'] as num?)?.toInt() ?? 0,
      metric: GoalMetric.values.firstWhere(
        (m) => m.name == map['metric'],
        orElse: () => GoalMetric.meters,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
      dueDate: dueRaw != null ? DateTime.tryParse(dueRaw) : null,
    );
  }
}

/// Firestore/JSON DTO for [DailyPlanItem].
abstract final class DailyPlanItemDto {
  static Map<String, Object?> toMap(DailyPlanItem plan) {
    return <String, Object?>{
      'title': plan.title,
      'subtitle': plan.subtitle,
      'targetDistanceMeters': plan.targetDistanceMeters,
      'targetDurationMinutes': plan.targetDurationMinutes,
      'workoutType': plan.workoutType.name,
      'isCompleted': plan.isCompleted,
    };
  }

  static DailyPlanItem fromMap(String id, Map<String, dynamic> map) {
    return DailyPlanItem(
      id: id,
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      targetDistanceMeters:
          (map['targetDistanceMeters'] as num?)?.toInt() ?? 0,
      targetDurationMinutes:
          (map['targetDurationMinutes'] as num?)?.toInt() ?? 0,
      workoutType: WorkoutType.values.firstWhere(
        (type) => type.name == map['workoutType'],
        orElse: () => WorkoutType.freeRow,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
