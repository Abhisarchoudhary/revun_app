class PetInfo {
  final String? id;
  final bool hasPet;
  final String? petType;
  final String? breedType;
  final String? weight;
  final String? gender;
  final bool? isNeutered;
  final String? animalDescription;
  final String? profilePhoto;

  const PetInfo({
    this.id,
    this.hasPet = false,
    this.petType,
    this.breedType,
    this.weight,
    this.gender,
    this.isNeutered,
    this.animalDescription,
    this.profilePhoto,
  });

  String get displayName {
    final name = animalDescription?.trim();
    final type = petType?.trim();
    if (name != null && name.isNotEmpty && type != null && type.isNotEmpty) {
      return '$name - $type';
    }
    return name ?? type ?? 'Pet';
  }

  factory PetInfo.fromJson(Map<String, dynamic> json) => PetInfo(
        id: json['id']?.toString(),
        hasPet: json['has_pet'] == true,
        petType: json['pet_type']?.toString(),
        breedType: json['breed_type']?.toString(),
        weight: json['weight']?.toString(),
        gender: json['gender']?.toString(),
        isNeutered: json['is_neutered'] as bool?,
        animalDescription: json['animal_description']?.toString(),
        profilePhoto: json['profile_photo']?.toString(),
      );
}
