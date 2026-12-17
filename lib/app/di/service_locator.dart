import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/data/datasources/profile_local_store.dart';
import 'package:open_oar/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:open_oar/features/auth/domain/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight dependency injection container for Open Oar.
class ServiceLocator {
  ServiceLocator._({
    required this.authRepository,
  });

  final AuthRepository authRepository;

  static Future<ServiceLocator> create() async {
    final preferences = await SharedPreferences.getInstance();
    const secureStorage = FlutterSecureStorage();
    final localStore = SecureProfileLocalStore(
      secureStorage: secureStorage,
      preferences: preferences,
    );
    final authRepository = FirebaseAuthRepository(localStore: localStore);

    return ServiceLocator._(authRepository: authRepository);
  }

  AuthCubit createAuthCubit() {
    return AuthCubit(authRepository: authRepository);
  }
}
