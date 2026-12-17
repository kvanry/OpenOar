import 'package:equatable/equatable.dart';

/// Category of rowing workout session.
enum WorkoutType {
  freeRow,
  game,
  interval,
  pulse,
}

/// Pure domain entity representing a completed rowing session.
class WorkoutSession extends Equatable {
  const WorkoutSession({
    required this.id,
    required this.performedAt,
    required this.distanceMeters,
    required this.calories,
    required this.durationSeconds,
    required this.averageSplitSeconds,
    required this.averageSpm,
    required this.workoutType,
  });

  final String id;
  final DateTime performedAt;
  final int distanceMeters;
  final int calories;
  final int durationSeconds;
  final double averageSplitSeconds;
  final int averageSpm;
  final WorkoutType workoutType;

  @override
  List<Object?> get props => [
        id,
        performedAt,
        distanceMeters,
        calories,
        durationSeconds,
        averageSplitSeconds,
        averageSpm,
        workoutType,
      ];
}
