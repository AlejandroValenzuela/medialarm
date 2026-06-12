import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/pet.dart';
import '../models/reminder.dart';
import '../services/pet_service.dart';
import '../themes/app_theme.dart';

class AddReminderScreen extends StatefulWidget {
  final Pet pet;
  final Reminder? reminder;

  const AddReminderScreen({super.key, required this.pet, this.reminder});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  ReminderType _type = ReminderType.food;
  DateTime _selectedTime = DateTime.now();
  int _repeatHours = 24;
  List<bool> _selectedDays = List.generate(7, (_) => true);
  final _noteController = TextEditingController();

  bool get _isEditing => widget.reminder != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final r = widget.reminder!;
      _type = r.type;
      _selectedTime = r.time;
      _repeatHours = r.repeatIntervalHours;
      _selectedDays = List<bool>.from(r.selectedDays);
      _noteController.text = r.note;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_selectedDays.contains(true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un día')),
      );
      return;
    }

    final service = Provider.of<PetService>(context, listen: false);

    final reminder = Reminder(
      id: _isEditing
          ? widget.reminder!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      petId: widget.pet.id,
      petName: widget.pet.name,
      type: _type,
      time: _selectedTime,
      repeatIntervalHours: _repeatHours,
      selectedDays: List<bool>.from(_selectedDays),
      note: _noteController.text.trim(),
      isActive: _isEditing ? widget.reminder!.isActive : true,
    );

    if (_isEditing) {
      service.updateReminder(widget.reminder!.id, reminder);
    } else {
      service.addReminder(reminder);
    }

    Navigator.pop(context);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedTime),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _selectedTime =
            DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar recordatorio' : 'Nuevo recordatorio'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pet banner with sound hint
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(widget.pet.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.pet.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(
                          _soundHint(widget.pet.type),
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('¿Qué necesita?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReminderType.values.map((type) {
                return ChoiceChip(
                  label: Text('${type.emoji} ${type.label}'),
                  selected: _type == type,
                  selectedColor: AppTheme.primary.withOpacity(0.2),
                  onSelected: (sel) {
                    if (sel) setState(() => _type = type);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            const Text('Hora',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickTime,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: AppTheme.primary),
                    const SizedBox(width: 12),
                    Text(DateFormat('HH:mm').format(_selectedTime),
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const Text('Cambiar',
                        style: TextStyle(color: AppTheme.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text('Repetir cada',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _repeatHours,
              items: [1, 2, 3, 4, 6, 8, 12, 24].map((h) {
                return DropdownMenuItem(
                  value: h,
                  child: Text(h == 24 ? 'Una vez al día' : '$h horas'),
                );
              }).toList(),
              onChanged: (v) => setState(() => _repeatHours = v!),
            ),
            const SizedBox(height: 24),

            const Text('Días',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (i) {
                const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedDays[i] = !_selectedDays[i]),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _selectedDays[i]
                          ? AppTheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: _selectedDays[i]
                            ? AppTheme.primary
                            : Colors.grey.shade300,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        days[i],
                        style: TextStyle(
                          color: _selectedDays[i]
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Ej: La comida húmeda está en el refri',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(
                    _isEditing ? 'Guardar cambios' : 'Crear recordatorio'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _soundHint(PetType type) {
    switch (type) {
      case PetType.dog:
        return '🔊 La notificación sonará con un ladrido';
      case PetType.cat:
        return '🔊 La notificación sonará con un maullido';
      case PetType.bird:
        return '🔊 La notificación sonará con un trino';
      case PetType.hamster:
        return '🔊 La notificación sonará con un chillido';
      default:
        return '🔊 La notificación tendrá un sonido especial';
    }
  }
}
