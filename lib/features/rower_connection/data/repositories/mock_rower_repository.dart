import 'dart:async';
import 'dart:math' as math;

import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_log_entry.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';
import 'package:open_oar/features/rower_connection/domain/repositories/rower_repository.dart';

/// Deterministic WaterRower S4 simulator for UI, game, and desktop testing.
///
/// Simulates realistic 24 SPM catch -> drive -> finish -> recovery stroke curves
/// at 25 Hz and emits matching S4-style diagnostic log entries.
class MockRowerRepository implements RowerRepository {
  MockRowerRepository({
    this.targetSpm = 24,
    this.baseWatts = 175,
  });

  final int targetSpm;
  final int baseWatts;

  final _statusController = StreamController<RowerConnectionStatus>.broadcast();
  final _telemetryController = StreamController<RowerTelemetry>.broadcast();
  final _logController = StreamController<RowerLogEntry>.broadcast();

  RowerConnectionStatus _currentStatus = RowerConnectionStatus.disconnected;
  RowerTelemetry _currentTelemetry = RowerTelemetry.empty;
  RowerConnectionFailureCode _lastFailureCode = RowerConnectionFailureCode.none;

  Timer? _tickTimer;
  double _elapsedSeconds = 0;
  double _distanceMeters = 0;
  double _calories = 0;
  int _totalStrokes = 0;
  int _frameCount = 0;
  StrokePhase _lastPhase = StrokePhase.idle;
  bool _disposed = false;

  @override
  Stream<RowerConnectionStatus> get statusStream => _statusController.stream;

  @override
  Stream<RowerTelemetry> get telemetryStream => _telemetryController.stream;

  @override
  Stream<RowerLogEntry> get logStream => _logController.stream;

  @override
  RowerConnectionStatus get currentStatus => _currentStatus;

  @override
  RowerTelemetry get currentTelemetry => _currentTelemetry;

  @override
  RowerConnectionFailureCode get lastFailureCode => _lastFailureCode;

  @override
  Future<List<RowerDeviceInfo>> scanDevices() async {
    return const [RowerDeviceInfo.mockSimulator];
  }

  @override
  Future<void> connect(RowerDeviceInfo device) async {
    await disconnect();
    _lastFailureCode = RowerConnectionFailureCode.none;
    _emitStatus(RowerConnectionStatus.connecting);

    _emitLog(RowerLogDirection.tx, 'USB');
    _emitLog(RowerLogDirection.rx, '_WR_');
    _emitStatus(RowerConnectionStatus.connected);

    const dt = 0.04; // 25 Hz
    _tickTimer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      _stepSimulation(dt);
    });
  }

  @override
  Future<void> disconnect() async {
    _tickTimer?.cancel();
    _tickTimer = null;
    if (_currentStatus != RowerConnectionStatus.disconnected) {
      _emitLog(RowerLogDirection.tx, 'EXIT');
      _emitStatus(RowerConnectionStatus.disconnected);
    }
  }

  @override
  Future<void> resetSession() async {
    _elapsedSeconds = 0;
    _distanceMeters = 0;
    _calories = 0;
    _totalStrokes = 0;
    _lastPhase = StrokePhase.idle;
    _currentTelemetry = RowerTelemetry.empty;
    if (!_telemetryController.isClosed) {
      _telemetryController.add(_currentTelemetry);
    }
    _emitLog(RowerLogDirection.tx, 'RESET');
    _emitLog(RowerLogDirection.rx, 'AKR');
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _tickTimer?.cancel();
    _tickTimer = null;
    await _statusController.close();
    await _telemetryController.close();
    await _logController.close();
  }

  void _stepSimulation(double dt) {
    _elapsedSeconds += dt;
    _frameCount++;

    final cycleDuration = 60.0 / targetSpm; // e.g., 2.5s at 24 SPM
    final phaseProgress = (_elapsedSeconds % cycleDuration) / cycleDuration;
    final isDrive = phaseProgress < 0.36;
    final phase = isDrive ? StrokePhase.drive : StrokePhase.recovery;

    if (phase != _lastPhase) {
      if (phase == StrokePhase.drive) {
        _totalStrokes++;
        _emitLog(RowerLogDirection.rx, 'SS');
      } else {
        _emitLog(RowerLogDirection.rx, 'SE');
      }
      _lastPhase = phase;
    }

    // Smooth sinusoidal power pulse during drive, coasting decay on recovery.
    final driveCurve = isDrive
        ? math.sin((phaseProgress / 0.36) * math.pi)
        : 0.15 * (1.0 - ((phaseProgress - 0.36) / 0.64));
    final watts = (baseWatts * (0.65 + 0.55 * driveCurve)).round();

    // Concept2/WaterRower power-to-pace approximation: P = 2.8 * v^3
    final speed = math.pow(watts / 2.8, 1 / 3).toDouble();
    _distanceMeters += speed * dt;
    // Rough kcal/hr = (watts * 4 * 0.86) + 300 -> per second
    _calories += ((watts * 3.44 + 300) / 3600.0) * dt;

    final snapshot = RowerTelemetry(
      distanceMeters: _distanceMeters.round(),
      elapsed: Duration(milliseconds: (_elapsedSeconds * 1000).round()),
      strokeRateSpm: targetSpm,
      totalStrokes: _totalStrokes,
      speedMetersPerSec: speed,
      watts: watts,
      calories: _calories.round(),
      strokePhase: phase,
      heartRateBpm: 138 + (math.sin(_elapsedSeconds * 0.25) * 4).round(),
      rawFrameCount: _frameCount,
      timestamp: DateTime.now(),
    );

    _currentTelemetry = snapshot;
    if (!_telemetryController.isClosed) {
      _telemetryController.add(snapshot);
    }
  }

  void _emitStatus(RowerConnectionStatus status) {
    _currentStatus = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  void _emitLog(RowerLogDirection direction, String message) {
    if (_logController.isClosed) return;
    _logController.add(
      RowerLogEntry(
        timestamp: DateTime.now(),
        direction: direction,
        message: message,
      ),
    );
  }
}
