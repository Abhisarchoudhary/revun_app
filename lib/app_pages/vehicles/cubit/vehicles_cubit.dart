// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
// import 'package:revun/app_pages/vehicles/cubit/vehicles_state.dart';
// import 'package:revun/routes/app_pages.dart';
// import 'package:revun/utils/navigation.dart';
//
// import '../../../api/api_service/account_details.dart';
// import '../../../api/base_service.dart';
// import '../../../models/account_details/vehicle_model.dart';
//
// class VehiclesCubit extends Cubit<VehiclesState> {
//
//   VehiclesCubit() : super(VehiclesState());
//   final BaseService _apiService = BaseService();
//
//   void selectHaveVehicle(HaveVehicle? value) {
//     if (value == HaveVehicle.no) {
//       // Clear all vehicle-related errors when "No" is selected
//       emit(
//         state.copyWith(
//           haveVehicle: value,
//           haveVehicleError: null,
//           typeError: null,
//           makeError: null,
//           modelError: null,
//           licensePlateError: null,
//           ownershipError: null,
//         ),
//       );
//     } else {
//       emit(state.copyWith(haveVehicle: value, haveVehicleError: null));
//     }
//   }
//
//   void selectVehicleType(VehicleType? value) {
//     emit(
//       state.copyWith(
//         type: value,
//         typeError: value != null ? null : state.typeError,
//       ),
//     );
//     print("Vehicle type selected: $value, isFormValid: $isFormValid");
//   }
//
//   void selectVehicleMake(VehicleMake? value) {
//     emit(
//       state.copyWith(
//         make: value,
//         makeError: value != null ? null : state.makeError,
//       ),
//     );
//     print("Vehicle make selected: $value, isFormValid: $isFormValid");
//   }
//
//   void onVehicleModelChanged(String value) {
//     emit(
//       state.copyWith(
//         model: value,
//         modelError: value.isNotEmpty ? null : state.modelError,
//       ),
//     );
//     print("Vehicle model changed: '$value', isFormValid: $isFormValid");
//   }
//
//   void onVehicleLicensePlateChanged(String value) {
//     emit(
//       state.copyWith(
//         licensePlate: value,
//         licensePlateError: value.isNotEmpty ? null : state.licensePlateError,
//       ),
//     );
//     print("Vehicle license plate changed: '$value', isFormValid: $isFormValid");
//   }
//
//   void selectVehicleOwnership(VehicleOwnership? value) {
//     emit(
//       state.copyWith(
//         ownership: value,
//         ownershipError: value != null ? null : state.ownershipError,
//       ),
//     );
//     print("Vehicle ownership selected: $value, isFormValid: $isFormValid");
//   }
//
//   void onNextStep(BuildContext context) async {
//     final List<Vehicle> vehicleList = List<Vehicle>.from(state.vehicles ?? []);
//
//     vehicleList.add(
//       Vehicle(
//         type: state.type,
//         make: state.make,
//         model: state.model,
//         licensePlate: state.licensePlate,
//         ownership: state.ownership,
//       ),
//     );
//
//     emit(state.copyWith(vehicles: vehicleList));
//
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       final vehicles = vehicleList.map((v) {
//         return VehicleData(
//           type: v.type?.name ?? "",
//           make: v.make?.name ?? "",
//           model: v.model ?? "",
//           licensePlate: v.licensePlate ?? "",
//           carOwnership: v.ownership?.name ?? "",
//         );
//       }).toList();
//
//       final model = VehiclesModel(type: "VEHICLE_INFORMATION", data: vehicles);
//
//       log("➡️ Saving vehicles before navigation: ${model.toJson()}");
//
//       final response = await AccountDetailsService.saveVehicles(model);
//
//       if (response != null && response['success'] == true) {
//         log("✅ Vehicles saved successfully: ${response['message']}");
//
//         Navigator.of(context).pop();
//         NavigationService.navigateTo(AppRoutes.petsView);
//       } else {
//         log("❌ Failed to save vehicles: ${response?['message']}");
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response?['message'] ?? "Failed to save vehicles")),
//         );
//       }
//     } catch (e) {
//       log("Error saving vehicles on next step: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Something went wrong, please try again.")),
//       );
//     } finally {
//       emit(state.copyWith(isLoading: false));
//     }
//   }
//   void addAdditionalVehicle() {
//     if (state.haveVehicle == HaveVehicle.yes) {
//       Vehicle newVehicle = Vehicle(
//         type: state.type,
//         make: state.make,
//         model: state.model,
//         licensePlate: state.licensePlate,
//         ownership: state.ownership,
//       );
//
//       List<Vehicle> updatedVehicles = [...state.vehicles ?? [], newVehicle];
//
//       emit(
//         state.copyWith(
//           vehicles: updatedVehicles,
//           type: null,
//           make: null,
//           model: null,
//           licensePlate: null,
//           ownership: null,
//         ),
//       );
//
//       print(
//         "Vehicle added successfully! Total vehicles: ${updatedVehicles.length}",
//       );
//     }
//   }
//
//   void checkFormValidation() {
//     ErrorMessage? haveVehicleError;
//     ErrorMessage? typeError;
//     ErrorMessage? makeError;
//     ErrorMessage? modelError;
//     ErrorMessage? licensePlateError;
//     ErrorMessage? ownershipError;
//
//     if (state.haveVehicle == null) {
//       haveVehicleError = ErrorMessage(
//         true,
//         "Please select whether you have a vehicle",
//       );
//     } else {
//       haveVehicleError = null;
//     }
//
//     if (state.haveVehicle == HaveVehicle.yes) {
//       if (state.type == null) {
//         typeError = ErrorMessage(true, "Vehicle type is required");
//       } else {
//         typeError = null;
//       }
//       if (state.make == null) {
//         makeError = ErrorMessage(true, "Vehicle make is required");
//       } else {
//         makeError = null;
//       }
//       if (state.model == null || state.model!.isEmpty) {
//         modelError = ErrorMessage(true, "Vehicle model is required");
//       } else {
//         modelError = null;
//       }
//       if (state.licensePlate == null || state.licensePlate!.isEmpty) {
//         licensePlateError = ErrorMessage(true, "License plate is required");
//       } else {
//         licensePlateError = null;
//       }
//       if (state.ownership == null) {
//         ownershipError = ErrorMessage(true, "Ownership status is required");
//       } else {
//         ownershipError = null;
//       }
//     } else {
//       // If no vehicle, clear all other errors
//       typeError = null;
//       makeError = null;
//       modelError = null;
//       licensePlateError = null;
//       ownershipError = null;
//     }
//
//     emit(
//       state.copyWith(
//         haveVehicleError: haveVehicleError,
//         typeError: typeError,
//         makeError: makeError,
//         modelError: modelError,
//         licensePlateError: licensePlateError,
//         ownershipError: ownershipError,
//       ),
//     );
//   }
//
//   void clearAllErrors() {
//     emit(
//       state.copyWith(
//         haveVehicleError: null,
//         typeError: null,
//         makeError: null,
//         modelError: null,
//         licensePlateError: null,
//         ownershipError: null,
//       ),
//     );
//   }
//
//   bool get isFormValid {
//     if (state.haveVehicle == null) {
//       print("isFormValid: false - haveVehicle is null");
//       return false;
//     }
//     if (state.haveVehicle == HaveVehicle.no) {
//       print("isFormValid: true - haveVehicle is no");
//       return true;
//     }
//
//     // Check if current form fields are filled
//     bool currentFormValid =
//         state.type != null &&
//         state.make != null &&
//         state.model != null &&
//         state.model!.isNotEmpty &&
//         state.licensePlate != null &&
//         state.licensePlate!.isNotEmpty &&
//         state.ownership != null;
//
//     print(
//       "isFormValid: $currentFormValid - type: ${state.type}, make: ${state.make}, model: '${state.model}', licensePlate: '${state.licensePlate}', ownership: ${state.ownership}",
//     );
//     return currentFormValid;
//   }
//
//   bool get isStep1Valid {
//     return state.haveVehicle != null;
//   }
//
//   bool get hasVehicles {
//     return state.vehicles != null && state.vehicles!.isNotEmpty;
//   }
//
//   int get vehicleCount {
//     return state.vehicles?.length ?? 0;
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
//
//   // Add these methods to your VehiclesCubit class
//
//   // Load all vehicle data from API
//   Future<void> loadAllVehicleData() async {
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       // Replace with your actual API endpoint for fetching vehicles
//       final response = await _apiService.get(
//         '/account-information?type=VEHICLE_INFORMATION',
//       );
//       if (response != null && response['success'] == true) {
//         final data = response['data'];
//         if (data != null && data is List) {
//           List<Vehicle> vehicleList = [];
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
//   // Map API data to Vehicle object
//   Vehicle? _mapApiDataToVehicle(Map<String, dynamic> apiData) {
//     try {
//       // Map vehicle type string to enum
//       VehicleType? vehicleType;
//       final typeStr = apiData['type']?.toString();
//       if (typeStr != null) {
//         vehicleType = VehicleType.values
//             .where((type) => type.name.toLowerCase() == typeStr.toLowerCase())
//             .firstOrNull;
//       }
//
//       // Map vehicle make string to enum
//       VehicleMake? vehicleMake;
//       final makeStr = apiData['make']?.toString();
//       if (makeStr != null) {
//         vehicleMake = VehicleMake.values
//             .where((make) => make.name.toLowerCase() == makeStr.toLowerCase())
//             .firstOrNull;
//       }
//
//       // Map vehicle ownership string to enum
//       VehicleOwnership? vehicleOwnership;
//       final ownershipStr = apiData['car_ownership']?.toString() ?? apiData['carOwnership']?.toString();
//       if (ownershipStr != null) {
//         vehicleOwnership = VehicleOwnership.values
//             .where((ownership) => ownership.name.toLowerCase() == ownershipStr.toLowerCase())
//             .firstOrNull;
//       }
//
//       return Vehicle(
//         type: vehicleType,
//         make: vehicleMake,
//         model: apiData['model']?.toString(),
//         licensePlate: apiData['license_plate']?.toString() ?? apiData['licensePlate']?.toString(),
//         ownership: vehicleOwnership,
//       );
//     } catch (e) {
//       log('Error mapping API data to Vehicle: $e');
//       return null;
//     }
//   }
//
//   // Edit vehicle - populate form with selected vehicle data
//   void editVehicle(Vehicle vehicle, int index) {
//     emit(state.copyWith(
//       haveVehicle: HaveVehicle.yes,
//       type: vehicle.type,
//       make: vehicle.make,
//       model: vehicle.model,
//       licensePlate: vehicle.licensePlate,
//       ownership: vehicle.ownership,
//       // editingIndex: index, // You may need to add this to your state if editing is required
//     ));
//   }
//
//   // Delete selected vehicles
//   Future<void> deleteSelectedVehicles(List<int> selectedIndices) async {
//     try {
//       emit(state.copyWith(isLoading: true));
//
//       final currentList = List<Vehicle>.from(state.vehicles ?? []);
//
//       // Sort indices in descending order to avoid index shifting issues
//       selectedIndices.sort((a, b) => b.compareTo(a));
//
//       // Remove selected items from the list
//       for (int index in selectedIndices) {
//         if (index >= 0 && index < currentList.length) {
//           currentList.removeAt(index);
//         }
//       }
//
//       // Update the API with the remaining vehicles
//       // await _saveAllVehicleDataToApi(currentList);
//
//       emit(state.copyWith(
//         vehicles: currentList,
//         haveVehicle: currentList.isNotEmpty ? HaveVehicle.yes : HaveVehicle.no,
//         isLoading: false,
//       ));
//
//       log('Deleted ${selectedIndices.length} vehicle(s)');
//     } catch (e) {
//       log('Error deleting vehicles: $e');
//       emit(state.copyWith(
//         isLoading: false,
//         // Add error message handling here if your state supports it
//       ));
//     }
//   }
//
//   // Save all vehicle data to API
//   Future<bool> _saveAllVehicleDataToApi(List<Vehicle> vehicleList) async {
//     try {
//       final vehicles = vehicleList.map((v) {
//         return VehicleData(
//           type: v.type?.name ?? "",
//           make: v.make?.name ?? "",
//           model: v.model ?? "",
//           licensePlate: v.licensePlate ?? "",
//           carOwnership: v.ownership?.name ?? "",
//         );
//       }).toList();
//
//       final model = VehiclesModel(type: "VEHICLE_INFORMATION", data: vehicles);
//
//       log("Saving all vehicles to API: ${model.toJson()}");
//
//       final response = await AccountDetailsService.saveVehicles(model);
//
//       if (response != null && response['success'] == true) {
//         log('All vehicle data saved successfully');
//         return true;
//       } else {
//         log('Failed to save all vehicle data: $response');
//         return false;
//       }
//     } catch (e) {
//       log('Error saving all vehicle data: $e');
//       return false;
//     }
//   }
//
//   // Clear vehicle form data
//   void clearVehicleForm() {
//     emit(state.copyWith(
//       type: null,
//       make: null,
//       model: null,
//       licensePlate: null,
//       ownership: null,
//       // Clear any errors if your state has them
//       typeError: null,
//       makeError: null,
//       modelError: null,
//       licensePlateError: null,
//       ownershipError: null,
//     ));
//   }
//
//   // Add a new vehicle to the list (after successful form submission)
//   void addVehicleToList() {
//     if (state.haveVehicle == HaveVehicle.yes) {
//       Vehicle newVehicle = Vehicle(
//         type: state.type,
//         make: state.make,
//         model: state.model,
//         licensePlate: state.licensePlate,
//         ownership: state.ownership,
//       );
//
//       List<Vehicle> updatedVehicles = [...state.vehicles ?? [], newVehicle];
//
//       emit(state.copyWith(
//         vehicles: updatedVehicles,
//         haveVehicle: HaveVehicle.yes,
//       ));
//
//       log("Vehicle added to list successfully! Total vehicles: ${updatedVehicles.length}");
//     }
//   }
//
//   // Update existing vehicle in the list (if editing)
//   void updateVehicleInList(int index) {
//     if (state.vehicles != null && index >= 0 && index < state.vehicles!.length) {
//       Vehicle updatedVehicle = Vehicle(
//         type: state.type,
//         make: state.make,
//         model: state.model,
//         licensePlate: state.licensePlate,
//         ownership: state.ownership,
//       );
//
//       List<Vehicle> updatedVehicles = List<Vehicle>.from(state.vehicles!);
//       updatedVehicles[index] = updatedVehicle;
//
//       emit(state.copyWith(
//         vehicles: updatedVehicles,
//       ));
//
//       log("Vehicle updated in list successfully!");
//     }
//   }
//
//
//
//
//
//
// }

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

