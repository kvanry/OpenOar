import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/theme_x.dart';

/// Animated 60/120 FPS "Tron of Water Rowing" flowing river background.
///
/// Uses a [CustomPainter] with pre-allocated [Paint] and [Path] objects so
/// zero heap allocations occur per frame.
class FlowingTronRiver extends StatefulWidget {
  const FlowingTronRiver({
    super.key,
    this.speedMultiplier = 1.0,
    this.child,
  });

  /// Controls how fast the digital river currents and grid lines flow.
  final double speedMultiplier;

  /// Optional foreground widget layered above the river canvas.
  final Widget? child;

  @override
  State<FlowingTronRiver> createState() => _FlowingTronRiverState();
}

class _FlowingTronRiverState extends State<FlowingTronRiver>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final riverTheme = context.tronRiverTheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _TronRiverStaticPainter(riverTheme: riverTheme),
            isComplex: true,
          ),
        ),
        RepaintBoundary(
          child: CustomPaint(
            painter: _TronRiverPainter(
              animation: _controller,
              speedMultiplier: widget.speedMultiplier,
              riverTheme: riverTheme,
            ),
            isComplex: true,
            willChange: true,
          ),
        ),
        if (widget.child != null)
          RepaintBoundary(
            child: widget.child!,
          ),
      ],
    );
  }
}

class _TronRiverStaticPainter extends CustomPainter {
  _TronRiverStaticPainter({required this.riverTheme});

  final TronRiverTheme riverTheme;

  final Paint _bgPaint = Paint();
  final Paint _horizonGlowPaint = Paint();
  final Paint _horizonLinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4;

  Size? _cachedSize;
  TronRiverTheme? _cachedTheme;
  ui.Shader? _cachedBgShader;
  ui.Shader? _cachedHorizonShader;

  void _ensureShaders(Size size, double horizonY) {
    if (_cachedSize == size &&
        _cachedTheme == riverTheme &&
        _cachedBgShader != null) {
      return;
    }
    _cachedSize = size;
    _cachedTheme = riverTheme;

    _cachedBgShader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      [
        riverTheme.voidColor,
        riverTheme.midDepthColor,
        riverTheme.slateColor,
      ],
      const [0.0, 0.36, 1.0],
    );

    _cachedHorizonShader = ui.Gradient.radial(
      Offset(size.width * 0.5, horizonY),
      size.width * 0.55,
      [
        riverTheme.primaryGlowColor.withValues(alpha: 0.30),
        riverTheme.secondaryGridColor.withValues(alpha: 0.12),
        Colors.transparent,
      ],
      const [0.0, 0.45, 1.0],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final horizonY = height * 0.34;

    _ensureShaders(size, horizonY);

    _bgPaint.shader = _cachedBgShader;
    canvas.drawRect(Offset.zero & size, _bgPaint);

    _horizonGlowPaint.shader = _cachedHorizonShader;
    canvas.drawRect(
      Rect.fromLTRB(0, horizonY - 110, width, horizonY + 110),
      _horizonGlowPaint,
    );

    _horizonLinePaint.color =
        riverTheme.primaryGlowColor.withValues(alpha: 0.45);
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(width, horizonY),
      _horizonLinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TronRiverStaticPainter oldDelegate) {
    return oldDelegate.riverTheme != riverTheme;
  }
}

class _TronRiverPainter extends CustomPainter {
  _TronRiverPainter({
    required Animation<double> animation,
    required this.speedMultiplier,
    required this.riverTheme,
  }) : super(repaint: animation) {
    _animation = animation;
  }

  late final Animation<double> _animation;
  final double speedMultiplier;
  final TronRiverTheme riverTheme;

  // Pre-allocated paints & paths (never allocated inside paint()).
  final Paint _gridLinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;
  final Paint _currentGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Paint _currentCorePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Paint _ripplePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Path _currentPath = Path();

  static const int _horizontalLines = 14;
  static const int _verticalLines = 12;
  static const int _currentStreams = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final horizonY = height * 0.34;
    final vanishX = width * 0.5;
    final t = (_animation.value * speedMultiplier) % 1.0;

