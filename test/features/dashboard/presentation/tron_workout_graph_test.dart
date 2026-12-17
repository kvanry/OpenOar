import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/presentation/widgets/tron_workout_graph.dart';

void main() {
  final summaries = [
    DailyWorkoutSummary(
      day: DateTime(2026, 12, 15),
      distanceMeters: 2100,
      calories: 150,
      durationMinutes: 9,
    ),
    DailyWorkoutSummary(
      day: DateTime(2026, 12, 16),
      distanceMeters: 5200,
      calories: 380,
      durationMinutes: 22,
    ),
    DailyWorkoutSummary(
      day: DateTime(2026, 12, 17),
      distanceMeters: 3400,
      calories: 245,
      durationMinutes: 14,
    ),
  ];

  testWidgets(
      'shows closest day popup on touch and fades out after 500ms on release',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: TronWorkoutGraph(summaries: summaries),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    final graphRect = tester.getRect(find.byType(GestureDetector));
    // Touch near the center (closest to Dec 16: 5200 m, 380 kcal, 22 min).
    final gesture = await tester.startGesture(graphRect.center);
    await tester.pump();

    expect(find.text('5200 m'), findsWidgets);
    expect(find.text('380 kcal'), findsOneWidget);
    expect(find.text('22 min'), findsOneWidget);

    // Release finger: popup remains visible before 500ms elapses.
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('380 kcal'), findsOneWidget);

    // After 500ms + fade duration, popup fades out and is removed.
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('380 kcal'), findsNothing);
  });
}
