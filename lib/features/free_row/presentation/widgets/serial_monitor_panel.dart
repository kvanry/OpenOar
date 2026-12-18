import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/core/widgets/tron_card.dart';
import 'package:open_oar/features/rower_connection/domain/entities/rower_log_entry.dart';

/// Collapsible diagnostic drawer displaying live TX/RX USB Serial frames
/// for verifying WaterRower S4 parsing against Ergatta.
class SerialMonitorPanel extends StatelessWidget {
  const SerialMonitorPanel({
    super.key,
    required this.logListenable,
    required this.frameCount,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onClear,
  });

  final ValueListenable<List<RowerLogEntry>> logListenable;
  final int frameCount;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

    return TronCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderColor: tron.primaryAccent.withValues(alpha: 0.35),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onToggleExpanded,
            child: Row(
              children: [
                Icon(
                  Icons.terminal,
                  size: 16,
                  color: tron.primaryAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.serialMonitorTitle,
                  style: textTheme.labelLarge?.copyWith(
                    color: tron.primaryAccent,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.serialMonitorFramesCount(frameCount),
                  style: textTheme.bodySmall?.copyWith(
                    color: tron.mutedText,
                  ),
                ),
                const Spacer(),
                if (isExpanded)
                  TextButton(
                    onPressed: onClear,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 28),
                    ),
                    child: Text(
                      l10n.serialMonitorClear,
                      style: textTheme.labelMedium?.copyWith(
                        color: tron.warningAccent,
                      ),
                    ),
                  ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_up,
                  color: tron.primaryAccent,
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ValueListenableBuilder<List<RowerLogEntry>>(
                valueListenable: logListenable,
                builder: (context, entries, _) {
                  if (entries.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.serialMonitorEmpty,
                        style: textTheme.bodySmall?.copyWith(
                          color: tron.mutedText,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    reverse: true,
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[entries.length - 1 - index];
                      final color = switch (entry.direction) {
                        RowerLogDirection.tx => tron.warningAccent,
                        RowerLogDirection.rx => tron.successAccent,
                        RowerLogDirection.info => tron.primaryAccent,
                      };
                      final prefix = switch (entry.direction) {
                        RowerLogDirection.tx => 'TX',
                        RowerLogDirection.rx => 'RX',
                        RowerLogDirection.info => 'II',
                      };
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Text(
                          '[$prefix] ${entry.message}',
                          style: textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: color,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
