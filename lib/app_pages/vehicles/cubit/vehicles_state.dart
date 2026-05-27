import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';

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
  ownedWithFinancing('Owned – With Financing'),
  ownedNoPayments('Owned – No Monthly Payments'),
  leased('Leased'),
  familyOrFriends('Family or Friends'),
  company('Company Vehicle');

  final String title;
  const VehicleOwnership(this.title);
}

enum VehicleMake {
  acura('Acura'),
  alfaRomeo('Alfa Romeo'),
  audi('Audi'),
  bmw('BMW'),
  buick('Buick'),
  cadillac('Cadillac'),
  chevrolet('Chevrolet'),
  chrysler('Chrysler'),
  citroen('Citroën'),
  dodge('Dodge'),
  fiat('Fiat'),
  ford('Ford'),
  gmc('GMC'),
  honda('Honda'),
  hyundai('Hyundai'),
  infiniti('Infiniti'),
  jaguar('Jaguar'),
  jeep('Jeep'),
  kia('Kia'),
  lamborghini('Lamborghini'),
  landRover('Land Rover'),
  lexus('Lexus'),
  lincoln('Lincoln'),
  lotus('Lotus'),
  maserati('Maserati'),
  mazda('Mazda'),
  mclaren('McLaren'),
  mercedesBenz('Mercedes-Benz'),
  mini('Mini'),
  mitsubishi('Mitsubishi'),
  nissan('Nissan'),
  pagani('Pagani'),
  peugeot('Peugeot'),
  porsche('Porsche'),
  ram('Ram'),
  renault('Renault'),
  rollsRoyce('Rolls-Royce'),
  saab('Saab'),
  subaru('Subaru'),
  suzuki('Suzuki'),
  tesla('Tesla'),
  toyota('Toyota'),
  volkswagen('Volkswagen (VW)'),
  volvo('Volvo'),
  astonMartin('Aston Martin'),
  bentley('Bentley'),
  bugatti('Bugatti'),
  ferrari('Ferrari'),
  genesis('Genesis'),
  hummer('Hummer'),
  koenigsegg('Koenigsegg'),
  smart('Smart'),
  tataMotors('Tata Motors'),
  morgan('Morgan'),
  fisker('Fisker'),
  lucidMotors('Lucid Motors'),
  rivian('Rivian'),
  polestar('Polestar'),
  bydAuto('BYD Auto'),
  greatWallMotors('Great Wall Motors'),
  cheryAutomobile('Chery Automobile'),
  geely('Geely'),
  zhongtaiMotor('Zhongtai Motor'),
  wulingMotors('Wuling Motors'),
  baojun('Baojun'),
  dongfengMotorCorporation('Dongfeng Motor Corporation'),
  mahindra('Mahindra & Mahindra'),
  perodua('Perodua'),
  proton('Proton'),
  isuzu('Isuzu'),
  daihatsu('Daihatsu'),
  rimacAutomobili('Rimac Automobili'),
  nikolaMotors('Nikola Motors'),
  lordstownMotors('Lordstown Motors'),
  karmaAutomotive('Karma Automotive'),
  apteraMotors('Aptera Motors'),
  electraMeccanica('Electra Meccanica'),
  canoo('Canoo'),
  faradayFuture('Faraday Future'),
  arcimoto('Arcimoto'),
  bollingerMotors('Bollinger Motors'),
  navistar('Navistar'),
  troller('Troller'),
  lynkAndCo('Lynk & Co.'),
  zotyeAuto('Zotye Auto'),
  fotonMotor('Foton Motor'),
  mahindraElectric('Mahindra Electric'),
  tataElectric('Tata Electric'),
  abarth('Abarth'),
  spykerCars('Spyker Cars'),
  alpine('Alpine'),
  dacia('Dacia'),
  renaultSamsungMotors('Renault Samsung Motors'),
  deloreanMotorCompany('DeLorean Motor Company'),
  peelEngineering('Peel Engineering'),
  gordonMurrayAutomotive('Gordon Murray Automotive'),
  zenvoAutomotive('Zenvo Automotive'),
  arielMotorCompany('Ariel Motor Company'),
  tatra('Tatra'),
  qoros('Qoros'),
  scion('Scion'),
  vauxhallMotors('Vauxhall Motors'),
  seat('Seat'),
  trident('Trident');

  final String title;
  const VehicleMake(this.title);
}
