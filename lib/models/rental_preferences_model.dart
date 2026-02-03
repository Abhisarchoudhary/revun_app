import 'dart:convert';
RentalPreferencesModel rentalPreferencesModelFromJson(String str) => RentalPreferencesModel.fromJson(json.decode(str));
String rentalPreferencesModelToJson(RentalPreferencesModel data) => json.encode(data.toJson());
class RentalPreferencesModel {
  RentalPreferencesModel({
      num? statusCode, 
      bool? success, 
      String? message, 
      RentalPreferencesData? data,}){
    _statusCode = statusCode;
    _success = success;
    _message = message;
    _data = data;
}

  RentalPreferencesModel.fromJson(dynamic json) {
    _statusCode = json['statusCode'];
    _success = json['success'];
    _message = json['message'];
    _data = json['data'] != null ? RentalPreferencesData.fromJson(json['data']) : null;
  }
  num? _statusCode;
  bool? _success;
  String? _message;
  RentalPreferencesData? _data;
RentalPreferencesModel copyWith({  num? statusCode,
  bool? success,
  String? message,
  RentalPreferencesData? data,
}) => RentalPreferencesModel(  statusCode: statusCode ?? _statusCode,
  success: success ?? _success,
  message: message ?? _message,
  data: data ?? _data,
);
  num? get statusCode => _statusCode;
  bool? get success => _success;
  String? get message => _message;
  RentalPreferencesData? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['statusCode'] = _statusCode;
    map['success'] = _success;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    return map;
  }

}

