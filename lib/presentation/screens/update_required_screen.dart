import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/platform/external_link.dart';
import '../../core/theme/app_spacing.dart';
import '../components/app_button.dart';
import '../components/app_logo.dart';

/// Shown instead of the whole app when this build is older than the
/// backend's `min_build`. The only action is opening the store.
/// [title] and [message] are the admin's own words; empty uses the app's text.
class UpdateRequiredScreen extends StatefulWidget {
  const UpdateRequiredScreen({super.key, required this.storeUrl, this.title = '', this.message = ''});

  final String storeUrl;
  final String title;
  final String message;

  @override
  State<UpdateRequiredScreen> createState() => _UpdateRequiredScreenState();
}

class _UpdateRequiredScreenState extends State<UpdateRequiredScreen> {
  bool _openFailed = false;

  Future<void> _open() async {
    final ok = await openExternal(widget.storeUrl);
    if (mounted) setState(() => _openFailed = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = Theme.of(context).textTheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLogo(size: 72),
                    const SizedBox(height: AppSpacing.xl),
                    Text(widget.title.isNotEmpty ? widget.title : l10n.updateRequiredTitle, style: t.titleLarge, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.sm),
                    Text(widget.message.isNotEmpty ? widget.message : l10n.updateRequiredBody, style: t.bodyMedium, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(label: l10n.updateNow, icon: Icons.system_update_outlined, expand: true, onPressed: _open),
                    if (_openFailed) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(l10n.updateOpenFailed, style: t.bodySmall, textAlign: TextAlign.center),
                    ],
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
