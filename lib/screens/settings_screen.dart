import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // Importa MediAlarm

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() {
      _isDarkMode = value;
      _applyTheme();
    });
  }

  void _applyTheme() {
    if (_isDarkMode) {
      // Cambiar al tema oscuro
      MediAlarm.of(context)?.setTheme(ThemeMode.dark);
    } else {
      // Cambiar al tema claro
      MediAlarm.of(context)?.setTheme(ThemeMode.light);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajustes")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_6, color: Colors.blueAccent),
            title: const Text("Modo Oscuro"),
            trailing: Switch(
              value: _isDarkMode,
              onChanged: _toggleDarkMode,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info, color: Colors.green),
            title: const Text("Acerca de"),
            subtitle: const Text("Versión 1.0.0"),
          ),
        ],
      ),
    );
  }
}
