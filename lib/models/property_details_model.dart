// To parse this JSON data, do
//
//     final propertyDetailsModel = propertyDetailsModelFromJson(jsonString);

import 'dart:convert';

PropertyDetailsModel propertyDetailsModelFromJson(String str) => PropertyDetailsModel.fromJson(json.decode(str));

String propertyDetailsModelToJson(PropertyDetailsModel data) => json.encode(data.toJson());

class PropertyDetailsModel {
  int? statusCode;
  bool? success;
  String? message;
  PropertyDetailsData? data;

  PropertyDetailsModel({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory PropertyDetailsModel.fromJson(Map<String, dynamic> json) => PropertyDetailsModel(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : PropertyDetailsData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };

  // PropertyDetailsModel copyWith method
  PropertyDetailsModel copyWith({
    int? statusCode,
    bool? success,
    String? message,
    PropertyDetailsData? data,
  }) {
    return PropertyDetailsModel(
      statusCode: statusCode ?? this.statusCode,
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}

class PropertyDetailsData {
  String? id;
  String? ownerId;
  String? zcrmId;
  String? territoryId;
  String? propertyType;
  String? houseType;
  String? address;
  dynamic streetAddress;
  String? city;
  String? province;
  String? postalCode;
  String? country;
  String? latitude;
  String? longitude;
  String? unitNo;
  String? ownership;
  String? companyName;
  String? corporationNumber;
  String? taxId;
  String? companyPhoneNumber;
  String? companyWebsite;
  String? companyLocation;
  String? mlsListingId;
  String? listedBy;
  String? dataSource;
  String? community;
  String? municipality;
  String? frontingOn;
  String? portionForRent;
  String? style;
  String? construction;
  num? tax;
  String? heatingFuel;
  String? telephone;
  String? sewer;
  String? frontage;
  String? depth;
  String? lotSize;
  String? crossStreet;
  num? kitchen;
  DateTime? availableDate;
  String? bedrooms;
  num? bathrooms;
  num? parkingGarage;
  num? lockerStorage;
  num? squareFeet;
  dynamic propertyCondition;
  num? price;
  dynamic thumbnailUrl;
  String? currency;
  String? propertyStatus;
  dynamic propertyAssessmentSetting;
  String? tourSetting;
  dynamic imageSetting;
  DateTime? createdAt;
  DateTime? updatedAt;
  PropertyDetails2? propertyDetails2;
  dynamic propertyOccupancy;
  PropertyKeys? propertyKeys;
  dynamic propertyEvent;
  List<dynamic>? propertyAttachments;
  bool? liked;
  AttachmentCounts? attachmentCounts;
  dynamic tourScheduled;
  String? description;
  String? bathroomDetail;
  num? daysOnMarket;
  DateTime? listingStartDate;
  String? buildingMgmt;
  String? buildingAge;
  num? totalRooms;
  String? cooling;
  String? heatingType;
  String? garage;
  num? totalParking;
  String? buildingId;

  PropertyDetailsData({
    this.id,
    this.ownerId,
    this.zcrmId,
    this.territoryId,
    this.propertyType,
    this.houseType,
    this.address,
    this.streetAddress,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.latitude,
    this.longitude,
    this.unitNo,
    this.ownership,
    this.companyName,
    this.corporationNumber,
    this.taxId,
    this.companyPhoneNumber,
    this.companyWebsite,
    this.companyLocation,
    this.mlsListingId,
    this.listedBy,
    this.dataSource,
    this.community,
    this.municipality,
    this.frontingOn,
    this.portionForRent,
    this.style,
    this.construction,
    this.tax,
    this.heatingFuel,
    this.telephone,
    this.sewer,
    this.frontage,
    this.depth,
    this.lotSize,
    this.crossStreet,
    this.kitchen,
    this.availableDate,
    this.bedrooms,
    this.bathrooms,
    this.parkingGarage,
    this.lockerStorage,
    this.squareFeet,
    this.propertyCondition,
    this.price,
    this.thumbnailUrl,
    this.currency,
    this.propertyStatus,
    this.propertyAssessmentSetting,
    this.tourSetting,
    this.imageSetting,
    this.createdAt,
    this.updatedAt,
    this.propertyDetails2,
    this.propertyOccupancy,
    this.propertyKeys,
    this.propertyEvent,
    this.propertyAttachments,
    this.liked,
    this.attachmentCounts,
    this.tourScheduled,
    this.description,
    this.bathroomDetail,
    this.daysOnMarket,
    this.listingStartDate,
    this.buildingMgmt,
    this.buildingAge,
    this.totalRooms,
    this.cooling,
    this.heatingType,
    this.garage,
    this.totalParking,
    this.buildingId,
  });

  factory PropertyDetailsData.fromJson(Map<String, dynamic> json) => PropertyDetailsData(
    id: json["id"],
    ownerId: json["owner_id"],
    zcrmId: json["zcrm_id"],
    territoryId: json["territory_id"],
    propertyType: json["property_type"],
    houseType: json["house_type"],
    address: json["address"],
    streetAddress: json["street_address"],
    city: json["city"],
    province: json["province"],
    postalCode: json["postal_code"],
    country: json["country"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    unitNo: json["unit_no"],
    ownership: json["ownership"],
    companyName: json["company_name"],
    corporationNumber: json["corporation_number"],
    taxId: json["tax_id"],
    companyPhoneNumber: json["company_phone_number"],
    companyWebsite: json["company_website"],
    companyLocation: json["company_location"],
    mlsListingId: json["mls_listing_id"],
    listedBy: json["listed_by"],
    dataSource: json["data_source"],
    community: json["community"],
    municipality: json["municipality"],
    frontingOn: json["fronting_on"],
    portionForRent: json["portion_for_rent"],
    style: json["style"],
    construction: json["construction"],
    tax: json["tax"],
    heatingFuel: json["heating_fuel"],
    telephone: json["telephone"],
    sewer: json["sewer"],
    frontage: json["frontage"],
    depth: json["depth"],
    lotSize: json["lot_size"],
    crossStreet: json["cross_street"],
    kitchen: json["kitchen"],
    availableDate: json["available_date"] == null ? null : DateTime.parse(json["available_date"]),
    bedrooms: json["bedrooms"],
    bathrooms: json["bathrooms"],
    parkingGarage: json["parking_garage"],
    lockerStorage: json["locker_storage"],
    squareFeet: json["square_feet"],
    propertyCondition: json["property_condition"],
    price: json["price"],
    thumbnailUrl: json["thumbnail_url"],
    currency: json["currency"],
    propertyStatus: json["property_status"],
    propertyAssessmentSetting: json["property_assessment_setting"],
    tourSetting: json["tour_setting"],
    imageSetting: json["image_setting"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    propertyDetails2: json["property_details2"] == null ? null : PropertyDetails2.fromJson(json["property_details2"]),
    propertyOccupancy: json["property_occupancy"],
    propertyKeys: json["property_keys"] == null ? null : PropertyKeys.fromJson(json["property_keys"]),
    propertyEvent: json["property_event"],
    propertyAttachments: json["property_attachments"] == null ? [] : List<dynamic>.from(json["property_attachments"]!.map((x) => x)),
    liked: json["liked"],
    attachmentCounts: json["attachment_counts"] == null ? null : AttachmentCounts.fromJson(json["attachment_counts"]),
    tourScheduled: json["tour_scheduled"],
    description: json["description"]?.toString(),
    bathroomDetail: json["bathroom_detail"]?.toString(),
    daysOnMarket: json["days_on_market"] is num ? json["days_on_market"] as num : null,
    listingStartDate: json["listing_start_date"] == null ? null : DateTime.tryParse(json["listing_start_date"].toString()),
    buildingMgmt: json["building_mgmt"]?.toString(),
    buildingAge: json["building_age"]?.toString(),
    totalRooms: json["total_rooms"] is num ? json["total_rooms"] as num : null,
    cooling: json["cooling"]?.toString(),
    heatingType: json["heating_type"]?.toString(),
    garage: json["garage"]?.toString(),
    totalParking: json["total_parking"] is num ? json["total_parking"] as num : null,
    buildingId: json["building_id"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "owner_id": ownerId,
    "zcrm_id": zcrmId,
    "territory_id": territoryId,
    "property_type": propertyType,
    "house_type": houseType,
    "address": address,
    "street_address": streetAddress,
    "city": city,
    "province": province,
    "postal_code": postalCode,
    "country": country,
    "latitude": latitude,
    "longitude": longitude,
    "unit_no": unitNo,
    "ownership": ownership,
    "company_name": companyName,
    "corporation_number": corporationNumber,
    "tax_id": taxId,
    "company_phone_number": companyPhoneNumber,
    "company_website": companyWebsite,
    "company_location": companyLocation,
    "mls_listing_id": mlsListingId,
    "listed_by": listedBy,
    "data_source": dataSource,
    "community": community,
    "municipality": municipality,
    "fronting_on": frontingOn,
    "portion_for_rent": portionForRent,
    "style": style,
    "construction": construction,
    "tax": tax,
    "heating_fuel": heatingFuel,
    "telephone": telephone,
    "sewer": sewer,
    "frontage": frontage,
    "depth": depth,
    "lot_size": lotSize,
    "cross_street": crossStreet,
    "kitchen": kitchen,
    "available_date": availableDate?.toIso8601String(),
    "bedrooms": bedrooms,
    "bathrooms": bathrooms,
    "parking_garage": parkingGarage,
    "locker_storage": lockerStorage,
    "square_feet": squareFeet,
    "property_condition": propertyCondition,
    "price": price,
    "thumbnail_url": thumbnailUrl,
    "currency": currency,
    "property_status": propertyStatus,
    "property_assessment_setting": propertyAssessmentSetting,
    "tour_setting": tourSetting,
    "image_setting": imageSetting,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "property_details2": propertyDetails2?.toJson(),
    "property_occupancy": propertyOccupancy,
    "property_keys": propertyKeys?.toJson(),
    "property_event": propertyEvent,
    "property_attachments": propertyAttachments == null ? [] : List<dynamic>.from(propertyAttachments!.map((x) => x)),
    "liked": liked,
    "attachment_counts": attachmentCounts?.toJson(),
    "tour_scheduled": tourScheduled,
    "description": description,
    "bathroom_detail": bathroomDetail,
    "days_on_market": daysOnMarket,
    "listing_start_date": listingStartDate?.toIso8601String(),
    "building_mgmt": buildingMgmt,
    "building_age": buildingAge,
    "total_rooms": totalRooms,
    "cooling": cooling,
    "heating_type": heatingType,
    "garage": garage,
    "total_parking": totalParking,
    "building_id": buildingId,
  };

  // PropertyDetailsData copyWith method
  PropertyDetailsData copyWith({
    String? id,
    String? ownerId,
    String? zcrmId,
    String? territoryId,
    String? propertyType,
    String? houseType,
    String? address,
    dynamic streetAddress,
    String? city,
    String? province,
    String? postalCode,
    String? country,
    String? latitude,
    String? longitude,
    String? unitNo,
    String? ownership,
    String? companyName,
    String? corporationNumber,
    String? taxId,
    String? companyPhoneNumber,
    String? companyWebsite,
    String? companyLocation,
    String? mlsListingId,
    String? listedBy,
    String? dataSource,
    String? community,
    String? municipality,
    String? frontingOn,
    String? portionForRent,
    String? style,
    String? construction,
    num? tax,
    String? heatingFuel,
    String? telephone,
    String? sewer,
    String? frontage,
    String? depth,
    String? lotSize,
    String? crossStreet,
    num? kitchen,
    DateTime? availableDate,
    String? bedrooms,
    num? bathrooms,
    num? parkingGarage,
    num? lockerStorage,
    num? squareFeet,
    dynamic propertyCondition,
    num? price,
    dynamic thumbnailUrl,
    String? currency,
    String? propertyStatus,
    dynamic propertyAssessmentSetting,
    String? tourSetting,
    dynamic imageSetting,
    DateTime? createdAt,
    DateTime? updatedAt,
    PropertyDetails2? propertyDetails2,
    dynamic propertyOccupancy,
    PropertyKeys? propertyKeys,
    dynamic propertyEvent,
    List<dynamic>? propertyAttachments,
    bool? liked,
    AttachmentCounts? attachmentCounts,
    dynamic tourScheduled,
  }) {
    return PropertyDetailsData(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      zcrmId: zcrmId ?? this.zcrmId,
      territoryId: territoryId ?? this.territoryId,
      propertyType: propertyType ?? this.propertyType,
      houseType: houseType ?? this.houseType,
      address: address ?? this.address,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      unitNo: unitNo ?? this.unitNo,
      ownership: ownership ?? this.ownership,
      companyName: companyName ?? this.companyName,
      corporationNumber: corporationNumber ?? this.corporationNumber,
      taxId: taxId ?? this.taxId,
      companyPhoneNumber: companyPhoneNumber ?? this.companyPhoneNumber,
      companyWebsite: companyWebsite ?? this.companyWebsite,
      companyLocation: companyLocation ?? this.companyLocation,
      mlsListingId: mlsListingId ?? this.mlsListingId,
      listedBy: listedBy ?? this.listedBy,
      dataSource: dataSource ?? this.dataSource,
      community: community ?? this.community,
      municipality: municipality ?? this.municipality,
      frontingOn: frontingOn ?? this.frontingOn,
      portionForRent: portionForRent ?? this.portionForRent,
      style: style ?? this.style,
      construction: construction ?? this.construction,
      tax: tax ?? this.tax,
      heatingFuel: heatingFuel ?? this.heatingFuel,
      telephone: telephone ?? this.telephone,
      sewer: sewer ?? this.sewer,
      frontage: frontage ?? this.frontage,
      depth: depth ?? this.depth,
      lotSize: lotSize ?? this.lotSize,
      crossStreet: crossStreet ?? this.crossStreet,
      kitchen: kitchen ?? this.kitchen,
      availableDate: availableDate ?? this.availableDate,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      parkingGarage: parkingGarage ?? this.parkingGarage,
      lockerStorage: lockerStorage ?? this.lockerStorage,
      squareFeet: squareFeet ?? this.squareFeet,
      propertyCondition: propertyCondition ?? this.propertyCondition,
      price: price ?? this.price,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      currency: currency ?? this.currency,
      propertyStatus: propertyStatus ?? this.propertyStatus,
      propertyAssessmentSetting: propertyAssessmentSetting ?? this.propertyAssessmentSetting,
      tourSetting: tourSetting ?? this.tourSetting,
      imageSetting: imageSetting ?? this.imageSetting,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      propertyDetails2: propertyDetails2 ?? this.propertyDetails2,
      propertyOccupancy: propertyOccupancy ?? this.propertyOccupancy,
      propertyKeys: propertyKeys ?? this.propertyKeys,
      propertyEvent: propertyEvent ?? this.propertyEvent,
      propertyAttachments: propertyAttachments ?? this.propertyAttachments,
      liked: liked ?? this.liked,
      attachmentCounts: attachmentCounts ?? this.attachmentCounts,
      tourScheduled: tourScheduled ?? this.tourScheduled,
    );
  }

  List<String> get imageUrls {
    final items = propertyAttachments;
    if (items == null || items.isEmpty) return const [];
    const keys = [
      'url',
      'image_url',
      'file_url',
      'attachment_url',
      'file_path',
      'path',
      'secure_url',
    ];
    final urls = <String>[];
    for (final item in items) {
      String? url;
      if (item is String) {
        url = item;
      } else if (item is Map) {
        for (final k in keys) {
          final v = item[k];
          if (v is String && v.isNotEmpty) {
            url = v;
            break;
          }
        }
      }
      if (url != null && url.isNotEmpty) urls.add(url);
    }
    return urls;
  }

  String get daysOnMarketLabel {
    final fromApi = daysOnMarket;
    if (fromApi != null) return '${fromApi.toInt()}';
    if (createdAt == null) return '-';
    final diff = DateTime.now().difference(createdAt!).inDays;
    return '${diff < 0 ? 0 : diff}';
  }
}

class AttachmentCounts {
  int? images;
  int? videos;

  AttachmentCounts({
    this.images,
    this.videos,
  });

  factory AttachmentCounts.fromJson(Map<String, dynamic> json) => AttachmentCounts(
    images: json["images"],
    videos: json["videos"],
  );

  Map<String, dynamic> toJson() => {
    "images": images,
    "videos": videos,
  };

  // AttachmentCounts copyWith method
  AttachmentCounts copyWith({
    int? images,
    int? videos,
  }) {
    return AttachmentCounts(
      images: images ?? this.images,
      videos: videos ?? this.videos,
    );
  }
}

class PropertyDetails2 {
  String? id;
  String? ownerId;
  String? property2Id;
  dynamic basementDetails;
  dynamic basementIncluded;
  dynamic floorInUnit;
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
  String? condoCorporationNumber;
  String? buildingName;
  String? buildingManagedBy;
  String? yearBuilt;
  dynamic centralHvac;
  dynamic heatingAcUnit;
  dynamic washerDryer;
  dynamic waterHeaterTank;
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
  bool? propertyDetails2Library;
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
  dynamic ventilationHood;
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
  dynamic createdBy;
  dynamic modifiedBy;
  dynamic associatedPortfolio;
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
  dynamic electricityIncludedPercentage;
  String? waterProvider;
  dynamic waterIncludedPercentage;
  String? gasProvider;
  dynamic gasIncludedPercentage;
  String? hotWaterTankProvider;
  dynamic hotWaterTankIncludedPercentage;
  dynamic internetProvider;
  dynamic internetIncludedPercentage;
  dynamic cableTvProvider;
  dynamic cableTvIncludedPercentage;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<RoomDetail>? roomDetails;
  List<dynamic>? furnishing;
  List<Appliance>? appliances;

  PropertyDetails2({
    this.id,
    this.ownerId,
    this.property2Id,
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
    this.centralHvac,
    this.heatingAcUnit,
    this.washerDryer,
    this.waterHeaterTank,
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
    this.propertyDetails2Library,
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
    this.createdAt,
    this.updatedAt,
    this.roomDetails,
    this.furnishing,
    this.appliances,
  });

  factory PropertyDetails2.fromJson(Map<String, dynamic> json) => PropertyDetails2(
    id: json["id"],
    ownerId: json["owner_id"],
    property2Id: json["property2_id"],
    basementDetails: json["basement_details"],
    basementIncluded: json["basement_included"],
    floorInUnit: json["floor_in_unit"],
    remoteGarage: json["remote_garage"],
    visitorParking: json["visitor_parking"],
    parkingGarage: json["parking_garage"],
    subwayAccess: json["subway_access"],
    busTransit: json["bus_transit"],
    carWash: json["car_wash"],
    evChargingStation: json["ev_charging_station"],
    bikeStorage: json["bike_storage"],
    parkingSecurity: json["parking_security"],
    wheelchairAccess: json["wheelchair_access"],
    barbecueArea: json["barbecue_area"],
    rooftopPatio: json["rooftop_patio"],
    outdoorPool: json["outdoor_pool"],
    outdoorGames: json["outdoor_games"],
    patio: json["patio"],
    childPlayArea: json["child_play_area"],
    centralHvac: json["central_hvac"],
    heatingAcUnit: json["heating_ac_unit"],
    washerDryer: json["washer_dryer"],
    waterHeaterTank: json["water_heater_tank"],
    cabanas: json["cabanas"],
    firePit: json["fire_pit"],
    jacuzzi: json["jacuzzi"],
    gardenLawn: json["garden_lawn"],
    sportsFacility: json["sports_facility"],
    outdoorLight: json["outdoor_light"],
    fencing: json["fencing"],
    meetingRoom: json["meeting_room"],
    gym: json["gym"],
    gameRoom: json["game_room"],
    propertyDetails2Library: json["library"],
    billiardsRoom: json["billiards_room"],
    steamRoom: json["steam_room"],
    basketball: json["basketball"],
    indoorPool: json["indoor_pool"],
    pianoLounge: json["piano_lounge"],
    golfRange: json["golf_range"],
    yogaPilatesRoom: json["yoga_pilates_room"],
    recRoom: json["rec_room"],
    partyRoom: json["party_room"],
    movieRoom: json["movie_room"],
    whirlpool: json["whirlpool"],
    sauna: json["sauna"],
    tennis: json["tennis"],
    bowlingAlley: json["bowling_alley"],
    miniBar: json["mini_bar"],
    ventilationHood: json["ventilation_hood"],
    keylessEntry: json["keyless_entry"],
    buzzerSystem: json["buzzer_system"],
    onsiteStaff: json["onsite_staff"],
    elevator: json["elevator"],
    securityOnsite: json["security_onsite"],
    conciergeService: json["concierge_service"],
    bicycleStorage: json["bicycle_storage"],
    guestSuite: json["guest_suite"],
    laundryFacility: json["laundry_facility"],
    lawnSnow: json["lawn_snow"],
    petSpa: json["pet_spa"],
    territory: json["territory"] == null ? null : Territory.fromJson(json["territory"]),
    createdBy: json["created_by"],
    modifiedBy: json["modified_by"],
    associatedPortfolio: json["associated_portfolio"],
    associatedBuilding: json["associated_building"] == null ? null : AssociatedBuilding.fromJson(json["associated_building"]),
    associatedBuildingId: json["associated_building_id"],
    owner: json["owner"] == null ? null : Owner.fromJson(json["owner"]),
    electricityNotCoveredByRent: json["electricity_not_covered_by_rent"],
    waterNotCoveredByRent: json["water_not_covered_by_rent"],
    gasNotCoveredByRent: json["gas_not_covered_by_rent"],
    hotWaterTankNotCoveredByRent: json["hot_water_tank_not_covered_by_rent"],
    internetNotCoveredByRent: json["internet_not_covered_by_rent"],
    cableTvNotCoveredByRent: json["cable_tv_not_covered_by_rent"],
    electricityProvider: json["electricity_provider"],
    electricityIncludedPercentage: json["electricity_included_percentage"],
    waterProvider: json["water_provider"],
    waterIncludedPercentage: json["water_included_percentage"],
    gasProvider: json["gas_provider"],
    gasIncludedPercentage: json["gas_included_percentage"],
    hotWaterTankProvider: json["hot_water_tank_provider"],
    hotWaterTankIncludedPercentage: json["hot_water_tank_included_percentage"],
    internetProvider: json["internet_provider"],
    internetIncludedPercentage: json["internet_included_percentage"],
    cableTvProvider: json["cable_tv_provider"],
    cableTvIncludedPercentage: json["cable_tv_included_percentage"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    roomDetails: json["room_details"] == null ? [] : List<RoomDetail>.from(json["room_details"]!.map((x) => RoomDetail.fromJson(x))),
    furnishing: json["furnishing"] == null ? [] : List<dynamic>.from(json["furnishing"]!.map((x) => x)),
    appliances: json["appliances"] == null ? [] : List<Appliance>.from(json["appliances"]!.map((x) => Appliance.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "owner_id": ownerId,
    "property2_id": property2Id,
    "basement_details": basementDetails,
    "basement_included": basementIncluded,
    "floor_in_unit": floorInUnit,
    "remote_garage": remoteGarage,
    "visitor_parking": visitorParking,
    "parking_garage": parkingGarage,
    "subway_access": subwayAccess,
    "bus_transit": busTransit,
    "car_wash": carWash,
    "ev_charging_station": evChargingStation,
    "bike_storage": bikeStorage,
    "parking_security": parkingSecurity,
    "wheelchair_access": wheelchairAccess,
    "barbecue_area": barbecueArea,
    "rooftop_patio": rooftopPatio,
    "outdoor_pool": outdoorPool,
    "outdoor_games": outdoorGames,
    "patio": patio,
    "child_play_area": childPlayArea,
    "central_hvac": centralHvac,
    "heating_ac_unit": heatingAcUnit,
    "washer_dryer": washerDryer,
    "water_heater_tank": waterHeaterTank,
    "cabanas": cabanas,
    "fire_pit": firePit,
    "jacuzzi": jacuzzi,
    "garden_lawn": gardenLawn,
    "sports_facility": sportsFacility,
    "outdoor_light": outdoorLight,
    "fencing": fencing,
    "meeting_room": meetingRoom,
    "gym": gym,
    "game_room": gameRoom,
    "library": propertyDetails2Library,
    "billiards_room": billiardsRoom,
    "steam_room": steamRoom,
    "basketball": basketball,
    "indoor_pool": indoorPool,
    "piano_lounge": pianoLounge,
    "golf_range": golfRange,
    "yoga_pilates_room": yogaPilatesRoom,
    "rec_room": recRoom,
    "party_room": partyRoom,
    "movie_room": movieRoom,
    "whirlpool": whirlpool,
    "sauna": sauna,
    "tennis": tennis,
    "bowling_alley": bowlingAlley,
    "mini_bar": miniBar,
    "ventilation_hood": ventilationHood,
    "keyless_entry": keylessEntry,
    "buzzer_system": buzzerSystem,
    "onsite_staff": onsiteStaff,
    "elevator": elevator,
    "security_onsite": securityOnsite,
    "concierge_service": conciergeService,
    "bicycle_storage": bicycleStorage,
    "guest_suite": guestSuite,
    "laundry_facility": laundryFacility,
    "lawn_snow": lawnSnow,
    "pet_spa": petSpa,
    "territory": territory?.toJson(),
    "created_by": createdBy,
    "modified_by": modifiedBy,
    "associated_portfolio": associatedPortfolio,
    "associated_building": associatedBuilding?.toJson(),
    "associated_building_id": associatedBuildingId,
    "owner": owner?.toJson(),
    "electricity_not_covered_by_rent": electricityNotCoveredByRent,
    "water_not_covered_by_rent": waterNotCoveredByRent,
    "gas_not_covered_by_rent": gasNotCoveredByRent,
    "hot_water_tank_not_covered_by_rent": hotWaterTankNotCoveredByRent,
    "internet_not_covered_by_rent": internetNotCoveredByRent,
    "cable_tv_not_covered_by_rent": cableTvNotCoveredByRent,
    "electricity_provider": electricityProvider,
    "electricity_included_percentage": electricityIncludedPercentage,
    "water_provider": waterProvider,
    "water_included_percentage": waterIncludedPercentage,
    "gas_provider": gasProvider,
    "gas_included_percentage": gasIncludedPercentage,
    "hot_water_tank_provider": hotWaterTankProvider,
    "hot_water_tank_included_percentage": hotWaterTankIncludedPercentage,
    "internet_provider": internetProvider,
    "internet_included_percentage": internetIncludedPercentage,
    "cable_tv_provider": cableTvProvider,
    "cable_tv_included_percentage": cableTvIncludedPercentage,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "room_details": roomDetails == null ? [] : List<dynamic>.from(roomDetails!.map((x) => x.toJson())),
    "furnishing": furnishing == null ? [] : List<dynamic>.from(furnishing!.map((x) => x)),
    "appliances": appliances == null ? [] : List<dynamic>.from(appliances!.map((x) => x.toJson())),
  };

  // PropertyDetails2 copyWith method
  PropertyDetails2 copyWith({
    String? id,
    String? ownerId,
    String? property2Id,
    dynamic basementDetails,
    dynamic basementIncluded,
    dynamic floorInUnit,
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
    dynamic centralHvac,
    dynamic heatingAcUnit,
    dynamic washerDryer,
    dynamic waterHeaterTank,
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
    bool? propertyDetails2Library,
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
    dynamic ventilationHood,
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
    Territory? territory,
    dynamic createdBy,
    dynamic modifiedBy,
    dynamic associatedPortfolio,
    AssociatedBuilding? associatedBuilding,
    String? associatedBuildingId,
    Owner? owner,
    bool? electricityNotCoveredByRent,
    bool? waterNotCoveredByRent,
    bool? gasNotCoveredByRent,
    bool? hotWaterTankNotCoveredByRent,
    bool? internetNotCoveredByRent,
    bool? cableTvNotCoveredByRent,
    String? electricityProvider,
    dynamic electricityIncludedPercentage,
    String? waterProvider,
    dynamic waterIncludedPercentage,
    String? gasProvider,
    dynamic gasIncludedPercentage,
    String? hotWaterTankProvider,
    dynamic hotWaterTankIncludedPercentage,
    dynamic internetProvider,
    dynamic internetIncludedPercentage,
    dynamic cableTvProvider,
    dynamic cableTvIncludedPercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<RoomDetail>? roomDetails,
    List<dynamic>? furnishing,
    List<Appliance>? appliances,
  }) {
    return PropertyDetails2(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      property2Id: property2Id ?? this.property2Id,
      basementDetails: basementDetails ?? this.basementDetails,
      basementIncluded: basementIncluded ?? this.basementIncluded,
      floorInUnit: floorInUnit ?? this.floorInUnit,
      remoteGarage: remoteGarage ?? this.remoteGarage,
      visitorParking: visitorParking ?? this.visitorParking,
      parkingGarage: parkingGarage ?? this.parkingGarage,
      subwayAccess: subwayAccess ?? this.subwayAccess,
      busTransit: busTransit ?? this.busTransit,
      carWash: carWash ?? this.carWash,
      evChargingStation: evChargingStation ?? this.evChargingStation,
      bikeStorage: bikeStorage ?? this.bikeStorage,
      parkingSecurity: parkingSecurity ?? this.parkingSecurity,
      wheelchairAccess: wheelchairAccess ?? this.wheelchairAccess,
      barbecueArea: barbecueArea ?? this.barbecueArea,
      rooftopPatio: rooftopPatio ?? this.rooftopPatio,
      outdoorPool: outdoorPool ?? this.outdoorPool,
      outdoorGames: outdoorGames ?? this.outdoorGames,
      patio: patio ?? this.patio,
      childPlayArea: childPlayArea ?? this.childPlayArea,
      centralHvac: centralHvac ?? this.centralHvac,
      heatingAcUnit: heatingAcUnit ?? this.heatingAcUnit,
      washerDryer: washerDryer ?? this.washerDryer,
      waterHeaterTank: waterHeaterTank ?? this.waterHeaterTank,
      cabanas: cabanas ?? this.cabanas,
      firePit: firePit ?? this.firePit,
      jacuzzi: jacuzzi ?? this.jacuzzi,
      gardenLawn: gardenLawn ?? this.gardenLawn,
      sportsFacility: sportsFacility ?? this.sportsFacility,
      outdoorLight: outdoorLight ?? this.outdoorLight,
      fencing: fencing ?? this.fencing,
      meetingRoom: meetingRoom ?? this.meetingRoom,
      gym: gym ?? this.gym,
      gameRoom: gameRoom ?? this.gameRoom,
      propertyDetails2Library: propertyDetails2Library ?? this.propertyDetails2Library,
      billiardsRoom: billiardsRoom ?? this.billiardsRoom,
      steamRoom: steamRoom ?? this.steamRoom,
      basketball: basketball ?? this.basketball,
      indoorPool: indoorPool ?? this.indoorPool,
      pianoLounge: pianoLounge ?? this.pianoLounge,
      golfRange: golfRange ?? this.golfRange,
      yogaPilatesRoom: yogaPilatesRoom ?? this.yogaPilatesRoom,
      recRoom: recRoom ?? this.recRoom,
      partyRoom: partyRoom ?? this.partyRoom,
      movieRoom: movieRoom ?? this.movieRoom,
      whirlpool: whirlpool ?? this.whirlpool,
      sauna: sauna ?? this.sauna,
      tennis: tennis ?? this.tennis,
      bowlingAlley: bowlingAlley ?? this.bowlingAlley,
      miniBar: miniBar ?? this.miniBar,
      ventilationHood: ventilationHood ?? this.ventilationHood,
      keylessEntry: keylessEntry ?? this.keylessEntry,
      buzzerSystem: buzzerSystem ?? this.buzzerSystem,
      onsiteStaff: onsiteStaff ?? this.onsiteStaff,
      elevator: elevator ?? this.elevator,
      securityOnsite: securityOnsite ?? this.securityOnsite,
      conciergeService: conciergeService ?? this.conciergeService,
      bicycleStorage: bicycleStorage ?? this.bicycleStorage,
      guestSuite: guestSuite ?? this.guestSuite,
      laundryFacility: laundryFacility ?? this.laundryFacility,
      lawnSnow: lawnSnow ?? this.lawnSnow,
      petSpa: petSpa ?? this.petSpa,
      territory: territory ?? this.territory,
      createdBy: createdBy ?? this.createdBy,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      associatedPortfolio: associatedPortfolio ?? this.associatedPortfolio,
      associatedBuilding: associatedBuilding ?? this.associatedBuilding,
      associatedBuildingId: associatedBuildingId ?? this.associatedBuildingId,
      owner: owner ?? this.owner,
      electricityNotCoveredByRent: electricityNotCoveredByRent ?? this.electricityNotCoveredByRent,
      waterNotCoveredByRent: waterNotCoveredByRent ?? this.waterNotCoveredByRent,
      gasNotCoveredByRent: gasNotCoveredByRent ?? this.gasNotCoveredByRent,
      hotWaterTankNotCoveredByRent: hotWaterTankNotCoveredByRent ?? this.hotWaterTankNotCoveredByRent,
      internetNotCoveredByRent: internetNotCoveredByRent ?? this.internetNotCoveredByRent,
      cableTvNotCoveredByRent: cableTvNotCoveredByRent ?? this.cableTvNotCoveredByRent,
      electricityProvider: electricityProvider ?? this.electricityProvider,
      electricityIncludedPercentage: electricityIncludedPercentage ?? this.electricityIncludedPercentage,
      waterProvider: waterProvider ?? this.waterProvider,
      waterIncludedPercentage: waterIncludedPercentage ?? this.waterIncludedPercentage,
      gasProvider: gasProvider ?? this.gasProvider,
      gasIncludedPercentage: gasIncludedPercentage ?? this.gasIncludedPercentage,
      hotWaterTankProvider: hotWaterTankProvider ?? this.hotWaterTankProvider,
      hotWaterTankIncludedPercentage: hotWaterTankIncludedPercentage ?? this.hotWaterTankIncludedPercentage,
      internetProvider: internetProvider ?? this.internetProvider,
      internetIncludedPercentage: internetIncludedPercentage ?? this.internetIncludedPercentage,
      cableTvProvider: cableTvProvider ?? this.cableTvProvider,
      cableTvIncludedPercentage: cableTvIncludedPercentage ?? this.cableTvIncludedPercentage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      roomDetails: roomDetails ?? this.roomDetails,
      furnishing: furnishing ?? this.furnishing,
      appliances: appliances ?? this.appliances,
    );
  }
}

class Appliance {
  String? id;
  String? roomDetailId;
  String? type;
  String? brand;
  dynamic color;
  dynamic model;
  dynamic age;
  String? property2Id;
  String? propertyDetails2Id;
  DateTime? createdAt;
  DateTime? updatedAt;

  Appliance({
    this.id,
    this.roomDetailId,
    this.type,
    this.brand,
    this.color,
    this.model,
    this.age,
    this.property2Id,
    this.propertyDetails2Id,
    this.createdAt,
    this.updatedAt,
  });

  factory Appliance.fromJson(Map<String, dynamic> json) => Appliance(
    id: json["id"],
    roomDetailId: json["room_detail_id"],
    type: json["type"],
    brand: json["brand"],
    color: json["color"],
    model: json["model"],
    age: json["age"],
    property2Id: json["property2_id"],
    propertyDetails2Id: json["property_details2_id"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "room_detail_id": roomDetailId,
    "type": type,
    "brand": brand,
    "color": color,
    "model": model,
    "age": age,
    "property2_id": property2Id,
    "property_details2_id": propertyDetails2Id,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  Appliance copywith({
    String? id,
    String? roomDetailId,
    String? type,
    String? brand,
    dynamic color,
    dynamic model,
    dynamic age,
    String? property2Id,
    String? propertyDetails2Id,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appliance(
      id: id ?? this.id,
      roomDetailId: roomDetailId ?? this.roomDetailId,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      color: color ?? this.color,
      model: model ?? this.model,
      age: age ?? this.age,
      property2Id: property2Id ?? this.property2Id,
      propertyDetails2Id: propertyDetails2Id ?? this.propertyDetails2Id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AssociatedBuilding {
  String? id;
  dynamic name;
  dynamic buildingId;

  AssociatedBuilding({
    this.id,
    this.name,
    this.buildingId,
  });

  factory AssociatedBuilding.fromJson(Map<String, dynamic> json) => AssociatedBuilding(
    id: json["id"],
    name: json["name"],
    buildingId: json["building_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "building_id": buildingId,
  };

  // AssociatedBuilding copyWith method
  AssociatedBuilding copyWith({
    String? id,
    dynamic name,
    dynamic buildingId,
  }) {
    return AssociatedBuilding(
      id: id ?? this.id,
      name: name ?? this.name,
      buildingId: buildingId ?? this.buildingId,
    );
  }
}

class Owner {
  String? id;
  dynamic name;
  dynamic email;
  dynamic contact;

  Owner({
    this.id,
    this.name,
    this.email,
    this.contact,
  });

  factory Owner.fromJson(Map<String, dynamic> json) => Owner(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    contact: json["contact"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "contact": contact,
  };

  // Owner copyWith method
  Owner copyWith({
    String? id,
    dynamic name,
    dynamic email,
    dynamic contact,
  }) {
    return Owner(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      contact: contact ?? this.contact,
    );
  }
}

class RoomDetail {
  String? id;
  String? propertyId;
  String? ownerId;
  String? propertyDetails2Id;
  String? type;
  dynamic denAsBedroom;
  dynamic flooring;
  String? fireplace;
  dynamic balcony;
  dynamic countertop;
  dynamic windows;
  dynamic windowCovering;
  bool? furnished;
  dynamic closets;
  dynamic showerBathType;
  dynamic ensuiteBathroom;
  dynamic lastRenovated;
  dynamic centralHvac;
  dynamic heatingAcUnit;
  dynamic heatedFloor;
  dynamic washerDryer;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<dynamic>? furnishings;
  List<Appliance>? appliances;

  RoomDetail({
    this.id,
    this.propertyId,
    this.ownerId,
    this.propertyDetails2Id,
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
    this.ensuiteBathroom,
    this.lastRenovated,
    this.centralHvac,
    this.heatingAcUnit,
    this.heatedFloor,
    this.washerDryer,
    this.createdAt,
    this.updatedAt,
    this.furnishings,
    this.appliances,
  });

  factory RoomDetail.fromJson(Map<String, dynamic> json) => RoomDetail(
    id: json["id"],
    propertyId: json["property_id"],
    ownerId: json["owner_id"],
    propertyDetails2Id: json["property_details2_id"],
    type: json["type"],
    denAsBedroom: json["den_as_bedroom"],
    flooring: json["flooring"],
    fireplace: json["fireplace"],
    balcony: json["balcony"],
    countertop: json["countertop"],
    windows: json["windows"],
    windowCovering: json["window_covering"],
    furnished: json["furnished"],
    closets: json["closets"],
    showerBathType: json["shower_bath_type"],
    ensuiteBathroom: json["ensuite_bathroom"],
    lastRenovated: json["last_renovated"],
    centralHvac: json["central_hvac"],
    heatingAcUnit: json["heating_ac_unit"],
    heatedFloor: json["heated_floor"],
    washerDryer: json["washer_dryer"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    furnishings: json["furnishings"] == null ? [] : List<dynamic>.from(json["furnishings"]!.map((x) => x)),
    appliances: json["appliances"] == null ? [] : List<Appliance>.from(json["appliances"]!.map((x) => Appliance.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "property_id": propertyId,
    "owner_id": ownerId,
    "property_details2_id": propertyDetails2Id,
    "type": type,
    "den_as_bedroom": denAsBedroom,
    "flooring": flooring,
    "fireplace": fireplace,
    "balcony": balcony,
    "countertop": countertop,
    "windows": windows,
    "window_covering": windowCovering,
    "furnished": furnished,
    "closets": closets,
    "shower_bath_type": showerBathType,
    "ensuite_bathroom": ensuiteBathroom,
    "last_renovated": lastRenovated,
    "central_hvac": centralHvac,
    "heating_ac_unit": heatingAcUnit,
    "heated_floor": heatedFloor,
    "washer_dryer": washerDryer,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "furnishings": furnishings == null ? [] : List<dynamic>.from(furnishings!.map((x) => x)),
    "appliances": appliances == null ? [] : List<dynamic>.from(appliances!.map((x) => x.toJson())),
  };


// RoomDetail copyWith method
  RoomDetail copyWith({
    String? id,
    String? propertyId,
    String? ownerId,
    String? propertyDetails2Id,
    String? type,
    dynamic denAsBedroom,
    dynamic flooring,
    String? fireplace,
    dynamic balcony,
    dynamic countertop,
    dynamic windows,
    dynamic windowCovering,
    bool? furnished,
    dynamic closets,
    dynamic showerBathType,
    dynamic ensuiteBathroom,
    dynamic lastRenovated,
    dynamic centralHvac,
    dynamic heatingAcUnit,
    dynamic heatedFloor,
    dynamic washerDryer,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<dynamic>? furnishings,
    List<Appliance>? appliances,
  }) {
    return RoomDetail(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      ownerId: ownerId ?? this.ownerId,
      propertyDetails2Id: propertyDetails2Id ?? this.propertyDetails2Id,
      type: type ?? this.type,
      denAsBedroom: denAsBedroom ?? this.denAsBedroom,
      flooring: flooring ?? this.flooring,
      fireplace: fireplace ?? this.fireplace,
      balcony: balcony ?? this.balcony,
      countertop: countertop ?? this.countertop,
      windows: windows ?? this.windows,
      windowCovering: windowCovering ?? this.windowCovering,
      furnished: furnished ?? this.furnished,
      closets: closets ?? this.closets,
      showerBathType: showerBathType ?? this.showerBathType,
      ensuiteBathroom: ensuiteBathroom ?? this.ensuiteBathroom,
      lastRenovated: lastRenovated ?? this.lastRenovated,
      centralHvac: centralHvac ?? this.centralHvac,
      heatingAcUnit: heatingAcUnit ?? this.heatingAcUnit,
      heatedFloor: heatedFloor ?? this.heatedFloor,
      washerDryer: washerDryer ?? this.washerDryer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      furnishings: furnishings ?? this.furnishings,
      appliances: appliances ?? this.appliances,
    );
  }
}

class Territory {
  String? id;
  String? name;

  Territory({
    this.id,
    this.name,
  });

  factory Territory.fromJson(Map<String, dynamic> json) => Territory(
    id: json["id"],
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
  };

  // Territory copyWith method
  Territory copyWith({
    String? id,
    String? name,
  }) {
    return Territory(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}

class PropertyKeys {
  String? id;
  String? property2Id;
  String? ownerId;
  bool? frontDoor;
  bool? bedroomDoor;
  bool? backDoor;
  bool? pool;
  bool? sideDoor;
  bool? elevator;
  bool? mailbox;
  bool? laundryRoom;
  bool? garage;
  bool? electricalPanel;
  bool? storageUnit;
  bool? garbageRoom;
  bool? commonArea;
  bool? balconyPatioDoor;
  bool? securityGate;
  bool? fobAccessCard;
  bool? basement;
  bool? intercom;
  String? keySetsProvided;
  String? lockboxProvided;
  String? keyLocation;
  dynamic lockboxCode;
  dynamic keysPhotoUrl;
  dynamic lockboxPhotoUrl;
  dynamic lockboxZoomedPhotoUrl;
  DateTime? createdAt;
  DateTime? updatedAt;

  PropertyKeys({
    this.id,
    this.property2Id,
    this.ownerId,
    this.frontDoor,
    this.bedroomDoor,
    this.backDoor,
    this.pool,
    this.sideDoor,
    this.elevator,
    this.mailbox,
    this.laundryRoom,
    this.garage,
    this.electricalPanel,
    this.storageUnit,
    this.garbageRoom,
    this.commonArea,
    this.balconyPatioDoor,
    this.securityGate,
    this.fobAccessCard,
    this.basement,
    this.intercom,
    this.keySetsProvided,
    this.lockboxProvided,
    this.keyLocation,
    this.lockboxCode,
    this.keysPhotoUrl,
    this.lockboxPhotoUrl,
    this.lockboxZoomedPhotoUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory PropertyKeys.fromJson(Map<String, dynamic> json) => PropertyKeys(
    id: json["id"],
    property2Id: json["property2_id"],
    ownerId: json["owner_id"],
    frontDoor: json["front_door"],
    bedroomDoor: json["bedroom_door"],
    backDoor: json["back_door"],
    pool: json["pool"],
    sideDoor: json["side_door"],
    elevator: json["elevator"],
    mailbox: json["mailbox"],
    laundryRoom: json["laundry_room"],
    garage: json["garage"],
    electricalPanel: json["electrical_panel"],
    storageUnit: json["storage_unit"],
    garbageRoom: json["garbage_room"],
    commonArea: json["common_area"],
    balconyPatioDoor: json["balcony_patio_door"],
    securityGate: json["security_gate"],
    fobAccessCard: json["fob_access_card"],
    basement: json["basement"],
    intercom: json["intercom"],
    keySetsProvided: json["key_sets_provided"],
    lockboxProvided: json["lockbox_provided"],
    keyLocation: json["key_location"],
    lockboxCode: json["lockbox_code"],
    keysPhotoUrl: json["keys_photo_url"],
    lockboxPhotoUrl: json["lockbox_photo_url"],
    lockboxZoomedPhotoUrl: json["lockbox_zoomed_photo_url"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "property2_id": property2Id,
    "owner_id": ownerId,
    "front_door": frontDoor,
    "bedroom_door": bedroomDoor,
    "back_door": backDoor,
    "pool": pool,
    "side_door": sideDoor,
    "elevator": elevator,
    "mailbox": mailbox,
    "laundry_room": laundryRoom,
    "garage": garage,
    "electrical_panel": electricalPanel,
    "storage_unit": storageUnit,
    "garbage_room": garbageRoom,
    "common_area": commonArea,
    "balcony_patio_door": balconyPatioDoor,
    "security_gate": securityGate,
    "fob_access_card": fobAccessCard,
    "basement": basement,
    "intercom": intercom,
    "key_sets_provided": keySetsProvided,
    "lockbox_provided": lockboxProvided,
    "key_location": keyLocation,
    "lockbox_code": lockboxCode,
    "keys_photo_url": keysPhotoUrl,
    "lockbox_photo_url": lockboxPhotoUrl,
    "lockbox_zoomed_photo_url": lockboxZoomedPhotoUrl,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  // PropertyKeys copyWith method
  PropertyKeys copyWith({
    String? id,
    String? property2Id,
    String? ownerId,
    bool? frontDoor,
    bool? bedroomDoor,
    bool? backDoor,
    bool? pool,
    bool? sideDoor,
    bool? elevator,
    bool? mailbox,
    bool? laundryRoom,
    bool? garage,
    bool? electricalPanel,
    bool? storageUnit,
    bool? garbageRoom,
    bool? commonArea,
    bool? balconyPatioDoor,
    bool? securityGate,
    bool? fobAccessCard,
    bool? basement,
    bool? intercom,
    String? keySetsProvided,
    String? lockboxProvided,
    String? keyLocation,
    dynamic lockboxCode,
    dynamic keysPhotoUrl,
    dynamic lockboxPhotoUrl,
    dynamic lockboxZoomedPhotoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PropertyKeys(
      id: id ?? this.id,
      property2Id: property2Id ?? this.property2Id,
      ownerId: ownerId ?? this.ownerId,
      frontDoor: frontDoor ?? this.frontDoor,
      bedroomDoor: bedroomDoor ?? this.bedroomDoor,
      backDoor: backDoor ?? this.backDoor,
      pool: pool ?? this.pool,
      sideDoor: sideDoor ?? this.sideDoor,
      elevator: elevator ?? this.elevator,
      mailbox: mailbox ?? this.mailbox,
      laundryRoom: laundryRoom ?? this.laundryRoom,
      garage: garage ?? this.garage,
      electricalPanel: electricalPanel ?? this.electricalPanel,
      storageUnit: storageUnit ?? this.storageUnit,
      garbageRoom: garbageRoom ?? this.garbageRoom,
      commonArea: commonArea ?? this.commonArea,
      balconyPatioDoor: balconyPatioDoor ?? this.balconyPatioDoor,
      securityGate: securityGate ?? this.securityGate,
      fobAccessCard: fobAccessCard ?? this.fobAccessCard,
      basement: basement ?? this.basement,
      intercom: intercom ?? this.intercom,
      keySetsProvided: keySetsProvided ?? this.keySetsProvided,
      lockboxProvided: lockboxProvided ?? this.lockboxProvided,
      keyLocation: keyLocation ?? this.keyLocation,
      lockboxCode: lockboxCode ?? this.lockboxCode,
      keysPhotoUrl: keysPhotoUrl ?? this.keysPhotoUrl,
      lockboxPhotoUrl: lockboxPhotoUrl ?? this.lockboxPhotoUrl,
      lockboxZoomedPhotoUrl: lockboxZoomedPhotoUrl ?? this.lockboxZoomedPhotoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