import '../../../api/api_service/account_details.dart';
import '../../../api/base_service.dart';
import '../../../models/account_details/vehicle_model.dart';
import '../../account_details/cubit/account_details_cubit.dart';

class VehiclesCubit extends Cubit<VehiclesState> {
  VehiclesCubit() : super(VehiclesState());
  final BaseService _apiService = BaseService();

  void init() {
    emit(VehiclesState());
    // loadAllVehicleData();
  }

  void selectHaveVehicle(HaveVehicle? value) {
    if (value == HaveVehicle.no) {
      emit(
        state.copyWith(
          haveVehicle: value,
          clearHaveVehicleError: true,
          clearTypeError: true,
          clearMakeError: true,
          clearModelError: true,
          clearLicensePlateError: true,
          clearOwnershipError: true,
        ),
      );
    } else {
      emit(state.copyWith(haveVehicle: value, clearHaveVehicleError: true));
    }
  }

  void selectVehicleType(VehicleType? value) {
    emit(state.copyWith(type: value, clearTypeError: true));
    print("Vehicle type selected: $value, isFormValid: $isFormValid");
  }

  void selectVehicleMake(VehicleMake? value) {
    emit(state.copyWith(make: value, clearMakeError: true));
    print("Vehicle make selected: $value, isFormValid: $isFormValid");
  }

