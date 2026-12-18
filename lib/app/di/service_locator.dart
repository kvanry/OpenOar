import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/data/datasources/profile_local_store.dart';
import 'package:open_oar/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:open_oar/features/auth/domain/repositories/auth_repository.dart';
import 'package:open_oar/features/dashboard/application/dashboard_cubit.dart';
import 'package:open_oar/features/dashboard/data/repositories/firestore_dashboard_repository.dart';
import 'package:open_oar/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_cubit.dart';
import 'package:open_oar/features/rower_connection/data/repositories/mock_rower_repository.dart';
import 'package:open_oar/features/rower_connection/data/repositories/usb_rower_repository.dart';
import 'package:open_oar/features/rower_connection/domain/repositories/rower_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight dependency injection container for Open Oar.
class ServiceLocator {
  ServiceLocator._({
    required this.authRepository,
    required this.dashboardRepository,
    required this.usbRowerRepository,
    required this.mockRowerRepository,
  });

  final AuthRepository authRepository;
  final DashboardRepository dashboardRepository;
  final RowerRepository usbRowerRepository;
  final RowerRepository mockRowerRepository;

  static Future<ServiceLocator> create() async {
    final preferences = await SharedPreferences.getInstance();
    const secureStorage = FlutterSecureStorage();
    final localStore = SecureProfileLocalStore(
      secureStorage: secureStorage,
      preferences: preferences,
    );
    final authRepository = FirebaseAuthRepository(localStore: localStore);
    final dashboardRepository = FirestoreDashboardRepository();
    final usbRowerRepository = UsbRowerRepository();
    final mockRowerRepository = MockRowerRepository();

    return ServiceLocator._(
      authRepository: authRepository,
      dashboardRepository: dashboardRepository,
      usbRowerRepository: usbRowerRepository,
      mockRowerRepository: mockRowerRepository,
    );
  }

  AuthCubit createAuthCubit() {
    return AuthCubit(authRepository: authRepository);
  }

  DashboardCubit createDashboardCubit() {
    return DashboardCubit(dashboardRepository: dashboardRepository);
  }

  RowerConnectionCubit createRowerConnectionCubit() {
    return RowerConnectionCubit(
      usbRepository: usbRowerRepository,
      mockRepository: mockRowerRepository,
    );
  }
}