RentalPreferencesData dataFromJson(String str) => RentalPreferencesData.fromJson(json.decode(str));
String dataToJson(RentalPreferencesData data) => json.encode(data.toJson());
class RentalPreferencesData {
  RentalPreferencesData({
      String? id, 
      String? tenantId, 
      num? priceMin, 
      num? priceMax, 
      String? bedrooms, 
      String? bathrooms, 
      String? parking, 
      List<String>? propertyType,
      String? moveInDate, 
      bool? furnished, 
      dynamic city, 
      List<dynamic>? localities, 
      bool? remoteGarage, 
      bool? visitorParking, 
      bool? parkingGarage, 
      bool? subwayAccess, 
      bool? busTransit, 
      bool? carWash, 
      bool? evChargingStation, 
      bool? bikeStorage, 
      bool? parkingSecurity, 
      bool? wheelchairAccess, 
      bool? barbecueArea, 
      bool? rooftopPatio, 
      bool? outdoorPool, 
      bool? outdoorGames, 
      bool? patio, 
      bool? childPlayArea, 
      bool? cabanas, 
      bool? firePit, 
      bool? jacuzzi, 
      bool? gardenLawn, 
      bool? sportsFacility, 
      bool? outdoorLight, 
      bool? fencing, 
      bool? meetingRoom, 
      bool? gym, 
      bool? gameRoom, 
      bool? library, 
      bool? billiardsRoom, 
      bool? steamRoom, 
      bool? basketball, 
      bool? indoorPool, 
      bool? pianoLounge, 
      bool? golfRange, 
      bool? yogaPilatesRoom, 
      bool? recRoom, 
      bool? partyRoom, 
      bool? movieRoom, 
      bool? whirlpool, 
      bool? sauna, 
      bool? tennis, 
      bool? bowlingAlley, 
      bool? miniBar, 
      bool? keylessEntry, 
      bool? buzzerSystem, 
      bool? onsiteStaff, 
      bool? elevator, 
      bool? securityOnsite, 
      bool? conciergeService, 
      bool? bicycleStorage, 
      bool? guestSuite, 
      bool? laundryFacility, 
      bool? lawnSnow, 
      bool? petSpa, 
      bool? electricityNotCoveredByRent, 
      bool? waterNotCoveredByRent, 
      bool? gasNotCoveredByRent, 
      bool? hotWaterTankNotCoveredByRent, 
      bool? centralHVAC,
      bool? washerAndDryer,
      bool? waterHeaterTank,
      bool? heatingAndAcUnit,
      bool? internetNotCoveredByRent,
      bool? cableTvNotCoveredByRent, 
      String? createdAt, 
      String? updatedAt,}){
    _id = id;
    _tenantId = tenantId;
    _priceMin = priceMin;
    _priceMax = priceMax;
    _bedrooms = bedrooms;
    _bathrooms = bathrooms;
    _parking = parking;
    _propertyType = propertyType;
    _moveInDate = moveInDate;
    _furnished = furnished;
    _city = city;
    _localities = localities;
    _remoteGarage = remoteGarage;
    _visitorParking = visitorParking;
    _parkingGarage = parkingGarage;
    _subwayAccess = subwayAccess;
    _busTransit = busTransit;
    _carWash = carWash;
    _evChargingStation = evChargingStation;
    _bikeStorage = bikeStorage;
    _parkingSecurity = parkingSecurity;
    _wheelchairAccess = wheelchairAccess;
    _barbecueArea = barbecueArea;
    _rooftopPatio = rooftopPatio;
    _outdoorPool = outdoorPool;
    _outdoorGames = outdoorGames;
    _patio = patio;
    _childPlayArea = childPlayArea;
    _cabanas = cabanas;
    _firePit = firePit;
    _jacuzzi = jacuzzi;
    _gardenLawn = gardenLawn;
    _sportsFacility = sportsFacility;
    _outdoorLight = outdoorLight;
    _fencing = fencing;
    _meetingRoom = meetingRoom;
    _gym = gym;
    _gameRoom = gameRoom;
    _library = library;
    _billiardsRoom = billiardsRoom;
    _steamRoom = steamRoom;
    _basketball = basketball;
    _indoorPool = indoorPool;
    _pianoLounge = pianoLounge;
    _golfRange = golfRange;
    _yogaPilatesRoom = yogaPilatesRoom;
    _recRoom = recRoom;
    _partyRoom = partyRoom;
    _movieRoom = movieRoom;
    _whirlpool = whirlpool;
    _sauna = sauna;
    _tennis = tennis;
    _bowlingAlley = bowlingAlley;
    _miniBar = miniBar;
    _keylessEntry = keylessEntry;
    _buzzerSystem = buzzerSystem;
    _onsiteStaff = onsiteStaff;
    _elevator = elevator;
    _securityOnsite = securityOnsite;
    _conciergeService = conciergeService;
    _bicycleStorage = bicycleStorage;
    _guestSuite = guestSuite;
    _laundryFacility = laundryFacility;
    _lawnSnow = lawnSnow;
    _petSpa = petSpa;
    _electricityNotCoveredByRent = electricityNotCoveredByRent;
    _waterNotCoveredByRent = waterNotCoveredByRent;
    _gasNotCoveredByRent = gasNotCoveredByRent;
    _hotWaterTankNotCoveredByRent = hotWaterTankNotCoveredByRent;
    _centralHVAC = centralHVAC;
    _washerAndDryer = washerAndDryer;
    _waterHeaterTank = waterHeaterTank;
    _heatingAndAcUnit = heatingAndAcUnit;
    _internetNotCoveredByRent = internetNotCoveredByRent;
    _cableTvNotCoveredByRent = cableTvNotCoveredByRent;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
}

