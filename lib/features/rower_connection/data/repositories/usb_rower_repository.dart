import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:open_oar/features/rower_connection/data/isolates/waterrower_parser_isolate.dart';
import 'package:open_oar/features/rower_connection/data/protocol/waterrower_s4_protocol.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_log_entry.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';
import 'package:open_oar/features/rower_connection/domain/repositories/rower_repository.dart';
import 'package:usb_serial/usb_serial.dart';

/// USB Serial implementation of [RowerRepository] for WaterRower S4/S5 on Android.
///
/// Serial framing, protocol decoding, and telemetry accumulation run on a
/// dedicated background [WaterRowerParserIsolate] to keep the UI isolate at 60/120 FPS.
class UsbRowerRepository implements RowerRepository {
  UsbRowerRepository();

  final _statusController = StreamController<RowerConnectionStatus>.broadcast();
  final _telemetryController = StreamController<RowerTelemetry>.broadcast();
  final _logController = StreamController<RowerLogEntry>.broadcast();

  RowerConnectionStatus _currentStatus = RowerConnectionStatus.disconnected;
  RowerTelemetry _currentTelemetry = RowerTelemetry.empty;
  RowerConnectionFailureCode _lastFailureCode = RowerConnectionFailureCode.none;

  UsbPort? _port;
  int? _connectedDeviceId;
  WaterRowerParserIsolate? _parserIsolate;
  StreamSubscription<Uint8List>? _inputSubscription;
  StreamSubscription<ParserIsolateEvent>? _parserSubscription;
  StreamSubscription<UsbEvent>? _usbEventSubscription;
  Timer? _pollTimer;
  int _pollIndex = 0;
  bool _handshakeAcked = false;
  bool _pendingReset = false;
  DateTime? _connectedAt;
  DateTime? _suppressPollUntil;
  bool _disposed = false;

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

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
    if (!_isAndroid) {
      _lastFailureCode = RowerConnectionFailureCode.unsupportedPlatform;
      _emitLog(
        RowerLogDirection.info,
        'USB Host scan skipped: physical USB Serial requires Android.',
      );
      return const [];
    }

