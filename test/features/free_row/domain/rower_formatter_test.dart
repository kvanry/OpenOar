import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/features/free_row/domain/rower_formatter.dart';

void main() {
  group('RowerFormatter', () {
    test('formatSplit500m formats valid splits and stationary fallback', () {
      expect(RowerFormatter.formatSplit500m(null), '--:--.-');
      expect(RowerFormatter.formatSplit500m(0), '--:--.-');
      expect(RowerFormatter.formatSplit500m(125.0), '2:05.0');
      expect(RowerFormatter.formatSplit500m(119.96), '2:00.0');
    });

    test('formatDuration formats mm:ss and h:mm:ss', () {
      expect(RowerFormatter.formatDuration(Duration.zero), '00:00');
      expect(
        RowerFormatter.formatDuration(const Duration(minutes: 4, seconds: 7)),
        '04:07',
      );
      expect(
        RowerFormatter.formatDuration(
          const Duration(hours: 1, minutes: 2, seconds: 3),
        ),
        '1:02:03',
      );
    });
  });
}
