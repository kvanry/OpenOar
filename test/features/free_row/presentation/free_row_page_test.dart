import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/features/free_row/presentation/pages/free_row_page.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_cubit.dart';
import 'package:open_oar/features/rower_connection/data/repositories/mock_rower_repository.dart';
import 'package:open_oar/features/rower_connection/data/repositories/usb_rower_repository.dart';

void main() {
  testWidgets('FreeRowPage connects to Mock Simulator and displays telemetry',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cubit = RowerConnectionCubit(
      usbRepository: UsbRowerRepository(),
      mockRepository: MockRowerRepository(),
    );

    await tester.pumpWidget(
      BlocProvider<RowerConnectionCubit>.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FreeRowPage(),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('FREE ROW'), findsOneWidget);
    expect(find.text('DISCONNECTED'), findsOneWidget);

    await tester.tap(find.text('CONNECT ROWER'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('SELECT ROWER SOURCE'), findsOneWidget);
    await tester.tap(find.text('USE MOCK SIMULATOR'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text('CONNECTED'), findsOneWidget);
    expect(find.text('SIM'), findsOneWidget);
    expect(find.text('24'), findsOneWidget); // 24 SPM from MockRowerRepository

    // Expand Raw Serial Log
    await tester.tap(find.text('RAW SERIAL LOG'));
    await tester.pump();
    expect(find.textContaining('[RX] _WR_'), findsOneWidget);

    // Cancel periodic simulator timer and unmount before test exits.
    await cubit.disconnect();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