  RentalPreferencesData.fromJson(dynamic json) {
    _id = json['id'];
    _tenantId = json['tenant_id'];
    _priceMin = json['price_min'];
    _priceMax = json['price_max'];
    _bedrooms = json['bedrooms'];
    _bathrooms = json['bathrooms'];
    _parking = json['parking'];
    // _propertyType = json['property_type'];
    if (json['property_type'] != null) {
      _propertyType = [];
      json['property_type'].forEach((v) {
        _propertyType?.add(v);
      });
    }
    _moveInDate = json['move_in_date'];
    _furnished = json['furnished'];
    _city = json['city'];
    if (json['localities'] != null) {
      _localities = [];
      json['localities'].forEach((v) {
        _localities?.add(v);
        // _localities?.add(Dynamic.fromJson(v));
      });
    }
    _remoteGarage = json['remote_garage'];
    _visitorParking = json['visitor_parking'];
    _parkingGarage = json['parking_garage'];
    _subwayAccess = json['subway_access'];
    _busTransit = json['bus_transit'];
    _carWash = json['car_wash'];
    _evChargingStation = json['ev_charging_station'];
    _bikeStorage = json['bike_storage'];
    _parkingSecurity = json['parking_security'];
    _wheelchairAccess = json['wheelchair_access'];
    _barbecueArea = json['barbecue_area'];
    _rooftopPatio = json['rooftop_patio'];
    _outdoorPool = json['outdoor_pool'];
    _outdoorGames = json['outdoor_games'];
    _patio = json['patio'];
    _childPlayArea = json['child_play_area'];
    _cabanas = json['cabanas'];
    _firePit = json['fire_pit'];
    _jacuzzi = json['jacuzzi'];
    _gardenLawn = json['garden_lawn'];
    _sportsFacility = json['sports_facility'];
    _outdoorLight = json['outdoor_light'];
    _fencing = json['fencing'];
    _meetingRoom = json['meeting_room'];
    _gym = json['gym'];
    _gameRoom = json['game_room'];
    _library = json['library'];
    _billiardsRoom = json['billiards_room'];
    _steamRoom = json['steam_room'];
    _basketball = json['basketball'];
    _indoorPool = json['indoor_pool'];
    _pianoLounge = json['piano_lounge'];
    _golfRange = json['golf_range'];
    _yogaPilatesRoom = json['yoga_pilates_room'];
    _recRoom = json['rec_room'];
    _partyRoom = json['party_room'];
    _movieRoom = json['movie_room'];
    _whirlpool = json['whirlpool'];
    _sauna = json['sauna'];
    _tennis = json['tennis'];
    _bowlingAlley = json['bowling_alley'];
    _miniBar = json['mini_bar'];
    _keylessEntry = json['keyless_entry'];
    _buzzerSystem = json['buzzer_system'];
    _onsiteStaff = json['onsite_staff'];
    _elevator = json['elevator'];
    _securityOnsite = json['security_onsite'];
    _conciergeService = json['concierge_service'];
    _bicycleStorage = json['bicycle_storage'];
    _guestSuite = json['guest_suite'];
    _laundryFacility = json['laundry_facility'];
    _lawnSnow = json['lawn_snow'];
    _petSpa = json['pet_spa'];
    _electricityNotCoveredByRent = json['electricity_not_covered_by_rent'];
    _waterNotCoveredByRent = json['water_not_covered_by_rent'];
    _gasNotCoveredByRent = json['gas_not_covered_by_rent'];
    _centralHVAC = json['central_hvac'];
    _washerAndDryer = json['washer_and_dryer'];
    _waterHeaterTank = json['water_heater_tank'];
    _heatingAndAcUnit = json['heating_ac_unit'];//json['heating_and_ac_unit'];
    _hotWaterTankNotCoveredByRent = json['hot_water_tank_not_covered_by_rent'];
    _internetNotCoveredByRent = json['internet_not_covered_by_rent'];
    _cableTvNotCoveredByRent = json['cable_tv_not_covered_by_rent'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
  }
  String? _id;
  String? _tenantId;
  num? _priceMin;
  num? _priceMax;
  String? _bedrooms;
  String? _bathrooms;
  String? _parking;
  List<String>? _propertyType;
  String? _moveInDate;
  bool? _furnished;
  dynamic _city;
  List<dynamic>? _localities;
  bool? _remoteGarage;
  bool? _visitorParking;
  bool? _parkingGarage;
  bool? _subwayAccess;
  bool? _busTransit;
  bool? _carWash;
  bool? _evChargingStation;
  bool? _bikeStorage;
  bool? _parkingSecurity;
  bool? _wheelchairAccess;
  bool? _barbecueArea;
  bool? _rooftopPatio;
  bool? _outdoorPool;
  bool? _outdoorGames;
  bool? _patio;
  bool? _childPlayArea;
  bool? _cabanas;
  bool? _firePit;
  bool? _jacuzzi;
  bool? _gardenLawn;
  bool? _sportsFacility;
  bool? _outdoorLight;
  bool? _fencing;
  bool? _meetingRoom;
  bool? _gym;
  bool? _gameRoom;
  bool? _library;
  bool? _billiardsRoom;
  bool? _steamRoom;
  bool? _basketball;
  bool? _indoorPool;
  bool? _pianoLounge;
  bool? _golfRange;
  bool? _yogaPilatesRoom;
  bool? _recRoom;
  bool? _partyRoom;
  bool? _movieRoom;
  bool? _whirlpool;
  bool? _sauna;
  bool? _tennis;
  bool? _bowlingAlley;
  bool? _miniBar;
  bool? _keylessEntry;
  bool? _buzzerSystem;
  bool? _onsiteStaff;
  bool? _elevator;
  bool? _securityOnsite;
  bool? _conciergeService;
  bool? _bicycleStorage;
  bool? _guestSuite;
  bool? _laundryFacility;
  bool? _lawnSnow;
  bool? _petSpa;
  bool? _electricityNotCoveredByRent;
  bool? _waterNotCoveredByRent;
  bool? _gasNotCoveredByRent;
  bool? _hotWaterTankNotCoveredByRent;
  bool? _centralHVAC;
  bool? _waterHeaterTank;
  bool? _heatingAndAcUnit;
  bool? _washerAndDryer;
  bool? _internetNotCoveredByRent;
  bool? _cableTvNotCoveredByRent;
  String? _createdAt;
  String? _updatedAt;
RentalPreferencesData copyWith({  String? id,
  String? tenantId,
  num? priceMin,
  num? priceMax,
  String? bedrooms,
  String? bathrooms,
  String? parking,
  List<String>? propertyType,
  String? moveInDate,
  bool? furnished,
  dynamic city,
  List<dynamic>? localities,
  bool? remoteGarage,
  bool? visitorParking,
  bool? parkingGarage,
  bool? subwayAccess,
  bool? busTransit,
  bool? carWash,
  bool? evChargingStation,
  bool? bikeStorage,
  bool? parkingSecurity,
  bool? wheelchairAccess,
  bool? barbecueArea,
  bool? rooftopPatio,
  bool? outdoorPool,
  bool? outdoorGames,
  bool? patio,
  bool? childPlayArea,
  bool? cabanas,
  bool? firePit,
  bool? jacuzzi,
  bool? gardenLawn,
  bool? sportsFacility,
  bool? outdoorLight,
  bool? fencing,
  bool? meetingRoom,
  bool? gym,
  bool? gameRoom,
  bool? library,
  bool? billiardsRoom,
  bool? steamRoom,
  bool? basketball,
  bool? indoorPool,
  bool? pianoLounge,
  bool? golfRange,
  bool? yogaPilatesRoom,
  bool? recRoom,
  bool? partyRoom,
  bool? movieRoom,
  bool? whirlpool,
  bool? sauna,
  bool? tennis,
  bool? bowlingAlley,
  bool? miniBar,
  bool? keylessEntry,
  bool? buzzerSystem,
  bool? onsiteStaff,
  bool? elevator,
  bool? securityOnsite,
  bool? conciergeService,
  bool? bicycleStorage,
  bool? guestSuite,
  bool? laundryFacility,
  bool? lawnSnow,
  bool? petSpa,
  bool? electricityNotCoveredByRent,
  bool? waterNotCoveredByRent,
  bool? gasNotCoveredByRent,
  bool? hotWaterTankNotCoveredByRent,
  bool? internetNotCoveredByRent,
  bool? cableTvNotCoveredByRent,
  bool? centralHVAC,
  bool? washerAndDryer,
  bool? waterHeaterTank,
  bool? heatingAndAcUnit,
  String? createdAt,
  String? updatedAt,
}) => RentalPreferencesData(  id: id ?? _id,
  tenantId: tenantId ?? _tenantId,
  priceMin: priceMin ?? _priceMin,
  priceMax: priceMax ?? _priceMax,
  bedrooms: bedrooms ?? _bedrooms,
  bathrooms: bathrooms ?? _bathrooms,
  parking: parking ?? _parking,
  propertyType: propertyType ?? _propertyType,
  moveInDate: moveInDate ?? _moveInDate,
  furnished: furnished ?? _furnished,
  city: city ?? _city,
  localities: localities ?? _localities,
  remoteGarage: remoteGarage ?? _remoteGarage,
  visitorParking: visitorParking ?? _visitorParking,
  parkingGarage: parkingGarage ?? _parkingGarage,
  subwayAccess: subwayAccess ?? _subwayAccess,
  busTransit: busTransit ?? _busTransit,
  carWash: carWash ?? _carWash,
  evChargingStation: evChargingStation ?? _evChargingStation,
  bikeStorage: bikeStorage ?? _bikeStorage,
  parkingSecurity: parkingSecurity ?? _parkingSecurity,
  wheelchairAccess: wheelchairAccess ?? _wheelchairAccess,
  barbecueArea: barbecueArea ?? _barbecueArea,
  rooftopPatio: rooftopPatio ?? _rooftopPatio,
  outdoorPool: outdoorPool ?? _outdoorPool,
  outdoorGames: outdoorGames ?? _outdoorGames,
  patio: patio ?? _patio,
  childPlayArea: childPlayArea ?? _childPlayArea,
  cabanas: cabanas ?? _cabanas,
  firePit: firePit ?? _firePit,
  jacuzzi: jacuzzi ?? _jacuzzi,
  gardenLawn: gardenLawn ?? _gardenLawn,
  sportsFacility: sportsFacility ?? _sportsFacility,
  outdoorLight: outdoorLight ?? _outdoorLight,
  fencing: fencing ?? _fencing,
  meetingRoom: meetingRoom ?? _meetingRoom,
  gym: gym ?? _gym,
  gameRoom: gameRoom ?? _gameRoom,
  library: library ?? _library,
  billiardsRoom: billiardsRoom ?? _billiardsRoom,
  steamRoom: steamRoom ?? _steamRoom,
  basketball: basketball ?? _basketball,
  indoorPool: indoorPool ?? _indoorPool,
  pianoLounge: pianoLounge ?? _pianoLounge,
  golfRange: golfRange ?? _golfRange,
  yogaPilatesRoom: yogaPilatesRoom ?? _yogaPilatesRoom,
  recRoom: recRoom ?? _recRoom,
  partyRoom: partyRoom ?? _partyRoom,
  movieRoom: movieRoom ?? _movieRoom,
  whirlpool: whirlpool ?? _whirlpool,
  sauna: sauna ?? _sauna,
  tennis: tennis ?? _tennis,
  bowlingAlley: bowlingAlley ?? _bowlingAlley,
  miniBar: miniBar ?? _miniBar,
  keylessEntry: keylessEntry ?? _keylessEntry,
  buzzerSystem: buzzerSystem ?? _buzzerSystem,
  onsiteStaff: onsiteStaff ?? _onsiteStaff,
  elevator: elevator ?? _elevator,
  securityOnsite: securityOnsite ?? _securityOnsite,
  conciergeService: conciergeService ?? _conciergeService,
  bicycleStorage: bicycleStorage ?? _bicycleStorage,
  guestSuite: guestSuite ?? _guestSuite,
  laundryFacility: laundryFacility ?? _laundryFacility,
  lawnSnow: lawnSnow ?? _lawnSnow,
  petSpa: petSpa ?? _petSpa,
  electricityNotCoveredByRent: electricityNotCoveredByRent ?? _electricityNotCoveredByRent,
  waterNotCoveredByRent: waterNotCoveredByRent ?? _waterNotCoveredByRent,
  gasNotCoveredByRent: gasNotCoveredByRent ?? _gasNotCoveredByRent,
  hotWaterTankNotCoveredByRent: hotWaterTankNotCoveredByRent ?? _hotWaterTankNotCoveredByRent,
  centralHVAC: centralHVAC ?? _centralHVAC,
  washerAndDryer: washerAndDryer ?? _washerAndDryer,
  heatingAndAcUnit: heatingAndAcUnit ?? _heatingAndAcUnit,
  waterHeaterTank: waterHeaterTank ?? _waterHeaterTank,
  internetNotCoveredByRent: internetNotCoveredByRent ?? _internetNotCoveredByRent,
  cableTvNotCoveredByRent: cableTvNotCoveredByRent ?? _cableTvNotCoveredByRent,
  createdAt: createdAt ?? _createdAt,
  updatedAt: updatedAt ?? _updatedAt,
);
  String? get id => _id;
  String? get tenantId => _tenantId;
  num? get priceMin => _priceMin;
  num? get priceMax => _priceMax;
  String? get bedrooms => _bedrooms;
  String? get bathrooms => _bathrooms;
  String? get parking => _parking;
  List<String>? get propertyType => _propertyType;
  String? get moveInDate => _moveInDate;
  bool? get furnished => _furnished;
  dynamic get city => _city;
  List<dynamic>? get localities => _localities;
  bool? get remoteGarage => _remoteGarage;
  bool? get visitorParking => _visitorParking;
  bool? get parkingGarage => _parkingGarage;
  bool? get subwayAccess => _subwayAccess;
  bool? get busTransit => _busTransit;
  bool? get carWash => _carWash;
  bool? get evChargingStation => _evChargingStation;
  bool? get bikeStorage => _bikeStorage;
  bool? get parkingSecurity => _parkingSecurity;
  bool? get wheelchairAccess => _wheelchairAccess;
  bool? get barbecueArea => _barbecueArea;
  bool? get rooftopPatio => _rooftopPatio;
  bool? get outdoorPool => _outdoorPool;
  bool? get outdoorGames => _outdoorGames;
  bool? get patio => _patio;
  bool? get childPlayArea => _childPlayArea;
  bool? get cabanas => _cabanas;
  bool? get firePit => _firePit;
  bool? get jacuzzi => _jacuzzi;
  bool? get gardenLawn => _gardenLawn;
  bool? get sportsFacility => _sportsFacility;
  bool? get outdoorLight => _outdoorLight;
  bool? get fencing => _fencing;
  bool? get meetingRoom => _meetingRoom;
  bool? get gym => _gym;
  bool? get gameRoom => _gameRoom;
  bool? get library => _library;
  bool? get billiardsRoom => _billiardsRoom;
  bool? get steamRoom => _steamRoom;
  bool? get basketball => _basketball;
  bool? get indoorPool => _indoorPool;
  bool? get pianoLounge => _pianoLounge;
  bool? get golfRange => _golfRange;
  bool? get yogaPilatesRoom => _yogaPilatesRoom;
  bool? get recRoom => _recRoom;
  bool? get partyRoom => _partyRoom;
  bool? get movieRoom => _movieRoom;
  bool? get whirlpool => _whirlpool;
  bool? get sauna => _sauna;
  bool? get tennis => _tennis;
  bool? get bowlingAlley => _bowlingAlley;
  bool? get miniBar => _miniBar;
  bool? get keylessEntry => _keylessEntry;
  bool? get buzzerSystem => _buzzerSystem;
  bool? get onsiteStaff => _onsiteStaff;
  bool? get elevator => _elevator;
  bool? get securityOnsite => _securityOnsite;
  bool? get conciergeService => _conciergeService;
  bool? get bicycleStorage => _bicycleStorage;
  bool? get guestSuite => _guestSuite;
  bool? get laundryFacility => _laundryFacility;
  bool? get lawnSnow => _lawnSnow;
  bool? get petSpa => _petSpa;
  bool? get electricityNotCoveredByRent => _electricityNotCoveredByRent;
  bool? get waterNotCoveredByRent => _waterNotCoveredByRent;
  bool? get gasNotCoveredByRent => _gasNotCoveredByRent;
  bool? get hotWaterTankNotCoveredByRent => _hotWaterTankNotCoveredByRent;
  bool? get centralHVAC => _centralHVAC;
  bool? get heatingAndAcUnit => _heatingAndAcUnit;
  bool? get washerAndDryer => _washerAndDryer;
  bool? get waterHeaterTank => _waterHeaterTank;
  bool? get internetNotCoveredByRent => _internetNotCoveredByRent;
  bool? get cableTvNotCoveredByRent => _cableTvNotCoveredByRent;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['tenant_id'] = _tenantId;
    map['price_min'] = _priceMin;
    map['price_max'] = _priceMax;
    map['bedrooms'] = _bedrooms;
    map['bathrooms'] = _bathrooms;
    map['parking'] = _parking;
    map['property_type'] = _propertyType;
    map['move_in_date'] = _moveInDate;
    map['furnished'] = _furnished;
    map['city'] = _city;
    if (_localities != null) {
      map['localities'] = _localities?.map((v) => v.toJson()).toList();
    }
    map['remote_garage'] = _remoteGarage;
    map['visitor_parking'] = _visitorParking;
    map['parking_garage'] = _parkingGarage;
    map['subway_access'] = _subwayAccess;
    map['bus_transit'] = _busTransit;
    map['car_wash'] = _carWash;
    map['ev_charging_station'] = _evChargingStation;
    map['bike_storage'] = _bikeStorage;
    map['parking_security'] = _parkingSecurity;
    map['wheelchair_access'] = _wheelchairAccess;
    map['barbecue_area'] = _barbecueArea;
    map['rooftop_patio'] = _rooftopPatio;
    map['outdoor_pool'] = _outdoorPool;
    map['outdoor_games'] = _outdoorGames;
    map['patio'] = _patio;
    map['child_play_area'] = _childPlayArea;
    map['cabanas'] = _cabanas;
    map['fire_pit'] = _firePit;
    map['jacuzzi'] = _jacuzzi;
    map['garden_lawn'] = _gardenLawn;
    map['sports_facility'] = _sportsFacility;
    map['outdoor_light'] = _outdoorLight;
    map['fencing'] = _fencing;
    map['meeting_room'] = _meetingRoom;
    map['gym'] = _gym;
    map['game_room'] = _gameRoom;
    map['library'] = _library;
    map['billiards_room'] = _billiardsRoom;
    map['steam_room'] = _steamRoom;
    map['basketball'] = _basketball;
    map['indoor_pool'] = _indoorPool;
    map['piano_lounge'] = _pianoLounge;
    map['golf_range'] = _golfRange;
    map['yoga_pilates_room'] = _yogaPilatesRoom;
    map['rec_room'] = _recRoom;
    map['party_room'] = _partyRoom;
    map['movie_room'] = _movieRoom;
    map['whirlpool'] = _whirlpool;
    map['sauna'] = _sauna;
    map['tennis'] = _tennis;
    map['bowling_alley'] = _bowlingAlley;
    map['mini_bar'] = _miniBar;
    map['keyless_entry'] = _keylessEntry;
    map['buzzer_system'] = _buzzerSystem;
    map['onsite_staff'] = _onsiteStaff;
    map['elevator'] = _elevator;
    map['security_onsite'] = _securityOnsite;
    map['concierge_service'] = _conciergeService;
    map['bicycle_storage'] = _bicycleStorage;
    map['guest_suite'] = _guestSuite;
    map['laundry_facility'] = _laundryFacility;
    map['lawn_snow'] = _lawnSnow;
    map['pet_spa'] = _petSpa;
    map['electricity_not_covered_by_rent'] = _electricityNotCoveredByRent;
    map['water_not_covered_by_rent'] = _waterNotCoveredByRent;
    map['gas_not_covered_by_rent'] = _gasNotCoveredByRent;
    map['hot_water_tank_not_covered_by_rent'] = _hotWaterTankNotCoveredByRent;
    map['central_HVAC'] = _centralHVAC;
    map['water_heater_tank'] = _waterHeaterTank;
    map['heating_ac_unit'] = _heatingAndAcUnit; // map['heating_ac_unit']
    map['washer_and_dryer'] = _washerAndDryer;
    map['internet_not_covered_by_rent'] = _internetNotCoveredByRent;
    map['cable_tv_not_covered_by_rent'] = _cableTvNotCoveredByRent;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }

}