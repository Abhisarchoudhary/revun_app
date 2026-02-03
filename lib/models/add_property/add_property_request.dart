import 'package:rypm_app/app_pages/add_property/add_property_state.dart';

class AddPropertyRequest {
  String? propertyId;
  String? propertyType;
  String? houseType;
  String? address;
  String? streetAddress;
  String? city;
  String? province;
  String? country;
  String? postalCode;
  String? bedrooms;
  double? bathrooms;
  int? parkingGarage;
  int? squareFeet;
  int? price;
  String? latitude;
  String? longitude;
  String? currency;
  String? tourSetting;
  String? propertyStatus;
  DateTime? availableDate;
  int? lockerStorage;
  String? imageSetting;
  String? propertyCondition;
  String? thumbnailUrl;
  String? propertyAssessmentSetting;
  String? description;
  PropertyDetails? propertyDetails;
  List<RoomDetail>? roomDetails;
  PropertyKeys? propertyKeys;

  AddPropertyRequest({
    this.propertyId,
    this.propertyType,
    this.houseType,
    this.address,
    this.streetAddress,
    this.city,
    this.province,
    this.country,
    this.postalCode,
    this.bedrooms,
    this.bathrooms,
    this.parkingGarage,
    this.squareFeet,
    this.price,
    this.latitude,
    this.longitude,
    this.currency,
    this.tourSetting,
    this.propertyStatus,
    this.availableDate,
    this.lockerStorage,
    this.imageSetting,
    this.propertyCondition,
    this.thumbnailUrl,
    this.propertyAssessmentSetting,
    this.description,
    this.propertyDetails,
    this.roomDetails,
    this.propertyKeys,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (propertyId != null) data["property_id"] = propertyId;
    if (propertyType != null) data["property_type"] = propertyType;
    if (houseType != null) data["house_type"] = houseType;
    if (address != null) data["address"] = address;
    if (streetAddress != null) data["street_address"] = streetAddress;
    if (city != null) data["city"] = city;
    if (province != null) data["province"] = province;
    if (country != null) data["country"] = country;
    if (postalCode != null) data["postal_code"] = postalCode;
    if (bedrooms != null) data["bedrooms"] = bedrooms;
    if (bathrooms != null) data["bathrooms"] = bathrooms;
    if (parkingGarage != null) data["parking_garage"] = parkingGarage;
    if (squareFeet != null) data["square_feet"] = squareFeet;
    if (price != null) data["price"] = price;
    if (latitude != null) data["latitude"] = latitude;
    if (longitude != null) data["longitude"] = longitude;
    if (currency != null) data["currency"] = currency;
    if (tourSetting != null) data["tour_setting"] = tourSetting;
    if (propertyStatus != null) data["property_status"] = propertyStatus;
    if (availableDate != null) data["available_date"] = availableDate?.toIso8601String();
    if (lockerStorage != null) data["locker_storage"] = lockerStorage;
    if (imageSetting != null) data["image_setting"] = imageSetting;
    if (propertyCondition != null) data["property_condition"] = propertyCondition;
    if (thumbnailUrl != null) data["thumbnail_url"] = thumbnailUrl;
    if (propertyAssessmentSetting != null) data["property_assessment_setting"] = propertyAssessmentSetting;
    if (description != null) data["description"] = description;
    if (propertyDetails != null) data["property_details"] = propertyDetails?.toJson();
    if (roomDetails != null) data["room_details"] = List<dynamic>.from(roomDetails!.map((x) => x.toJson()));
    if (propertyKeys != null) data["property_keys"] = propertyKeys?.toJson();
    
    return data;
  }
}

class PropertyDetails {
  String? basementDetails;
  String? basementIncluded;
  int? floorInUnit;
  bool? remoteGarage;
  bool? visitorParking;
  bool? parkingGarage;
  bool? subwayAccess;
  bool? busTransit;
  bool? carWash;
  bool? evChargingStation;
  bool? bikeStorage;
  bool? parkingSecurity;
  bool? wheelchairAccess;
  bool? barbecueArea;
  bool? rooftopPatio;
  bool? outdoorPool;
  bool? outdoorGames;
  bool? patio;
  bool? childPlayArea;
  bool? cabanas;
  bool? firePit;
  bool? jacuzzi;
  bool? gardenLawn;
  bool? sportsFacility;
  bool? outdoorLight;
  bool? fencing;
  bool? meetingRoom;
  bool? gym;
  bool? gameRoom;
  bool? propertyDetailsLibrary;
  bool? billiardsRoom;
  bool? steamRoom;
  bool? basketball;
  bool? indoorPool;
  bool? pianoLounge;
  bool? golfRange;
  bool? yogaPilatesRoom;
  bool? recRoom;
  bool? partyRoom;
  bool? movieRoom;
  bool? whirlpool;
  bool? sauna;
  bool? tennis;
  bool? bowlingAlley;
  bool? miniBar;
  bool? ventilationHood;
  bool? keylessEntry;
  bool? buzzerSystem;
  bool? onsiteStaff;
  bool? elevator;
  bool? securityOnsite;
  bool? conciergeService;
  bool? bicycleStorage;
  bool? guestSuite;
  bool? laundryFacility;
  bool? lawnSnow;
  bool? petSpa;
  Territory? territory;
  AssociatedBuilding? createdBy;
  AssociatedBuilding? modifiedBy;
  AssociatedBuilding? associatedPortfolio;
  AssociatedBuilding? associatedBuilding;
  String? associatedBuildingId;
  Owner? owner;
  bool? electricityNotCoveredByRent;
  bool? waterNotCoveredByRent;
  bool? gasNotCoveredByRent;
  bool? hotWaterTankNotCoveredByRent;
  bool? internetNotCoveredByRent;
  bool? cableTvNotCoveredByRent;
  String? electricityProvider;
  int? electricityIncludedPercentage;
  String? waterProvider;
  int? waterIncludedPercentage;
  String? gasProvider;
  int? gasIncludedPercentage;
  String? hotWaterTankProvider;
  int? hotWaterTankIncludedPercentage;
  String? internetProvider;
  int? internetIncludedPercentage;
  String? cableTvProvider;
  int? cableTvIncludedPercentage;

