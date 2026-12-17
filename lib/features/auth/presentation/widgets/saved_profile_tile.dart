import 'package:flutter/material.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

/// Tappable card row representing a saved rower profile for 1-tap login.
class SavedProfileTile extends StatelessWidget {
  const SavedProfileTile({
    super.key,
    required this.profile,
    required this.onTap,
    required this.onRemove,
  });

  final RowerProfile profile;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final initials = _initialsFor(profile.displayName, l10n.defaultRowerInitial);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: tron.canvasBackground.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: tron.secondaryAccent.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: tron.primaryAccent.withValues(alpha: 0.18),
                foregroundImage: profile.photoUrl != null
                    ? NetworkImage(profile.photoUrl!)
                    : null,
                child: Text(
                  initials,
                  style: TextStyle(
                    color: tron.primaryAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tron.primaryText,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tron.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.removeProfileTooltip,
                onPressed: onRemove,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: tron.mutedText,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: tron.primaryAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initialsFor(String name, String fallback) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return fallback;
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
