/// Hardware/simulator connection lifecycle status.
enum RowerConnectionStatus {
  disconnected,
  scanning,
  connecting,
  connected,
  permissionDenied,
  error,
}

/// Typed failure codes mapped to localized messages in presentation.
enum RowerConnectionFailureCode {
  none,
  noDevicesFound,
  permissionDenied,
  portOpenFailed,
  deviceDetached,
  unsupportedPlatform,
  unexpected,
}
