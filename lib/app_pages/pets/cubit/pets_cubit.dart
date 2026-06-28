// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
// import 'package:revun/app_pages/pets/cubit/pets_state.dart';
// import 'package:revun/routes/app_pages.dart';
// import 'package:revun/utils/navigation.dart';
//
// import '../../../api/api_service/account_details.dart';
// import '../../../api/base_service.dart';
// import '../../../models/account_details/pets_model.dart';
//
// class PetsCubit extends Cubit<PetsState> {
//   PetsCubit() : super(PetsState());
//   final BaseService _apiService = BaseService();
//   void addAdditionalPet() {
//     final petList = List.of(state.pets);
//     petList.add(
//       Pet(
//         petBreed: state.petBreed,
//         petWeight: state.petWeight,
//         petGender: state.petGender,
//         petNurturing: state.petNurturing,
//         petType: state.petType,
//         petOtherType: state.petOtherType,
//       ),
//     );
//     emit(PetsState(pets: petList, havePets: HavePets.yes));
//   }
//
//   Future<void> savePetsDetails() async {
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       // Convert UI state to PetData list
//       final pets = state.pets.map((pet) {
//         return PetData(
//           hasPet: true,
//           petType: pet.petType?.name ?? "",
//           breedType: pet.petBreed ?? "",
//           weight: pet.petWeight ?? "",
//           gender: pet.petGender?.name ?? "",
//           isNeutered: pet.petNurturing == PetNurturing.yes,
//           animalDescription: "Friendly and energetic", // or from state
//         );
//       }).toList();
//
//       final model = PetsModel(type: "PETS", data: pets);
//
//       log("🐶 Saving pets: ${model.toJson()}");
//
//       final response = await AccountDetailsService.savePets(model);
//
//       if (response != null && response['success'] == true) {
//         log("✅ Pets saved successfully: ${response['message']}");
//       } else {
//         log("❌ Failed to save pets: ${response?['message']}");
//       }
//     } catch (e) {
//       log("Error saving pets: $e");
//     } finally {
//       emit(state.copyWith(isLoading: false));
//     }
//   }
//
//
//   void onNextStep(BuildContext context) async {
//     // Add current pet to list before saving
//     final petList = List.of(state.pets);
//     petList.add(
//       Pet(
//         petBreed: state.petBreed,
//         petWeight: state.petWeight,
//         petGender: state.petGender,
//         petNurturing: state.petNurturing,
//         petType: state.petType,
//         petOtherType: state.petOtherType,
//       ),
//     );
//     emit(state.copyWith(pets: petList));
//
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       // Convert UI pets -> API pets
//       final pets = petList.map((pet) {
//         return PetData(
//           hasPet: true,
//           petType: pet.petType?.name ?? "",
//           breedType: pet.petBreed ?? "",
//           weight: pet.petWeight ?? "",
//           gender: pet.petGender?.name ?? "",
//           isNeutered: pet.petNurturing == PetNurturing.yes,
//           animalDescription: "Friendly and energetic",
//         );
//       }).toList();
//
//       final model = PetsModel(type: "PETS", data: pets);
//
//       log("➡️ Saving pets before navigation: ${model.toJson()}");
//
//       final response = await AccountDetailsService.savePets(model);
//
//       if (response != null && response['success'] == true) {
//         log("✅ Pets saved successfully: ${response['message']}");
//
//         // ✅ Navigate only on success
//         Navigator.of(context).pop();
//         NavigationService.navigateTo(AppRoutes.bankDetailsView);
//       } else {
//         log("❌ Failed to save pets: ${response?['message']}");
//         // You can show a snackbar/toast here
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response?['message'] ?? "Failed to save pets")),
//         );
//       }
//     } catch (e) {
//       log("Error saving pets on next step: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Something went wrong, please try again.")),
//       );
//     } finally {
//       emit(state.copyWith(isLoading: false));
//     }
//   }
//
//   void selectHavePets(HavePets? value) {
//     emit(state.copyWith(havePets: value));
//   }
//
//   void selectPetType(PetType? value) {
//     emit(state.copyWith(petType: value));
//   }
//
//   void updatePetBreed(String value) {
//     emit(state.copyWith(petBreed: value));
//   }
//
//   void updatePetWeight(String value) {
//     emit(state.copyWith(petWeight: value));
//   }
//
//   void selectPetGender(PetGender? value) {
//     emit(state.copyWith(petGender: value));
//   }
//
//   void selectPetNurturing(PetNurturing? value) {
//     emit(state.copyWith(petNurturing: value));
//   }
//
//   void updatePetOtherType(String value) {
//     emit(state.copyWith(petOtherType: value));
//   }
//
//   void init() {
//     emit(PetsState());
//   }
//
//   void checkFormValidation() {
//     ErrorMessage? havePetsError;
//     ErrorMessage? petTypeError;
//     ErrorMessage? petBreedError;
//     ErrorMessage? petWeightError;
//     ErrorMessage? petGenderError;
//     ErrorMessage? petNurturingError;
//     ErrorMessage? petOtherTypeError;
//
//     if (state.havePets == HavePets.no) {
//       havePetsError = null;
//     } else if (state.havePets == HavePets.yes) {
//       havePetsError = null; // No error for having pets
//     } else {
//       havePetsError = ErrorMessage(true, "Please select if you have pets");
//     }
//
//     if (state.petType == null) {
//       petTypeError = ErrorMessage(true, "Please select a pet type");
//     } else {
//       petTypeError = null;
//     }
//
//     if (state.petType == PetType.hamster) {
//       petBreedError = null; // Hamsters don't require breed
//       petWeightError = null; // Hamsters don't require weight
//       petGenderError = null; // Hamsters don't require gender
//       petNurturingError = null; // Hamsters don't require nurturing
//       petOtherTypeError = null; // Hamsters don't require other type
//     } else {
//       if (state.petBreed == null || state.petBreed!.isEmpty) {
//         petBreedError = ErrorMessage(true, "Pet breed is required");
//       } else {
//         petBreedError = null;
//         petWeightError = null;
//         petGenderError = null;
//         petNurturingError = null;
//         petOtherTypeError = null;
//       }
//       if (state.petWeight == null || state.petWeight!.isEmpty) {
//         petWeightError = ErrorMessage(true, "Pet weight is required");
//       } else {
//         petWeightError = null;
//       }
//       if (state.petGender == null) {
//         petGenderError = ErrorMessage(true, "Pet gender is required");
//       } else {
//         petGenderError = null;
//       }
//       if (state.petNurturing == null) {
//         petNurturingError = ErrorMessage(true, "Pet nurturing is required");
//       } else {
//         petNurturingError = null;
//       }
//       if (state.petOtherType == null || state.petOtherType!.isEmpty) {
//         petOtherTypeError = ErrorMessage(true, "Pet other type is required");
//       } else {
//         petOtherTypeError = null;
//       }
//     }
//     emit(
//       state.copyWith(
//         havePetsError: havePetsError,
//         petTypeError: petTypeError,
//         petBreedError: petBreedError,
//         petWeightError: petWeightError,
//         petGenderError: petGenderError,
//         petNurturingError: petNurturingError,
//         petOtherTypeError: petOtherTypeError,
//       ),
//     );
//   }
//
//   bool get isFormValid {
//     if (state.havePets == HavePets.no) {
//       return true;
//     }
//     if (state.havePets == HavePets.yes) {
//       switch (state.petType) {
//         case PetType.dog:
//         case PetType.cat:
//           return state.petBreed != null &&
//               state.petBreed?.isEmpty == false &&
//               state.petWeight != null &&
//               state.petWeight?.isEmpty == false &&
//               state.petGender != null &&
//               state.petNurturing != null;
//         case PetType.bird:
//         case PetType.snake:
//           return state.petBreed != null &&
//               state.petBreed?.isEmpty == false &&
//               state.petWeight != null &&
//               state.petWeight?.isEmpty == false;
//         case PetType.hamster:
//           return true;
//         case PetType.other:
//           return state.petOtherType != null &&
//               state.petOtherType?.isEmpty == false &&
//               state.petWeight != null &&
//               state.petWeight?.isEmpty == false;
//         default:
//           return false;
//       }
//     }
//     return false;
//   }
//
//
//
//
//
//
//
//
//
//
//
//   // Add these methods to your existing PetsCubit class
//
//   /// Load all pet data (for when the list page opens)
//   void loadAllPetData() {
//     // This could load from API or local storage
//     // For now, it uses the existing state.pets
//     emit(state.copyWith(isLoading: false));
//   }
//   Future<void> loadAllPetsData() async {
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       // Replace with your actual API endpoint for fetching vehicles
//       final response = await _apiService.get(
//         '/account-information?type=PETS',
//       );
//       if (response != null && response['success'] == true) {
//         final data = response['data'];
//         if (data != null && data is List) {
//           List<PetsModel> petsList = [];
//
//           for (var item in data) {
//             final vehicleData = _mapApiDataToVehicle(item);
//             if (vehicleData != null) {
//               vehicleList.add(vehicleData);
//             }
//           }
//
//           emit(state.copyWith(
//             vehicles: vehicleList,
//             haveVehicle: vehicleList.isNotEmpty ? HaveVehicle.yes : HaveVehicle.no,
//             isLoading: false,
//           ));
//           log('Loaded ${vehicleList.length} vehicles');
//         } else {
//           emit(state.copyWith(
//             vehicles: [],
//             haveVehicle: HaveVehicle.no,
//             isLoading: false,
//           ));
//         }
//       } else {
//         emit(state.copyWith(
//           vehicles: [],
//           haveVehicle: HaveVehicle.no,
//           isLoading: false,
//         ));
//       }
//     } catch (e) {
//       log('Error loading all vehicle data: $e');
//       emit(state.copyWith(
//         isLoading: false,
//         // You can add error message handling here if your state supports it
//       ));
//     }
//   }
//
//   /// Delete selected pets by indices
//   void deleteSelectedPets(List<int> selectedIndices) {
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       final petList = List.of(state.pets);
//
//       // Sort indices in descending order to avoid index shifting issues
//       selectedIndices.sort((a, b) => b.compareTo(a));
//
//       // Remove pets at selected indices
//       for (int index in selectedIndices) {
//         if (index >= 0 && index < petList.length) {
//           petList.removeAt(index);
//         }
//       }
//
//       emit(state.copyWith(pets: petList, isLoading: false));
//
//       // Optionally save to API
//       // savePetsDetails();
//
//     } catch (e) {
//       log("Error deleting selected pets: $e");
//       emit(state.copyWith(isLoading: false));
//     }
//   }
//
//   /// Edit a specific pet
//   void editPet(Pet pet, int index) {
//     // Set the current form data to the selected pet's data
//     emit(state.copyWith(
//       petType: pet.petType,
//       petBreed: pet.petBreed,
//       petWeight: pet.petWeight,
//       petGender: pet.petGender,
//       petNurturing: pet.petNurturing,
//       petOtherType: pet.petOtherType,
//       havePets: HavePets.yes,
//       // You might want to store the edit index
//       // editingIndex: index,
//     ));
//   }
//
//   /// Clear the pet form (for adding new pet)
//   void clearPetForm() {
//     emit(PetsState(
//       havePets: HavePets.yes,
//       pets: state.pets, // Keep existing pets
//     ));
//   }
//
//   /// Update an existing pet (if editing)
//   void updateExistingPet(int editIndex) {
//     try {
//       final petList = List.of(state.pets);
//
//       if (editIndex >= 0 && editIndex < petList.length) {
//         // Update the pet at the specified index
//         petList[editIndex] = Pet(
//           petBreed: state.petBreed,
//           petWeight: state.petWeight,
//           petGender: state.petGender,
//           petNurturing: state.petNurturing,
//           petType: state.petType,
//           petOtherType: state.petOtherType,
//         );
//
//         emit(state.copyWith(pets: petList));
//
//         // Optionally save to API
//         // savePetsDetails();
//       }
//     } catch (e) {
//       log("Error updating existing pet: $e");
//     }
//   }
//
//
//
//
// }

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:revun/app_pages/pets/cubit/pets_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../../api/api_service/account_details.dart';
import '../../../api/base_service.dart';
import '../../../models/account_details/pets_model.dart';
import '../../account_details/cubit/account_details_cubit.dart';

