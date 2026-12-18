import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/features/rower_connection/data/protocol/waterrower_s4_protocol.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';

Uint8List _bytes(String ascii) => Uint8List.fromList(ascii.codeUnits);

void main() {
  group('WaterRowerS4Parser', () {
    late WaterRowerS4Parser parser;

    setUp(() {
      parser = WaterRowerS4Parser();
    });

    test('parses _WR_ handshake and SS/SE stroke phase events', () {
      expect(parser.handshakeAcked, isFalse);

      parser.feedBytes(_bytes('_WR_\r\n'));
      expect(parser.handshakeAcked, isTrue);

      parser.feedBytes(_bytes('SS\r\n'));
      expect(parser.buildSnapshot().strokePhase, StrokePhase.drive);

      parser.feedBytes(_bytes('SE\r\n'));
      expect(parser.buildSnapshot().strokePhase, StrokePhase.recovery);
    });

    test('parses full S4 register telemetry frames', () {
      final frames = <String>[];
      parser.feedBytes(
        _bytes(
          'SS\r\n'
          'IDD05704D2\r\n' // 1234 m
          'IDD1490190\r\n' // 400 cm/s -> 4.00 m/s -> 125.0s / 500m
          'IDS1A91A\r\n' // 26 SPM
          'IDD140002A\r\n' // 42 strokes
          'IDD08800C8\r\n' // 200 W
          'IDD08A0032\r\n' // 50 kcal
          'IDS1A092\r\n', // 146 BPM
        ),
        onFrame: frames.add,
      );

      final t = parser.buildSnapshot();
      expect(t.distanceMeters, 1234);
      expect(t.speedMetersPerSec, closeTo(4.0, 0.001));
      expect(t.split500mSeconds, closeTo(125.0, 0.001));
      expect(t.strokeRateSpm, 26);
      expect(t.totalStrokes, 42);
      expect(t.watts, 200);
      expect(t.calories, 50);
      expect(t.elapsed, greaterThanOrEqualTo(Duration.zero));
      expect(t.heartRateBpm, 146);
      expect(t.rawFrameCount, 8);
      expect(frames.length, 8);
    });

    test('derives speed from watts when S4 speed register is implausible', () {
      parser.feedBytes(
        _bytes(
          'IDS1A918\r\n' // 24 SPM
          'IDD149FFFF\r\n' // implausible 655.35 m/s
          'IDD08800B4\r\n', // 180 W -> (180 / 2.8)^(1/3) ~= 4.006 m/s
        ),
      );

      final t = parser.buildSnapshot();
      expect(t.speedMetersPerSec, closeTo(4.006, 0.01));
    });

    test('zeros speed, watts, and split when stroke rate drops to 0 SPM', () {
      parser.feedBytes(
        _bytes(
          'SS\r\n'
          'IDS1A91A\r\n' // 26 SPM
          'IDD1490119\r\n' // 281 cm/s -> 2.81 m/s
          'IDD088003E\r\n', // 62 W
        ),
      );

      var t = parser.buildSnapshot();
      expect(t.strokeRateSpm, 26);
      expect(t.speedMetersPerSec, closeTo(2.81, 0.001));
      expect(t.split500mSeconds, isNotNull);

      // Stop rowing: S4 finishes stroke, SPM drops to 0, but S4 still reports
      // stale speed/watts registers on subsequent polls.
      parser.feedBytes(
        _bytes(
          'SE\r\n'
          'IDS1A900\r\n' // 0 SPM
          'IDD1490119\r\n' // stale 2.81 m/s
          'IDD088003E\r\n', // stale 62 W
        ),
      );

      t = parser.buildSnapshot();
      expect(t.strokeRateSpm, 0);
      expect(t.speedMetersPerSec, 0.0);
      expect(t.watts, 0);
      expect(t.split500mSeconds, isNull);
      expect(t.strokePhase, StrokePhase.idle);
    });

    test('handles split frames across multiple USB chunks', () {
      parser.feedBytes(_bytes('IDD05'));
      expect(parser.buildSnapshot().distanceMeters, 0);

      parser.feedBytes(_bytes('700FA\r\n'));
      expect(parser.buildSnapshot().distanceMeters, 250);
    });

    test('resynchronizes cleanly after corrupt or non-printable bytes', () {
      parser.feedBytes(
        Uint8List.fromList([...'GARB'.codeUnits, 0xFF, 0x00, 0x1B]),
      );
      parser.feedBytes(_bytes('IDD0570064\r\n'));

      expect(parser.buildSnapshot().distanceMeters, 100);
    });

    test('resetMetrics clears accumulated telemetry values', () {
      parser.feedBytes(_bytes('SS\r\nIDD0570100\r\nIDS1A918\r\n'));
      expect(parser.buildSnapshot().distanceMeters, 256);

      parser.resetMetrics();
      final t = parser.buildSnapshot();
      expect(t.distanceMeters, 0);
      expect(t.strokeRateSpm, 0);
      expect(t.strokePhase, StrokePhase.idle);
      expect(t.elapsed, Duration.zero);
    });
  });
}
