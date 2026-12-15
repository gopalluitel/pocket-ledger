import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

bool _isCupertino(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

/// Platform-aware confirmation dialog: a Cupertino alert on iOS and a
/// Material alert on Android. Destructive actions are styled in red AND
/// clearly worded (e.g. "Delete"), so colour is not the only signal.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final cupertino = _isCupertino(context);
  final errorColor = Theme.of(context).colorScheme.error;

  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: Text(message),
      actions: cupertino
          ? [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              CupertinoDialogAction(
                isDestructiveAction: destructive,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel),
              ),
            ]
          : [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                style: destructive
                    ? TextButton.styleFrom(foregroundColor: errorColor)
                    : null,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel),
              ),
            ],
    ),
  );
  return result ?? false;
}

/// Explains, in plain language, what data the app handles and why.
/// Reused from the welcome screen (consent) and from Settings.
Future<void> showPrivacyNotice(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final text = Theme.of(ctx).textTheme;
      Widget point(IconData icon, String title, String body) => Padding(
            padding: const EdgeInsets.only(bottom: Insets.md),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(icon, color: Theme.of(ctx).colorScheme.primary),
                  ),
                  const SizedBox(width: Insets.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        const SizedBox(height: Insets.xs),
                        Text(body, style: text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                Insets.lg, 0, Insets.lg, Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text('Privacy notice', style: text.headlineSmall),
                ),
                const SizedBox(height: Insets.md),
                point(Icons.science_outlined, 'Prototype with fictional data',
                    'Everything shown is sample data for demonstration. Nothing you enter leaves this device.'),
                point(Icons.inventory_2_outlined, 'Only what is needed',
                    'We store a description, amount, category, date and payment type. We never ask for bank logins, card numbers or your address.'),
                point(Icons.lock_outline, 'Stored securely',
                    'In a full release, data would be encrypted on your device and synced only over HTTPS to an Australian-hosted server.'),
                point(Icons.toggle_off_outlined, 'You are in control',
                    'Optional analytics are off by default. You can export or permanently delete your data at any time in Settings.'),
                point(Icons.handshake_outlined, 'No selling of data',
                    'Your spending data is never sold or used for advertising.'),
                const SizedBox(height: Insets.sm),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
