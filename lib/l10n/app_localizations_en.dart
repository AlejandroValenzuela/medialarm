// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MediAlarm';

  @override
  String get homeTitle => 'Home';

  @override
  String get calendarTitle => 'Medicine Calendar';

  @override
  String get addMedicine => 'Add Medicine';

  @override
  String get editMedicine => 'Edit Medicine';

  @override
  String get saveMedicine => 'Save Medicine';

  @override
  String get deleteMedicine => 'Delete';

  @override
  String get noMedicine => 'No medicines for this day.';
}
