class Pet {
  final String id;
  String name;
  PetType type;
  String emoji;

  Pet({
    required this.id,
    required this.name,
    required this.type,
    required this.emoji,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'emoji': emoji,
      };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        type: PetType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => PetType.other,
        ),
        emoji: json['emoji'] ?? '🐾',
      );
}

enum PetType {
  dog,
  cat,
  bird,
  fish,
  hamster,
  rabbit,
  turtle,
  other;

  String get label {
    switch (this) {
      case PetType.dog:
        return 'Perro';
      case PetType.cat:
        return 'Gato';
      case PetType.bird:
        return 'Ave';
      case PetType.fish:
        return 'Pez';
      case PetType.hamster:
        return 'Hámster';
      case PetType.rabbit:
        return 'Conejo';
      case PetType.turtle:
        return 'Tortuga';
      case PetType.other:
        return 'Otro';
    }
  }

  String get defaultEmoji {
    switch (this) {
      case PetType.dog:
        return '🐕';
      case PetType.cat:
        return '🐱';
      case PetType.bird:
        return '🐦';
      case PetType.fish:
        return '🐟';
      case PetType.hamster:
        return '🐹';
      case PetType.rabbit:
        return '🐰';
      case PetType.turtle:
        return '🐢';
      case PetType.other:
        return '🐾';
    }
  }

  /// Raw resource sound (android/app/src/main/res/raw/) without extension.
  /// Dog barks, cat meows, bird chirps, hamster squeaks, rest = generic ding.
  String get soundResource {
    switch (this) {
      case PetType.dog:
        return 'sound_dog';
      case PetType.cat:
        return 'sound_cat';
      case PetType.bird:
        return 'sound_bird';
      case PetType.hamster:
        return 'sound_hamster';
      case PetType.fish:
      case PetType.rabbit:
      case PetType.turtle:
      case PetType.other:
        return 'sound_generic';
    }
  }

  /// Notification channel id. IMPORTANT: Android locks a channel's sound after
  /// creation. If you replace the audio files, bump the _v1 suffix to _v2.
  String get channelId => 'notificame_${soundResource}_v2';

  String get channelName {
    switch (soundResource) {
      case 'sound_dog':
        return 'Recordatorios Perro 🐕';
      case 'sound_cat':
        return 'Recordatorios Gato 🐱';
      case 'sound_bird':
        return 'Recordatorios Ave 🐦';
      case 'sound_hamster':
        return 'Recordatorios Hámster 🐹';
      default:
        return 'Recordatorios Mascota 🐾';
    }
  }
}
