class RoommatePreferencesResponse {
  final int statusCode;
  final bool success;
  final String message;
  final List<RoommatePreference> data;

  RoommatePreferencesResponse({
    required this.statusCode,
    required this.success,
    required this.message,
    required this.data,
  });

  factory RoommatePreferencesResponse.fromJson(Map<String, dynamic> json) {
    return RoommatePreferencesResponse(
      statusCode: json['statusCode'] ?? 0,
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => RoommatePreference.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class RoommatePreference {
  final String id;
  final String tenantId;
  final int priceMin;
  final int priceMax;
  final String bedrooms;
  final String bathrooms;
  final String parking;
  final String propertyType;
  final String moveInDate;
  final bool furnished;
  final String city;
  final List<String> localities;
  final Map<String, bool> propertyFeatures;
  final Map<String, bool> utilities;
  final String type;
  final List<String> whoIsMovingIn;
  final String? url;
  final List<String> bestDescribeWorkSetup;
  final List<String> sleepSchedule;
  final List<String> weekdayVibeAtHome;
  final List<String> weekendVibeAtHome;
  final List<String> howOftenHostGuest;
  final List<String> doYouKeepQuietHours;
  final List<String> cleanlinessLevel;
  final List<String> preferToSplitChore;
  final List<String> kitchenHabit;
  final List<String> dietaryNeedsOrAllergies;
  final List<String> havePets;
  final List<String> petsOkayWithLiveIn;
  final List<String> yourPetsBoundaries;
  final List<String> haveAllergies;
  final List<String> yourStanceOnSmokingAndSubstances;
  final List<String> socialVibePreferAtHome;
  final List<String> preferToCommunicate;
  final List<String> yourDealBreaker;
  final List<String> hobbiesAndInterests;
  final List<String> politicalViews;
  final List<String> religiousViews;
  final List<String> ethnicity;
  final List<String> propertyFurnishing;
  final String? leaseDuration;
  final bool? isCompleted;
  final String createdAt;
  final String updatedAt;
  final TenantInfo? tenant;
  final dynamic property;

  RoommatePreference({
    required this.id,
    required this.tenantId,
    required this.priceMin,
    required this.priceMax,
    required this.bedrooms,
    required this.bathrooms,
    required this.parking,
    required this.propertyType,
    required this.moveInDate,
    required this.furnished,
    required this.city,
    required this.localities,
    required this.propertyFeatures,
    required this.utilities,
    required this.type,
    required this.whoIsMovingIn,
    this.url,
    required this.bestDescribeWorkSetup,
    required this.sleepSchedule,
    required this.weekdayVibeAtHome,
    required this.weekendVibeAtHome,
    required this.howOftenHostGuest,
    required this.doYouKeepQuietHours,
    required this.cleanlinessLevel,
    required this.preferToSplitChore,
    required this.kitchenHabit,
    required this.dietaryNeedsOrAllergies,
    required this.havePets,
    required this.petsOkayWithLiveIn,
    required this.yourPetsBoundaries,
    required this.haveAllergies,
    required this.yourStanceOnSmokingAndSubstances,
    required this.socialVibePreferAtHome,
    required this.preferToCommunicate,
    required this.yourDealBreaker,
    required this.hobbiesAndInterests,
    required this.politicalViews,
    required this.religiousViews,
    required this.ethnicity,
    required this.propertyFurnishing,
    this.leaseDuration,
    this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
    this.tenant,
    this.property,
  });

  factory RoommatePreference.fromJson(Map<String, dynamic> json) {
    // Extract property features
    Map<String, bool> propertyFeatures = {};
    List<String> propertyFeatureKeys = [
      'remote_garage',
      'visitor_parking',
      'parking_garage',
      'subway_access',
      'bus_transit',
      'car_wash',
      'ev_charging_station',
      'bike_storage',
      'parking_security',
      'wheelchair_access',
      'barbecue_area',
      'rooftop_patio',
      'outdoor_pool',
      'outdoor_games',
      'patio',
      'child_play_area',
      'cabanas',
      'fire_pit',
      'jacuzzi',
      'garden_lawn',
      'sports_facility',
      'outdoor_light',
      'fencing',
      'meeting_room',
      'gym',
      'game_room',
      'library',
      'billiards_room',
      'steam_room',
      'basketball',
      'indoor_pool',
      'piano_lounge',
      'golf_range',
      'yoga_pilates_room',
      'rec_room',
      'party_room',
      'movie_room',
      'whirlpool',
      'sauna',
      'tennis',
      'bowling_alley',
      'mini_bar',
      'keyless_entry',
      'buzzer_system',
      'onsite_staff',
      'elevator',
      'security_onsite',
      'concierge_service',
      'bicycle_storage',
      'guest_suite',
      'laundry_facility',
      'lawn_snow',
      'pet_spa',
    ];

    for (String key in propertyFeatureKeys) {
      if (json.containsKey(key)) {
        propertyFeatures[key] = json[key] ?? false;
      }
    }

    // Extract utilities
    Map<String, bool> utilities = {};
    List<String> utilityKeys = [
      'electricity_not_covered_by_rent',
      'water_not_covered_by_rent',
      'gas_not_covered_by_rent',
      'hot_water_tank_not_covered_by_rent',
      'internet_not_covered_by_rent',
      'cable_tv_not_covered_by_rent',
      'central_hvac',
      'heating_ac_unit',
      'washer_dryer',
      'water_heater_tank',
    ];

    for (String key in utilityKeys) {
      if (json.containsKey(key)) {
        utilities[key] = json[key] ?? false;
      }
    }

    return RoommatePreference(
      id: json['id'] ?? '',
      tenantId: json['tenant_id'] ?? '',
      priceMin: json['price_min'] ?? 0,
      priceMax: json['price_max'] ?? 0,
      bedrooms: json['bedrooms'] ?? '',
      bathrooms: json['bathrooms'] ?? '',
      parking: json['parking'] ?? '',
      propertyType: json['property_type'] ?? '',
      moveInDate: json['move_in_date'] ?? '',
      furnished: json['furnished'] ?? false,
      city: json['city'] ?? '',
      localities: (json['localities'] as List<dynamic>?)?.cast<String>() ?? [],
      propertyFeatures: propertyFeatures,
      utilities: utilities,
      type: json['type'] ?? '',
      whoIsMovingIn:
          (json['who_is_moving_in'] as List<dynamic>?)?.cast<String>() ?? [],
      url: json['url'],
      bestDescribeWorkSetup:
          (json['best_describe_work_setup'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      sleepSchedule:
          (json['sleep_schedule'] as List<dynamic>?)?.cast<String>() ?? [],
      weekdayVibeAtHome:
          (json['weekday_vibe_at_home'] as List<dynamic>?)?.cast<String>() ??
          [],
      weekendVibeAtHome:
          (json['weekend_vibe_at_home'] as List<dynamic>?)?.cast<String>() ??
          [],
      howOftenHostGuest:
          (json['how_often_host_guest'] as List<dynamic>?)?.cast<String>() ??
          [],
      doYouKeepQuietHours:
          (json['do_you_keep_quiet_hours'] as List<dynamic>?)?.cast<String>() ??
          [],
      cleanlinessLevel:
          (json['cleanliness_level'] as List<dynamic>?)?.cast<String>() ?? [],
      preferToSplitChore:
          (json['prefer_to_split_chore'] as List<dynamic>?)?.cast<String>() ??
          [],
      kitchenHabit:
          (json['kitchen_habit'] as List<dynamic>?)?.cast<String>() ?? [],
      dietaryNeedsOrAllergies:
          (json['dietary_needs_or_allergies'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      havePets: (json['have_pets'] as List<dynamic>?)?.cast<String>() ?? [],
      petsOkayWithLiveIn:
          (json['pets_okay_with_live_in'] as List<dynamic>?)?.cast<String>() ??
          [],
      yourPetsBoundaries:
          (json['your_pets_boundaries'] as List<dynamic>?)?.cast<String>() ??
          [],
      haveAllergies:
          (json['have_allergies'] as List<dynamic>?)?.cast<String>() ?? [],
      yourStanceOnSmokingAndSubstances:
          (json['your_stance_on_smoking_and_substances'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      socialVibePreferAtHome:
          (json['social_vibe_prefer_at_home'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      preferToCommunicate:
          (json['prefer_to_communicate'] as List<dynamic>?)?.cast<String>() ??
          [],
      yourDealBreaker:
          (json['your_deal_breaker'] as List<dynamic>?)?.cast<String>() ?? [],
      hobbiesAndInterests:
          (json['hobbies_and_interests'] as List<dynamic>?)?.cast<String>() ??
          [],
      politicalViews:
          (json['political_views'] as List<dynamic>?)?.cast<String>() ?? [],
      religiousViews:
          (json['religious_views'] as List<dynamic>?)?.cast<String>() ?? [],
      ethnicity: (json['ethnicity'] as List<dynamic>?)?.cast<String>() ?? [],
      propertyFurnishing:
          (json['property_furnishing'] as List<dynamic>?)?.cast<String>() ?? [],
      leaseDuration: json['lease_duration'],
      isCompleted: json['is_completed'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      tenant:
          json['tenant'] != null ? TenantInfo.fromJson(json['tenant']) : null,
      property: json['property'],
    );
  }
}

class TenantInfo {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? profilePhoto;
  final TenantInfoPersonalInformation? personalInformations;

  TenantInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.profilePhoto,
    this.personalInformations,
  });

  factory TenantInfo.fromJson(Map<String, dynamic> json) {
    return TenantInfo(
      id: json['id'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      profilePhoto: json['profile_photo'],
      personalInformations:
          json['personal_informations'] != null
              ? TenantInfoPersonalInformation.fromJson(
                json['personal_informations'],
              )
              : null,
    );
  }
}

class TenantInfoPersonalInformation {
  final int? age;
  final String? gender;
  final String? maritalStatus;
  final String? creditScore;
  final String? governmentIdName;
  final String? governmentIdNumber;
  final String? socialInsuranceNumber;

  TenantInfoPersonalInformation({
    this.age,
    this.gender,
    this.maritalStatus,
    this.creditScore,
    this.governmentIdName,
    this.governmentIdNumber,
    this.socialInsuranceNumber,
  });

  factory TenantInfoPersonalInformation.fromJson(Map<String, dynamic> json) {
    return TenantInfoPersonalInformation(
      age: json['age'],
      gender: json['gender'],
      maritalStatus: json['marital_status'],
      creditScore: json['credit_score'],
      governmentIdName: json['government_id_name'],
      governmentIdNumber: json['government_id_number'],
      socialInsuranceNumber: json['social_insurance_number'],
    );
  }
}
