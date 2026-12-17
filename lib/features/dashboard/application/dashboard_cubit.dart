import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/features/dashboard/application/dashboard_state.dart';
import 'package:open_oar/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Coordinates loading and updating a rower's dashboard plans, goals, and workouts.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required this.dashboardRepository,
  }) : super(const DashboardInitial());

  final DashboardRepository dashboardRepository;

  /// Loads recent sessions, today's plans, and goals for [profileId].
  Future<void> loadDashboard(String profileId) async {
    emit(const DashboardLoading());
    try {
      final snapshot = await dashboardRepository.loadDashboard(profileId);
      emit(DashboardLoaded(snapshot: snapshot));
    } catch (_) {
      emit(const DashboardFailure(errorCode: DashboardErrorCode.loadFailed));
    }
  }

  /// Toggles completion of a plan item for [profileId] and persists the change.
  Future<void> togglePlanCompletion(String profileId, String planId) async {
    final current = state;
    if (current is! DashboardLoaded) return;

    final targetIndex =
        current.snapshot.todaysPlans.indexWhere((p) => p.id == planId);
    if (targetIndex == -1) return;

    final target = current.snapshot.todaysPlans[targetIndex];
    final nextCompleted = !target.isCompleted;

    final updatedPlans = [
      for (final plan in current.snapshot.todaysPlans)
        if (plan.id == planId)
          plan.copyWith(isCompleted: nextCompleted)
        else
          plan,
    ];

    emit(
      DashboardLoaded(
        snapshot: current.snapshot.copyWith(todaysPlans: updatedPlans),
      ),
    );

    await dashboardRepository.setPlanCompleted(
      profileId,
      planId,
      isCompleted: nextCompleted,
    );
  }
}
