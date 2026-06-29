class PetInfo {
  final String? id;
  final String? tenantId;
  final bool hasPet;
  final String? petName;
  final String? petType;
  final String? breedType;
  final String? weight;
  final String? gender;
  final bool? isNeutered;
  final String? animalDescription;
  final String? profilePhoto;
  final String? createdAt;
  final String? updatedAt;

  const PetInfo({
    this.id,
    this.tenantId,
    this.hasPet = false,
    this.petName,
    this.petType,
    this.breedType,
    this.weight,
    this.gender,
    this.isNeutered,
    this.animalDescription,
    this.profilePhoto,
    this.createdAt,
    this.updatedAt,
  });

  String get displayName {
    final name = petName?.trim();
    final type = petType?.trim();
    if (name != null && name.isNotEmpty && type != null && type.isNotEmpty) {
      return '$name - $type';
    }
    return name ?? type ?? animalDescription?.trim() ?? 'Pet';
  }

  factory PetInfo.fromJson(Map<String, dynamic> json) => PetInfo(
        id: json['id']?.toString(),
        tenantId: json['tenant_id']?.toString(),
        hasPet: json['has_pet'] == true,
        petName: json['pet_name']?.toString(),
        petType: json['pet_type']?.toString(),
        breedType: json['breed_type']?.toString(),
        weight: json['weight']?.toString(),
        gender: json['gender']?.toString(),
        isNeutered: json['is_neutered'] as bool?,
        animalDescription: json['animal_description']?.toString(),
        // API returns the image under `pet_image`; keep `profile_photo` as a fallback.
        profilePhoto:
            (json['pet_image'] ?? json['profile_photo'])?.toString(),
        createdAt: json['created_at']?.toString(),
        updatedAt: json['updated_at']?.toString(),
      );
}
