import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../services/pet_service.dart';
import '../models/reminder.dart';
import '../themes/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  String? _petFilter; // null = all pets

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendario')),
      body: Consumer<PetService>(
        builder: (context, service, _) {
          return Column(
            children: [
              // ===== PET FILTER CHIPS =====
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('🐾 Todas'),
                        selected: _petFilter == null,
                        selectedColor: AppTheme.primary.withOpacity(0.2),
                        onSelected: (_) =>
                            setState(() => _petFilter = null),
                      ),
                    ),
                    ...service.pets.map((pet) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text('${pet.emoji} ${pet.name}'),
                            selected: _petFilter == pet.id,
                            selectedColor:
                                AppTheme.primary.withOpacity(0.2),
                            onSelected: (_) =>
                                setState(() => _petFilter = pet.id),
                          ),
                        )),
                  ],
                ),
              ),

              // ===== CALENDAR =====
              TableCalendar(
                locale: 'es',
                firstDay: DateTime(2024),
                lastDay: DateTime(2035),
                focusedDay: _focusedDay,
                calendarFormat: _format,
                selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onFormatChanged: (f) => setState(() => _format = f),
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Mes',
                  CalendarFormat.twoWeeks: '2 semanas',
                  CalendarFormat.week: 'Semana',
                },
                eventLoader: (day) =>
                    service.tasksForDay(day, petId: _petFilter),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppTheme.secondary,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 4,
                ),
                headerStyle: const HeaderStyle(
                  titleCentered: true,
                  formatButtonShowsNext: false,
                ),
              ),
              const Divider(height: 1),

              // ===== EVENT LIST =====
              Expanded(child: _buildDayTasks(service)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayTasks(PetService service) {
    final tasks = service.tasksForDay(_selectedDay, petId: _petFilter);

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😴', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text(
              'Nada programado este día',
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    final isToday = isSameDay(_selectedDay, DateTime.now());

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: tasks.length,
      itemBuilder: (context, i) {
        final task = tasks[i];
        final pet = service.getPetById(task.petId);
        final done = task.isCompletedOn(_selectedDay);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Text(
              '${pet?.emoji ?? '🐾'}${task.type.emoji}',
              style: const TextStyle(fontSize: 22),
            ),
            title: Text(
              '${task.type.label} · ${task.petName}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              '${DateFormat('HH:mm').format(task.time)}'
              '${task.note.isNotEmpty ? ' · ${task.note}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: isToday
                ? Checkbox(
                    value: done,
                    activeColor: AppTheme.accent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                    onChanged: (_) => service.toggleTaskDone(task.id),
                  )
                : done
                    ? const Icon(Icons.check_circle,
                        color: AppTheme.accent, size: 20)
                    : null,
          ),
        );
      },
    );
  }
}
