import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:open_oar/features/rower_connection/data/protocol/waterrower_s4_protocol.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';

/// Message types sent from the background parser Isolate to the main Isolate.
sealed class ParserIsolateEvent {
  const ParserIsolateEvent();
}

final class ParserHandshakeAckedEvent extends ParserIsolateEvent {
  const ParserHandshakeAckedEvent();
}

final class ParserTelemetryEvent extends ParserIsolateEvent {
  const ParserTelemetryEvent(this.telemetry);
  final RowerTelemetry telemetry;
}

final class ParserRawFrameEvent extends ParserIsolateEvent {
  const ParserRawFrameEvent(this.frame);
  final String frame;
}

/// Manages a dedicated background [Isolate] for WaterRower S4 frame buffering,
/// protocol decoding, and throttled telemetry emission.
class WaterRowerParserIsolate {
  WaterRowerParserIsolate._(
    this._isolate,
    this._commandPort,
    this._receivePort,
    this._events,
  );

  final Isolate _isolate;
  final SendPort _commandPort;
  final ReceivePort _receivePort;
  final Stream<ParserIsolateEvent> _events;
  bool _disposed = false;

  Stream<ParserIsolateEvent> get events => _events;

  /// Spawns the background parser Isolate and waits for its [SendPort].
  static Future<WaterRowerParserIsolate> spawn() async {
    final receivePort = ReceivePort();
    final readyCompleter = Completer<SendPort>();
    final eventController = StreamController<ParserIsolateEvent>.broadcast();

    receivePort.listen((message) {
      if (message is SendPort) {
        if (!readyCompleter.isCompleted) {
          readyCompleter.complete(message);
        }
      } else if (message is ParserIsolateEvent) {
        if (!eventController.isClosed) {
          eventController.add(message);
        }
      }
    });

    final isolate = await Isolate.spawn<SendPort>(
      _isolateEntryPoint,
      receivePort.sendPort,
      debugName: 'WaterRowerParserIsolate',
    );

    final commandPort = await readyCompleter.future;

    return WaterRowerParserIsolate._(
      isolate,
      commandPort,
      receivePort,
      eventController.stream,
    );
  }

  /// Transfers a raw [Uint8List] chunk to the background Isolate for parsing.
  void feedBytes(Uint8List chunk) {
    if (_disposed) return;
    _commandPort.send(TransferableTypedData.fromList([chunk]));
  }

  /// Resets the parser's accumulated metrics.
  void resetMetrics() {
    if (_disposed) return;
    _commandPort.send(_IsolateControl.reset);
  }

  /// Cleanly shuts down the background Isolate and closes ports.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _commandPort.send(_IsolateControl.stop);
    _receivePort.close();
    _isolate.kill(priority: Isolate.immediate);
  }
}

enum _IsolateControl { reset, stop }

void _isolateEntryPoint(SendPort mainPort) {
  final commandPort = ReceivePort();
  mainPort.send(commandPort.sendPort);

  final parser = WaterRowerS4Parser();
  var handshakeNotified = false;
  var lastEmitMs = 0;
  StrokePhase? lastPhase;

  commandPort.listen((message) {
    if (message == _IsolateControl.stop) {
      commandPort.close();
      return;
    }
    if (message == _IsolateControl.reset) {
      lastEmitMs = 0;
      lastPhase = null;
      parser.resetMetrics();
      mainPort.send(ParserTelemetryEvent(parser.buildSnapshot()));
      return;
    }
    if (message is TransferableTypedData) {
      final chunk = message.materialize().asUint8List();
      final updated = parser.feedBytes(
        chunk,
        onFrame: (frame) {
          mainPort.send(ParserRawFrameEvent(frame));
        },
      );

      if (parser.handshakeAcked && !handshakeNotified) {
        handshakeNotified = true;
        mainPort.send(const ParserHandshakeAckedEvent());
      }

      if (updated) {
        final snapshot = parser.buildSnapshot();
        final nowMs = snapshot.timestamp.millisecondsSinceEpoch;
        final phaseChanged = snapshot.strokePhase != lastPhase;
        // Throttle steady-state telemetry to ~25 Hz (40 ms), but emit
        // immediately on stroke catch/finish transitions for crisp 60/120 FPS HUDs.
        if (phaseChanged || (nowMs - lastEmitMs) >= 40) {
          lastEmitMs = nowMs;
          lastPhase = snapshot.strokePhase;
          mainPort.send(ParserTelemetryEvent(snapshot));
        }
      }
    }
  });
}