  void selectVehicleOwnership(VehicleOwnership? value) {
    emit(state.copyWith(ownership: value, clearOwnershipError: true));
    print("Vehicle ownership selected: $value, isFormValid: $isFormValid");
  }

  void onVehicleModelChanged(String value) {
    emit(state.copyWith(model: value, clearModelError: value.isNotEmpty));
    print("Vehicle model changed: '$value', isFormValid: $isFormValid");
  }

  void onVehicleLicensePlateChanged(String value) {
    emit(
      state.copyWith(
        licensePlate: value,
        clearLicensePlateError: value.isNotEmpty,
      ),
    );
    print("Vehicle license plate changed: '$value', isFormValid: $isFormValid");
  }

  // Load all vehicle data from API
  Future<void> loadAllVehicleData() async {
    try {
      emit(state.copyWith(isLoading: true));

      final response = await _apiService.get(
        '/account-information?type=VEHICLE_INFORMATION',
      );

      if (response != null && response['success'] == true) {
        log("Vehicle response data: ${response['data']}");
        final data = response['data'];
        if (data != null && data is List) {
          List<Vehicle> vehicleList = [];

          for (var item in data) {
            final vehicleData = _mapApiDataToVehicle(item);
            if (vehicleData != null) {
              vehicleList.add(vehicleData);
            }
          }

          emit(
            state.copyWith(
              vehicles: vehicleList,
              haveVehicle:
                  vehicleList.isNotEmpty ? HaveVehicle.yes : HaveVehicle.no,
              isLoading: false,
            ),
          );
          log('Loaded ${vehicleList.length} vehicles');
        } else {
          emit(
            state.copyWith(
              vehicles: [],
              haveVehicle: HaveVehicle.no,
              isLoading: false,
            ),
          );
        }
      } else {
        emit(
          state.copyWith(
            vehicles: [],
            haveVehicle: HaveVehicle.no,
            isLoading: false,
          ),
        );
      }
    } catch (e) {
      log('Error loading all vehicle data: $e');
      emit(
        state.copyWith(
          isLoading: false,
          // errorMessage: 'Failed to load vehicle data',
        ),
      );
    }
  }

