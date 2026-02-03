class VehicleData {
  final String type;          // e.g., "Car"
  final String make;          // e.g., "Toyota"
  final String model;         // e.g., "Corolla"
  final String licensePlate;  // e.g., "ABC123"
  final String carOwnership;  // e.g., "Own"

  VehicleData({
    required this.type,
    required this.make,
    required this.model,
    required this.licensePlate,
    required this.carOwnership,
  });

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "make": make,
      "model": model,
      "license_plate": licensePlate,
      "car_ownership": carOwnership,
    };
  }
}

class VehiclesModel {
  final String type;             // "VEHICLE_INFORMATION"
  final List<VehicleData> data;  // List of vehicles

  VehiclesModel({
    required this.type,
    required this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "data": data.map((e) => e.toJson()).toList(),
    };
  }
}
