class PetData {
  final bool hasPet;
  final String petType;
  final String breedType;
  final String weight;
  final String gender;
  final bool isNeutered;
  final String animalDescription;

  PetData({
    required this.hasPet,
    required this.petType,
    required this.breedType,
    required this.weight,
    required this.gender,
    required this.isNeutered,
    required this.animalDescription,
  });

  Map<String, dynamic> toJson() {
    return {
      "has_pet": hasPet,
      "pet_type": petType,
      "breed_type": breedType,
      "weight": weight,
      "gender": gender,
      "is_neutered": isNeutered,
      "animal_description": animalDescription,
    };
  }
}

class PetsModel {
  final String type;
  final List<PetData> data;

  PetsModel({required this.type, required this.data});

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "data": data.map((e) => e.toJson()).toList(),
    };
  }
}
