import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// "Sobre" / About screen.
///
/// Reachable from the Profile tab → "Sobre" tile. Shows the app version
/// and links to the user docs / repository. Notification preferences
/// live in `profile/presentation/notifications_screen.dart` — this
/// screen intentionally does not duplicate that UI.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // About Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.settingsAbout,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(l10n.settingsVersion),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.self_improvement),
            title: Text(l10n.appTitle),
            subtitle: Text(l10n.settingsAppBlurb),
          ),
          const Divider(),

          // Help Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.settingsHelp,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: Text(l10n.settingsUserManual),
            subtitle: Text(l10n.settingsUserManualSubtitle),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsUserManualSnack)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: Text(l10n.settingsRepo),
            subtitle: Text(l10n.settingsRepoSubtitle),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsRepoSnack)),
              );
            },
          ),
        ],
      ),
    );
  }
}
