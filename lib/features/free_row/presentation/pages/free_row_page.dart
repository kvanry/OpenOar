import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/core/widgets/neon_button.dart';
import 'package:open_oar/core/widgets/tron_card.dart';
import 'package:open_oar/features/free_row/domain/rower_formatter.dart';
import 'package:open_oar/features/free_row/presentation/widgets/serial_monitor_panel.dart';
import 'package:open_oar/features/free_row/presentation/widgets/tron_wake_canvas.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_cubit.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_state.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';
import 'package:open_oar/features/rower_connection/presentation/widgets/rower_device_picker_sheet.dart';

/// Free Row live telemetry HUD and USB Serial testbed for comparing
/// WaterRower S4 parsed metrics directly against Ergatta.
class FreeRowPage extends StatefulWidget {
  const FreeRowPage({super.key});

  @override
  State<FreeRowPage> createState() => _FreeRowPageState();
}

class _FreeRowPageState extends State<FreeRowPage> {
  bool _serialMonitorExpanded = false;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<RowerConnectionCubit>().enterFreeRow());
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RowerConnectionCubit>();
    final tron = context.tronTheme;

    return Scaffold(
      backgroundColor: tron.canvasBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          TronWakeCanvas(telemetryListenable: cubit.telemetryNotifier),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _FreeRowHeader(
                    onBack: () => Navigator.of(context).pop(),
                    onOpenPicker: () => RowerDevicePickerSheet.show(context),
                    onDisconnect: () => cubit.disconnect(),
                    onReset: () => cubit.resetSession(),
                  ),
                  const SizedBox(height: 12),
                  const _ConnectionErrorBanner(),
                  Expanded(
                    child: ValueListenableBuilder<RowerTelemetry>(
                      valueListenable: cubit.telemetryNotifier,
                      builder: (context, telemetry, _) {
                        return Column(
                          children: [
                            Expanded(
                              child: _TelemetryCockpit(telemetry: telemetry),
                            ),
                            const SizedBox(height: 10),
                            SerialMonitorPanel(
                              logListenable: cubit.logNotifier,
                              frameCount: telemetry.rawFrameCount,
                              isExpanded: _serialMonitorExpanded,
                              onToggleExpanded: () => setState(
                                () => _serialMonitorExpanded =
                                    !_serialMonitorExpanded,
                              ),
                              onClear: cubit.clearLogs,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FreeRowHeader extends StatelessWidget {
  const _FreeRowHeader({
    required this.onBack,
    required this.onOpenPicker,
    required this.onDisconnect,
    required this.onReset,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenPicker;
  final VoidCallback onDisconnect;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return BlocBuilder<RowerConnectionCubit, RowerConnectionState>(
      builder: (context, state) {
        final statusColor = switch (state.status) {
          RowerConnectionStatus.connected => tron.successAccent,
          RowerConnectionStatus.connecting ||
          RowerConnectionStatus.scanning =>
            tron.warningAccent,
          RowerConnectionStatus.permissionDenied ||
          RowerConnectionStatus.error =>
            tron.sprintAccent,
          RowerConnectionStatus.disconnected => tron.mutedText,
        };

        final statusLabel = switch (state.status) {
          RowerConnectionStatus.connected => l10n.rowerStatusConnected,
          RowerConnectionStatus.connecting => l10n.rowerStatusConnecting,
          RowerConnectionStatus.scanning => l10n.rowerStatusScanning,
          RowerConnectionStatus.permissionDenied =>
            l10n.rowerStatusPermissionDenied,
          RowerConnectionStatus.error => l10n.rowerStatusError,
          RowerConnectionStatus.disconnected => l10n.rowerStatusDisconnected,
        };

        return Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: Icon(Icons.arrow_back_ios_new, color: tron.primaryAccent),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.freeRowTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      color: tron.primaryAccent,
                    ),
                  ),
                  Text(
                    l10n.freeRowSubtitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: tron.mutedText,
                      letterSpacing: 1.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: onOpenPicker,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: tron.surfacePanel.withValues(alpha: 0.8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.8)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusLabel,
                      style: textTheme.labelMedium?.copyWith(
                        color: statusColor,
                      ),
                    ),
                    if (state.isMockMode && state.isConnected) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: tron.warningAccent.withValues(alpha: 0.2),
                        ),
                        child: Text(
                          l10n.rowerMockBadge,
                          style: textTheme.labelSmall?.copyWith(
                            color: tron.warningAccent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (state.isConnected) ...[
              NeonButton(
                label: l10n.rowerResetSessionAction,
                accentColor: tron.warningAccent,
                onPressed: onReset,
              ),
              const SizedBox(width: 8),
              NeonButton(
                label: l10n.rowerDisconnectAction,
                accentColor: tron.sprintAccent,
                onPressed: onDisconnect,
              ),
            ] else
              NeonButton(
                label: l10n.rowerConnectAction,
                icon: const Icon(Icons.usb, size: 18),
                onPressed: onOpenPicker,
              ),
          ],
        );
      },
    );
  }
}

class _ConnectionErrorBanner extends StatelessWidget {
  const _ConnectionErrorBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return BlocBuilder<RowerConnectionCubit, RowerConnectionState>(
      buildWhen: (prev, curr) => prev.failureCode != curr.failureCode,
      builder: (context, state) {
        if (state.failureCode == RowerConnectionFailureCode.none) {
          return const SizedBox.shrink();
        }
        final message = switch (state.failureCode) {
          RowerConnectionFailureCode.none => '',
          RowerConnectionFailureCode.noDevicesFound =>
            l10n.rowerFailureNoDevices,
          RowerConnectionFailureCode.permissionDenied =>
            l10n.rowerFailurePermissionDenied,
          RowerConnectionFailureCode.portOpenFailed =>
            l10n.rowerFailurePortOpen,
          RowerConnectionFailureCode.deviceDetached =>
            l10n.rowerFailureDetached,
          RowerConnectionFailureCode.unsupportedPlatform =>
            l10n.rowerFailureUnsupported,
          RowerConnectionFailureCode.unexpected => l10n.rowerFailureUnexpected,
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TronCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            borderColor: tron.sprintAccent,
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: tron.sprintAccent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: tron.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TelemetryCockpit extends StatelessWidget {
  const _TelemetryCockpit({required this.telemetry});

  final RowerTelemetry telemetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    final splitText = RowerFormatter.formatSplit500m(telemetry.split500mSeconds);
    final elapsedText = RowerFormatter.formatDuration(telemetry.elapsed);

    final phaseLabel = switch (telemetry.strokePhase) {
      StrokePhase.drive => l10n.strokePhaseDrive,
      StrokePhase.recovery => l10n.strokePhaseRecovery,
      StrokePhase.idle => l10n.strokePhaseIdle,
    };
    final phaseColor = switch (telemetry.strokePhase) {
      StrokePhase.drive => tron.sprintAccent,
      StrokePhase.recovery => tron.primaryAccent,
      StrokePhase.idle => tron.mutedText,
    };

    final heroCards = [
      _HeroMetricCard(
        label: l10n.metricSplit500m,
        value: splitText,
        accentColor: tron.primaryAccent,
      ),
      _HeroMetricCard(
        label: l10n.metricStrokeRate,
        value: '${telemetry.strokeRateSpm}',
        unit: l10n.metricSpmUnit,
        accentColor: tron.secondaryAccent,
      ),
      _HeroMetricCard(
        label: l10n.metricDistance,
        value: '${telemetry.distanceMeters}',
        unit: l10n.metricMetersUnit,
        accentColor: tron.successAccent,
      ),
      _HeroMetricCard(
        label: l10n.metricElapsed,
        value: elapsedText,
        accentColor: tron.warningAccent,
      ),
    ];

    final secondaryCards = [
      _SecondaryMetricCard(
        label: l10n.metricWatts,
        value: '${telemetry.watts}',
        unit: l10n.metricWattsUnit,
      ),
      _SecondaryMetricCard(
        label: l10n.metricCalories,
        value: '${telemetry.calories}',
        unit: l10n.metricKcalUnit,
      ),
      _SecondaryMetricCard(
        label: l10n.metricTotalStrokes,
        value: '${telemetry.totalStrokes}',
      ),
      _SecondaryMetricCard(
        label: l10n.metricSpeed,
        value: telemetry.speedMetersPerSec.toStringAsFixed(2),
        unit: l10n.metricSpeedUnit,
      ),
      _SecondaryMetricCard(
        label: l10n.metricHeartRate,
        value: telemetry.heartRateBpm != null ? '${telemetry.heartRateBpm}' : '--',
        unit: l10n.metricBpmUnit,
      ),
      _SecondaryMetricCard(
        label: phaseLabel,
        value: phaseLabel,
        valueColor: phaseColor,
      ),
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isWide)
          Expanded(
            flex: 3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < heroCards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: heroCards[i]),
                ],
              ],
            ),
          )
        else
          Expanded(
            flex: 3,
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: heroCards,
            ),
          ),
        const SizedBox(height: 12),
        if (isWide)
          Expanded(
            flex: 2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < secondaryCards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: secondaryCards[i]),
                ],
              ],
            ),
          )
        else
          Expanded(
            flex: 2,
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.4,
              children: secondaryCards,
            ),
          ),
      ],
    );
  }
}

class _HeroMetricCard extends StatelessWidget {
  const _HeroMetricCard({
    required this.label,
    required this.value,
    required this.accentColor,
    this.unit,
  });

  final String label;
  final String value;
  final Color accentColor;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return TronCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderColor: accentColor.withValues(alpha: 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: tron.mutedText,
              letterSpacing: 1.1,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: tron.metricTabularStyle.copyWith(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    unit!,
                    style: textTheme.titleMedium?.copyWith(
                      color: tron.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryMetricCard extends StatelessWidget {
  const _SecondaryMetricCard({
    required this.label,
    required this.value,
    this.unit,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? unit;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return TronCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderColor: tron.primaryAccent.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: tron.mutedText,
              letterSpacing: 1.0,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: tron.metricTabularStyle.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? tron.primaryText,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit!,
                    style: textTheme.bodySmall?.copyWith(
                      color: tron.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
