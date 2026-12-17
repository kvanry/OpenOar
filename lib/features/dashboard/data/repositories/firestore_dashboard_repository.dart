import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:open_oar/features/dashboard/data/models/dashboard_dtos.dart';
import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';
import 'package:open_oar/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Cloud Firestore implementation of [DashboardRepository].
///
/// Stores per-profile workout data under `users/{profileId}/`:
/// - `sessions/{sessionId}`
/// - `goals/{goalId}`
/// - `plans/{planId}`
class FirestoreDashboardRepository implements DashboardRepository {
  FirestoreDashboardRepository({
    this.firestore,
  });

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String profileId) {
    return _db.collection('users').doc(profileId);
  }

  @override
  Future<DashboardSnapshot> loadDashboard(String profileId) async {
    final userRef = _userDoc(profileId);
    final sessionsFuture = userRef
        .collection('sessions')
        .orderBy('performedAt', descending: false)
        .limit(30)
        .get()
        .timeout(const Duration(seconds: 6));
    final plansFuture = userRef
        .collection('plans')
        .get()
        .timeout(const Duration(seconds: 6));
    final goalsFuture = userRef
        .collection('goals')
        .get()
        .timeout(const Duration(seconds: 6));

    final results = await Future.wait([
      sessionsFuture,
      plansFuture,
      goalsFuture,
    ]);

    final sessions = results[0]
        .docs
        .map((doc) => WorkoutSessionDto.fromMap(doc.id, doc.data()))
        .toList(growable: false);
    final plans = results[1]
        .docs
        .map((doc) => DailyPlanItemDto.fromMap(doc.id, doc.data()))
        .toList(growable: false);
    final goals = results[2]
        .docs
        .map((doc) => RowingGoalDto.fromMap(doc.id, doc.data()))
        .toList(growable: false);

    return DashboardSnapshot(
      recentSessions: sessions,
      todaysPlans: plans,
      goals: goals,
    );
  }

  @override
  Future<void> saveWorkoutSession(
    String profileId,
    WorkoutSession session,
  ) async {
    await _userDoc(profileId)
        .collection('sessions')
        .doc(session.id)
        .set(WorkoutSessionDto.toMap(session));
  }

  @override
  Future<void> saveGoal(String profileId, RowingGoal goal) async {
    await _userDoc(profileId)
        .collection('goals')
        .doc(goal.id)
        .set(RowingGoalDto.toMap(goal));
  }

  @override
  Future<void> setPlanCompleted(
    String profileId,
    String planId, {
    required bool isCompleted,
  }) async {
    await _userDoc(profileId)
        .collection('plans')
        .doc(planId)
        .set({'isCompleted': isCompleted}, SetOptions(merge: true));
  }

  @override
  Future<void> saveDailyPlan(String profileId, DailyPlanItem plan) async {
    await _userDoc(profileId)
        .collection('plans')
        .doc(plan.id)
        .set(DailyPlanItemDto.toMap(plan));
  }
}
