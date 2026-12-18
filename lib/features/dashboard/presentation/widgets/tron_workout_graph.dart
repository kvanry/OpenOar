import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';

/// Futuristic multi-metric Tron telemetry chart that draws left-to-right
/// like an extending lightsaber and supports touch scrubbing with a
/// 500ms fade-out data popup.
class TronWorkoutGraph extends StatefulWidget {
  const TronWorkoutGraph({
    super.key,
    required this.summaries,
    this.height = 190,
    this.expandChart = false,
  });

  final List<DailyWorkoutSummary> summaries;
  final double height;
  final bool expandChart;

  @override
  State<TronWorkoutGraph> createState() => _TronWorkoutGraphState();
}

class _TronWorkoutGraphState extends State<TronWorkoutGraph>
    with SingleTickerProviderStateMixin {
  static const double _horizontalPad = 14.0;
  static const Duration _releaseFadeDelay = Duration(milliseconds: 500);
  static const Duration _fadeDuration = Duration(milliseconds: 220);

  late final AnimationController _controller;
  late final Animation<double> _reveal;

  Timer? _hideTimer;
  int? _selectedIndex;
  Offset? _touchPosition;
  double _tooltipOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );
    _reveal = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant TronWorkoutGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summaries != widget.summaries) {
      _hideTimer?.cancel();
      _selectedIndex = null;
      _touchPosition = null;
      _tooltipOpacity = 0.0;
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _handleTouch(Offset localPosition, BoxConstraints constraints) {
    if (widget.summaries.isEmpty) return;

    _hideTimer?.cancel();
    final width = constraints.maxWidth;
    final chartWidth = math.max(1.0, width - _horizontalPad * 2);
    final count = widget.summaries.length;

    final int index;
    if (count == 1) {
      index = 0;
    } else {
      final stepX = chartWidth / (count - 1);
      final clampedDx = (localPosition.dx - _horizontalPad).clamp(0.0, chartWidth);
      index = (clampedDx / stepX).round().clamp(0, count - 1);
    }

    setState(() {
      _selectedIndex = index;
      _touchPosition = localPosition;
      _tooltipOpacity = 1.0;
    });
  }

  void _scheduleFadeOut() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_releaseFadeDelay, () {
      if (!mounted) return;
      setState(() {
        _tooltipOpacity = 0.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final graphTheme = context.tronWorkoutGraphTheme;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final dayFormat = DateFormat.E(localeName);
    final tooltipDateFormat = DateFormat.MMMd(localeName);

    final totalMeters = widget.summaries.fold<int>(
      0,
      (sum, d) => sum + d.distanceMeters,
    );
    final totalCalories = widget.summaries.fold<int>(
      0,
      (sum, d) => sum + d.calories,
    );
    final totalMinutes = widget.summaries.fold<int>(
      0,
      (sum, d) => sum + d.durationMinutes,
    );

    final interactiveChart = LayoutBuilder(
      builder: (context, constraints) {
        final selected = _selectedIndex != null &&
                _selectedIndex! < widget.summaries.length
            ? widget.summaries[_selectedIndex!]
            : null;

        const popupWidth = 156.0;
        const popupHeight = 84.0;
        final chartWidth = math.max(1.0, constraints.maxWidth - _horizontalPad * 2);
        final count = widget.summaries.length;
        final anchorX = _selectedIndex != null && count > 1
            ? _horizontalPad + (chartWidth / (count - 1)) * _selectedIndex!
            : constraints.maxWidth / 2;
        final popupLeft = (anchorX - popupWidth / 2)
            .clamp(0.0, math.max(0.0, constraints.maxWidth - popupWidth))
            .toDouble();
        final touchY = _touchPosition?.dy ?? (constraints.maxHeight * 0.55);
        final popupTop = (touchY - popupHeight - 32)
            .clamp(0.0, math.max(0.0, constraints.maxHeight - popupHeight))
            .toDouble();

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => _handleTouch(details.localPosition, constraints),
          onTapUp: (_) => _scheduleFadeOut(),
          onTapCancel: _scheduleFadeOut,
          onPanDown: (details) => _handleTouch(details.localPosition, constraints),
          onPanStart: (details) => _handleTouch(details.localPosition, constraints),
          onPanUpdate: (details) => _handleTouch(details.localPosition, constraints),
          onPanEnd: (_) => _scheduleFadeOut(),
          onPanCancel: _scheduleFadeOut,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: _TronWorkoutGraphPainter(
                    animation: _reveal,
                    summaries: widget.summaries,
                    graphTheme: graphTheme,
                    selectedIndex: _selectedIndex,
                    highlightOpacity: _tooltipOpacity,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              if (selected != null)
                Positioned(
                  left: popupLeft,
                  top: popupTop,
                  width: popupWidth,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _tooltipOpacity,
                      duration: _fadeDuration,
                      curve: Curves.easeOut,
                      onEnd: () {
                        if (_tooltipOpacity == 0.0 && mounted) {
                          setState(() {
                            _selectedIndex = null;
                            _touchPosition = null;
                          });
                        }
                      },
                      child: _DayTooltipCard(
                        dayLabel:
                            '${dayFormat.format(selected.day).toUpperCase()} • ${tooltipDateFormat.format(selected.day)}',
                        distanceLabel:
                            l10n.totalDistanceStat(selected.distanceMeters),
                        caloriesLabel:
                            l10n.totalCaloriesStat(selected.calories),
                        durationLabel:
                            l10n.totalDurationStat(selected.durationMinutes),
                        graphTheme: graphTheme,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _LegendChip(
              color: graphTheme.distanceLineColor,
              label: l10n.metricDistanceLabel,
              value: l10n.totalDistanceStat(totalMeters),
            ),
            _LegendChip(
              color: graphTheme.caloriesLineColor,
              label: l10n.metricCaloriesLabel,
              value: l10n.totalCaloriesStat(totalCalories),
            ),
            _LegendChip(
              color: graphTheme.durationLineColor,
              label: l10n.metricDurationLabel,
              value: l10n.totalDurationStat(totalMinutes),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (widget.expandChart)
          Expanded(child: interactiveChart)
        else
          SizedBox(height: widget.height, child: interactiveChart),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < widget.summaries.length; i++)
              Expanded(
                child: Text(
                  dayFormat.format(widget.summaries[i].day).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: context.textTheme.labelMedium?.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    color: _selectedIndex == i && _tooltipOpacity > 0
                        ? graphTheme.distanceLineColor
                        : graphTheme.axisLabelColor,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayTooltipCard extends StatelessWidget {
  const _DayTooltipCard({
    required this.dayLabel,
    required this.distanceLabel,
    required this.caloriesLabel,
    required this.durationLabel,
    required this.graphTheme,
  });

  final String dayLabel;
  final String distanceLabel;
  final String caloriesLabel;
  final String durationLabel;
  final TronWorkoutGraphTheme graphTheme;

  @override
  Widget build(BuildContext context) {
    final tron = context.tronTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tron.surfacePanel.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: graphTheme.distanceLineColor.withValues(alpha: 0.75),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: graphTheme.distanceLineColor.withValues(alpha: 0.25),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dayLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelMedium?.copyWith(
              fontSize: 10,
              letterSpacing: 1.0,
              color: tron.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          _TooltipMetricRow(
            color: graphTheme.distanceLineColor,
            value: distanceLabel,
          ),
          const SizedBox(height: 2),
          _TooltipMetricRow(
            color: graphTheme.caloriesLineColor,
            value: caloriesLabel,
          ),
          const SizedBox(height: 2),
          _TooltipMetricRow(
            color: graphTheme.durationLineColor,
            value: durationLabel,
          ),
        ],
      ),
    );
  }
}

class _TooltipMetricRow extends StatelessWidget {
  const _TooltipMetricRow({
    required this.color,
    required this.value,
  });

  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tron = context.tronTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tron.metricTabularStyle.copyWith(
              fontSize: 11,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tron = context.tronTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.7),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelMedium?.copyWith(
              fontSize: 10,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: tron.metricTabularStyle.copyWith(
            fontSize: 12,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _TronWorkoutGraphPainter extends CustomPainter {
  _TronWorkoutGraphPainter({
    required Animation<double> animation,
    required this.summaries,
    required this.graphTheme,
    required this.selectedIndex,
    required this.highlightOpacity,
  }) : super(repaint: animation) {
    _animation = animation;
  }

  late final Animation<double> _animation;
  final List<DailyWorkoutSummary> summaries;
  final TronWorkoutGraphTheme graphTheme;
  final int? selectedIndex;
  final double highlightOpacity;

  // Pre-allocated Paint & Path objects to avoid per-frame allocations.
  final Paint _gridPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8;
  final Paint _crosshairPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4;
  final Paint _areaPaint = Paint()..style = PaintingStyle.fill;
  final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _corePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _nodePaint = Paint()..style = PaintingStyle.fill;
  final Paint _tipGlowPaint = Paint()..style = PaintingStyle.fill;
  final Paint _tipCorePaint = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white;

  final Path _distanceLinePath = Path();
  final Path _caloriesLinePath = Path();
  final Path _durationLinePath = Path();
  final Path _caloriesAreaPath = Path();
  final Path _distanceAreaPath = Path();

  Size? _cachedSize;
  List<DailyWorkoutSummary>? _cachedSummaries;
  TronWorkoutGraphTheme? _cachedTheme;
  List<Offset> _distancePoints = const [];
  List<Offset> _caloriesPoints = const [];
  List<Offset> _durationPoints = const [];
  ui.Shader? _caloriesAreaShader;
  ui.Shader? _distanceAreaShader;

  static const int _horizontalGridLines = 4;

  void _ensureGeometryAndShaders(
    Size size,
    double horizontalPad,
    double topPad,
    double chartWidth,
    double chartHeight,
    double chartBottom,
  ) {
    if (_cachedSize == size &&
        identical(_cachedSummaries, summaries) &&
        _cachedTheme == graphTheme &&
        _caloriesAreaShader != null) {
      return;
    }
    _cachedSize = size;
    _cachedSummaries = summaries;
    _cachedTheme = graphTheme;

    final count = summaries.length;
    final stepX = count > 1 ? chartWidth / (count - 1) : 0.0;

    final maxDistance = math.max(
      1.0,
      summaries.fold<int>(0, (m, s) => math.max(m, s.distanceMeters)) * 1.15,
    );
    final maxCalories = math.max(
      1.0,
      summaries.fold<int>(0, (m, s) => math.max(m, s.calories)) * 1.15,
    );
    final maxDuration = math.max(
      1.0,
      summaries.fold<int>(0, (m, s) => math.max(m, s.durationMinutes)) * 1.15,
    );

    _distancePoints = _buildPoints(
      count: count,
      stepX: stepX,
      horizontalPad: horizontalPad,
      chartWidth: chartWidth,
      chartBottom: chartBottom,
      chartHeight: chartHeight,
      valueAt: (i) => summaries[i].distanceMeters / maxDistance,
    );
    _caloriesPoints = _buildPoints(
      count: count,
      stepX: stepX,
      horizontalPad: horizontalPad,
      chartWidth: chartWidth,
      chartBottom: chartBottom,
      chartHeight: chartHeight,
      valueAt: (i) => summaries[i].calories / maxCalories,
    );
    _durationPoints = _buildPoints(
      count: count,
      stepX: stepX,
      horizontalPad: horizontalPad,
      chartWidth: chartWidth,
      chartBottom: chartBottom,
      chartHeight: chartHeight,
      valueAt: (i) => summaries[i].durationMinutes / maxDuration,
    );

    _buildSmoothPath(_durationPoints, _durationLinePath);
    _buildSmoothPath(_caloriesPoints, _caloriesLinePath);
    _buildSmoothPath(_distancePoints, _distanceLinePath);

    _buildAreaPath(_caloriesPoints, _caloriesLinePath, _caloriesAreaPath, chartBottom);
    _buildAreaPath(_distancePoints, _distanceLinePath, _distanceAreaPath, chartBottom);

    _caloriesAreaShader = ui.Gradient.linear(
      Offset(0, topPad),
      Offset(0, chartBottom),
      [
        graphTheme.caloriesLineColor.withValues(alpha: 0.24),
        graphTheme.caloriesLineColor.withValues(alpha: 0.0),
      ],
    );
    _distanceAreaShader = ui.Gradient.linear(
      Offset(0, topPad),
      Offset(0, chartBottom),
      [
        graphTheme.distanceLineColor.withValues(alpha: 0.24),
        graphTheme.distanceLineColor.withValues(alpha: 0.0),
      ],
    );
  }

  void _buildSmoothPath(List<Offset> points, Path out) {
    out.reset();
    if (points.isEmpty) return;
    out.moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final midX = (current.dx + next.dx) / 2;
      out.cubicTo(midX, current.dy, midX, next.dy, next.dx, next.dy);
    }
  }

  void _buildAreaPath(
    List<Offset> points,
    Path linePath,
    Path out,
    double chartBottom,
  ) {
    out.reset();
    if (points.isEmpty) return;
    out
      ..addPath(linePath, Offset.zero)
      ..lineTo(points.last.dx, chartBottom)
      ..lineTo(points.first.dx, chartBottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (summaries.isEmpty) return;

    const horizontalPad = 14.0;
    const topPad = 12.0;
    const bottomPad = 10.0;
    final chartWidth = math.max(1.0, size.width - horizontalPad * 2);
    final chartHeight = math.max(1.0, size.height - topPad - bottomPad);
    final chartBottom = topPad + chartHeight;
    final progress = _animation.value.clamp(0.0, 1.0);

    // 1. Perspective horizontal & vertical Tron grid lines.
    for (int i = 0; i <= _horizontalGridLines; i++) {
      final y = topPad + (chartHeight / _horizontalGridLines) * i;
      _gridPaint.color = graphTheme.gridLineColor.withValues(
        alpha: i == _horizontalGridLines ? 0.35 : 0.14,
      );
      canvas.drawLine(
        Offset(horizontalPad, y),
        Offset(size.width - horizontalPad, y),
        _gridPaint,
      );
    }

    final count = summaries.length;
    final stepX = count > 1 ? chartWidth / (count - 1) : 0.0;
    for (int i = 0; i < count; i++) {
      final x = count > 1
          ? horizontalPad + stepX * i
          : horizontalPad + chartWidth / 2;
      _gridPaint.color = graphTheme.gridLineColor.withValues(alpha: 0.10);
      canvas.drawLine(
        Offset(x, topPad),
        Offset(x, chartBottom),
        _gridPaint,
      );
    }

    _ensureGeometryAndShaders(
      size,
      horizontalPad,
      topPad,
      chartWidth,
      chartHeight,
      chartBottom,
    );

    // 2. Lightsaber left-to-right clip reveal.
    final revealRight = horizontalPad + chartWidth * progress;
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, 0, revealRight + 16, size.height),
    );

    _drawSeries(
      canvas: canvas,
      points: _durationPoints,
      linePath: _durationLinePath,
      color: graphTheme.durationLineColor,
      strokeWidth: graphTheme.strokeWidth * 0.85,
    );
    _drawSeries(
      canvas: canvas,
      points: _caloriesPoints,
      linePath: _caloriesLinePath,
      areaPath: _caloriesAreaPath,
      areaShader: _caloriesAreaShader,
      color: graphTheme.caloriesLineColor,
      strokeWidth: graphTheme.strokeWidth,
    );
    _drawSeries(
      canvas: canvas,
      points: _distancePoints,
      linePath: _distanceLinePath,
      areaPath: _distanceAreaPath,
      areaShader: _distanceAreaShader,
      color: graphTheme.distanceLineColor,
      strokeWidth: graphTheme.strokeWidth + 0.4,
    );

    canvas.restore();

    // 3. Draw active touch crosshair & highlighted nodes when scrubbing.
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < count &&
        highlightOpacity > 0.0) {
      final idx = selectedIndex!;
      final x = _distancePoints[idx].dx;
      _crosshairPaint.color =
          graphTheme.distanceLineColor.withValues(alpha: 0.65 * highlightOpacity);
      canvas.drawLine(
        Offset(x, topPad),
        Offset(x, chartBottom),
        _crosshairPaint,
      );

      _drawSelectedNode(
        canvas,
        _durationPoints[idx],
        graphTheme.durationLineColor,
      );
      _drawSelectedNode(
        canvas,
        _caloriesPoints[idx],
        graphTheme.caloriesLineColor,
      );
      _drawSelectedNode(
        canvas,
        _distancePoints[idx],
        graphTheme.distanceLineColor,
      );
    }

    // 4. Draw glowing lightsaber tip flares while extending.
    if (progress > 0.01 && progress < 0.999) {
      _drawLightsaberTip(
        canvas,
        _distancePoints,
        progress,
        graphTheme.distanceLineColor,
      );
      _drawLightsaberTip(
        canvas,
        _caloriesPoints,
        progress,
        graphTheme.caloriesLineColor,
      );
      _drawLightsaberTip(
        canvas,
        _durationPoints,
        progress,
        graphTheme.durationLineColor,
      );
    }
  }

  void _drawSelectedNode(Canvas canvas, Offset point, Color color) {
    _tipGlowPaint.color = color.withValues(alpha: 0.25 * highlightOpacity);
    canvas.drawCircle(point, 11.5, _tipGlowPaint);
    _tipGlowPaint.color = color.withValues(alpha: 0.45 * highlightOpacity);
    canvas.drawCircle(point, 7.5, _tipGlowPaint);
    _nodePaint.color = color.withValues(alpha: highlightOpacity);
    canvas.drawCircle(point, 4.6, _nodePaint);
    _nodePaint.color = Colors.white.withValues(alpha: highlightOpacity);
    canvas.drawCircle(point, 2.0, _nodePaint);
  }

  List<Offset> _buildPoints({
    required int count,
    required double stepX,
    required double horizontalPad,
    required double chartWidth,
    required double chartBottom,
    required double chartHeight,
    required double Function(int index) valueAt,
  }) {
    return List<Offset>.generate(count, (i) {
      final x = count > 1
          ? horizontalPad + stepX * i
          : horizontalPad + chartWidth / 2;
      final normalized = valueAt(i).clamp(0.0, 1.0);
      final y = chartBottom - normalized * chartHeight;
      return Offset(x, y);
    }, growable: false);
  }

  void _drawSeries({
    required Canvas canvas,
    required List<Offset> points,
    required Path linePath,
    Path? areaPath,
    ui.Shader? areaShader,
    required Color color,
    required double strokeWidth,
  }) {
    if (points.isEmpty) return;

    if (areaPath != null && areaShader != null) {
      _areaPaint.shader = areaShader;
      canvas.drawPath(areaPath, _areaPaint);
    }

    _glowPaint
      ..color = color.withValues(alpha: 0.14)
      ..strokeWidth = strokeWidth * 4.2;
    canvas.drawPath(linePath, _glowPaint);

    _glowPaint
      ..color = color.withValues(alpha: 0.30)
      ..strokeWidth = strokeWidth * 2.4;
    canvas.drawPath(linePath, _glowPaint);

    _corePaint
      ..color = color
      ..strokeWidth = strokeWidth;
    canvas.drawPath(linePath, _corePaint);

    for (final point in points) {
      _nodePaint.color = color;
      canvas.drawCircle(point, 3.3, _nodePaint);
      _nodePaint.color = Colors.white;
      canvas.drawCircle(point, 1.4, _nodePaint);
    }
  }

  void _drawLightsaberTip(
    Canvas canvas,
    List<Offset> points,
    double progress,
    Color color,
  ) {
    if (points.length < 2) return;
    final scaled = progress * (points.length - 1);
    final index = scaled.floor().clamp(0, points.length - 2);
    final localT = scaled - index;
    final p0 = points[index];
    final p1 = points[index + 1];
    final tip = Offset.lerp(p0, p1, localT)!;

    _tipGlowPaint.color = color.withValues(alpha: 0.25);
    canvas.drawCircle(tip, 13.0, _tipGlowPaint);
    _tipGlowPaint.color = color.withValues(alpha: 0.55);
    canvas.drawCircle(tip, 7.5, _tipGlowPaint);
    canvas.drawCircle(tip, 2.8, _tipCorePaint);
  }

  @override
  bool shouldRepaint(covariant _TronWorkoutGraphPainter oldDelegate) {
    return oldDelegate.summaries != summaries ||
        oldDelegate.graphTheme != graphTheme ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.highlightOpacity != highlightOpacity;
  }
}