  PropertyDetails({
    this.basementDetails,
    this.basementIncluded,
    this.floorInUnit,
    this.remoteGarage,
    this.visitorParking,
    this.parkingGarage,
    this.subwayAccess,
    this.busTransit,
    this.carWash,
    this.evChargingStation,
    this.bikeStorage,
    this.parkingSecurity,
    this.wheelchairAccess,
    this.barbecueArea,
    this.rooftopPatio,
    this.outdoorPool,
    this.outdoorGames,
    this.patio,
    this.childPlayArea,
    this.cabanas,
    this.firePit,
    this.jacuzzi,
    this.gardenLawn,
    this.sportsFacility,
    this.outdoorLight,
    this.fencing,
    this.meetingRoom,
    this.gym,
    this.gameRoom,
    this.propertyDetailsLibrary,
    this.billiardsRoom,
    this.steamRoom,
    this.basketball,
    this.indoorPool,
    this.pianoLounge,
    this.golfRange,
    this.yogaPilatesRoom,
    this.recRoom,
    this.partyRoom,
    this.movieRoom,
    this.whirlpool,
    this.sauna,
    this.tennis,
    this.bowlingAlley,
    this.miniBar,
    this.ventilationHood,
    this.keylessEntry,
    this.buzzerSystem,
    this.onsiteStaff,
    this.elevator,
    this.securityOnsite,
    this.conciergeService,
    this.bicycleStorage,
    this.guestSuite,
    this.laundryFacility,
    this.lawnSnow,
    this.petSpa,
    this.territory,
    this.createdBy,
    this.modifiedBy,
    this.associatedPortfolio,
    this.associatedBuilding,
    this.associatedBuildingId,
    this.owner,
    this.electricityNotCoveredByRent,
    this.waterNotCoveredByRent,
    this.gasNotCoveredByRent,
    this.hotWaterTankNotCoveredByRent,
    this.internetNotCoveredByRent,
    this.cableTvNotCoveredByRent,
    this.electricityProvider,
    this.electricityIncludedPercentage,
    this.waterProvider,
    this.waterIncludedPercentage,
    this.gasProvider,
    this.gasIncludedPercentage,
    this.hotWaterTankProvider,
    this.hotWaterTankIncludedPercentage,
    this.internetProvider,
    this.internetIncludedPercentage,
    this.cableTvProvider,
    this.cableTvIncludedPercentage,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (basementDetails != null) data["basement_details"] = basementDetails;
    if (basementIncluded != null) data["basement_included"] = basementIncluded;
    if (floorInUnit != null) data["floor_in_unit"] = floorInUnit;
    if (remoteGarage != null) data["remote_garage"] = remoteGarage;
    if (visitorParking != null) data["visitor_parking"] = visitorParking;
    if (parkingGarage != null) data["parking_garage"] = parkingGarage;
    if (subwayAccess != null) data["subway_access"] = subwayAccess;
    if (busTransit != null) data["bus_transit"] = busTransit;
    if (carWash != null) data["car_wash"] = carWash;
    if (evChargingStation != null) data["ev_charging_station"] = evChargingStation;
    if (bikeStorage != null) data["bike_storage"] = bikeStorage;
    if (parkingSecurity != null) data["parking_security"] = parkingSecurity;
    if (wheelchairAccess != null) data["wheelchair_access"] = wheelchairAccess;
    if (barbecueArea != null) data["barbecue_area"] = barbecueArea;
    if (rooftopPatio != null) data["rooftop_patio"] = rooftopPatio;
    if (outdoorPool != null) data["outdoor_pool"] = outdoorPool;
    if (outdoorGames != null) data["outdoor_games"] = outdoorGames;
    if (patio != null) data["patio"] = patio;
    if (childPlayArea != null) data["child_play_area"] = childPlayArea;
    if (cabanas != null) data["cabanas"] = cabanas;
    if (firePit != null) data["fire_pit"] = firePit;
    if (jacuzzi != null) data["jacuzzi"] = jacuzzi;
    if (gardenLawn != null) data["garden_lawn"] = gardenLawn;
    if (sportsFacility != null) data["sports_facility"] = sportsFacility;
    if (outdoorLight != null) data["outdoor_light"] = outdoorLight;
    if (fencing != null) data["fencing"] = fencing;
    if (meetingRoom != null) data["meeting_room"] = meetingRoom;
    if (gym != null) data["gym"] = gym;
    if (gameRoom != null) data["game_room"] = gameRoom;
    if (propertyDetailsLibrary != null) data["library"] = propertyDetailsLibrary;
    if (billiardsRoom != null) data["billiards_room"] = billiardsRoom;
    if (steamRoom != null) data["steam_room"] = steamRoom;
    if (basketball != null) data["basketball"] = basketball;
    if (indoorPool != null) data["indoor_pool"] = indoorPool;
    if (pianoLounge != null) data["piano_lounge"] = pianoLounge;
    if (golfRange != null) data["golf_range"] = golfRange;
    if (yogaPilatesRoom != null) data["yoga_pilates_room"] = yogaPilatesRoom;
    if (recRoom != null) data["rec_room"] = recRoom;
    if (partyRoom != null) data["party_room"] = partyRoom;
    if (movieRoom != null) data["movie_room"] = movieRoom;
    if (whirlpool != null) data["whirlpool"] = whirlpool;
    if (sauna != null) data["sauna"] = sauna;
    if (tennis != null) data["tennis"] = tennis;
    if (bowlingAlley != null) data["bowling_alley"] = bowlingAlley;
    if (miniBar != null) data["mini_bar"] = miniBar;
    if (ventilationHood != null) data["ventilation_hood"] = ventilationHood;
    if (keylessEntry != null) data["keyless_entry"] = keylessEntry;
    if (buzzerSystem != null) data["buzzer_system"] = buzzerSystem;
    if (onsiteStaff != null) data["onsite_staff"] = onsiteStaff;
    if (elevator != null) data["elevator"] = elevator;
    if (securityOnsite != null) data["security_onsite"] = securityOnsite;
    if (conciergeService != null) data["concierge_service"] = conciergeService;
    if (bicycleStorage != null) data["bicycle_storage"] = bicycleStorage;
    if (guestSuite != null) data["guest_suite"] = guestSuite;
    if (laundryFacility != null) data["laundry_facility"] = laundryFacility;
    if (lawnSnow != null) data["lawn_snow"] = lawnSnow;
    if (petSpa != null) data["pet_spa"] = petSpa;
    if (territory != null) data["territory"] = territory?.toJson();
    if (createdBy != null) data["created_by"] = createdBy?.toJson();
    if (modifiedBy != null) data["modified_by"] = modifiedBy?.toJson();
    if (associatedPortfolio != null) data["associated_portfolio"] = associatedPortfolio?.toJson();
    if (associatedBuilding != null) data["associated_building"] = associatedBuilding?.toJson();
    if (associatedBuildingId != null) data["associated_building_id"] = associatedBuildingId;
    if (owner != null) data["owner"] = owner?.toJson();
    if (electricityNotCoveredByRent != null) data["electricity_not_covered_by_rent"] = electricityNotCoveredByRent;
    if (waterNotCoveredByRent != null) data["water_not_covered_by_rent"] = waterNotCoveredByRent;
    if (gasNotCoveredByRent != null) data["gas_not_covered_by_rent"] = gasNotCoveredByRent;
    if (hotWaterTankNotCoveredByRent != null) data["hot_water_tank_not_covered_by_rent"] = hotWaterTankNotCoveredByRent;
    if (internetNotCoveredByRent != null) data["internet_not_covered_by_rent"] = internetNotCoveredByRent;
    if (cableTvNotCoveredByRent != null) data["cable_tv_not_covered_by_rent"] = cableTvNotCoveredByRent;
    if (electricityProvider != null) data["electricity_provider"] = electricityProvider;
    if (electricityIncludedPercentage != null) data["electricity_included_percentage"] = electricityIncludedPercentage;
    if (waterProvider != null) data["water_provider"] = waterProvider;
    if (waterIncludedPercentage != null) data["water_included_percentage"] = waterIncludedPercentage;
    if (gasProvider != null) data["gas_provider"] = gasProvider;
    if (gasIncludedPercentage != null) data["gas_included_percentage"] = gasIncludedPercentage;
    if (hotWaterTankProvider != null) data["hot_water_tank_provider"] = hotWaterTankProvider;
    if (hotWaterTankIncludedPercentage != null) data["hot_water_tank_included_percentage"] = hotWaterTankIncludedPercentage;
    if (internetProvider != null) data["internet_provider"] = internetProvider;
    if (internetIncludedPercentage != null) data["internet_included_percentage"] = internetIncludedPercentage;
    if (cableTvProvider != null) data["cable_tv_provider"] = cableTvProvider;
    if (cableTvIncludedPercentage != null) data["cable_tv_included_percentage"] = cableTvIncludedPercentage;
    return data;
  }
}

class AssociatedBuilding {
  String? name;
  String? id;

