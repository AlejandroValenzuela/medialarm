import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/medicine_service.dart';
import '../models/medicine.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late CalendarFormat _calendarFormat;
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  Map<DateTime, List<Medicine>> _events = {};

  @override
  void initState() {
    super.initState();
    _calendarFormat = CalendarFormat.month;
    _focusedDay = DateTime.now();
    _selectedDay = _focusedDay;
    initializeDateFormatting();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateEvents();
    });
  }

  void _generateEvents() {
    final medicineService = Provider.of<MedicineService>(context, listen: false);
    final List<Medicine> medicines = medicineService.medicines;
    Map<DateTime, List<Medicine>> tempEvents = {};

    for (var medicine in medicines) {
      // Fecha y hora de inicio de la medicación.
      DateTime startTime = medicine.time;
      // La duración se cuenta en días completos; se asume que el medicamento se toma hasta el final del último día.
      DateTime endDate = DateTime(startTime.year, startTime.month, startTime.day)
          .add(Duration(days: medicine.durationDays - 1));
      // Definimos el límite final como el final del día (23:59:59).
      DateTime endTime = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

      DateTime doseTime = startTime;
      // Generamos la serie de dosis desde el inicio hasta el fin del período terapéutico.
      while (doseTime.isBefore(endTime) || doseTime.isAtSameMomentAs(endTime)) {
        // Verificamos si el día de la dosis está seleccionado (asumiendo que Monday es índice 0).
        int weekDayIndex = doseTime.weekday - 1;
        if (medicine.selectedDays[weekDayIndex]) {
          DateTime eventKey = DateTime(doseTime.year, doseTime.month, doseTime.day);
          tempEvents.putIfAbsent(eventKey, () => []);
          // Evitamos duplicados (por si acaso)
          bool exists = tempEvents[eventKey]!.any((event) => event.time == doseTime);
          if (!exists) {
            tempEvents[eventKey]!.add(
              Medicine(
                name: medicine.name,
                time: doseTime,
                repeatInterval: medicine.repeatInterval,
                reminderTime: medicine.reminderTime,
                durationDays: medicine.durationDays,
                selectedDays: List<bool>.from(medicine.selectedDays),
                note: medicine.note,
              ),
            );
          }
        }
        // Incrementamos la dosis en el intervalo programado.
        doseTime = doseTime.add(Duration(hours: medicine.repeatInterval));
      }
    }

    // Actualizamos el estado tras un breve retraso para asegurar la generación completa de eventos.
    Future.delayed(Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          // Agrupamos los eventos por día, descartando la información de la hora en la clave.
          _events = tempEvents.map((key, value) => MapEntry(DateTime(key.year, key.month, key.day), value));
        });
      }
    });

    debugPrint("Eventos generados: $_events");
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: const Text("Calendario de Medicamentos")),
      body: Column(
        children: [
          TableCalendar(
            locale: locale,
            firstDay: DateTime(2020),
            lastDay: DateTime(2035),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            calendarFormat: _calendarFormat,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              if (format != _calendarFormat) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            availableCalendarFormats: {
              CalendarFormat.month: locale == 'es' ? 'Mes' : 'Month',
              CalendarFormat.twoWeeks: locale == 'es' ? '2 semanas' : '2 weeks',
              CalendarFormat.week: locale == 'es' ? 'Semana' : 'Week'
            },
            eventLoader: (day) {
              DateTime eventKey = DateTime(day.year, day.month, day.day);
              return _events[eventKey] ?? [];
            },
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Color.fromRGBO(33, 150, 243, 0.6),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _buildEventList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEventList() {
    if (_selectedDay == null) return const SizedBox();

    DateTime eventKey = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);

    if (_events[eventKey] == null || _events[eventKey]!.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text("No hay medicamentos para este día."),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _events[eventKey]!.length,
      itemBuilder: (context, index) {
        Medicine medicine = _events[eventKey]![index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.medical_services, color: Colors.blue),
            title: Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hora: ${DateFormat('hh:mm a').format(medicine.time)}"),
                if (medicine.note.isNotEmpty) Text("Nota: ${medicine.note}", style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }
}
