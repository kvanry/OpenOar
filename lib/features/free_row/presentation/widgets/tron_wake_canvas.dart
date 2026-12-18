import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';

/// 60/120 FPS perspective Tron water-grid and stroke-wake visualizer.
///
/// Driven by a [Ticker] and [telemetryListenable] so high-frequency telemetry
/// never triggers widget tree rebuilds.
class TronWakeCanvas extends StatefulWidget {
  const TronWakeCanvas({
    super.key,
    required this.telemetryListenable,
  });

  final ValueListenable<RowerTelemetry> telemetryListenable;

  @override
  State<TronWakeCanvas> createState() => _TronWakeCanvasState();
}

class _TronWakeCanvasState extends State<TronWakeCanvas>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<int> _paintTick = ValueNotifier<int>(0);

  Duration _lastElapsed = Duration.zero;
  double _gridOffset = 0;
  double _rippleProgress = 1.0; // 0..1 active expanding wake pulse
  StrokePhase _lastPhase = StrokePhase.idle;

  @override
  void initState() {
    super.initState();
    widget.telemetryListenable.addListener(_onTelemetryChanged);
    _ticker = createTicker(_onTick)..start();
  }

  void _onTelemetryChanged() {
    final telemetry = widget.telemetryListenable.value;
    if (telemetry.strokePhase == StrokePhase.drive &&
        _lastPhase != StrokePhase.drive) {
      _rippleProgress = 0.0;
    }
    _lastPhase = telemetry.strokePhase;
  }

  void _onTick(Duration elapsed) {
    final dt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;

    final clampedDt = dt.clamp(0.0, 0.05);
    final speed = widget.telemetryListenable.value.speedMetersPerSec;
    final scrollSpeed = 0.15 + (speed * 0.35);
    _gridOffset = (_gridOffset + scrollSpeed * clampedDt) % 1.0;

    if (_rippleProgress < 1.0) {
      _rippleProgress = (_rippleProgress + clampedDt * 1.15).clamp(0.0, 1.0);
    }

    _paintTick.value++;
  }

  @override
  void dispose() {
    widget.telemetryListenable.removeListener(_onTelemetryChanged);
    _ticker.dispose();
    _paintTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tron = context.tronTheme;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _TronWakePainter(
          repaint: _paintTick,
          telemetryListenable: widget.telemetryListenable,
          gridColor: tron.primaryAccent,
          driveColor: tron.sprintAccent,
          backgroundColor: tron.canvasBackground,
          getGridOffset: () => _gridOffset,
          getRippleProgress: () => _rippleProgress,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _TronWakePainter extends CustomPainter {
  _TronWakePainter({
    required Listenable repaint,
    required this.telemetryListenable,
    required this.gridColor,
    required this.driveColor,
    required this.backgroundColor,
    required this.getGridOffset,
    required this.getRippleProgress,
  }) : super(repaint: repaint);

  final ValueListenable<RowerTelemetry> telemetryListenable;
  final Color gridColor;
  final Color driveColor;
  final Color backgroundColor;
  final double Function() getGridOffset;
  final double Function() getRippleProgress;

  // Pre-allocated paints & cached shader so paint() performs zero allocations.
  final Paint _horizonPaint = Paint();
  final Paint _lanePaint = Paint()..strokeWidth = 1.0;
  final Paint _ribPaint = Paint();
  final Paint _ripplePaint = Paint()..style = PaintingStyle.stroke;

  Size? _cachedSize;
  bool? _cachedIsDrive;
  Color? _cachedGridColor;
  Color? _cachedDriveColor;
  Color? _cachedBgColor;
  Shader? _cachedHorizonShader;

  void _ensureHorizonShader(Size size, bool isDrive) {
    if (_cachedSize == size &&
        _cachedIsDrive == isDrive &&
        _cachedGridColor == gridColor &&
        _cachedDriveColor == driveColor &&
        _cachedBgColor == backgroundColor &&
        _cachedHorizonShader != null) {
      return;
    }
    _cachedSize = size;
    _cachedIsDrive = isDrive;
    _cachedGridColor = gridColor;
    _cachedDriveColor = driveColor;
    _cachedBgColor = backgroundColor;
    _cachedHorizonShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        backgroundColor,
        (isDrive ? driveColor : gridColor).withValues(alpha: 0.14),
        backgroundColor,
      ],
      stops: const [0.0, 0.35, 1.0],
    ).createShader(Offset.zero & size);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final telemetry = telemetryListenable.value;
    final isDrive = telemetry.strokePhase == StrokePhase.drive;
    final horizonY = size.height * 0.34;
    final centerX = size.width * 0.5;

    // Subtle horizon glow
    _ensureHorizonShader(size, isDrive);
    _horizonPaint.shader = _cachedHorizonShader;
    canvas.drawRect(Offset.zero & size, _horizonPaint);

    // Perspective lane lines radiating from horizon
    _lanePaint.color = gridColor.withValues(alpha: 0.22);

    const laneCount = 12;
    for (var i = -laneCount; i <= laneCount; i++) {
      final norm = i / laneCount;
      final bottomX = centerX + norm * size.width * 1.15;
      final topX = centerX + norm * size.width * 0.08;
      canvas.drawLine(
        Offset(topX, horizonY),
        Offset(bottomX, size.height),
        _lanePaint,
      );
    }

    // Scrolling horizontal perspective ribs
    final offset = getGridOffset();
    const ribCount = 10;
    for (var i = 0; i < ribCount; i++) {
      final t = (i + offset) / ribCount;
      final eased = math.pow(t, 2.2).toDouble();
      final y = horizonY + eased * (size.height - horizonY);
      _ribPaint
        ..color = gridColor.withValues(alpha: 0.08 + eased * 0.24)
        ..strokeWidth = 0.8 + eased * 1.2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _ribPaint);
    }

    // Expanding stroke-catch wake pulse
    final ripple = getRippleProgress();
    if (ripple < 1.0) {
      final alpha = (1.0 - ripple) * 0.65;
      final radiusX = (size.width * 0.45) * ripple + 24;
      final radiusY = (size.height * 0.18) * ripple + 10;
      _ripplePaint
        ..strokeWidth = 2.4 * (1.0 - ripple * 0.5)
        ..color = driveColor.withValues(alpha: alpha);

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(centerX, size.height * 0.72),
          width: radiusX * 2,
          height: radiusY * 2,
        ),
        _ripplePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TronWakePainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.driveColor != driveColor ||
      oldDelegate.backgroundColor != backgroundColor;
}
