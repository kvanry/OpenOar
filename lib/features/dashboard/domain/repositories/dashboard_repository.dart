import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';

/// Contract for loading and persisting rower sessions, goals, and daily plans.
abstract interface class DashboardRepository {
  /// Loads recent workout sessions, today's plans, and active goals for [profileId].
  Future<DashboardSnapshot> loadDashboard(String profileId);

  /// Persists a completed [session] for [profileId].
  Future<void> saveWorkoutSession(String profileId, WorkoutSession session);

  /// Creates or updates a [goal] for [profileId].
  Future<void> saveGoal(String profileId, RowingGoal goal);

  /// Updates the completion state of a [DailyPlanItem] for [profileId].
  Future<void> setPlanCompleted(
    String profileId,
    String planId, {
    required bool isCompleted,
  });

  /// Updates or creates a [plan] for [profileId].
  Future<void> saveDailyPlan(String profileId, DailyPlanItem plan);
}
