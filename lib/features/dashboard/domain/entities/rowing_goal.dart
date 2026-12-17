import 'package:equatable/equatable.dart';

/// Metric tracked by a rower's goal.
enum GoalMetric {
  meters,
  calories,
  sessions,
  minutes,
}

/// Pure domain entity representing a user's rowing goal.
class RowingGoal extends Equatable {
  const RowingGoal({
    required this.id,
    required this.title,
    required this.targetValue,
    required this.currentValue,
    required this.metric,
    this.isCompleted = false,
    this.dueDate,
  });

  final String id;
  final String title;
  final int targetValue;
  final int currentValue;
  final GoalMetric metric;
  final bool isCompleted;
  final DateTime? dueDate;

  /// Normalized completion ratio in `[0.0, 1.0]`.
  double get progress {
    if (targetValue <= 0) return 0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  RowingGoal copyWith({
    String? id,
    String? title,
    int? targetValue,
    int? currentValue,
    GoalMetric? metric,
    bool? isCompleted,
    DateTime? dueDate,
  }) {
    return RowingGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      metric: metric ?? this.metric,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        targetValue,
        currentValue,
        metric,
        isCompleted,
        dueDate,
      ];
}