class PetsCubit extends Cubit<PetsState> {
  PetsCubit() : super(PetsState());
  final BaseService _apiService = BaseService();
  // void init() {
  //   emit(PetsState());
  //   loadAllPetData();
  // }

  void selectHavePets(HavePets? value) {
    if (value == HavePets.no) {
      // Clear all pet-related errors when "No" is selected
      emit(
        state.copyWith(
          havePets: value,
          clearHavePetsError: true,
          clearPetTypeError: true,
          clearPetBreedError: true,
          clearPetWeightError: true,
          clearPetGenderError: true,
          clearPetNurturingError: true,
          clearPetOtherTypeError: true,
        ),
      );
    } else {
      emit(state.copyWith(havePets: value, clearHavePetsError: true));
    }
  }

  void selectPetType(PetType? value) {
    emit(state.copyWith(petType: value, clearPetTypeError: true));
    print("Pet type selected: $value, isFormValid: $isFormValid");
  }

  void updatePetName(String value) {
    emit(state.copyWith(petName: value, clearPetNameError: value.isNotEmpty));
    print("Pet name changed: '$value', isFormValid: $isFormValid");
  }

  void updatePetBreed(String value) {
    emit(state.copyWith(petBreed: value, clearPetBreedError: value.isNotEmpty));
    print("Pet breed changed: '$value', isFormValid: $isFormValid");
  }

