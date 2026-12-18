import 'dart:math' as math;
import 'dart:typed_data';

import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';

/// WaterRower S4 / S5 USB CDC-ACM serial protocol constants & zero-churn parser.
///
/// Reference: WaterRower S4/S5 USB Protocol Specification (Iss 1.04).
class WaterRowerS4Protocol {
  WaterRowerS4Protocol._();

  static const int baudRate = 115200;
  static const int dataBits = 8;
  static const int stopBits = 1;
  static const int parityNone = 0;

  /// WaterRower S4 Microchip USB-CDC Vendor & Product IDs.
  static const int waterRowerVendorId = 0x04D8;
  static const int waterRowerProductId = 0x000A;

  /// Pre-encoded ASCII commands (CR+LF terminated) to avoid allocations.
  static final Uint8List cmdUsbInit = Uint8List.fromList('USB\r\n'.codeUnits);
  static final Uint8List cmdExit = Uint8List.fromList('EXIT\r\n'.codeUnits);
  static final Uint8List cmdReset = Uint8List.fromList('RESET\r\n'.codeUnits);

  /// Polling sequence for core Free Row telemetry.
  static final List<Uint8List> pollCommands = [
    Uint8List.fromList('IRD057\r\n'.codeUnits), // Distance (m, 2 bytes)
    Uint8List.fromList('IRD149\r\n'.codeUnits), // Speed (cm/s, 2 bytes)
    Uint8List.fromList('IRS1A9\r\n'.codeUnits), // Stroke rate (SPM, 1 byte)
    Uint8List.fromList('IRD140\r\n'.codeUnits), // Total strokes (2 bytes)
    Uint8List.fromList('IRD088\r\n'.codeUnits), // Watts (2 bytes)
    Uint8List.fromList('IRD08A\r\n'.codeUnits), // Calories (kcal, 2 bytes)
    Uint8List.fromList('IRS1A0\r\n'.codeUnits), // Heart rate (BPM, 1 byte)
  ];

  static final List<String> pollCommandLabels = [
    'IRD057',
    'IRD149',
    'IRS1A9',
    'IRD140',
    'IRD088',
    'IRD08A',
    'IRS1A0',
  ];
}

/// Callback invoked for each complete ASCII frame decoded from the ring buffer.
typedef FrameCallback = void Function(String frameLabel);

/// Zero-churn frame buffer and WaterRower S4 protocol accumulator.
///
/// Designed to run inside a dedicated background [Isolate]. Incoming [Uint8List]
/// chunks are copied into a fixed 512-byte line buffer and parsed in-place
/// without allocating intermediate per-byte strings or lists.
class WaterRowerS4Parser {
  static const int _maxLineLength = 512;

  final Uint8List _lineBuffer = Uint8List(_maxLineLength);
  int _lineLength = 0;

  // Mutable accumulator state
  int _distanceMeters = 0;
  DateTime? _sessionStartedAt;
  int _strokeRateSpm = 0;
  int _totalStrokes = 0;
  double _speedMetersPerSec = 0;
  int _watts = 0;
  int _calories = 0;
  int? _heartRateBpm;
  StrokePhase _strokePhase = StrokePhase.idle;
  int _rawFrameCount = 0;
  bool _handshakeAcked = false;

  bool get handshakeAcked => _handshakeAcked;

  /// Feeds a raw byte chunk from USB Serial into the frame parser.
  ///
  /// Returns `true` if at least one frame updated telemetry.
  bool feedBytes(
    Uint8List chunk, {
    void Function(String asciiFrame)? onFrame,
  }) {
    var updated = false;
    for (var i = 0; i < chunk.length; i++) {
      final byte = chunk[i];
      if (byte == 0x0A /* \n */) {
        if (_lineLength > 0) {
          if (onFrame != null) {
            onFrame(String.fromCharCodes(_lineBuffer, 0, _lineLength));
          }
          if (_parseLine(_lineBuffer, _lineLength)) {
            updated = true;
          }
          _lineLength = 0;
        }
      } else if (byte == 0x0D /* \r */) {
        // Ignore CR; wait for LF (or if S4 sends CR-only, handle gracefully).
        continue;
      } else if (byte >= 0x20 && byte <= 0x7E) {
        if (_lineLength < _maxLineLength) {
          _lineBuffer[_lineLength++] = byte;
        } else {
          // Buffer overflow on corrupt stream: resynchronize cleanly.
          _lineLength = 0;
        }
      } else {
        // Non-printable noise byte: resynchronize line buffer.
        _lineLength = 0;
      }
    }
    return updated;
  }

  /// Resets all accumulated workout metrics.
  void resetMetrics() {
    _distanceMeters = 0;
    _sessionStartedAt = null;
    _strokeRateSpm = 0;
    _totalStrokes = 0;
    _speedMetersPerSec = 0;
    _watts = 0;
    _calories = 0;
    _heartRateBpm = null;
    _strokePhase = StrokePhase.idle;
  }

