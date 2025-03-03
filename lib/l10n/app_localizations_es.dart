// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'MediAlarm';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get calendarTitle => 'Calendario de Medicamentos';

  @override
  String get addMedicine => 'Agregar Medicamento';

  @override
  String get editMedicine => 'Editar Medicamento';

  @override
  String get saveMedicine => 'Guardar Medicamento';

  @override
  String get deleteMedicine => 'Eliminar';

  @override
  String get noMedicine => 'No hay medicamentos para este día.';
}
