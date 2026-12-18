import 'package:equatable/equatable.dart';

/// Direction of a diagnostic serial frame or lifecycle note.
enum RowerLogDirection {
  tx,
  rx,
  info,
}

/// Diagnostic log entry for comparing live serial frames and parsed output.
class RowerLogEntry extends Equatable {
  const RowerLogEntry({
    required this.timestamp,
    required this.direction,
    required this.message,
  });

  final DateTime timestamp;
  final RowerLogDirection direction;
  final String message;

  @override
  List<Object?> get props => [timestamp, direction, message];
}
