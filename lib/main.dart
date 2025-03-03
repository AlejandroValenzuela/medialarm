import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'services/medicine_service.dart';
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_medicine_screen.dart';
import 'screens/calendar_screen.dart';
import 'themes/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'dart:developer';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart'; // Importa google_mobile_ads

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initNotifications();
  await requestNotificationPermission();

  final prefs = await SharedPreferences.getInstance();
  final bool isDarkMode = prefs.getBool('darkMode') ?? false;

  // Inicializa Google Mobile Ads
  await MobileAds.instance.initialize();

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => MedicineService()), // ✅ Se inicializa aquí
    ],
    child: MediAlarm(isDarkMode: isDarkMode),
  ));
}

Future<void> requestNotificationPermission() async {
  if (await Permission.notification.isDenied) {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      log("✅ Permiso de notificaciones concedido");
    } else {
      log("❌ Permiso de notificaciones DENEGADO");
    }
  } else {
    log("🔔 Permiso de notificaciones ya concedido");
  }
}

class MediAlarm extends StatefulWidget {
  final bool isDarkMode;
  const MediAlarm({super.key, required this.isDarkMode});

  static MediAlarmState? of(BuildContext context) =>
      context.findAncestorStateOfType<MediAlarmState>();

  @override
  State<MediAlarm> createState() => MediAlarmState();
}

class MediAlarmState extends State<MediAlarm> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.isDarkMode;
  }

  void setTheme(ThemeMode themeMode) {
    setState(() {
      _isDarkMode = themeMode == ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,

      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        for (var supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        return const Locale('en', '');
      },

      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => HomeScreen(isDarkMode: _isDarkMode, toggleTheme: _toggleTheme),
        '/add_medicine': (context) => const AddMedicineScreen(),
        '/calendar': (context) => const CalendarScreen(),
      },
    );
  }

  void _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() {
      _isDarkMode = value;
    });
  }
}
