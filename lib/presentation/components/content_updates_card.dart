import 'package:flutter/material.dart';

import '../../application/app_settings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/content_loader.dart';
import '../../data/content_sync_service.dart';
import 'app_button.dart';
import 'app_card.dart';

/// Settings section for optional online content updates.
/// The app is fully usable while a check runs; nothing here blocks or pops up.
class ContentUpdatesCard extends StatelessWidget {
  const ContentUpdatesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = AppScope.of(context);
    final ctrl = settings.updates;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final version = settings.content.manifest.contentVersion;
    final origin = settings.contentOrigin == ContentOrigin.downloaded ? l.originDownloaded : l.originBundled;

    Widget body(BuildContext context) {
      final configured = ctrl?.isConfigured ?? false;
      // When online updates are not set up, no message is shown.
      final status = configured ? ctrl!.lastStatus : null;
      final pending = ctrl?.pendingVersion != null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row(t, l.contentVersion(version), origin),
          const SizedBox(height: AppSpacing.md),
          _row(t, l.updatesLastSuccess, _formatDate(ctrl?.lastSuccess) ?? l.updatesNever),
          if (configured) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.updatesAuto, style: t.titleSmall),
              subtitle: Text(l.updatesAutoHint),
              value: ctrl!.autoUpdate,
              onChanged: ctrl.setAutoUpdate,
            ),
          ],
          if (status != null || pending) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: AppRadii.mdAll,
              ),
              child: Text(
                pending ? l.syncPending : _statusText(l, status!),
                style: t.bodySmall?.copyWith(color: scheme.onSurface),
              ),
            ),
          ],
          if (configured) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: ctrl!.checking ? l.updatesChecking : l.updatesCheck,
                    icon: Icons.sync_rounded,
                    variant: AppButtonVariant.secondary,
                    onPressed: ctrl.checking ? null : () => ctrl.check(applyNow: true),
                  ),
                ),
                if (ctrl.lastStatus != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(
                    label: l.updatesClear,
                    variant: AppButtonVariant.text,
                    onPressed: ctrl.checking ? null : ctrl.clearStatus,
                  ),
                ],
              ],
            ),
          ],
        ],
      );
    }

    return AppCard(
      child: ctrl == null ? body(context) : ListenableBuilder(listenable: ctrl, builder: (c, _) => body(c)),
    );
  }

  /// Small label above its value —
  /// stacks cleanly in every language instead of wrapping in two columns.
  Widget _row(TextTheme t, String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.labelMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(value, style: t.bodyMedium),
        ],
      );

  static String _statusText(AppLocalizations l, SyncStatus s) => switch (s) {
        SyncStatus.notConfigured => l.syncNotConfigured,
        SyncStatus.upToDate => l.syncUpToDate,
        SyncStatus.updated => l.syncUpdated,
        SyncStatus.offline => l.syncOffline,
        SyncStatus.serverError => l.syncServerError,
        SyncStatus.rejected => l.syncRejected,
      };

  /// Locale-neutral date (intl has no Somali date symbols).
  static String? _formatDate(DateTime? d) {
    if (d == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    final x = d.toLocal();
    return '${x.year}-${two(x.month)}-${two(x.day)} ${two(x.hour)}:${two(x.minute)}';
  }
}
