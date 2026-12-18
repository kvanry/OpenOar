import 'package:equatable/equatable.dart';

/// Represents a discoverable rowing machine (physical USB or mock simulator).
class RowerDeviceInfo extends Equatable {
  const RowerDeviceInfo({
    required this.id,
    required this.name,
    this.vendorId,
    this.productId,
    this.isMock = false,
  });

  static const RowerDeviceInfo mockSimulator = RowerDeviceInfo(
    id: 'mock-waterrower-s4',
    name: 'WaterRower S4 Simulator',
    isMock: true,
  );

  final String id;
  final String name;
  final int? vendorId;
  final int? productId;
  final bool isMock;

  /// Whether this device matches the WaterRower S4/S5 USB-CDC VID/PID.
  bool get isWaterRowerS4 => vendorId == 0x04D8 && productId == 0x000A;

  @override
  List<Object?> get props => [id, name, vendorId, productId, isMock];
}
