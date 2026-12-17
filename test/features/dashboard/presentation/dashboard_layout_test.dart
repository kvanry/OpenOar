import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/dashboard/application/dashboard_cubit.dart';
import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';
import 'package:open_oar/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:open_oar/features/dashboard/presentation/pages/dashboard_page.dart';

class _MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late _MockDashboardRepository repository;

  final profile = RowerProfile(
    id: 'uid-1',
    displayName: 'Kody',
    email: 'kody@example.com',
    lastActiveAt: DateTime(2026, 12, 17, 15, 0),
  );

  final snapshot = DashboardSnapshot(
    recentSessions: [
      WorkoutSession(
        id: 's1',
        performedAt: DateTime.now(),
        distanceMeters: 4500,
        calories: 320,
        durationSeconds: 1140,
        averageSplitSeconds: 115.0,
        averageSpm: 26,
        workoutType: WorkoutType.pulse,
      ),
    ],
    todaysPlans: const [
      DailyPlanItem(
        id: 'p1',
        title: 'Hydro Pulse Warmup',
        subtitle: 'Zone 2 steady catch',
        targetDistanceMeters: 2000,
        targetDurationMinutes: 10,
        workoutType: WorkoutType.pulse,
      ),
    ],
    goals: const [
      RowingGoal(
        id: 'g1',
        title: 'Weekly Distance',
        targetValue: 10000,
        currentValue: 4500,
        metric: GoalMetric.meters,
      ),
    ],
  );

  setUp(() {
    repository = _MockDashboardRepository();
    when(() => repository.loadDashboard(any()))
        .thenAnswer((_) async => snapshot);
  });

  Widget buildSubject() {
    return BlocProvider<DashboardCubit>(
      create: (_) =>
          DashboardCubit(dashboardRepository: repository)..loadDashboard('uid-1'),
      child: MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DashboardPage(profile: profile),
      ),
    );
  }

  testWidgets('Phone layout hides START GAME and FREE ROW buttons',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildSubject());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('START GAME'), findsNothing);
    expect(find.text('FREE ROW'), findsNothing);
    expect(find.text('7-DAY TELEMETRY'), findsOneWidget);
    expect(find.text('ACTIVE GOALS'), findsOneWidget);
    expect(find.text("TODAY'S PLANS"), findsOneWidget);
  });

  testWidgets(
      'Tablet layout locks viewport and arranges goals above plans on left, graph center top, buttons center bottom',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildSubject());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final exitBtn = tester.getTopLeft(find.text('Exit Profile'));
    final goalsRect = tester.getRect(find.text('ACTIVE GOALS'));
    final plansRect = tester.getRect(find.text("TODAY'S PLANS"));
    final graphRect = tester.getRect(find.text('7-DAY TELEMETRY'));
    final startGameRect = tester.getRect(find.text('START GAME'));
    final freeRowRect = tester.getRect(find.text('FREE ROW'));

    // Exit Profile is top-left
    expect(exitBtn.dx, lessThan(150));
    expect(exitBtn.dy, lessThan(80));

    // Active Goals is directly above Today's Plans on the left
    expect(goalsRect.top, lessThan(plansRect.top));
    expect(goalsRect.left, lessThan(graphRect.left));
    expect(plansRect.left, lessThan(graphRect.left));

    // Graph is center top, launch buttons are center bottom
    expect(graphRect.top, lessThan(startGameRect.top));
    expect(graphRect.top, lessThan(freeRowRect.top));

    // Right side is open beyond the center column
    expect(freeRowRect.right, lessThan(1050));
  });
}
