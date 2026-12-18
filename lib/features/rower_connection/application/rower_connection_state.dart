import 'package:equatable/equatable.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';

/// Low-frequency UI state for USB Serial / Simulator rower connection.
class RowerConnectionState extends Equatable {
  const RowerConnectionState({
    this.status = RowerConnectionStatus.disconnected,
    this.devices = const [],
    this.activeDevice,
    this.failureCode = RowerConnectionFailureCode.none,
    this.isMockMode = false,
  });

  final RowerConnectionStatus status;
  final List<RowerDeviceInfo> devices;
  final RowerDeviceInfo? activeDevice;
  final RowerConnectionFailureCode failureCode;
  final bool isMockMode;

  bool get isConnected => status == RowerConnectionStatus.connected;

  RowerConnectionState copyWith({
    RowerConnectionStatus? status,
    List<RowerDeviceInfo>? devices,
    RowerDeviceInfo? activeDevice,
    bool clearActiveDevice = false,
    RowerConnectionFailureCode? failureCode,
    bool? isMockMode,
  }) {
    return RowerConnectionState(
      status: status ?? this.status,
      devices: devices ?? this.devices,
      activeDevice:
          clearActiveDevice ? null : (activeDevice ?? this.activeDevice),
      failureCode: failureCode ?? this.failureCode,
      isMockMode: isMockMode ?? this.isMockMode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        devices,
        activeDevice,
        failureCode,
        isMockMode,
      ];
}
