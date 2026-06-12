import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../services/pet_service.dart';
import '../themes/app_theme.dart';

class AddPetScreen extends StatefulWidget {
  final Pet? pet; // null = create, non-null = edit
  const AddPetScreen({super.key, this.pet});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _nameController = TextEditingController();
  PetType _selectedType = PetType.dog;
  String _selectedEmoji = PetType.dog.defaultEmoji;
  bool get _isEditing => widget.pet != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.pet!.name;
      _selectedType = widget.pet!.type;
      _selectedEmoji = widget.pet!.emoji;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe el nombre de tu mascota')),
      );
      return;
    }

    final service = Provider.of<PetService>(context, listen: false);

    if (_isEditing) {
      service.updatePet(
        widget.pet!.id,
        Pet(
          id: widget.pet!.id,
          name: name,
          type: _selectedType,
          emoji: _selectedEmoji,
        ),
      );
    } else {
      service.addPet(Pet(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        type: _selectedType,
        emoji: _selectedEmoji,
      ));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar mascota' : 'Nueva mascota'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji preview
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Text(_selectedEmoji,
                      style: const TextStyle(fontSize: 50)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Name
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre de tu mascota',
                hintText: 'Ej: Paquito, Luna, Max...',
                prefixIcon: Icon(Icons.pets),
              ),
            ),
            const SizedBox(height: 24),

            // Pet type
            const Text(
              'Tipo de mascota',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PetType.values.map((type) {
                final isSelected = _selectedType == type;
                return ChoiceChip(
                  label: Text('${type.defaultEmoji} ${type.label}'),
                  selected: isSelected,
                  selectedColor: AppTheme.primary.withOpacity(0.2),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedType = type;
                        _selectedEmoji = type.defaultEmoji;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(_isEditing ? 'Guardar cambios' : 'Agregar mascota'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