  /// Builds an immutable [RowerTelemetry] snapshot from current accumulator state.
  RowerTelemetry buildSnapshot({DateTime? timestamp}) {
    final now = timestamp ?? DateTime.now();
    final elapsed = _sessionStartedAt != null
        ? now.difference(_sessionStartedAt!)
        : Duration.zero;
    // When the S4 reports 0 SPM (and not actively in a drive stroke),
    // treat the rower as idle so stale S4 speed/watts registers don't linger
    // after stopping.
    final isIdle = _strokeRateSpm == 0 && _strokePhase != StrokePhase.drive;

    // Use S4 reported speed when in plausible rowing range (0..10 m/s),
    // otherwise derive from verified watts via P = 2.8 * v^3.
    final effectiveSpeed = isIdle
        ? 0.0
        : ((_speedMetersPerSec > 0.1 && _speedMetersPerSec <= 10.0)
            ? _speedMetersPerSec
            : (_watts > 0 ? math.pow(_watts / 2.8, 1 / 3).toDouble() : 0.0));
    final effectiveWatts = isIdle ? 0 : _watts;

    return RowerTelemetry(
      distanceMeters: _distanceMeters,
      elapsed: elapsed.isNegative ? Duration.zero : elapsed,
      strokeRateSpm: _strokeRateSpm,
      totalStrokes: _totalStrokes,
      speedMetersPerSec: effectiveSpeed,
      watts: effectiveWatts,
      calories: _calories,
      strokePhase: _strokePhase,
      heartRateBpm: _heartRateBpm,
      rawFrameCount: _rawFrameCount,
      timestamp: now,
    );
  }

  bool _parseLine(Uint8List buf, int len) {
    _rawFrameCount++;

    // 2-byte frames: SS (Stroke Start), SE (Stroke End), AK (Ack)
    if (len == 2) {
      final b0 = buf[0];
      final b1 = buf[1];
      if (b0 == 0x53 /* S */ && b1 == 0x53 /* S */) {
        _strokePhase = StrokePhase.drive;
        _sessionStartedAt ??= DateTime.now();
        return true;
      }
      if (b0 == 0x53 /* S */ && b1 == 0x45 /* E */) {
        _strokePhase = StrokePhase.recovery;
        return true;
      }
      return false;
    }

    // 4-byte frames: _WR_ (handshake), PING
    if (len == 4) {
      if (buf[0] == 0x5F /* _ */ &&
          buf[1] == 0x57 /* W */ &&
          buf[2] == 0x52 /* R */ &&
          buf[3] == 0x5F /* _ */) {
        _handshakeAcked = true;
        return true;
      }
      return false;
    }

    // Memory read responses:
    // IDS<3-hex-addr><2-hex-val> -> len 8
    // IDD<3-hex-addr><4-hex-val> -> len 10
    // IDT<3-hex-addr><6-hex-val> -> len 12
    if (len >= 8 && buf[0] == 0x49 /* I */ && buf[1] == 0x44 /* D */) {
      final kind = buf[2];
      final addr = _parseHexN(buf, 3, 3);
      if (addr < 0) return false;

      if (kind == 0x53 /* S */ && len == 8) {
        final val = _parseHexN(buf, 6, 2);
        if (val < 0) return false;
        return _applySingleByteRegister(addr, val);
      }
      if (kind == 0x44 /* D */ && len == 10) {
        final val = _parseHexN(buf, 6, 4);
        if (val < 0) return false;
        return _applyDoubleByteRegister(addr, val);
      }
      if (kind == 0x54 /* T */ && len == 12) {
        final val = _parseHexN(buf, 6, 6);
        if (val < 0) return false;
        return _applyTripleByteRegister(addr, val);
      }
    }

    return false;
  }

  bool _applySingleByteRegister(int addr, int val) {
    switch (addr) {
      case 0x1A9: // Stroke rate (SPM)
        _strokeRateSpm = val;
        if (val == 0) {
          _strokePhase = StrokePhase.idle;
        }
        return true;
      case 0x1A0: // Heart rate (BPM)
        _heartRateBpm = val > 0 ? val : null;
        return true;
      default:
        return false;
    }
  }

  bool _applyDoubleByteRegister(int addr, int val) {
    switch (addr) {
      case 0x057: // Total distance (meters)
        _distanceMeters = val;
        return true;
      case 0x140: // Total strokes
        _totalStrokes = val;
        if (val > 0) {
          _sessionStartedAt ??= DateTime.now();
        }
        return true;
      case 0x149: // Instantaneous speed (cm/s -> m/s)
        _speedMetersPerSec = val / 100.0;
        return true;
      case 0x088: // Instantaneous power (watts)
        _watts = val;
        if (val > 0) {
          _sessionStartedAt ??= DateTime.now();
        }
        return true;
      case 0x08A: // Total calories (kcal)
        _calories = val;
        return true;
      default:
        return false;
    }
  }

  bool _applyTripleByteRegister(int addr, int val) {
    return false;
  }

  /// Parses [count] ASCII hex characters starting at [offset] without allocating.
  /// Returns `-1` on any non-hex character.
  int _parseHexN(Uint8List buf, int offset, int count) {
    var result = 0;
    for (var i = 0; i < count; i++) {
      final c = buf[offset + i];
      final int digit;
      if (c >= 0x30 && c <= 0x39) {
        digit = c - 0x30;
      } else if (c >= 0x41 && c <= 0x46) {
        digit = c - 0x41 + 10;
      } else if (c >= 0x61 && c <= 0x66) {
        digit = c - 0x61 + 10;
      } else {
        return -1;
      }
      result = (result << 4) | digit;
    }
    return result;
  }
}