  void updatePetWeight(String value) {
    emit(
      state.copyWith(petWeight: value, clearPetWeightError: value.isNotEmpty),
    );
    print("Pet weight changed: '$value', isFormValid: $isFormValid");
  }

  void selectPetGender(PetGender? value) {
    emit(state.copyWith(petGender: value, clearPetGenderError: true));
    print("Pet gender selected: $value, isFormValid: $isFormValid");
  }

  void selectPetNurturing(PetNurturing? value) {
    emit(state.copyWith(petNurturing: value, clearPetNurturingError: true));
    print("Pet nurturing selected: $value, isFormValid: $isFormValid");
  }

  void updatePetOtherType(String value) {
    emit(
      state.copyWith(
        petOtherType: value,
        clearPetOtherTypeError: value.isNotEmpty,
      ),
    );
    print("Pet other type changed: '$value', isFormValid: $isFormValid");
  }

  void updatePetPhoto(String? path) {
    if (path == null) {
      emit(state.copyWith(clearPetPhotoPath: true));
    } else {
      emit(state.copyWith(petPhotoPath: path));
    }
  }

  void onNextStep(BuildContext context) async {
    if (!validatePetForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).petsFillAllRequiredFields),
        ),
      );
      return;
    }

    try {
      emit(state.copyWith(isLoading: true));

      // Save the current pet data to API (handles both add and edit)
      final success = await savePetData();

      if (success) {
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        loadAllPetData();
        // Go two steps back after a successful save.
        Navigator.of(context).pop();
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).petsFailedToSavePetData,
            ),
          ),
        );
      }
    } catch (e) {
      log("Error saving pets on next step: $e");
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text("Something went wrong, please try again.")),
      // );
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Persists a "No pets" selection (has_pet: false) and exits the flow.
  /// Without this the "No" choice was never saved — the user just popped back.
  Future<void> onNoPets(BuildContext context) async {
    try {
      emit(state.copyWith(isLoading: true));

      final Map<String, dynamic> requestData = {
        'type': 'PETS',
        'data': [
          {'has_pet': false},
        ],
      };
      log("Saving no-pets: $requestData");

      final response = await _apiService.post(
        '/account-information',
        data: requestData,
      );

      final success = response != null && response['success'] == true;
      if (success) {
        if (context.mounted) {
          context.read<AccountDetailsCubit>().fetchAccountInformation();
          Navigator.of(context).pop();
        }
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).petsFailedToSave),
          ),
        );
      }
    } catch (e) {
      log("Error saving no-pets: $e");
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  void addAdditionalPet() {
    if (state.havePets == HavePets.yes) {
      Pet newPet = Pet(
        petBreed: state.petBreed,
        petWeight: state.petWeight,
        petGender: state.petGender,
        petNurturing: state.petNurturing,
        petType: state.petType,
        petName: state.petName,
        petOtherType: state.petOtherType,
      );

      List<Pet> updatedPets = [...state.pets ?? [], newPet];

      emit(
        state.copyWith(
          pets: updatedPets,
          petType: null,
          petBreed: null,
          petWeight: null,
          petGender: null,
          petNurturing: null,
          petName: null,
          petOtherType: null,
        ),
      );

      print("Pet added successfully! Total pets: ${updatedPets.length}");
    }
  }

  void checkFormValidation() {
    ErrorMessage? havePetsError;
    ErrorMessage? petTypeError;
    ErrorMessage? petNameError;
    ErrorMessage? petBreedError;
    ErrorMessage? petWeightError;
    ErrorMessage? petGenderError;
    ErrorMessage? petNurturingError;
    ErrorMessage? petOtherTypeError;

    if (state.havePets == null) {
      havePetsError = ErrorMessage(true, "Please select whether you have pets");
    } else {
      havePetsError = null;
    }

    if (state.havePets == HavePets.yes) {
      if (state.petType == null) {
        petTypeError = ErrorMessage(true, "Pet type is required");
      } else {
        petTypeError = null;
      }

      // Name is required for every type that shows the name field (all but
      // hamster).
      if (state.petType != null && state.petType != PetType.hamster) {
        if (state.petName == null || state.petName!.isEmpty) {
          petNameError = ErrorMessage(true, "Pet name is required");
        } else {
          petNameError = null;
        }
      } else {
        petNameError = null;
      }

      if (state.petType == PetType.hamster) {
        petBreedError = null;
        petWeightError = null;
        petGenderError = null;
        petNurturingError = null;
        petOtherTypeError = null;
      } else {
        if (state.petBreed == null || state.petBreed!.isEmpty) {
          petBreedError = ErrorMessage(true, "Pet breed is required");
        } else {
          petBreedError = null;
        }
        if (state.petWeight == null || state.petWeight!.isEmpty) {
          petWeightError = ErrorMessage(true, "Pet weight is required");
        } else {
          petWeightError = null;
        }
        if (state.petGender == null) {
          petGenderError = ErrorMessage(true, "Pet gender is required");
        } else {
          petGenderError = null;
        }
        if (state.petNurturing == null) {
          petNurturingError = ErrorMessage(true, "Pet nurturing is required");
        } else {
          petNurturingError = null;
        }
        if (state.petType == PetType.other &&
            (state.petOtherType == null || state.petOtherType!.isEmpty)) {
          petOtherTypeError = ErrorMessage(true, "Pet other type is required");
        } else {
          petOtherTypeError = null;
        }
      }
    } else {
      // If no pets, clear all other errors
      petTypeError = null;
      petNameError = null;
      petBreedError = null;
      petWeightError = null;
      petGenderError = null;
      petNurturingError = null;
      petOtherTypeError = null;
    }

    emit(
      state.copyWith(
        havePetsError: havePetsError,
        petTypeError: petTypeError,
        petNameError: petNameError,
        petBreedError: petBreedError,
        petWeightError: petWeightError,
        petGenderError: petGenderError,
        petNurturingError: petNurturingError,
        petOtherTypeError: petOtherTypeError,
      ),
    );
  }

  void clearAllErrors() {
    emit(
      state.copyWith(
        havePetsError: null,
        petTypeError: null,
        petBreedError: null,
        petWeightError: null,
        petGenderError: null,
        petNurturingError: null,
        petOtherTypeError: null,
      ),
    );
  }

  bool get isFormValid {
    if (state.havePets == null) {
      print("isFormValid: false - havePets is null");
      return false;
    }
    if (state.havePets == HavePets.no) {
      print("isFormValid: true - havePets is no");
      return true;
    }

    if (state.havePets == HavePets.yes) {
      switch (state.petType) {
        case PetType.dog:
        case PetType.cat:
          bool isValid =
              state.petName != null &&
              state.petName?.isEmpty == false &&
              state.petBreed != null &&
              state.petBreed?.isEmpty == false &&
              state.petWeight != null &&
              state.petWeight?.isEmpty == false &&
              state.petGender != null &&
              state.petNurturing != null;
          print("isFormValid (dog/cat): $isValid");
          return isValid;
        case PetType.bird:
        case PetType.snake:
          bool isValid =
              state.petName != null &&
              state.petName?.isEmpty == false &&
              state.petBreed != null &&
              state.petBreed?.isEmpty == false &&
              state.petWeight != null &&
              state.petWeight?.isEmpty == false;
          print("isFormValid (bird/snake): $isValid");
          return isValid;
        case PetType.hamster:
          print("isFormValid (hamster): true");
          return true;
        case PetType.other:
          bool isValid =
              state.petName != null &&
              state.petName?.isEmpty == false &&
              state.petOtherType != null &&
              state.petOtherType?.isEmpty == false &&
              state.petWeight != null &&
              state.petWeight?.isEmpty == false;
          print("isFormValid (other): $isValid");
          return isValid;
        default:
          print("isFormValid: false - no pet type selected");
          return false;
      }
    }
    return false;
  }

  bool get isPhotoPageValid {
    return isFormValid &&
        state.petPhotoPath != null &&
        state.petPhotoPath!.isNotEmpty;
  }

  bool get isStep1Valid {
    return state.havePets != null;
  }

  // Validates step 1 (PetsView) — does NOT require gender/nurturing
  bool get isPetDetailsValid {
    if (state.havePets == null) return false;
    if (state.havePets == HavePets.no) return true;
    if (state.havePets == HavePets.yes) {
      switch (state.petType) {
        case PetType.dog:
        case PetType.cat:
          return state.petName != null &&
              state.petName!.isNotEmpty &&
              state.petBreed != null &&
              state.petBreed!.isNotEmpty &&
              state.petWeight != null &&
              state.petWeight!.isNotEmpty;
        case PetType.bird:
        case PetType.snake:
          return state.petName != null &&
              state.petName!.isNotEmpty &&
              state.petBreed != null &&
              state.petBreed!.isNotEmpty &&
              state.petWeight != null &&
              state.petWeight!.isNotEmpty;
        case PetType.hamster:
          return true;
        case PetType.other:
          return state.petName != null &&
              state.petName!.isNotEmpty &&
              state.petOtherType != null &&
              state.petOtherType!.isNotEmpty &&
              state.petWeight != null &&
              state.petWeight!.isNotEmpty;
        default:
          return false;
      }
    }
    return false;
  }

  bool get hasPets {
    return state.pets != null && state.pets!.isNotEmpty;
  }

  int get petCount {
    return state.pets?.length ?? 0;
  }

  // ========== API Integration Methods ==========

  // Load all pet data from API
  Future<void> loadAllPetData() async {
    try {
      log('loadAllPetData called - starting to fetch pets...');
      emit(state.copyWith(isLoading: true));

      // Replace with your actual API endpoint for fetching pets
      final response = await _apiService.get('/account-information?type=PETS');
      log('API response received: $response');
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data is List) {
          List<Pet> petList = [];

          for (var item in data) {
            final petData = _mapApiDataToPet(item);
            if (petData != null) {
              petList.add(petData);
            }
          }

          emit(
            state.copyWith(
              pets: petList,
              havePets: petList.isNotEmpty ? HavePets.yes : HavePets.no,
              isLoading: false,
            ),
          );
          log('Loaded ${petList.length} pets');
        } else {
          log('No pets data found, setting empty list');
          emit(
            state.copyWith(pets: [], havePets: HavePets.no, isLoading: false),
          );
        }
      } else {
        log('API returned error or no success, setting empty list');
        emit(state.copyWith(pets: [], havePets: HavePets.no, isLoading: false));
      }
    } catch (e) {
      log('`: $e');
      emit(state.copyWith(pets: [], havePets: HavePets.no, isLoading: false));
    }
  }

  // Map API data to Pet object
  Pet? _mapApiDataToPet(Map<String, dynamic> apiData) {
    try {
      // Map pet type string to enum
      PetType? petType;
      final typeStr =
          apiData['pet_type']?.toString() ?? apiData['petType']?.toString();
      if (typeStr != null) {
        petType =
            PetType.values
                .where(
                  (type) => type.name.toLowerCase() == typeStr.toLowerCase(),
                )
                .firstOrNull;
      }

      // Map pet gender string to enum
      PetGender? petGender;
      final genderStr = apiData['gender']?.toString();
      if (genderStr != null) {
        petGender =
            PetGender.values
                .where(
                  (gender) =>
                      gender.name.toLowerCase() == genderStr.toLowerCase(),
                )
                .firstOrNull;
      }

      // Map nurturing status
      PetNurturing? petNurturing;
      final isNeutered = apiData['is_neutered'] ?? apiData['isNeutered'];
      if (isNeutered != null) {
        petNurturing = isNeutered == true ? PetNurturing.yes : PetNurturing.no;
      }

      return Pet(
        id: apiData['id']?.toString(),
        petType: petType,
        petName: apiData['pet_name']?.toString() ?? apiData['name']?.toString(),
        petBreed:
            apiData['breed_type']?.toString() ??
            apiData['breedType']?.toString(),
        petWeight: apiData['weight']?.toString(),
        petGender: petGender,
        petNurturing: petNurturing,
        petOtherType:
            apiData['animal_description']?.toString() ??
            apiData['animalDescription']?.toString(),
        petPhotoPath:
            apiData['pet_image']?.toString() ??
            apiData['photo_url']?.toString() ??
            apiData['photoUrl']?.toString() ??
            apiData['photo']?.toString(),
      );
    } catch (e) {
      log('Error mapping API data to Pet: $e');
      return null;
    }
  }

  // Add these methods to your existing PetsCubit class

  // Add currentEditingId to your PetsState class first:
  // final String? currentEditingId;

  // Method to add current pet and prepare for next one
  Future<void> addCurrentPetAndPrepareNext(BuildContext context) async {
    try {
      print("Adding current pet and preparing for next...");

      // First validate the current form
      if (!validatePetForm()) {
        print("Form validation failed");
        return;
      }

      emit(state.copyWith(isLoading: true));

      // Save the current pet data to API
      final success = await savePetData();

      if (success) {
        print("Current pet saved successfully");
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).petsDataAddedSuccessfully),
            backgroundColor: Colors.green,
          ),
        );
        // Reload all pets from API to get the updated list
        await loadAllPetData();

        // Clear the form for next pet
        clearPetFormForNewEntry();

        print(
          "Form cleared for next pet. Total pets: ${state.pets?.length ?? 0}",
        );
      } else {
        emit(state.copyWith(isLoading: false));
        print("Failed to save current pet");
      }
    } catch (e) {
      print("Error in addCurrentPetAndPrepareNext: $e");
      emit(state.copyWith(isLoading: false));
    }
  }

  // Save current pet form data to API
  Future<bool> savePetData() async {
    try {
      emit(state.copyWith(isLoading: true));

      // Create the data structure for API
      Map<String, dynamic> dataItem = {
        'has_pet': true,
        'pet_type': state.petType?.name ?? "",
        'pet_name': state.petName ?? "",
        'breed_type': state.petBreed ?? "",
        'weight': state.petWeight ?? "",
        'gender': state.petGender?.name ?? "",
        'is_neutered': state.petNurturing == PetNurturing.yes,
        'animal_description': state.petOtherType ?? "Friendly and energetic",
      };

      // Add ID if updating existing record
      if (state.currentEditingId != null &&
          state.currentEditingId!.isNotEmpty) {
        dataItem['_id'] = state.currentEditingId;
      }

      final Map<String, dynamic> requestData = {
        'type': 'PETS',
        'data': [dataItem],
      };

      log("Saving pet data: $requestData");

      final response = await _apiService.post(
        '/account-information',
        data: requestData,
      );

      if (response != null && response['success'] == true) {
        log('Pet data saved successfully');

        // Resolve the saved pet's id: an edit keeps currentEditingId, a newly
        // created pet gets its id from the API response (data.first.id).
        String? petId = state.currentEditingId;
        if (petId == null || petId.isEmpty) {
          final responseData = response['data'];
          if (responseData is List && responseData.isNotEmpty) {
            petId = responseData.first['id']?.toString();
          }
        }

        // Upload the freshly-picked pet photo against the saved pet.
        if (petId != null && petId.isNotEmpty) {
          await _uploadPetImage(petId);
        }

        emit(state.copyWith(isLoading: false));
        // Clear the currentEditingId after successful save
        emit(state.copyWith(currentEditingId: null));

        return true;
      } else {
        emit(state.copyWith(isLoading: false));
        log('Failed to save pet data: $response');
        return false;
      }
    } catch (e) {
      log('Error saving pet data: $e');
      emit(state.copyWith(isLoading: false));
      return false;
    }
  }

  /// Uploads the currently-selected pet photo for [petId]. No-ops when the path
  /// is empty or already a remote URL (an unchanged photo from an edited pet).
  Future<void> _uploadPetImage(String petId) async {
    final path = state.petPhotoPath;
    if (path == null || path.isEmpty || path.startsWith('http')) return;

    try {
      final response = await AccountDetailsService.uploadPetImage(
        petId: petId,
        filePath: path,
      );
      log('Pet image upload response: $response');
    } catch (e) {
      log('Error uploading pet image: $e');
    }
  }

  // Validate pet form
  bool validatePetForm() {
    bool isValid = true;
    Map<String, ErrorMessage?> updates = {};

    // Validate havePets selection
    if (state.havePets == null) {
      updates['havePetsError'] = ErrorMessage(
        true,
        'Please select whether you have pets',
      );
      isValid = false;
    } else {
      updates['havePetsError'] = null;
    }

    // If user has pets, validate pet details
    if (state.havePets == HavePets.yes) {
      // Pet name is required for every type that shows the name field
      // (all types except hamster).
      if (state.petType != null && state.petType != PetType.hamster) {
        if (state.petName == null || state.petName!.isEmpty) {
          updates['petNameError'] = ErrorMessage(true, 'Please enter pet name');
          isValid = false;
        } else {
          updates['petNameError'] = null;
        }
      } else {
        updates['petNameError'] = null;
      }

      if (state.petType == null) {
        updates['petTypeError'] = ErrorMessage(true, 'Please select pet type');
        isValid = false;
      } else {
        updates['petTypeError'] = null;
      }

      // Different validation rules based on pet type
      switch (state.petType) {
        case PetType.dog:
        case PetType.cat:
          if (state.petBreed == null || state.petBreed!.isEmpty) {
            updates['petBreedError'] = ErrorMessage(
              true,
              'Please enter pet breed',
            );
            isValid = false;
          } else {
            updates['petBreedError'] = null;
          }

          if (state.petWeight == null || state.petWeight!.isEmpty) {
            updates['petWeightError'] = ErrorMessage(
              true,
              'Please enter pet weight',
            );
            isValid = false;
          } else {
            updates['petWeightError'] = null;
          }

          if (state.petGender == null) {
            updates['petGenderError'] = ErrorMessage(
              true,
              'Please select pet gender',
            );
            isValid = false;
          } else {
            updates['petGenderError'] = null;
          }

          if (state.petNurturing == null) {
            updates['petNurturingError'] = ErrorMessage(
              true,
              'Please select nurturing status',
            );
            isValid = false;
          } else {
            updates['petNurturingError'] = null;
          }
          break;

        case PetType.bird:
        case PetType.snake:
          if (state.petBreed == null || state.petBreed!.isEmpty) {
            updates['petBreedError'] = ErrorMessage(
              true,
              'Please enter pet breed',
            );
            isValid = false;
          } else {
            updates['petBreedError'] = null;
          }

          if (state.petWeight == null || state.petWeight!.isEmpty) {
            updates['petWeightError'] = ErrorMessage(
              true,
              'Please enter pet weight',
            );
            isValid = false;
          } else {
            updates['petWeightError'] = null;
          }
          break;

        case PetType.hamster:
          // Hamsters don't require additional fields
          break;

        case PetType.other:
          if (state.petOtherType == null || state.petOtherType!.isEmpty) {
            updates['petOtherTypeError'] = ErrorMessage(
              true,
              'Please enter pet description',
            );
            isValid = false;
          } else {
            updates['petOtherTypeError'] = null;
          }

          if (state.petWeight == null || state.petWeight!.isEmpty) {
            updates['petWeightError'] = ErrorMessage(
              true,
              'Please enter pet weight',
            );
            isValid = false;
          } else {
            updates['petWeightError'] = null;
          }
          break;

        default:
          break;
      }
    }

    // Update state with validation results
    emit(
      state.copyWith(
        havePetsError: updates['havePetsError'],
        petTypeError: updates['petTypeError'],
        petNameError: updates['petNameError'],
        petBreedError: updates['petBreedError'],
        petWeightError: updates['petWeightError'],
        petGenderError: updates['petGenderError'],
        petNurturingError: updates['petNurturingError'],
        petOtherTypeError: updates['petOtherTypeError'],
      ),
    );

    return isValid;
  }

  void editPet(Pet pet, int index) {
    final updatedState = state.copyWith(
      currentEditingId: pet.id,
      havePets: HavePets.yes,
      petType: pet.petType,
      petName: pet.petName ?? '',
      petBreed: pet.petBreed ?? '',
      petWeight: pet.petWeight ?? '',
      petGender: pet.petGender,
      petNurturing: pet.petNurturing,
      petOtherType: pet.petOtherType ?? '',
      havePetsError: null,
      petTypeError: null,
      petNameError: null,
      petBreedError: null,
      petWeightError: null,
      petGenderError: null,
      petNurturingError: null,
      petOtherTypeError: null,
    );

    if (pet.petPhotoPath != null && pet.petPhotoPath!.isNotEmpty) {
      emit(updatedState.copyWith(petPhotoPath: pet.petPhotoPath));
    } else {
      emit(updatedState.copyWith(clearPetPhotoPath: true));
    }
    log('Editing pet with ID: ${pet.id}');
  }

  // Update the existing deleteSelectedPets method for API integration
  Future<void> deleteSelectedPets(
    BuildContext context,
    List<int> selectedIndices,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));
      print("Deleting pets at indices: $selectedIndices");

      final currentList = List<Pet>.from(state.pets ?? []);
      List<Map<String, dynamic>> dataToDelete = [];

      // Create delete requests for selected items
      for (int index in selectedIndices) {
        if (index >= 0 && index < currentList.length) {
          final pet = currentList[index];

          if (pet.id != null && pet.id!.isNotEmpty) {
            // Use ID-based deletion if ID is available
            dataToDelete.add({'_id': pet.id, '_delete': 'true'});
          }
        }
      }

      if (dataToDelete.isNotEmpty) {
        final Map<String, dynamic> requestData = {
          'type': 'PETS',
          'data': dataToDelete,
        };

        log('Deleting pets: $requestData');

        final response = await _apiService.post(
          '/account-information',
          data: requestData,
        );

        if (response != null && response['success'] == true) {
          print("`mnkjknwdsjk`: $response");

          // Reload data from API after deletion
          clearPetFormForNewEntry();
          log('Calling loadAllPetData after deletion...');
          if (response['data'].isNotEmpty) {
            await loadAllPetData();
          }
          // await loadAllPetData();
          context.read<AccountDetailsCubit>().fetchAccountInformation();

          log('Deleted ${selectedIndices.length} pet(s) successfully');
        } else {
          log('Failed to delete pets: $response');
          emit(state.copyWith(isLoading: false));
        }
      } else {
        emit(state.copyWith(isLoading: false));
        log('No valid pets found for deletion');
      }
    } catch (e) {
      log('Error deleting pets: $e');
      emit(state.copyWith(isLoading: false));
    }
  }

  // Update the existing _mapApiDataToPet method to include ID
  //   @override
  //   Pet? _mapApiDataToPet(Map<String, dynamic> apiData) {
  //     try {
  //       // Map pet type string to enum
  //       PetType? petType;
  //       final typeStr = apiData['pet_type']?.toString() ?? apiData['petType']?.toString();
  //       if (typeStr != null) {
  //         petType = PetType.values
  //             .where((type) => type.name.toLowerCase() == typeStr.toLowerCase())
  //             .firstOrNull;
  //       }
  //
  //       // Map pet gender string to enum
  //       PetGender? petGender;
  //       final genderStr = apiData['gender']?.toString();
  //       if (genderStr != null) {
  //         petGender = PetGender.values
  //             .where((gender) => gender.name.toLowerCase() == genderStr.toLowerCase())
  //             .firstOrNull;
  //       }
  //
  //       // Map nurturing status
  //       PetNurturing? petNurturing;
  //       final isNeutered = apiData['is_neutered'] ?? apiData['isNeutered'];
  //       if (isNeutered != null) {
  //         petNurturing = isNeutered == true ? PetNurturing.yes : PetNurturing.no;
  //       }
  //
  //       return Pet(
  //         id: apiData['id']?.toString(), // Store ID for updates/deletes
  //         petType: petType,
  //         petBreed: apiData['breed_type']?.toString() ?? apiData['breedType']?.toString(),
  //         petWeight: apiData['weight']?.toString(),
  //         petGender: petGender,
  //         petNurturing: petNurturing,
  //         petOtherType: apiData['animal_description']?.toString() ?? apiData['animalDescription']?.toString(),
  //       );
  //     } catch (e) {
  //       log('Error mapping API data to Pet: $e');
  //       return null;
  //     }
  //   }

  // Clear pet form for new entry
  // Clear pet form for new entry
  void clearPetFormForNewEntry() {
    print("Clearing pet form for new entry");
    emit(
      PetsState(
        currentEditingId: null,
        havePets: null,
        petType: null,
        petName: null,
        petBreed: null,
        petWeight: null,
        petGender: null,
        petNurturing: null,
        petOtherType: null,
        petPhotoPath: null,
        pets: [],
        petTypeError: null,
        petNameError: null,
        petBreedError: null,
        petWeightError: null,
        petGenderError: null,
        petNurturingError: null,
        petOtherTypeError: null,
        havePetsError: null,
        isLoading: false,
      ),
    );

    print(
      "Form cleared for new entry, existing pets count: ${state.pets?.length ?? 0}",
    );
  }

  // Save pets details (existing method)
  // Future<void> savePetsDetails() async {
  //   try {
  //     emit(state.copyWith(isLoading: true));
  //
  //     // Convert UI state to PetData list
  //     final pets = state.pets?.map((pet) {
  //       return PetData(
  //         hasPet: true,
  //         petType: pet.petType?.name ?? "",
  //         breedType: pet.petBreed ?? "",
  //         weight: pet.petWeight ?? "",
  //         gender: pet.petGender?.name ?? "",
  //         isNeutered: pet.petNurturing == PetNurturing.yes,
  //         animalDescription: pet.petOtherType ?? "Friendly and energetic",
  //       );
  //     }).toList() ?? [];
  //
  //     final model = PetsModel(type: "PETS", data: pets);
  //
  //     log("🐶 Saving pets: ${model.toJson()}");
  //
  //     final response = await AccountDetailsService.savePets(model);
  //
  //     if (response != null && response['success'] == true) {
  //       log("✅ Pets saved successfully: ${response['message']}");
  //     } else {
  //       log("❌ Failed to save pets: ${response?['message']}");
  //     }
  //   } catch (e) {
  //     log("Error saving pets: $e");
  //   } finally {
  //     emit(state.copyWith(isLoading: false));
  //   }
  // }
}
