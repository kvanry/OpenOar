import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_log_entry.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';

/// Hardware-agnostic contract for connecting to a rower and streaming telemetry.
abstract class RowerRepository {
  Stream<RowerConnectionStatus> get statusStream;
  Stream<RowerTelemetry> get telemetryStream;
  Stream<RowerLogEntry> get logStream;

  RowerConnectionStatus get currentStatus;
  RowerTelemetry get currentTelemetry;
  RowerConnectionFailureCode get lastFailureCode;

  Future<List<RowerDeviceInfo>> scanDevices();
  Future<void> connect(RowerDeviceInfo device);
  Future<void> disconnect();
  Future<void> resetSession();
  Future<void> dispose();
}
