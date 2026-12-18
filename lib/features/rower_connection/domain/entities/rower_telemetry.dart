import 'package:equatable/equatable.dart';

/// Current phase of the rowing stroke cycle reported by the monitor.
enum StrokePhase {
  idle,
  drive,
  recovery,
}

/// Immutable telemetry snapshot emitted by a [RowerRepository].
class RowerTelemetry extends Equatable {
  const RowerTelemetry({
    required this.distanceMeters,
    required this.elapsed,
    required this.strokeRateSpm,
    required this.totalStrokes,
    required this.speedMetersPerSec,
    required this.watts,
    required this.calories,
    required this.strokePhase,
    required this.rawFrameCount,
    required this.timestamp,
    this.heartRateBpm,
  });

  static final RowerTelemetry empty = RowerTelemetry(
    distanceMeters: 0,
    elapsed: Duration.zero,
    strokeRateSpm: 0,
    totalStrokes: 0,
    speedMetersPerSec: 0,
    watts: 0,
    calories: 0,
    strokePhase: StrokePhase.idle,
    rawFrameCount: 0,
    timestamp: DateTime.fromMillisecondsSinceEpoch(0),
  );

  final int distanceMeters;
  final Duration elapsed;
  final int strokeRateSpm;
  final int totalStrokes;
  final double speedMetersPerSec;
  final int watts;
  final int calories;
  final StrokePhase strokePhase;
  final int? heartRateBpm;
  final int rawFrameCount;
  final DateTime timestamp;

  /// Instantaneous 500m split time in seconds, or `null` when stationary
  /// or when stroke rate is 0 SPM.
  double? get split500mSeconds =>
      strokeRateSpm > 0 && speedMetersPerSec > 0.05
          ? 500.0 / speedMetersPerSec
          : null;

  RowerTelemetry copyWith({
    int? distanceMeters,
    Duration? elapsed,
    int? strokeRateSpm,
    int? totalStrokes,
    double? speedMetersPerSec,
    int? watts,
    int? calories,
    StrokePhase? strokePhase,
    int? heartRateBpm,
    bool clearHeartRate = false,
    int? rawFrameCount,
    DateTime? timestamp,
  }) {
    return RowerTelemetry(
      distanceMeters: distanceMeters ?? this.distanceMeters,
      elapsed: elapsed ?? this.elapsed,
      strokeRateSpm: strokeRateSpm ?? this.strokeRateSpm,
      totalStrokes: totalStrokes ?? this.totalStrokes,
      speedMetersPerSec: speedMetersPerSec ?? this.speedMetersPerSec,
      watts: watts ?? this.watts,
      calories: calories ?? this.calories,
      strokePhase: strokePhase ?? this.strokePhase,
      heartRateBpm:
          clearHeartRate ? null : (heartRateBpm ?? this.heartRateBpm),
      rawFrameCount: rawFrameCount ?? this.rawFrameCount,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
        distanceMeters,
        elapsed,
        strokeRateSpm,
        totalStrokes,
        speedMetersPerSec,
        watts,
        calories,
        strokePhase,
        heartRateBpm,
        rawFrameCount,
        timestamp,
      ];
}
