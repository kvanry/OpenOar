import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_oar/features/dashboard/application/dashboard_cubit.dart';
import 'package:open_oar/features/dashboard/application/dashboard_state.dart';
import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';
import 'package:open_oar/features/dashboard/domain/repositories/dashboard_repository.dart';

class _MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late _MockDashboardRepository repository;

  const snapshot = DashboardSnapshot(
    recentSessions: [],
    todaysPlans: [
      DailyPlanItem(
        id: 'plan-1',
        title: 'Warmup',
        subtitle: 'Steady state',
        targetDistanceMeters: 2000,
        targetDurationMinutes: 10,
        workoutType: WorkoutType.pulse,
        isCompleted: false,
      ),
    ],
    goals: [],
  );

  setUp(() {
    repository = _MockDashboardRepository();
  });

  group('DashboardCubit', () {
    blocTest<DashboardCubit, DashboardState>(
      'emits [DashboardLoading, DashboardLoaded] on successful load',
      build: () {
        when(() => repository.loadDashboard('uid-1'))
            .thenAnswer((_) async => snapshot);
        return DashboardCubit(dashboardRepository: repository);
      },
      act: (cubit) => cubit.loadDashboard('uid-1'),
      expect: () => const [
        DashboardLoading(),
        DashboardLoaded(snapshot: snapshot),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'emits [DashboardLoading, DashboardFailure] when load throws',
      build: () {
        when(() => repository.loadDashboard('uid-1'))
            .thenThrow(Exception('network error'));
        return DashboardCubit(dashboardRepository: repository);
      },
      act: (cubit) => cubit.loadDashboard('uid-1'),
      expect: () => const [
        DashboardLoading(),
        DashboardFailure(errorCode: DashboardErrorCode.loadFailed),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'toggles plan completion and persists via repository',
      build: () {
        when(() => repository.loadDashboard('uid-1'))
            .thenAnswer((_) async => snapshot);
        when(
          () => repository.setPlanCompleted(
            'uid-1',
            'plan-1',
            isCompleted: true,
          ),
        ).thenAnswer((_) async {});
        return DashboardCubit(dashboardRepository: repository);
      },
      act: (cubit) async {
        await cubit.loadDashboard('uid-1');
        await cubit.togglePlanCompletion('uid-1', 'plan-1');
      },
      verify: (_) {
        verify(
          () => repository.setPlanCompleted(
            'uid-1',
            'plan-1',
            isCompleted: true,
          ),
        ).called(1);
      },
      expect: () => [
        const DashboardLoading(),
        const DashboardLoaded(snapshot: snapshot),
        DashboardLoaded(
          snapshot: snapshot.copyWith(
            todaysPlans: [
              snapshot.todaysPlans.first.copyWith(isCompleted: true),
            ],
          ),
        ),
      ],
    );
  });
}
