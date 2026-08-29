import 'package:flutter/material.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Definições'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // About Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Sobre',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text('Versão'),
            subtitle: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.self_improvement),
            title: Text('Hábitos'),
            subtitle: Text('Hábitos católicos para crescer na fé, um dia de cada vez.'),
          ),
          const Divider(),

          // Help Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Ajuda',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text('Manual do utilizador'),
            subtitle: const Text('USER.md no repositório'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Veja USER.md no repositório do projecto.'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Repositório'),
            subtitle: const Text('github.com/joelsansana/habitos'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Veja o repositório no GitHub.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