  AssociatedBuilding({this.name, this.id});
  Map<String, dynamic> toJson() => {"name": name, "id": id};
}

class Owner {
  String? name;
  String? contact;
  String? email;

  Owner({this.name, this.contact, this.email});
  Map<String, dynamic> toJson() => {
    "name": name,
    "contact": contact,
    "email": email,
  };
}

class Territory {
  String? name;
  String? code;

  Territory({this.name, this.code});
  Map<String, dynamic> toJson() => {"name": name, "code": code};
}

class PropertyKeys {
  String? keyAccessType;
  bool? lockboxProvided;
  String? lockboxCode;
  String? lockboxPhotoUrl;
  String? lockboxZoomedPhotoUrl;
  int? totalKeySets;
  String? keysPhotoUrl;
  KeysData? keysData;

  PropertyKeys({
    this.keyAccessType,
    this.lockboxProvided,
    this.lockboxCode,
    this.lockboxPhotoUrl,
    this.lockboxZoomedPhotoUrl,
    this.totalKeySets,
    this.keysPhotoUrl,
    this.keysData,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (keyAccessType != null) data["key_access_type"] = keyAccessType;
    if (lockboxProvided != null) data["lockbox_provided"] = lockboxProvided;
    if (lockboxCode != null) data["lockbox_code"] = lockboxCode;
    if (lockboxPhotoUrl != null) data["lockbox_photo_url"] = lockboxPhotoUrl;
    if (lockboxZoomedPhotoUrl != null) data["lockbox_zoomed_photo_url"] = lockboxZoomedPhotoUrl;
    if (totalKeySets != null) data["total_key_sets"] = totalKeySets;
    if (keysPhotoUrl != null) data["keys_photo_url"] = keysPhotoUrl;
    if (keysData != null) data["keys_data"] = keysData?.toJson();
    
    return data;
  }
}

class KeysData {
  BackDoor? frontDoor;
  BackDoor? backDoor;
  BackDoor? sideDoor;
  BackDoor? bedroomDoor;
  BackDoor? mailbox;
  BackDoor? pool;
  BackDoor? elevator;
  BackDoor? laundryRoom;
  BackDoor? garage;