    _emitStatus(RowerConnectionStatus.scanning);
    try {
      final devices = await UsbSerial.listDevices();
      final mapped = devices
          .map(
            (d) => RowerDeviceInfo(
              id: (d.deviceId ?? d.hashCode).toString(),
              name: d.productName ?? d.manufacturerName ?? 'USB Serial Device',
              vendorId: d.vid,
              productId: d.pid,
            ),
          )
          .toList(growable: false);

      _emitLog(
        RowerLogDirection.info,
        'Scanned USB bus: found ${mapped.length} device(s).',
      );
      _lastFailureCode = mapped.isEmpty
          ? RowerConnectionFailureCode.noDevicesFound
          : RowerConnectionFailureCode.none;
      _emitStatus(RowerConnectionStatus.disconnected);
      return mapped;
    } catch (error) {
      _lastFailureCode = RowerConnectionFailureCode.unexpected;
      _emitLog(RowerLogDirection.info, 'USB scan failed: $error');
      _emitStatus(RowerConnectionStatus.error);
      return const [];
    }
  }

  @override
  Future<void> connect(RowerDeviceInfo device) async {
    if (!_isAndroid) {
      _lastFailureCode = RowerConnectionFailureCode.unsupportedPlatform;
      _emitStatus(RowerConnectionStatus.error);
      return;
    }

    await disconnect();
    _lastFailureCode = RowerConnectionFailureCode.none;
    _emitStatus(RowerConnectionStatus.connecting);

    try {
      final devices = await UsbSerial.listDevices();
      UsbDevice? target;
      for (final candidate in devices) {
        final candidateId = (candidate.deviceId ?? candidate.hashCode).toString();
        if (candidateId == device.id) {
          target = candidate;
          break;
        }
      }

      if (target == null) {
        _lastFailureCode = RowerConnectionFailureCode.noDevicesFound;
        _emitLog(RowerLogDirection.info, 'Selected USB device not found.');
        _emitStatus(RowerConnectionStatus.error);
        return;
      }

      final port = await target.create();
      if (port == null) {
        _lastFailureCode = RowerConnectionFailureCode.permissionDenied;
        _emitLog(
          RowerLogDirection.info,
          'USB permission denied or driver unavailable for ${device.name}.',
        );
        _emitStatus(RowerConnectionStatus.permissionDenied);
        return;
      }

      final opened = await port.open();
      if (!opened) {
        _lastFailureCode = RowerConnectionFailureCode.portOpenFailed;
        _emitLog(RowerLogDirection.info, 'Failed to open USB serial port.');
        _emitStatus(RowerConnectionStatus.error);
        return;
      }

      await port.setDTR(true);
      await port.setRTS(true);
      await port.setPortParameters(
        WaterRowerS4Protocol.baudRate,
        WaterRowerS4Protocol.dataBits,
        WaterRowerS4Protocol.stopBits,
        WaterRowerS4Protocol.parityNone,
      );

      final parserIsolate = await WaterRowerParserIsolate.spawn();

      _port = port;
      _connectedDeviceId = target.deviceId;
      _parserIsolate = parserIsolate;

      _parserSubscription = parserIsolate.events.listen(_handleParserEvent);
      _inputSubscription = port.inputStream?.listen(
        parserIsolate.feedBytes,
        onError: (Object error) {
          _emitLog(RowerLogDirection.info, 'USB read error: $error');
          unawaited(_handleUnexpectedDetach());
        },
        onDone: () {
          _emitLog(RowerLogDirection.info, 'USB input stream closed.');
          unawaited(_handleUnexpectedDetach());
        },
      );

      _usbEventSubscription = UsbSerial.usbEventStream?.listen((event) {
        if (event.event == UsbEvent.ACTION_USB_DETACHED &&
            event.device?.deviceId == _connectedDeviceId) {
          _emitLog(RowerLogDirection.info, 'USB device detached.');
          unawaited(_handleUnexpectedDetach());
        }
      });

      _emitStatus(RowerConnectionStatus.connected);
      _emitLog(
        RowerLogDirection.info,
        'Connected to ${device.name} at ${WaterRowerS4Protocol.baudRate} baud.',
      );

      // Initialize WaterRower S4 USB session.
      _handshakeAcked = false;
      _pendingReset = false;
      _connectedAt = DateTime.now();
      _suppressPollUntil = null;
      await _writeCommand(WaterRowerS4Protocol.cmdUsbInit, 'USB');

      // Start 20 Hz round-robin register polling (~2 full cycles/sec).
      _pollIndex = 0;
      _pollTimer = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => unawaited(_sendNextPollCommand()),
      );
    } on PlatformException catch (e) {
      final isPerm = e.code.toLowerCase().contains('permission');
      _lastFailureCode = isPerm
          ? RowerConnectionFailureCode.permissionDenied
          : RowerConnectionFailureCode.portOpenFailed;
      _emitLog(RowerLogDirection.info, 'USB platform error: ${e.message}');
      _emitStatus(
        isPerm
            ? RowerConnectionStatus.permissionDenied
            : RowerConnectionStatus.error,
      );
      await _cleanupHardware();
    } catch (error) {
      _lastFailureCode = RowerConnectionFailureCode.unexpected;
      _emitLog(RowerLogDirection.info, 'Unexpected USB error: $error');
      _emitStatus(RowerConnectionStatus.error);
      await _cleanupHardware();
    }
  }

  @override
  Future<void> disconnect() async {
    if (_port != null) {
      try {
        await _writeCommand(WaterRowerS4Protocol.cmdExit, 'EXIT');
      } catch (_) {
        // Ignore write errors during teardown.
      }
    }
    await _cleanupHardware();
    _emitStatus(RowerConnectionStatus.disconnected);
  }

  @override
  Future<void> resetSession() async {
    _parserIsolate?.resetMetrics();
    _currentTelemetry = RowerTelemetry.empty;
    if (!_telemetryController.isClosed) {
      _telemetryController.add(_currentTelemetry);
    }
    if (_port != null) {
      if (_handshakeAcked) {
        await _sendResetCommand();
      } else {
        // Defer RESET until the S4 acknowledges USB mode (_WR_).
        _pendingReset = true;
      }
    }
  }

  Future<void> _sendResetCommand() async {
    _suppressPollUntil = DateTime.now().add(const Duration(milliseconds: 300));
    await _writeCommand(WaterRowerS4Protocol.cmdReset, 'RESET');
    _parserIsolate?.resetMetrics();
    _currentTelemetry = RowerTelemetry.empty;
    if (!_telemetryController.isClosed) {
      _telemetryController.add(_currentTelemetry);
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _cleanupHardware();
    await _statusController.close();
    await _telemetryController.close();
    await _logController.close();
  }

  Future<void> _sendNextPollCommand() async {
    if (_port == null) return;
    final now = DateTime.now();
    if (!_handshakeAcked) {
      final connectedAt = _connectedAt;
      if (connectedAt != null &&
          now.difference(connectedAt) < const Duration(milliseconds: 1000)) {
        return;
      }
      // Fallback if _WR_ was not received within 1s (e.g. already in USB mode).
      _handshakeAcked = true;
      if (_pendingReset) {
        _pendingReset = false;
        await _sendResetCommand();
        return;
      }
    }
    final suppressUntil = _suppressPollUntil;
    if (suppressUntil != null && now.isBefore(suppressUntil)) {
      return;
    }
    final commands = WaterRowerS4Protocol.pollCommands;
    final labels = WaterRowerS4Protocol.pollCommandLabels;
    final index = _pollIndex % commands.length;
    _pollIndex++;
    await _writeCommand(commands[index], labels[index]);
  }

  Future<void> _writeCommand(Uint8List bytes, String label) async {
    final port = _port;
    if (port == null) return;
    try {
      await port.write(bytes);
      _emitLog(RowerLogDirection.tx, label);
    } catch (error) {
      _emitLog(RowerLogDirection.info, 'USB write error ($label): $error');
    }
  }

  void _handleParserEvent(ParserIsolateEvent event) {
    switch (event) {
      case ParserHandshakeAckedEvent():
        _handshakeAcked = true;
        _emitLog(RowerLogDirection.info, 'WaterRower S4 handshake (_WR_) ACKed.');
        if (_pendingReset) {
          _pendingReset = false;
          unawaited(_sendResetCommand());
        }
      case ParserRawFrameEvent(:final frame):
        _emitLog(RowerLogDirection.rx, frame);
      case ParserTelemetryEvent(:final telemetry):
        final suppressUntil = _suppressPollUntil;
        if (suppressUntil != null && DateTime.now().isBefore(suppressUntil)) {
          // Discard stale pre-reset frames while the S4 processes RESET.
          return;
        }
        _currentTelemetry = telemetry;
        if (!_telemetryController.isClosed) {
          _telemetryController.add(telemetry);
        }
    }
  }

  Future<void> _handleUnexpectedDetach() async {
    if (_currentStatus == RowerConnectionStatus.disconnected) return;
    _lastFailureCode = RowerConnectionFailureCode.deviceDetached;
    await _cleanupHardware();
    _emitStatus(RowerConnectionStatus.disconnected);
  }

  Future<void> _cleanupHardware() async {
    _pollTimer?.cancel();
    _pollTimer = null;
    _handshakeAcked = false;
    _pendingReset = false;
    _connectedAt = null;
    _suppressPollUntil = null;

    await _usbEventSubscription?.cancel();
    _usbEventSubscription = null;

    await _inputSubscription?.cancel();
    _inputSubscription = null;

    await _parserSubscription?.cancel();
    _parserSubscription = null;

    await _parserIsolate?.dispose();
    _parserIsolate = null;

    final port = _port;
    _port = null;
    _connectedDeviceId = null;
    if (port != null) {
      try {
        await port.close();
      } catch (_) {
        // Ignore close failures on detached ports.
      }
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
