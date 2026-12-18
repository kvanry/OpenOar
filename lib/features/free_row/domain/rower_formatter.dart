/// Pure Dart formatters for Ergatta-comparable rowing telemetry values.
class RowerFormatter {
  RowerFormatter._();

  /// Formats a 500m split time in seconds as `M:SS.d` (e.g., `2:04.3`),
  /// or `--:--.-` when stationary.
  static String formatSplit500m(double? splitSeconds) {
    if (splitSeconds == null ||
        splitSeconds.isNaN ||
        splitSeconds.isInfinite ||
        splitSeconds <= 0 ||
        splitSeconds > 3599) {
      return '--:--.-';
    }
    final tenthsTotal = (splitSeconds * 10).round();
    final tenths = tenthsTotal % 10;
    final totalSeconds = tenthsTotal ~/ 10;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}.$tenths';
  }

  /// Formats workout duration as `MM:SS` (or `H:MM:SS` when >= 1 hour).
  static String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }
}