  KeysData({
    this.frontDoor,
    this.backDoor,
    this.sideDoor,
    this.bedroomDoor,
    this.mailbox,
    this.pool,
    this.elevator,
    this.laundryRoom,
    this.garage,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (frontDoor != null) data["front_door"] = frontDoor?.toJson();
    if (backDoor != null) data["back_door"] = backDoor?.toJson();
    if (sideDoor != null) data["side_door"] = sideDoor?.toJson();
    if (bedroomDoor != null) data["bedroom_door"] = bedroomDoor?.toJson();
    if (mailbox != null) data["mailbox"] = mailbox?.toJson();
    if (pool != null) data["pool"] = pool?.toJson();
    if (elevator != null) data["elevator"] = elevator?.toJson();
    if (laundryRoom != null) data["laundry_room"] = laundryRoom?.toJson();
    if (garage != null) data["garage"] = garage?.toJson();
    
    return data;
  }
}

class BackDoor {
  int? quantity;
  List<LocationElement>? locations;

  BackDoor({this.quantity, this.locations});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (quantity != null) data["quantity"] = quantity;
    if (locations != null) data["locations"] = List<dynamic>.from(locations!.map((x) => x.toJson()));
    
    return data;
  }
}

class LocationElement {
  KeyLocation? location;
  int? quantity;

