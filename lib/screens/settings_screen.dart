import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Notificame.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Dark mode
          Card(
            child: ListTile(
              leading: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                color: Colors.amber,
              ),
              title: const Text('Modo oscuro'),
              trailing: Switch(
                value: isDark,
                onChanged: (val) => app?.toggleTheme(val),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // About
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.blue),
                  title: const Text('Notificame'),
                  subtitle: const Text('Versión 2.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_outline, color: Colors.orange),
                  title: const Text('Calificar en Play Store'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Replace with your Play Store URL
                    launchUrl(
                      Uri.parse('https://play.google.com/store/apps/details?id=com.digitalsoluciones.medialarm'),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_outlined, color: Colors.green),
                  title: const Text('Compartir app'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Simple share via URL
                    launchUrl(
                      Uri.parse('https://play.google.com/store/apps/details?id=com.digitalsoluciones.medialarm'),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Footer
          Center(
            child: Text(
              'Hecho con ❤️ para tu mascota',
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.4),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