  // Map API data to Vehicle object
  Vehicle? _mapApiDataToVehicle(Map<String, dynamic> apiData) {
    try {
      // Map vehicle type string to enum
      VehicleType? vehicleType;
      final typeStr = apiData['type']?.toString();
      if (typeStr != null) {
        vehicleType =
            VehicleType.values
                .where(
                  (type) => type.name.toLowerCase() == typeStr.toLowerCase(),
                )
                .firstOrNull;
      }

      // Map vehicle make string to enum
      VehicleMake? vehicleMake;
      final makeStr = apiData['make']?.toString();
      if (makeStr != null) {
        vehicleMake =
            VehicleMake.values
                .where(
                  (make) => make.name.toLowerCase() == makeStr.toLowerCase(),
                )
                .firstOrNull;
      }

      // Map vehicle ownership string to enum
      VehicleOwnership? vehicleOwnership;
      final ownershipStr =
          apiData['car_ownership']?.toString() ??
          apiData['carOwnership']?.toString();
      if (ownershipStr != null) {
        vehicleOwnership =
            VehicleOwnership.values
                .where(
                  (ownership) =>
                      ownership.name.toLowerCase() ==
                      ownershipStr.toLowerCase(),
                )
                .firstOrNull;
      }

      return Vehicle(
        id: apiData['id']?.toString(), // Store ID for updates/deletes
        type: vehicleType,
        make: vehicleMake,
        model: apiData['model']?.toString(),
        licensePlate:
            apiData['license_plate']?.toString() ??
            apiData['licensePlate']?.toString(),
        ownership: vehicleOwnership,
      );
    } catch (e) {
      log('Error mapping API data to Vehicle: $e');
      return null;
    }
  }

