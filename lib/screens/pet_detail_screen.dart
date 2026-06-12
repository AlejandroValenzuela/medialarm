import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/pet.dart';
import '../models/reminder.dart';
import '../services/pet_service.dart';
import '../services/ad_service.dart';
import '../themes/app_theme.dart';
import 'add_reminder_screen.dart';
import 'add_pet_screen.dart';

class PetDetailScreen extends StatelessWidget {
  final String petId;
  const PetDetailScreen({super.key, required this.petId});

  @override
  Widget build(BuildContext context) {
    return Consumer<PetService>(
      builder: (context, service, _) {
        final pet = service.getPetById(petId);
        if (pet == null) {
          return const Scaffold(
              body: Center(child: Text('Mascota no encontrada')));
        }

        final reminders = service.getRemindersForPet(petId);

        return Scaffold(
          appBar: AppBar(
            title: Text('${pet.emoji} ${pet.name}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddPetScreen(pet: pet)),
                  );
                },
              ),
            ],
          ),
          body: reminders.isEmpty
              ? _buildEmpty(context, pet)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reminders.length,
                  itemBuilder: (context, index) {
                    final reminder = reminders[index];
                    return _ReminderCard(
                      reminder: reminder,
                      onToggle: () => service.toggleReminder(reminder.id),
                      onEdit: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddReminderScreen(
                                pet: pet, reminder: reminder),
                          ),
                        );
                      },
                      onDelete: () =>
                          _confirmDelete(context, service, reminder),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              AdService().trackActionAndShowAd();
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddReminderScreen(pet: pet)),
              );
            },
            icon: const Icon(Icons.add_alarm),
            label: const Text('Recordatorio'),
          ),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, Pet pet) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(pet.emoji, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 20),
            const Text('¡Agrega un recordatorio!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Comida, agua, paseos, veterinario...\n${pet.name} cuenta contigo',
              style: TextStyle(
                fontSize: 14,
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, PetService service, Reminder reminder) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar recordatorio?'),
        content: Text('${reminder.type.emoji} ${reminder.type.label}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              service.removeReminder(reminder.id);
              Navigator.pop(ctx);
            },
            child:
                const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(reminder.time);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: reminder.isActive
                      ? AppTheme.primary.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(reminder.type.emoji,
                      style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.type.label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: reminder.isActive ? null : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$timeStr · ${reminder.repeatIntervalHours == 24 ? "1 vez al día" : "Cada ${reminder.repeatIntervalHours}h"} · ${_daysString()}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5),
                      ),
                    ),
                    if (reminder.note.isNotEmpty)
                      Text(
                        reminder.note,
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.4),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline,
                    size: 20, color: Colors.red.withOpacity(0.5)),
                onPressed: onDelete,
              ),
              Switch(
                value: reminder.isActive,
                activeColor: AppTheme.primary,
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _daysString() {
    const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    if (reminder.selectedDays.every((d) => d)) return 'Todos los días';
    final active = <String>[];
    for (var i = 0; i < 7; i++) {
      if (reminder.selectedDays[i]) active.add(days[i]);
    }
    return active.join(',');
  }
}