    // 1. Perspective longitudinal river bank & lane lines
    for (int i = -_verticalLines ~/ 2; i <= _verticalLines ~/ 2; i++) {
      final norm = i / (_verticalLines / 2);
      // Slight river curve offset driven by time
      final waveShift = math.sin(t * math.pi * 2) * 18.0 * norm.abs();
      final topX = vanishX + norm * width * 0.14;
      final bottomX = vanishX + norm * width * 0.92 + waveShift;
      final isCenterLane = i == 0;
      final alpha = isCenterLane ? 0.38 : (0.24 - norm.abs() * 0.12).clamp(0.06, 0.24);

      _gridLinePaint
        ..color = (isCenterLane
                ? riverTheme.primaryGlowColor
                : riverTheme.secondaryGridColor)
            .withValues(alpha: alpha)
        ..strokeWidth = isCenterLane ? 1.5 : 1.0;

      canvas.drawLine(
        Offset(topX, horizonY),
        Offset(bottomX, height),
        _gridLinePaint,
      );
    }

    // 5. Flowing horizontal perspective grid lines (accelerating toward camera)
    final riverDepth = height - horizonY;
    for (int i = 0; i < _horizontalLines; i++) {
      final progress = ((i / _horizontalLines) + t) % 1.0;
      // Exponential perspective curve so lines accelerate as they approach viewer
      final curved = math.pow(progress, 2.35).toDouble();
      final y = horizonY + curved * riverDepth;
      final alpha = (curved * 0.42).clamp(0.02, 0.42);

      _gridLinePaint
        ..color = riverTheme.secondaryGridColor.withValues(alpha: alpha)
        ..strokeWidth = 0.8 + curved * 1.1;

      canvas.drawLine(Offset(0, y), Offset(width, y), _gridLinePaint);
    }

    // 6. Bioluminescent flowing river currents (curved energy ribbons)
    for (int s = 0; s < _currentStreams; s++) {
      final laneNorm = (s - (_currentStreams - 1) / 2) / (_currentStreams / 2);
      final phase = t * math.pi * 2 + s * 1.3;

      _currentPath.reset();
      const segments = 16;
      for (int step = 0; step <= segments; step++) {
        final p = step / segments;
        final curvedY = horizonY + math.pow(p, 1.75) * riverDepth;
        final spread = 0.10 + p * 0.56;
        final meander = math.sin(p * 5.0 - phase) * (10.0 + p * 26.0);
        final x = vanishX + laneNorm * width * spread + meander;

        if (step == 0) {
          _currentPath.moveTo(x, curvedY);
        } else {
          _currentPath.lineTo(x, curvedY);
        }
      }

      final isPrimary = s == 2 || s == 1 || s == 3;
      final baseColor = isPrimary
          ? riverTheme.primaryGlowColor
          : riverTheme.secondaryGridColor;
      final pulse = 0.55 + 0.45 * math.sin(phase);

      _currentGlowPaint
        ..color = baseColor.withValues(alpha: 0.20 * pulse)
        ..strokeWidth = isPrimary ? 6.5 : 4.2;
      canvas.drawPath(_currentPath, _currentGlowPaint);

      _currentCorePaint
        ..color = baseColor.withValues(alpha: 0.55 * pulse)
        ..strokeWidth = isPrimary ? 1.8 : 1.1;
      canvas.drawPath(_currentPath, _currentCorePaint);
    }

    // 7. Subtle expanding wake ripples along the center river channel
    for (int r = 0; r < 2; r++) {
      final rippleProgress = (t + r * 0.5) % 1.0;
      final y = horizonY + math.pow(rippleProgress, 2.0) * riverDepth * 0.85 + 24;
      final radiusX = 24.0 + rippleProgress * width * 0.24;
      final radiusY = 6.0 + rippleProgress * 22.0;
      final alpha = (1.0 - rippleProgress) * 0.35;

      _ripplePaint.color = riverTheme.primaryGlowColor.withValues(alpha: alpha);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(vanishX, y),
          width: radiusX,
          height: radiusY,
        ),
        _ripplePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TronRiverPainter oldDelegate) {
    return oldDelegate.speedMultiplier != speedMultiplier ||
        oldDelegate.riverTheme != riverTheme;
  }
}
