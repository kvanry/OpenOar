import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_state.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_log_entry.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';
import 'package:open_oar/features/rower_connection/domain/repositories/rower_repository.dart';

/// Coordinates low-frequency rower connection state while exposing
/// high-frequency [telemetryNotifier] and [logNotifier] for 60/120 FPS HUDs.
class RowerConnectionCubit extends Cubit<RowerConnectionState> {
  RowerConnectionCubit({
    required RowerRepository usbRepository,
    required RowerRepository mockRepository,
    // ignore: prefer_initializing_formals
  })  : _usbRepository = usbRepository,
        // ignore: prefer_initializing_formals
        _mockRepository = mockRepository,
        super(const RowerConnectionState()) {
    _activeRepository = _usbRepository;
    _bindRepository(_activeRepository);
  }

  static const int _maxLogEntries = 80;

  final RowerRepository _usbRepository;
  final RowerRepository _mockRepository;
  late RowerRepository _activeRepository;

  final ValueNotifier<RowerTelemetry> telemetryNotifier =
      ValueNotifier<RowerTelemetry>(RowerTelemetry.empty);
  final ValueNotifier<List<RowerLogEntry>> logNotifier =
      ValueNotifier<List<RowerLogEntry>>(const []);

  StreamSubscription<RowerConnectionStatus>? _statusSub;
  StreamSubscription<RowerTelemetry>? _telemetrySub;
  StreamSubscription<RowerLogEntry>? _logSub;

  /// Scans for physical USB Serial devices (always includes the mock option).
  Future<void> scanUsbDevices() async {
    emit(
      state.copyWith(
        status: RowerConnectionStatus.scanning,
        failureCode: RowerConnectionFailureCode.none,
      ),
    );
    final usbDevices = await _usbRepository.scanDevices();
    emit(
      state.copyWith(
        status: _activeRepository.currentStatus,
        devices: usbDevices,
        failureCode: _usbRepository.lastFailureCode,
      ),
    );
  }

  /// Connects to a physical USB device or the [RowerDeviceInfo.mockSimulator].
  Future<void> connect(RowerDeviceInfo device) async {
    final targetRepo = device.isMock ? _mockRepository : _usbRepository;
    if (!identical(_activeRepository, targetRepo)) {
      await _activeRepository.disconnect();
      _activeRepository = targetRepo;
      _bindRepository(targetRepo);
    }

    emit(
      state.copyWith(
        status: RowerConnectionStatus.connecting,
        activeDevice: device,
        isMockMode: device.isMock,
        failureCode: RowerConnectionFailureCode.none,
      ),
    );

    await _activeRepository.connect(device);
  }

  /// Convenience helper to connect directly to the mock WaterRower S4 simulator.
  Future<void> connectMock() => connect(RowerDeviceInfo.mockSimulator);

  /// Disconnects from the active rower or simulator.
  Future<void> disconnect() async {
    await _activeRepository.disconnect();
    emit(
      state.copyWith(
        status: RowerConnectionStatus.disconnected,
        clearActiveDevice: true,
        failureCode: RowerConnectionFailureCode.none,
      ),
    );
  }

  /// Resets the current workout session on the monitor and telemetry stream.
  Future<void> resetSession() async {
    await _activeRepository.resetSession();
    telemetryNotifier.value = RowerTelemetry.empty;
  }

  void clearLogs() {
    logNotifier.value = const [];
  }

  void _bindRepository(RowerRepository repo) {
    _statusSub?.cancel();
    _telemetrySub?.cancel();
    _logSub?.cancel();

    _statusSub = repo.statusStream.listen((status) {
      emit(
        state.copyWith(
          status: status,
          failureCode: repo.lastFailureCode,
          clearActiveDevice: status == RowerConnectionStatus.disconnected,
        ),
      );
    });

    _telemetrySub = repo.telemetryStream.listen((telemetry) {
      telemetryNotifier.value = telemetry;
    });

    _logSub = repo.logStream.listen((entry) {
      final next = List<RowerLogEntry>.from(logNotifier.value)..add(entry);
      if (next.length > _maxLogEntries) {
        next.removeRange(0, next.length - _maxLogEntries);
      }
      logNotifier.value = List<RowerLogEntry>.unmodifiable(next);
    });
  }

  @override
  Future<void> close() async {
    await _statusSub?.cancel();
    await _telemetrySub?.cancel();
    await _logSub?.cancel();
    telemetryNotifier.dispose();
    logNotifier.dispose();
    await _usbRepository.dispose();
    await _mockRepository.dispose();
    return super.close();
  }
}
