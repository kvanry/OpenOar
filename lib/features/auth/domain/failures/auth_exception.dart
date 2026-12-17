/// Categorized authentication failures independent of Firebase/Google SDKs.
enum AuthErrorCode {
  cancelled,
  firebaseNotConfigured,
  networkError,
  profileNotFound,
  unknown,
}

/// Domain exception thrown by [AuthRepository] implementations.
class AuthException implements Exception {
  const AuthException(this.code, this.message);

  final AuthErrorCode code;
  final String message;

  @override
  String toString() => 'AuthException($code): $message';
}
