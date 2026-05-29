import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';

class PetsState {
  final HavePets? havePets;
  final PetNurturing? petNurturing;
  final PetType? petType;
  final PetGender? petGender;
  final String? petName;
  final String? petBreed;
  final String? petWeight;
  final String? petOtherType;
  final String? petPhotoPath;
  final List<Pet> pets;
  final ErrorMessage? havePetsError;
  final ErrorMessage? petNurturingError;
  final ErrorMessage? petTypeError;
  final ErrorMessage? petGenderError;
  final ErrorMessage? petNameError;
  final ErrorMessage? petBreedError;
  final ErrorMessage? petWeightError;
  final ErrorMessage? petOtherTypeError;
  final bool isLoading;
  final String? currentEditingId;

  PetsState({
    this.havePets,
    this.petNurturing,
    this.petType,
    this.petGender,
    this.petName,
    this.petBreed,
    this.petWeight,
    this.petOtherType,
    this.petPhotoPath,
    this.pets = const [],
    this.havePetsError,
    this.petNurturingError,
    this.petTypeError,
    this.petGenderError,
    this.petNameError,
    this.petBreedError,
    this.petWeightError,
    this.petOtherTypeError,
    this.isLoading = false,
    this.currentEditingId,
  });

  PetsState copyWith({
    HavePets? havePets,
    PetNurturing? petNurturing,
    PetType? petType,
    PetGender? petGender,
    String? petName,
    String? petBreed,
    String? petWeight,
    String? petOtherType,
    String? petPhotoPath,
    List<Pet>? pets,
    ErrorMessage? havePetsError,
    ErrorMessage? petNurturingError,
    ErrorMessage? petTypeError,
    ErrorMessage? petGenderError,
    ErrorMessage? petNameError,
    ErrorMessage? petBreedError,
    ErrorMessage? petWeightError,
    ErrorMessage? petOtherTypeError,
    bool? isLoading,
    String? currentEditingId,
    // Add flags to explicitly clear errors
    bool clearHavePetsError = false,
    bool clearPetNurturingError = false,
    bool clearPetTypeError = false,
    bool clearPetGenderError = false,
    bool clearPetNameError = false,
    bool clearPetBreedError = false,
    bool clearPetWeightError = false,
    bool clearPetOtherTypeError = false,
    bool clearPetPhotoPath = false,
  }) {
    return PetsState(
      havePets: havePets ?? this.havePets,
      petNurturing: petNurturing ?? this.petNurturing,
      petType: petType ?? this.petType,
      petGender: petGender ?? this.petGender,
      petName: petName ?? this.petName,
      petBreed: petBreed ?? this.petBreed,
      petWeight: petWeight ?? this.petWeight,
      petOtherType: petOtherType ?? this.petOtherType,
      petPhotoPath: clearPetPhotoPath ? null : (petPhotoPath ?? this.petPhotoPath),
      pets: pets ?? this.pets,
      havePetsError: clearHavePetsError ? null : (havePetsError ?? this.havePetsError),
      petNurturingError: clearPetNurturingError ? null : (petNurturingError ?? this.petNurturingError),
      petTypeError: clearPetTypeError ? null : (petTypeError ?? this.petTypeError),
      petGenderError: clearPetGenderError ? null : (petGenderError ?? this.petGenderError),
      petNameError: clearPetNameError ? null : (petNameError ?? this.petNameError),
      petBreedError: clearPetBreedError ? null : (petBreedError ?? this.petBreedError),
      petWeightError: clearPetWeightError ? null : (petWeightError ?? this.petWeightError),
      petOtherTypeError: clearPetOtherTypeError ? null : (petOtherTypeError ?? this.petOtherTypeError),
      isLoading: isLoading ?? this.isLoading,
      currentEditingId: currentEditingId ?? this.currentEditingId,
    );
  }
}

// Keep the rest of your classes unchanged
class Pet {
  final String? id;
  final PetNurturing? petNurturing;
  final PetType? petType;
  final PetGender? petGender;
  final String? petName;
  final String? petBreed;
  final String? petWeight;
  final String? petOtherType;
  final String? petPhotoPath;

  Pet({
    this.id,
    this.petNurturing,
    this.petType,
    this.petGender,
    this.petName,
    this.petBreed,
    this.petWeight,
    this.petOtherType,
    this.petPhotoPath,
  });

  @override
  String toString() {
    return 'Pet(id: $id, petNurturing: $petNurturing, petType: $petType, petGender: $petGender, petName: $petName, petBreed: $petBreed, petWeight: $petWeight, petOtherType: $petOtherType)';
  }
}

enum HavePets {
  yes("Yes", true),
  no("No", false);

  final String label;
  final bool value;
  const HavePets(this.label, this.value);
}

enum PetNurturing {
  yes("Yes", true),
  no("No", false);

  final String label;
  final bool value;
  const PetNurturing(this.label, this.value);
}

enum PetType {
  dog("Dog"),
  cat("Cat"),
  bird("Bird"),
  hamster("Hamster"),
  snake("Snake"),
  other("Other");

  final String label;
  const PetType(this.label);
}

enum PetGender {
  male("Male"),
  female("Female"),
  unknown("Unknown");

  final String label;
  const PetGender(this.label);
}