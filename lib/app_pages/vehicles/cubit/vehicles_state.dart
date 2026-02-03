import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_state.dart';

enum HaveVehicle {
  yes("Yes", true),
  no("No", false);

  final String label;
  final bool value;
  const HaveVehicle(this.label, this.value);
}

class VehiclesState {
  final HaveVehicle? haveVehicle;
  final VehicleType? type;
  final VehicleOwnership? ownership;
  final VehicleMake? make;
  final String? model;
  final String? licensePlate;
  final ErrorMessage? haveVehicleError;
  final ErrorMessage? typeError;
  final ErrorMessage? ownershipError;
  final ErrorMessage? makeError;
  final ErrorMessage? modelError;
  final ErrorMessage? licensePlateError;
  final bool isLoading;
  List<Vehicle>? vehicles;
  final String? currentEditingId;

  VehiclesState({
    this.haveVehicle,
    this.vehicles,
    this.type,
    this.ownership,
    this.make,
    this.model,
    this.licensePlate,
    this.haveVehicleError,
    this.typeError,
    this.ownershipError,
    this.makeError,
    this.modelError,
    this.licensePlateError,
    this.isLoading = false,
    this.currentEditingId,
  });

  VehiclesState copyWith({
    HaveVehicle? haveVehicle,
    VehicleType? type,
    VehicleOwnership? ownership,
    VehicleMake? make,
    String? model,
    String? licensePlate,
    List<Vehicle>? vehicles,
    ErrorMessage? haveVehicleError,
    ErrorMessage? typeError,
    ErrorMessage? ownershipError,
    ErrorMessage? makeError,
    ErrorMessage? modelError,
    ErrorMessage? licensePlateError,
    bool? isLoading,
    String? currentEditingId,
    // Add flags to explicitly clear errors
    bool clearHaveVehicleError = false,
    bool clearTypeError = false,
    bool clearOwnershipError = false,
    bool clearMakeError = false,
    bool clearModelError = false,
    bool clearLicensePlateError = false,
  }) {
    return VehiclesState(
      haveVehicle: haveVehicle ?? this.haveVehicle,
      type: type ?? this.type,
      ownership: ownership ?? this.ownership,
      make: make ?? this.make,
      model: model ?? this.model,
      licensePlate: licensePlate ?? this.licensePlate,
      vehicles: vehicles ?? this.vehicles,
      haveVehicleError:
          clearHaveVehicleError
              ? null
              : (haveVehicleError ?? this.haveVehicleError),
      typeError: clearTypeError ? null : (typeError ?? this.typeError),
      ownershipError:
          clearOwnershipError ? null : (ownershipError ?? this.ownershipError),
      makeError: clearMakeError ? null : (makeError ?? this.makeError),
      modelError: clearModelError ? null : (modelError ?? this.modelError),
      licensePlateError:
          clearLicensePlateError
              ? null
              : (licensePlateError ?? this.licensePlateError),
      isLoading: isLoading ?? this.isLoading,
      currentEditingId: currentEditingId ?? this.currentEditingId,
    );
  }
}

class Vehicle {
  final String? id;
  final VehicleType? type;
  final VehicleOwnership? ownership;
  final VehicleMake? make;
  final String? model;
  final String? licensePlate;

  Vehicle({
    this.id,
    this.type,
    this.ownership,
    this.make,
    this.model,
    this.licensePlate,
  });

  @override
  String toString() {
    return 'Vehicle(type: $type, ownership: $ownership, make: $make, model: $model, licensePlate: $licensePlate)';
  }
}

enum VehicleType {
  car('Car'),
  motorcycle('Motorcycle'),
  truck('Truck'),
  suv('SUV'),
  van('Van'),
  other('Other');

  final String title;
  const VehicleType(this.title);
}

enum VehicleOwnership {
  ownedWithFinancing('Owned – with financing'),
  ownedNoPayments('Owned – no monthly payments'),
  leased('Leased'),
  friendsFamilyMembers('Friends/ Family Members'),
  company('Company vehicle');

  final String title;
  const VehicleOwnership(this.title);
}

enum VehicleMake {
  toyota('Toyota'),
  honda('Honda'),
  ford('Ford'),
  chevrolet('Chevrolet'),
  nissan('Nissan');

  final String title;
  const VehicleMake(this.title);
}
