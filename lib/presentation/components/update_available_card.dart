import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/platform/external_link.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/app_update_check.dart';
import 'app_button.dart';

/// Closable card at the bottom of the app when a newer build exists
/// (below the admin's `latest_build`, but not below `min_build`).
/// It sits above the Navigator, so it must not use widgets that need an
/// Overlay (tooltips, menus).
class UpdateAvailableCard extends StatelessWidget {
  const UpdateAvailableCard({super.key, required this.update, required this.onClose});

  final AppUpdate update;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final t = theme.textTheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(16),
              color: theme.colorScheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      child: Icon(Icons.system_update_outlined, color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(update.title.isNotEmpty ? update.title : l10n.updateAvailableTitle, style: t.titleSmall),
                          const SizedBox(height: AppSpacing.xs),
                          Text(update.message.isNotEmpty ? update.message : l10n.updateAvailableBody, style: t.bodySmall),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              AppButton(
                                label: l10n.updateNow,
                                onPressed: () => openExternal(update.storeUrl),
                              ),
                              AppButton(label: l10n.updateLater, variant: AppButtonVariant.text, onPressed: onClose),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
