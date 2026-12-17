import 'package:equatable/equatable.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';

/// Pure domain entity representing a scheduled workout item for today.
class DailyPlanItem extends Equatable {
  const DailyPlanItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.targetDistanceMeters,
    required this.targetDurationMinutes,
    required this.workoutType,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final int targetDistanceMeters;
  final int targetDurationMinutes;
  final WorkoutType workoutType;
  final bool isCompleted;

  DailyPlanItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? targetDistanceMeters,
    int? targetDurationMinutes,
    WorkoutType? workoutType,
    bool? isCompleted,
  }) {
    return DailyPlanItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      targetDistanceMeters: targetDistanceMeters ?? this.targetDistanceMeters,
      targetDurationMinutes:
          targetDurationMinutes ?? this.targetDurationMinutes,
      workoutType: workoutType ?? this.workoutType,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        targetDistanceMeters,
        targetDurationMinutes,
        workoutType,
        isCompleted,
      ];
}
