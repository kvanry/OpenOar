import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/core/widgets/neon_button.dart';
import 'package:open_oar/core/widgets/tron_card.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_cubit.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_state.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_connection_status.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_device_info.dart';

/// Bottom sheet for discovering WaterRower S4 USB Serial devices or launching
/// the deterministic Mock Simulator.
class RowerDevicePickerSheet extends StatelessWidget {
  const RowerDevicePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<RowerConnectionCubit>();
    cubit.scanUsbDevices();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const RowerDevicePickerSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TronCard(
          padding: const EdgeInsets.all(20),
          child: BlocBuilder<RowerConnectionCubit, RowerConnectionState>(
            builder: (context, state) {
              final isScanning = state.status == RowerConnectionStatus.scanning;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.rowerDevicePickerTitle,
                          style: textTheme.titleLarge?.copyWith(
                            color: tron.primaryAccent,
                          ),
                        ),
                      ),
                      if (isScanning)
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: tron.primaryAccent,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.devices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.rowerNoUsbDevices,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tron.mutedText,
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: state.devices.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final device = state.devices[index];
                          return _DeviceTile(
                            device: device,
                            isActive: state.activeDevice?.id == device.id &&
                                state.isConnected,
                            onTap: () {
                              context
                                  .read<RowerConnectionCubit>()
                                  .connect(device);
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: NeonButton(
                          label: l10n.rowerScanUsbButton,
                          icon: const Icon(Icons.usb, size: 18),
                          isLoading: isScanning,
                          onPressed: () => context
                              .read<RowerConnectionCubit>()
                              .scanUsbDevices(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NeonButton(
                          label: l10n.rowerUseMockButton,
                          icon: const Icon(Icons.speed, size: 18),
                          accentColor: tron.secondaryAccent,
                          onPressed: () {
                            context.read<RowerConnectionCubit>().connectMock();
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.device,
    required this.isActive,
    required this.onTap,
  });

  final RowerDeviceInfo device;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    final vidHex = device.vendorId != null
        ? '0x${device.vendorId!.toRadixString(16).toUpperCase().padLeft(4, '0')}'
        : '--';
    final pidHex = device.productId != null
        ? '0x${device.productId!.toRadixString(16).toUpperCase().padLeft(4, '0')}'
        : '--';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: tron.surfacePanel.withValues(alpha: 0.65),
          border: Border.all(
            color: isActive
                ? tron.successAccent
                : tron.primaryAccent.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.usb_rounded,
              color: isActive ? tron.successAccent : tron.primaryAccent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.rowerUsbIdsLabel(vidHex, pidHex),
                    style: textTheme.bodySmall?.copyWith(
                      color: tron.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: tron.primaryAccent,
            ),
          ],
        ),
      ),
    );
  }
}
