import 'dart:convert';

import 'package:flutter/material.dart';

import '../routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs.dart';

/// Screen 7 - Settings / Profile / About.
///
/// Groups preferences, privacy controls (consent, export, erase) and app info.
/// Uses adaptive switches: a Cupertino switch on iOS, Material on Android.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showExport(BuildContext context, AppState state) {
    final json = const JsonEncoder.withIndent('  ')
        .convert(state.expenses.map((e) => e.toJson()).toList());
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export preview (JSON)'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'This is the format that would be exported, or sent to a '
                  'secure API over HTTPS in a full release.',
                ),
                const SizedBox(height: Insets.md),
                SelectableText(
                  json,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAll(BuildContext context, AppState state) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete all expenses?',
      message: 'This permanently removes every expense on this device. '
          'This cannot be undone.',
      confirmLabel: 'Delete all',
      destructive: true,
    );
    if (!confirmed) return;
    await state.deleteAllData();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('All expenses deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initials = state.displayName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .take(2)
        .join();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.only(bottom: Insets.xl),
          children: [
            // ---- Profile ----
            Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: Card(
                elevation: 0,
                color: scheme.primaryContainer,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: Insets.md, vertical: Insets.sm),
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: ExcludeSemantics(child: Text(initials)),
                  ),
                  title: Text(
                    state.displayName,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                  subtitle: Text(
                    'Demo profile · fictional data only',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ),
              ),
            ),

            // ---- Appearance ----
            const _SectionLabel('Appearance'),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: Insets.md, vertical: Insets.sm),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (s) => state.setThemeMode(s.first),
                ),
              ),
            ),

            // ---- Notifications ----
            const _SectionLabel('Notifications'),
            SwitchListTile.adaptive(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Weekly spending summary'),
              subtitle: const Text('A gentle reminder every Sunday (demo only)'),
              value: state.remindersEnabled,
              onChanged: state.setRemindersEnabled,
            ),

            // ---- Privacy ----
            const _SectionLabel('Privacy & data'),
            SwitchListTile.adaptive(
              secondary: const Icon(Icons.analytics_outlined),
              title: const Text('Share anonymous usage data'),
              subtitle: const Text(
                'Off by default. Never includes amounts, descriptions or notes.',
              ),
              value: state.analyticsConsent,
              onChanged: state.setAnalyticsConsent,
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy notice'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showPrivacyNotice(context),
            ),
            ListTile(
              leading: const Icon(Icons.download_outlined),
              title: const Text('Export my data'),
              subtitle: const Text('Preview the JSON export format'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showExport(context, state),
            ),
            ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: scheme.error),
              title: Text('Delete all expenses',
                  style: TextStyle(color: scheme.error)),
              subtitle: const Text('Permanently erase data on this device'),
              onTap: () => _deleteAll(context, state),
            ),

            // ---- About ----
            const _SectionLabel('About'),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Pocket Ledger'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Pocket Ledger',
                applicationVersion: '1.0.0 (prototype)',
                applicationIcon: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: scheme.primary,
                  size: 40,
                ),
                applicationLegalese:
                    'ICT205 UI/UX prototype. All data shown is fictional.',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.welcome,
                (_) => false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          Insets.md, Insets.lg, Insets.md, Insets.xs),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
