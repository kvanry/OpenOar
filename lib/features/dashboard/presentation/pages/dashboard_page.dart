import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/core/widgets/flowing_tron_river.dart';
import 'package:open_oar/core/widgets/neon_button.dart';
import 'package:open_oar/core/widgets/tron_card.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/dashboard/application/dashboard_cubit.dart';
import 'package:open_oar/features/dashboard/application/dashboard_state.dart';
import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/presentation/widgets/tron_workout_graph.dart';
import 'package:open_oar/features/free_row/presentation/pages/free_row_page.dart';

/// Post-login rower command deck showing today's plans, goals,
/// animated 7-day telemetry, and (on tablet) quick-launch workout actions.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.profile,
  });

  final RowerProfile profile;

  static const double _tabletShortestSideBreakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;
    final isTablet =
        MediaQuery.sizeOf(context).shortestSide >= _tabletShortestSideBreakpoint;

    return Scaffold(
      body: FlowingTronRiver(
        speedMultiplier: 0.9,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DashboardHeader(
                  profile: profile,
                  onExitProfile: () =>
                      context.read<AuthCubit>().switchUserRequested(),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: BlocBuilder<DashboardCubit, DashboardState>(
                    builder: (context, state) {
                      return switch (state) {
                        DashboardInitial() || DashboardLoading() => Center(
                            child: TronCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 36,
                                vertical: 36,
                              ),
                              child: CircularProgressIndicator(
                                color: tron.primaryAccent,
                              ),
                            ),
                          ),
                        DashboardFailure() => Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: TronCard(
                                borderColor: tron.sprintAccent,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.dashboardLoadError,
                                      style: textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 16),
                                    NeonButton(
                                      label: l10n.retryButton,
                                      accentColor: tron.sprintAccent,
                                      onPressed: () => context
                                          .read<DashboardCubit>()
                                          .loadDashboard(profile.id),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        DashboardLoaded(:final snapshot) => isTablet
                            ? _TabletDashboardBody(
                                profileId: profile.id,
                                snapshot: snapshot,
                                onStartGame: () => _showLaunchBanner(
                                  context,
                                  l10n.startGameComingSoon,
                                ),
                                onFreeRow: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FreeRowPage(),
                                  ),
                                ),
                              )
                            : _PhoneDashboardBody(
                                profileId: profile.id,
                                snapshot: snapshot,
                              ),
                      };
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLaunchBanner(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }
}

/// Non-scrolling 3-column cockpit layout for tablets:
/// - Left: Active Goals above Today's Plans
/// - Center: Telemetry Graph (top) + Start Game / Free Row buttons (bottom)
/// - Right: Reserved open space for future add-ons (e.g., smartwatches)
class _TabletDashboardBody extends StatelessWidget {
  const _TabletDashboardBody({
    required this.profileId,
    required this.snapshot,
    required this.onStartGame,
    required this.onFreeRow,
  });

  final String profileId;
  final DashboardSnapshot snapshot;
  final VoidCallback onStartGame;
  final VoidCallback onFreeRow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;
    final summaries = snapshot.buildDailySeries(days: 7);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left column: Active Goals directly above Today's Plans
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (snapshot.goals.isNotEmpty) ...[
                _GoalsCard(goals: snapshot.goals),
                const SizedBox(height: 14),
              ],
              Expanded(
                child: _TodaysPlansCard(
                  plans: snapshot.todaysPlans,
                  scrollableList: true,
                  onTogglePlan: (planId) => context
                      .read<DashboardCubit>()
                      .togglePlanCompletion(profileId, planId),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        // Center column: Graph on top, Start Game / Free Row buttons on bottom
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: TronCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.recentWorkoutsTitle,
                        style: textTheme.labelMedium?.copyWith(
                          color: tron.primaryAccent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: TronWorkoutGraph(
                          summaries: summaries,
                          expandChart: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _QuickLaunchRow(
                onStartGame: onStartGame,
                onFreeRow: onFreeRow,
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        // Right column: Intentionally left open for future add-ons (smartwatches, etc.)
        const Expanded(
          flex: 3,
          child: SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Scrollable single-column layout for phones (without Start Game / Free Row).
class _PhoneDashboardBody extends StatelessWidget {
  const _PhoneDashboardBody({
    required this.profileId,
    required this.snapshot,
  });

  final String profileId;
  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;
    final summaries = snapshot.buildDailySeries(days: 7);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TronCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.recentWorkoutsTitle,
                  style: textTheme.labelMedium?.copyWith(
                    color: tron.primaryAccent,
                  ),
                ),
                const SizedBox(height: 14),
                TronWorkoutGraph(summaries: summaries),
              ],
            ),
          ),
          if (snapshot.goals.isNotEmpty) ...[
            const SizedBox(height: 16),
            _GoalsCard(goals: snapshot.goals),
          ],
          const SizedBox(height: 16),
          _TodaysPlansCard(
            plans: snapshot.todaysPlans,
            scrollableList: false,
            onTogglePlan: (planId) => context
                .read<DashboardCubit>()
                .togglePlanCompletion(profileId, planId),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.profile,
    required this.onExitProfile,
  });

  final RowerProfile profile;
  final VoidCallback onExitProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 10,
      spacing: 16,
      children: [
        _ExitProfileButton(
          profile: profile,
          onPressed: onExitProfile,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dashboardGreeting(profile.displayName.toUpperCase()),
              style: textTheme.headlineLarge?.copyWith(
                fontSize: 20,
                letterSpacing: 2.0,
                shadows: [
                  Shadow(
                    color: tron.primaryAccent.withValues(alpha: 0.55),
                    blurRadius: 16,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.dashboardSubtitle,
              style: textTheme.labelMedium?.copyWith(
                color: tron.primaryAccent.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickLaunchRow extends StatelessWidget {
  const _QuickLaunchRow({
    required this.onStartGame,
    required this.onFreeRow,
  });

  final VoidCallback onStartGame;
  final VoidCallback onFreeRow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;

    return Row(
      children: [
        Expanded(
          child: NeonButton(
            label: l10n.startGameButton,
            accentColor: tron.sprintAccent,
            icon: Icon(
              Icons.sports_esports_rounded,
              size: 20,
              color: tron.sprintAccent,
            ),
            onPressed: onStartGame,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: NeonButton(
            label: l10n.freeRowButton,
            accentColor: tron.primaryAccent,
            icon: Icon(
              Icons.rowing_rounded,
              size: 20,
              color: tron.primaryAccent,
            ),
            onPressed: onFreeRow,
          ),
        ),
      ],
    );
  }
}

class _TodaysPlansCard extends StatelessWidget {
  const _TodaysPlansCard({
    required this.plans,
    required this.scrollableList,
    required this.onTogglePlan,
  });

  final List<DailyPlanItem> plans;
  final bool scrollableList;
  final ValueChanged<String> onTogglePlan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    final listContent = plans.isEmpty
        ? Text(
            l10n.noPlansToday,
            style: textTheme.bodyMedium?.copyWith(color: tron.mutedText),
          )
        : scrollableList
            ? ListView.separated(
                itemCount: plans.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, index) => _PlanRow(
                  plan: plans[index],
                  onTap: () => onTogglePlan(plans[index].id),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < plans.length; i++) ...[
                    _PlanRow(
                      plan: plans[i],
                      onTap: () => onTogglePlan(plans[i].id),
                    ),
                    if (i < plans.length - 1) const SizedBox(height: 10),
                  ],
                ],
              );

    return TronCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todaysPlansTitle,
            style: textTheme.labelMedium?.copyWith(color: tron.primaryAccent),
          ),
          const SizedBox(height: 10),
          if (scrollableList) Expanded(child: listContent) else listContent,
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.plan,
    required this.onTap,
  });

  final DailyPlanItem plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;
    final accent = plan.isCompleted ? tron.successAccent : tron.secondaryAccent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: tron.canvasBackground.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accent.withValues(alpha: plan.isCompleted ? 0.65 : 0.35),
            ),
          ),
          child: Row(
            children: [
              Icon(
                plan.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: plan.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: plan.isCompleted
                            ? tron.mutedText
                            : tron.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: tron.mutedText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.planTargetSummary(
                        plan.targetDistanceMeters,
                        plan.targetDurationMinutes,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tron.metricTabularStyle.copyWith(
                        fontSize: 11,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({required this.goals});

  final List<RowingGoal> goals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return TronCard(
      borderColor: tron.warningAccent,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.activeGoalsTitle,
            style: textTheme.labelMedium?.copyWith(color: tron.warningAccent),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < goals.length; i++) ...[
            _GoalRow(goal: goals[i]),
            if (i < goals.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal});

  final RowingGoal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;
    final barColor = switch (goal.metric) {
      GoalMetric.meters => tron.primaryAccent,
      GoalMetric.calories => tron.sprintAccent,
      GoalMetric.sessions || GoalMetric.minutes => tron.successAccent,
    };
    final progressLabel = switch (goal.metric) {
      GoalMetric.meters =>
        l10n.goalProgressMeters(goal.currentValue, goal.targetValue),
      GoalMetric.calories =>
        l10n.goalProgressCalories(goal.currentValue, goal.targetValue),
      GoalMetric.sessions || GoalMetric.minutes =>
        l10n.goalProgressGeneric(goal.currentValue, goal.targetValue),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                goal.title,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              progressLabel,
              style: tron.metricTabularStyle.copyWith(
                fontSize: 12,
                color: barColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: goal.progress,
            minHeight: 7,
            backgroundColor: tron.canvasBackground.withValues(alpha: 0.7),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class _ExitProfileButton extends StatelessWidget {
  const _ExitProfileButton({
    required this.profile,
    required this.onPressed,
  });

  final RowerProfile profile;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: tron.surfacePanel.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: tron.primaryAccent.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.logout_rounded,
                size: 17,
                color: tron.primaryAccent,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.exitProfile,
                style: TextStyle(
                  color: tron.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 12,
                backgroundColor: tron.primaryAccent.withValues(alpha: 0.2),
                foregroundImage: profile.photoUrl != null
                    ? NetworkImage(profile.photoUrl!)
                    : null,
                child: Text(
                  profile.displayName.isNotEmpty
                      ? profile.displayName[0].toUpperCase()
                      : l10n.defaultRowerInitial,
                  style: TextStyle(
                    color: tron.primaryAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