  // Edit vehicle - populate form with selected vehicle data
  void editVehicle(Vehicle vehicle, int index) {
    emit(
      state.copyWith(
        currentEditingId: vehicle.id, // Set the ID for editing
        haveVehicle: HaveVehicle.yes,
        type: vehicle.type,
        make: vehicle.make,
        // model: vehicle.model,
        model: vehicle.model ?? '', // Ensure non-null value
        licensePlate: vehicle.licensePlate ?? '',
        // licensePlate: vehicle.licensePlate,
        ownership: vehicle.ownership,
        makeError: null,
        haveVehicleError: null,
        licensePlateError: null,
        modelError: null,
        typeError: null,
        ownershipError: null,
      ),
    );
    log('Editing vehicle with ID: ${vehicle.id}');
  }

  // Save current vehicle form data
  Future<bool> saveVehicleData() async {
    try {
      emit(state.copyWith(isLoading: true));

      // Create the data structure for API
      Map<String, dynamic> dataItem = {
        'type': state.type?.name ?? "",
        'make': state.make?.name ?? "",
        'model': state.model ?? "",
        'license_plate': state.licensePlate ?? "",
        'car_ownership': state.ownership?.name ?? "",
      };

      // Add ID if updating existing record
      if (state.currentEditingId != null &&
          state.currentEditingId!.isNotEmpty) {
        dataItem['_id'] = state.currentEditingId;
      }

      final Map<String, dynamic> requestData = {
        'type': 'VEHICLE_INFORMATION',
        'data': [dataItem],
      };

      log("Saving vehicle data: $requestData");

      final response = await _apiService.post(
        '/account-information',
        data: requestData,
      );

      emit(state.copyWith(isLoading: false));

      if (response != null && response['success'] == true) {
        log('Vehicle data saved successfully');
        loadAllVehicleData();
        // Clear the currentEditingId after successful save
        // VehiclesState(
        //   currentEditingId: null, // Clear editing ID// Set to null instead of HaveVehicle.yes
        //   type: null,
        //   make: null,
        //   model: null,
        //   licensePlate: null,
        //   ownership: null,
        //   typeError: null,
        //   makeError: null,
        //   modelError: null,
        //   licensePlateError: null,
        //   ownershipError: null,
        //   haveVehicleError: null,
        //   haveVehicle: HaveVehicle.no,
        //   isLoading: false,
        // );
        return true;
      } else {
        log('Failed to save vehicle data: $response');
        // emit(state.copyWith(errorMessage: 'Failed to save data. Please try again.'));
        return false;
      }
    } catch (e) {
      log('Error saving vehicle data: $e');
      emit(
        state.copyWith(
          isLoading: false,
          // errorMessage: 'Error saving data: ${e.toString()}',
        ),
      );
      return false;
    }
  }

