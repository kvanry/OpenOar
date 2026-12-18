import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_cubit.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_state.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_log_entry.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_telemetry.dart';
import 'package:open_oar/features/rower_connection/domain/repositories/rower_repository.dart';

class _MockRowerRepository extends Mock implements RowerRepository {}

void main() {
  late _MockRowerRepository usbRepo;
  late _MockRowerRepository mockRepo;
  late StreamController<RowerConnectionStatus> usbStatusCtrl;
  late StreamController<RowerTelemetry> usbTelemetryCtrl;
  late StreamController<RowerLogEntry> usbLogCtrl;
  late StreamController<RowerConnectionStatus> mockStatusCtrl;
  late StreamController<RowerTelemetry> mockTelemetryCtrl;
  late StreamController<RowerLogEntry> mockLogCtrl;

  const usbDevice = RowerDeviceInfo(
    id: '1',
    name: 'WaterRower S4',
    vendorId: 0x04D8,
    productId: 0x000A,
  );

  setUpAll(() {
    registerFallbackValue(RowerDeviceInfo.mockSimulator);
  });

  setUp(() {
    usbRepo = _MockRowerRepository();
    mockRepo = _MockRowerRepository();
    usbStatusCtrl = StreamController<RowerConnectionStatus>.broadcast();
    usbTelemetryCtrl = StreamController<RowerTelemetry>.broadcast();
    usbLogCtrl = StreamController<RowerLogEntry>.broadcast();
    mockStatusCtrl = StreamController<RowerConnectionStatus>.broadcast();
    mockTelemetryCtrl = StreamController<RowerTelemetry>.broadcast();
    mockLogCtrl = StreamController<RowerLogEntry>.broadcast();

    when(() => usbRepo.statusStream).thenAnswer((_) => usbStatusCtrl.stream);
    when(() => usbRepo.telemetryStream)
        .thenAnswer((_) => usbTelemetryCtrl.stream);
    when(() => usbRepo.logStream).thenAnswer((_) => usbLogCtrl.stream);
    when(() => usbRepo.currentStatus)
        .thenReturn(RowerConnectionStatus.disconnected);
    when(() => usbRepo.lastFailureCode)
        .thenReturn(RowerConnectionFailureCode.none);
    when(() => usbRepo.disconnect()).thenAnswer((_) async {});
    when(() => usbRepo.dispose()).thenAnswer((_) async {});

    when(() => mockRepo.statusStream).thenAnswer((_) => mockStatusCtrl.stream);
    when(() => mockRepo.telemetryStream)
        .thenAnswer((_) => mockTelemetryCtrl.stream);
    when(() => mockRepo.logStream).thenAnswer((_) => mockLogCtrl.stream);
    when(() => mockRepo.currentStatus)
        .thenReturn(RowerConnectionStatus.disconnected);
    when(() => mockRepo.lastFailureCode)
        .thenReturn(RowerConnectionFailureCode.none);
    when(() => mockRepo.disconnect()).thenAnswer((_) async {});
    when(() => mockRepo.resetSession()).thenAnswer((_) async {});
    when(() => mockRepo.dispose()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await usbStatusCtrl.close();
    await usbTelemetryCtrl.close();
    await usbLogCtrl.close();
    await mockStatusCtrl.close();
    await mockTelemetryCtrl.close();
    await mockLogCtrl.close();
  });

  group('RowerConnectionCubit', () {
    blocTest<RowerConnectionCubit, RowerConnectionState>(
      'scanUsbDevices emits scanning then discovered devices',
      build: () {
        when(() => usbRepo.scanDevices())
            .thenAnswer((_) async => const [usbDevice]);
        return RowerConnectionCubit(
          usbRepository: usbRepo,
          mockRepository: mockRepo,
        );
      },
      act: (cubit) => cubit.scanUsbDevices(),
      expect: () => [
        const RowerConnectionState(status: RowerConnectionStatus.scanning),
        const RowerConnectionState(
          status: RowerConnectionStatus.disconnected,
          devices: [usbDevice],
        ),
      ],
    );

    blocTest<RowerConnectionCubit, RowerConnectionState>(
      'connectMock switches to mock repository and emits connected',
      build: () {
        when(() => mockRepo.connect(any())).thenAnswer((_) async {
          mockStatusCtrl.add(RowerConnectionStatus.connected);
        });
        return RowerConnectionCubit(
          usbRepository: usbRepo,
          mockRepository: mockRepo,
        );
      },
      act: (cubit) => cubit.connectMock(),
      expect: () => [
        const RowerConnectionState(
          status: RowerConnectionStatus.connecting,
          activeDevice: RowerDeviceInfo.mockSimulator,
          isMockMode: true,
        ),
        const RowerConnectionState(
          status: RowerConnectionStatus.connected,
          activeDevice: RowerDeviceInfo.mockSimulator,
          isMockMode: true,
        ),
      ],
    );

    test('forwards telemetry stream into telemetryNotifier without Cubit emit',
        () async {
      final cubit = RowerConnectionCubit(
        usbRepository: usbRepo,
        mockRepository: mockRepo,
      );
      addTearDown(cubit.close);

      final sample = RowerTelemetry.empty.copyWith(distanceMeters: 500);
      usbTelemetryCtrl.add(sample);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.telemetryNotifier.value.distanceMeters, 500);
    });

    test('enterFreeRow auto-connects to WaterRower S4 and resets session',
        () async {
      const otherDevice = RowerDeviceInfo(
        id: '2',
        name: 'Generic USB Serial',
        vendorId: 0x1A86,
        productId: 0x7523,
      );
      when(() => usbRepo.scanDevices())
          .thenAnswer((_) async => const [otherDevice, usbDevice]);
      when(() => usbRepo.connect(any())).thenAnswer((_) async {
        usbStatusCtrl.add(RowerConnectionStatus.connected);
      });
      when(() => usbRepo.resetSession()).thenAnswer((_) async {});

      final cubit = RowerConnectionCubit(
        usbRepository: usbRepo,
        mockRepository: mockRepo,
      );
      addTearDown(cubit.close);

      cubit.telemetryNotifier.value =
          RowerTelemetry.empty.copyWith(distanceMeters: 350);

      await cubit.enterFreeRow();

      verify(() => usbRepo.connect(usbDevice)).called(1);
      verify(() => usbRepo.resetSession()).called(1);
      expect(cubit.state.isConnected, isTrue);
      expect(cubit.state.activeDevice, usbDevice);
      expect(cubit.telemetryNotifier.value, RowerTelemetry.empty);
    });

    test(
        'autoConnect stays disconnected without error banner when no USB devices found',
        () async {
      when(() => usbRepo.scanDevices()).thenAnswer((_) async {
        when(() => usbRepo.lastFailureCode)
            .thenReturn(RowerConnectionFailureCode.noDevicesFound);
        usbStatusCtrl.add(RowerConnectionStatus.disconnected);
        return const [];
      });

      final cubit = RowerConnectionCubit(
        usbRepository: usbRepo,
        mockRepository: mockRepo,
      );
      addTearDown(cubit.close);

      await cubit.autoConnect();

      verifyNever(() => usbRepo.connect(any()));
      expect(cubit.state.status, RowerConnectionStatus.disconnected);
      expect(cubit.state.failureCode, RowerConnectionFailureCode.none);
    });

    test('enterFreeRow resets without reconnecting when already connected',
        () async {
      when(() => mockRepo.connect(any())).thenAnswer((_) async {
        mockStatusCtrl.add(RowerConnectionStatus.connected);
      });

      final cubit = RowerConnectionCubit(
        usbRepository: usbRepo,
        mockRepository: mockRepo,
      );
      addTearDown(cubit.close);

      await cubit.connectMock();
      cubit.telemetryNotifier.value =
          RowerTelemetry.empty.copyWith(distanceMeters: 1200);

      await cubit.enterFreeRow();

      verifyNever(() => usbRepo.scanDevices());
      verify(() => mockRepo.resetSession()).called(1);
      expect(cubit.telemetryNotifier.value, RowerTelemetry.empty);
    });

    test('resetSession clears telemetryNotifier and failureCode state',
        () async {
      when(() => usbRepo.scanDevices()).thenAnswer((_) async {
        when(() => usbRepo.lastFailureCode)
            .thenReturn(RowerConnectionFailureCode.noDevicesFound);
        usbStatusCtrl.add(RowerConnectionStatus.disconnected);
        return const [];
      });
      when(() => usbRepo.resetSession()).thenAnswer((_) async {});

      final cubit = RowerConnectionCubit(
        usbRepository: usbRepo,
        mockRepository: mockRepo,
      );
      addTearDown(cubit.close);

      await cubit.scanUsbDevices();
      expect(cubit.state.failureCode, RowerConnectionFailureCode.noDevicesFound);

      cubit.telemetryNotifier.value =
          RowerTelemetry.empty.copyWith(distanceMeters: 400);

      await cubit.resetSession();

      expect(cubit.telemetryNotifier.value, RowerTelemetry.empty);
      expect(cubit.state.failureCode, RowerConnectionFailureCode.none);
    });
  });
}