  LocationElement({this.location, this.quantity});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (location != null) data["location"] = location?.displayName;
    if (quantity != null) data["quantity"] = quantity;
    
    return data;
  }
}

class RoomDetail {
  String? type;
  String? denAsBedroom;
  String? flooring;
  String? fireplace;
  String? balcony;
  String? countertop;
  String? windows;
  String? windowCovering;
  bool? furnished;
  String? closets;
  String? showerBathType;
  String? lastRenovated;
  String? centralHvac;
  String? heatingAcUnit;
  String? heatedFloor;
  String? washerDryer;
  String? ensuiteBathroom;
  List<Appliance>? appliances;
  Map<String, bool>? furnishing;
  List<FurnishingDetail>? furnishingDetails;

  RoomDetail({
    this.type,
    this.denAsBedroom,
    this.flooring,
    this.fireplace,
    this.balcony,
    this.countertop,
    this.windows,
    this.windowCovering,
    this.furnished,
    this.closets,
    this.showerBathType,
    this.lastRenovated,
    this.centralHvac,
    this.heatingAcUnit,
    this.heatedFloor,
    this.washerDryer,
    this.ensuiteBathroom,
    this.appliances,
    this.furnishing,
    this.furnishingDetails,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (type != null) data["type"] = type;
    if (denAsBedroom != null) data["den_as_bedroom"] = denAsBedroom;
    if (flooring != null) data["flooring"] = flooring;
    if (fireplace != null) data["fireplace"] = fireplace;
    if (balcony != null) data["balcony"] = balcony;
    if (countertop != null) data["countertop"] = countertop;
    if (windows != null) data["windows"] = windows;
    if (windowCovering != null) data["window_covering"] = windowCovering;
    if (furnished != null) data["furnished"] = furnished;
    if (closets != null) data["closets"] = closets;
    if (showerBathType != null) data["shower_bath_type"] = showerBathType;
    if (lastRenovated != null) data["last_renovated"] = lastRenovated;
    if (centralHvac != null) data["central_hvac"] = centralHvac;
    if (heatingAcUnit != null) data["heating_ac_unit"] = heatingAcUnit;
    if (heatedFloor != null) data["heated_floor"] = heatedFloor;
    if (washerDryer != null) data["washer_dryer"] = washerDryer;
    if (ensuiteBathroom != null) data["ensuite_bathroom"] = ensuiteBathroom;
    if (appliances != null) data["appliances"] = List<dynamic>.from(appliances!.map((x) => x.toJson()));
    if (furnishing != null) data["furnishing"] = Map.from(furnishing!).map((k, v) => MapEntry<String, dynamic>(k, v));
    if (furnishingDetails != null) data["furnishing_details"] = List<dynamic>.from(furnishingDetails!.map((x) => x.toJson()));
    
    return data;
  }
}

class Appliance {
  String? type;
  String? brand;
  String? color;
  String? model;
  String? age;

  Appliance({this.type, this.brand, this.color, this.model, this.age});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (type != null) data["type"] = type;
    if (brand != null) data["brand"] = brand;
    if (color != null) data["color"] = color;
    if (model != null) data["model"] = model;
    if (age != null) data["age"] = age;
    
    return data;
  }
}

class FurnishingDetail {
  String? category;
  int? quantity;
  List<String>? types;

  FurnishingDetail({this.category, this.quantity, this.types});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (category != null) data["category"] = category;
    if (quantity != null) data["quantity"] = quantity;
    if (types != null) data["types"] = List<dynamic>.from(types!.map((x) => x));
    
    return data;
  }
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
