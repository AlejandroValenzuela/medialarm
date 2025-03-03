import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/medicine_service.dart';
import '../models/medicine.dart';
import 'package:intl/intl.dart';

class AddMedicineScreen extends StatefulWidget {
  final Medicine? medicine;
  final int? index;

  const AddMedicineScreen({super.key, this.medicine, this.index});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime _selectedDateTime = DateTime.now();
  int _repeatInterval = 8;
  int _reminderTime = 10;
  int _durationDays = 1;
  List<bool> _selectedDays = List.generate(7, (index) => false);

  @override
  void initState() {
    super.initState();
    if (widget.medicine != null) {
      _nameController.text = widget.medicine!.name;
      _selectedDateTime = widget.medicine!.time;
      _repeatInterval = widget.medicine!.repeatInterval;
      _reminderTime = widget.medicine!.reminderTime;
      _noteController.text = widget.medicine!.note;
      _durationDays = widget.medicine!.durationDays;
      _selectedDays = List<bool>.from(widget.medicine!.selectedDays);
    }
  }

  void _saveMedicine() async {
    if (_nameController.text.isEmpty) return;

    final newMedicine = Medicine(
      name: _nameController.text,
      time: _selectedDateTime,
      repeatInterval: _repeatInterval,
      reminderTime: _reminderTime,
      durationDays: _durationDays,
      selectedDays: List<bool>.from(_selectedDays),
      note: _noteController.text.trim(),
    );

    final medicineService = Provider.of<MedicineService>(context, listen: false);

    if (widget.medicine == null) {
      medicineService.addMedicine(newMedicine);
    } else {
      medicineService.updateMedicine(widget.index!, newMedicine);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.lightBlue,
              onPrimary: Colors.white,
              onSurface: Theme.of(context).colorScheme.onSurface,
            ),
            dialogTheme: DialogTheme(
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;
    if (!mounted) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.lightBlue,
              onPrimary: Colors.white,
              onSurface: Theme.of(context).colorScheme.onSurface,
            ),
            dialogTheme: DialogTheme(
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!,
          ),
        );
      },
      initialEntryMode: TimePickerEntryMode.input,
    );

    if (pickedTime != null && mounted) {
      setState(() {
        _selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(widget.medicine == null ? 'AGREGAR MEDICAMENTO' : 'EDITAR MEDICAMENTO')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre del medicamento',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Fecha y Hora: ${DateFormat('dd/MM/yyyy HH:mm').format(_selectedDateTime)}', style: const TextStyle(fontSize: 16)),
                  ElevatedButton(
                    onPressed: _pickDateTime,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      textStyle: const TextStyle(fontSize: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      backgroundColor: Colors.lightBlue,
                      elevation: 0,
                    ),
                    child: const Text('Seleccionar', style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Días de la semana:'),
              Wrap(
                spacing: 8.0,
                children: List.generate(7, (index) {
                  List<String> days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
                  return ChoiceChip(
                    label: Text(days[index]),
                    selected: _selectedDays[index],
                    selectedColor: Colors.lightBlue,
                    labelStyle: TextStyle(color: isDarkTheme ? Colors.white : Colors.black),
                    onSelected: (selected) {
                      setState(() {
                        _selectedDays[index] = selected;
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              Text('Repetir cada:'),
              DropdownButtonFormField<int>(
                value: _repeatInterval,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: List.generate(24, (index) => index + 1).map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value horas'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _repeatInterval = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _durationDays,
                decoration: InputDecoration(
                  labelText: 'Duración del tratamiento',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: List.generate(30, (index) => index + 1).map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value días'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _durationDays = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Nota (Ej: Tomar después de comer)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: _saveMedicine,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    textStyle: const TextStyle(fontSize: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    backgroundColor: Colors.lightBlue,
                    elevation: 0,
                  ),
                  child: Text(widget.medicine == null ? 'GUARDAR MEDICAMENTO' : 'ACTUALIZAR MEDICAMENTO', style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}