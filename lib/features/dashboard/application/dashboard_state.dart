import 'package:equatable/equatable.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';

/// Error codes emitted by [DashboardCubit] and mapped to localized UI copy.
enum DashboardErrorCode {
  loadFailed,
}

/// Immutable state hierarchy for the rower dashboard.
sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.snapshot,
  });

  final DashboardSnapshot snapshot;

  @override
  List<Object?> get props => [snapshot];
}

final class DashboardFailure extends DashboardState {
  const DashboardFailure({
    required this.errorCode,
  });

  final DashboardErrorCode errorCode;

  @override
  List<Object?> get props => [errorCode];
}