  // Delete selected vehicles
  Future<bool> deleteSelectedVehicles(
    BuildContext context,
    List<int> selectedIndices,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));
      print("Deleting vehicles at indices: $selectedIndices");

      final currentList = List<Vehicle>.from(state.vehicles ?? []);
      List<Map<String, dynamic>> dataToDelete = [];

      // Create delete requests for selected items
      for (int index in selectedIndices) {
        if (index >= 0 && index < currentList.length) {
          final vehicle = currentList[index];

          if (vehicle.id != null && vehicle.id!.isNotEmpty) {
            // Use ID-based deletion if ID is available
            dataToDelete.add({'_id': vehicle.id, '_delete': 'true'});
          }
        }
      }

      if (dataToDelete.isNotEmpty) {
        final Map<String, dynamic> requestData = {
          'type': 'VEHICLE_INFORMATION',
          'data': dataToDelete,
        };

        log('Deleting vehicles: $requestData');

        final response = await _apiService.post(
          '/account-information',
          data: requestData,
        );

        if (response != null && response['success'] == true) {
          context.read<AccountDetailsCubit>().fetchAccountInformation();

          // Reload data from API after deletion
          await loadAllVehicleData();
          log('Deleted ${selectedIndices.length} vehicle(s) successfully');
          return true;
        } else {
          log('Failed to delete vehicles: $response');
          emit(
            state.copyWith(
              isLoading: false,
              // errorMessage: 'Failed to delete vehicles',
            ),
          );
          return false;
        }
      } else {
        emit(state.copyWith(isLoading: false));
        log('No valid vehicles found for deletion');
        return false;
      }
    } catch (e) {
      log('Error deleting vehicles: $e');
      emit(
        state.copyWith(
          isLoading: false,
          // errorMessage: 'Failed to delete vehicles',
        ),
      );
      return false;
    }
  }

  // Validate vehicle form
  bool validateVehicleForm() {
    bool isValid = true;
    Map<String, ErrorMessage?> updates = {};

    // Validate haveVehicle selection
    if (state.haveVehicle == null) {
      updates['haveVehicleError'] = ErrorMessage(
        true,
        'Please select whether you have a vehicle',
      );
      isValid = false;
    } else {
      updates['haveVehicleError'] = null;
    }

    // If user has vehicle, validate vehicle details
    if (state.haveVehicle == HaveVehicle.yes) {
      if (state.type == null) {
        updates['typeError'] = ErrorMessage(true, 'Please select vehicle type');
        isValid = false;
      } else {
        updates['typeError'] = null;
      }

      if (state.make == null) {
        updates['makeError'] = ErrorMessage(true, 'Please select vehicle make');
        isValid = false;
      } else {
        updates['makeError'] = null;
      }

      if (state.model == null || state.model!.isEmpty) {
        updates['modelError'] = ErrorMessage(
          true,
          'Please enter vehicle model',
        );
        isValid = false;
      } else {
        updates['modelError'] = null;
      }

      if (state.licensePlate == null || state.licensePlate!.isEmpty) {
        updates['licensePlateError'] = ErrorMessage(
          true,
          'Please enter license plate',
        );
        isValid = false;
      } else {
        updates['licensePlateError'] = null;
      }

      if (state.ownership == null) {
        updates['ownershipError'] = ErrorMessage(
          true,
          'Please select ownership type',
        );
        isValid = false;
      } else {
        updates['ownershipError'] = null;
      }
    }

    // Update state with validation results
    emit(
      state.copyWith(
        haveVehicleError: updates['haveVehicleError'],
        typeError: updates['typeError'],
        makeError: updates['makeError'],
        modelError: updates['modelError'],
        licensePlateError: updates['licensePlateError'],
        ownershipError: updates['ownershipError'],
      ),
    );

    return isValid;
  }

  // Clear vehicle form data
  // Clear vehicle form data
  void clearVehicleForm() {
    print("Clearing vehicle form for new entry");
    emit(
      VehiclesState(
        currentEditingId:
            null, // Clear editing ID// Set to null instead of HaveVehicle.yes
        type: null,
        make: null,
        model: null,
        licensePlate: null,
        ownership: null,
        typeError: null,
        makeError: null,
        modelError: null,
        licensePlateError: null,
        ownershipError: null,
        haveVehicleError: null,
        haveVehicle: null,
        isLoading: false,
      ),
    );

    print(
      "----- Form cleared, existing vehicles count: ${state.vehicles?.length ?? 0}",
    );
  }

  // Add a new vehicle to the list (after successful form submission)
  void addVehicleToList() {
    if (state.haveVehicle == HaveVehicle.yes) {
      Vehicle newVehicle = Vehicle(
        type: state.type,
        make: state.make,
        model: state.model,
        licensePlate: state.licensePlate,
        ownership: state.ownership,
      );

      List<Vehicle> updatedVehicles = [...state.vehicles ?? [], newVehicle];

      emit(
        state.copyWith(vehicles: updatedVehicles, haveVehicle: HaveVehicle.yes),
      );

      log(
        "Vehicle added to list successfully! Total vehicles: ${updatedVehicles.length}",
      );
    }
  }

  // Legacy methods (keeping for backward compatibility)
  void onNextStep(BuildContext context) async {
    if (!validateVehicleForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).vehiclesPleaseFillAllRequiredFields,
          ),
        ),
      );
      return;
    }

    final success = await saveVehicleData();

    if (success) {
      context.read<AccountDetailsCubit>().fetchAccountInformation();

      Navigator.of(context).pop();
      // NavigationService.navigateTo(AppRoutes.petsView);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).vehiclesFailedToSaveDataTryAgain,
          ),
        ),
      );
    }
  }

  Future<void> addCurrentVehicleAndPrepareNext(BuildContext context) async {
    try {
      print("Adding current vehicle and preparing for next...");

      // First validate the current form
      if (!validateVehicleForm()) {
        print("Form validation failed");
        return;
      }

      emit(state.copyWith(isLoading: true));

      // Save the current vehicle data to API
      final success = await saveVehicleData();

      if (success) {
        context.read<AccountDetailsCubit>().fetchAccountInformation();

        print("Current vehicle saved successfully");

        // Reload all vehicles from API to get the updated list
        await loadAllVehicleData();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).vehiclesDataAddedSuccessfully,
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Clear the form for next vehicle
        clearVehicleForm();

        print(
          "Form cleared for next vehicle. Total vehicles: ${state.vehicles?.length ?? 0}",
        );
      } else {
        emit(state.copyWith(isLoading: false));
        print("Failed to save current vehicle");
      }
    } catch (e) {
      print("Error in addCurrentVehicleAndPrepareNext: $e");
      emit(state.copyWith(isLoading: false));
    }
  }

  void checkFormValidation() {
    validateVehicleForm();
  }

  void clearAllErrors() {
    emit(
      state.copyWith(
        haveVehicleError: null,
        typeError: null,
        makeError: null,
        modelError: null,
        licensePlateError: null,
        ownershipError: null,
      ),
    );
  }

  bool get isFormValid {
    if (state.haveVehicle == null) {
      print("isFormValid: false - haveVehicle is null");
      return false;
    }
    if (state.haveVehicle == HaveVehicle.no) {
      print("isFormValid: true - haveVehicle is no");
      return true;
    }

    // Check if current form fields are filled
    bool currentFormValid =
        state.type != null &&
        state.make != null &&
        state.model != null &&
        state.model!.isNotEmpty &&
        state.licensePlate != null &&
        state.licensePlate!.isNotEmpty &&
        state.ownership != null;

    print(
      "isFormValid: $currentFormValid - type: ${state.type}, make: ${state.make}, model: '${state.model}', licensePlate: '${state.licensePlate}', ownership: ${state.ownership}",
    );
    return currentFormValid;
  }

  bool get isStep1Valid {
    return state.haveVehicle != null;
  }

  bool get hasVehicles {
    return state.vehicles != null && state.vehicles!.isNotEmpty;
  }

  int get vehicleCount {
    return state.vehicles?.length ?? 0;
  }

  // Update existing vehicle in the list (if editing)
  void updateVehicleInList(int index) {
    if (state.vehicles != null &&
        index >= 0 &&
        index < state.vehicles!.length) {
      Vehicle updatedVehicle = Vehicle(
        id: state.currentEditingId,
        type: state.type,
        make: state.make,
        model: state.model,
        licensePlate: state.licensePlate,
        ownership: state.ownership,
      );

      List<Vehicle> updatedVehicles = List<Vehicle>.from(state.vehicles!);
      updatedVehicles[index] = updatedVehicle;

      emit(state.copyWith(vehicles: updatedVehicles));

      log("Vehicle updated in list successfully!");
    }
  }
}
