import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/utils/constants.dart';

class TourAndTaskResponse {
  int? statusCode;
  bool? success;
  String? message;
  TourAndTaskData? data;

  TourAndTaskResponse({this.statusCode, this.success, this.message, this.data});

  factory TourAndTaskResponse.fromJson(
    Map<String, dynamic> json,
  ) => TourAndTaskResponse(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : TourAndTaskData.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class TourAndTaskData {
  List<Tour>? tours;
  List<TaskData>? tasks;
  int? totalTours;
  int? totalTasks;
  int? totalScheduled;

  TourAndTaskData({
    this.tours,
    this.tasks,
    this.totalTours,
    this.totalTasks,
    this.totalScheduled,
  });

  factory TourAndTaskData.fromJson(Map<String, dynamic> json) =>
      TourAndTaskData(
        tours:
            json["tours"] == null
                ? []
                : List<Tour>.from(json["tours"]!.map((x) => Tour.fromJson(x))),
        tasks:
            json["tasks"] == null
                ? []
                : List<TaskData>.from(
                  json["tasks"]!.map((x) => TaskData.fromJson(x)),
                ),
        totalTours: json["total_tours"],
        totalTasks: json["total_tasks"],
        totalScheduled: json["total_scheduled"],
      );

  Map<String, dynamic> toJson() => {
    "tours":
        tours == null ? [] : List<dynamic>.from(tours!.map((x) => x.toJson())),
    "tasks":
        tasks == null ? [] : List<dynamic>.from(tasks!.map((x) => x.toJson())),
    "total_tours": totalTours,
    "total_tasks": totalTasks,
    "total_scheduled": totalScheduled,
  };
}

class Tour {
  String? id;
  String? propertyId;
  dynamic property2Id;
  String? tenantId;
  String? agentId;
  DateTime? date;
  DateTime? moveInDate;
  int? monthlyIncome;
  String? creditScore;
  String? sourceOfIncome;
  dynamic occupation;
  String? status;
  String? typeOfTour;
  DateTime? createdAt;
  DateTime? updatedAt;
  Property? property;

  PropertyScheduleStatus get propertyScheduleStatus {
    switch (status?.toLowerCase()) {
      case 'pending':
        // Check if date is in the past or less than 4 hours away
        if (date != null) {
          final DateTime now = DateTime.now();
          final Duration timeDifference = date!.difference(now);

          // If date is in the past or less than 4 hours from now
          if (timeDifference.isNegative || timeDifference.inHours < 4) {
            return PropertyScheduleStatus.cancelled;
          }
        }
        return PropertyScheduleStatus.pending;
      case 'confirmed':
        return PropertyScheduleStatus.confirmed;
      case 'completed':
        return PropertyScheduleStatus.completed;
      case 'cancelled':
        return PropertyScheduleStatus.cancelled;
      case 'started':
        return PropertyScheduleStatus.started;
      default:
        return PropertyScheduleStatus.pending;
    }
  }

  Tour({
    this.id,
    this.propertyId,
    this.property2Id,
    this.tenantId,
    this.agentId,
    this.date,
    this.moveInDate,
    this.monthlyIncome,
    this.creditScore,
    this.sourceOfIncome,
    this.occupation,
    this.status,
    this.typeOfTour,
    this.createdAt,
    this.updatedAt,
    this.property,
  });

  factory Tour.fromJson(Map<String, dynamic> json) => Tour(
    id: json["id"],
    propertyId: json["property_id"],
    property2Id: json["property2_id"],
    tenantId: json["tenant_id"],
    agentId: json["agent_id"],
    date: json["date"] == null ? null : DateTime.parse(json["date"]).toLocal(),
    moveInDate:
        json["move_in_date"] == null
            ? null
            : DateTime.parse(json["move_in_date"]).toLocal(),
    monthlyIncome: json["monthly_income"],
    creditScore: json["credit_score"],
    sourceOfIncome: json["source_of_income"],
    occupation: json["occupation"],
    status: json["status"],
    typeOfTour: json["type_of_tour"],
    createdAt:
        json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt:
        json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    property:
        json["property"] == null ? null : Property.fromJson(json["property"]),
  );

  Tour copyWith({
    String? id,
    String? propertyId,
    dynamic property2Id,
    String? tenantId,
    String? agentId,
    DateTime? date,
    DateTime? moveInDate,
    int? monthlyIncome,
    String? creditScore,
    String? sourceOfIncome,
    dynamic occupation,
    String? status,
    String? typeOfTour,
    DateTime? createdAt,
    DateTime? updatedAt,
    Property? property,
  }) {
    return Tour(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      property2Id: property2Id ?? this.property2Id,
      tenantId: tenantId ?? this.tenantId,
      agentId: agentId ?? this.agentId,
      date: date ?? this.date,
      moveInDate: moveInDate ?? this.moveInDate,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      creditScore: creditScore ?? this.creditScore,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      occupation: occupation ?? this.occupation,
      status: status ?? this.status,
      typeOfTour: typeOfTour ?? this.typeOfTour,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      property: property ?? this.property,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "property_id": propertyId,
    "property2_id": property2Id,
    "tenant_id": tenantId,
    "agent_id": agentId,
    "date": date?.toIso8601String(),
    "move_in_date": moveInDate?.toIso8601String(),
    "monthly_income": monthlyIncome,
    "credit_score": creditScore,
    "source_of_income": sourceOfIncome,
    "occupation": occupation,
    "status": status,
    "type_of_tour": typeOfTour,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "property": property?.toJson(),
  };
}

class TaskData {
  String? id;
  dynamic propertyId;
  String? tenantId;
  dynamic agentId;
  String? consultation;
  String? meetingType;
  String? meetingPlace;
  String? location;
  String? streetAddress;
  String? unitNumber;
  String? city;
  String? postalCode;
  String? province;
  String? country;
  String? latitude;
  String? longitude;
  DateTime? date;
  DateTime? time;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic property;

  PropertyScheduleStatus get taskScheduleStatus {
    switch (status?.toLowerCase()) {
      case 'pending':
        // Check if date is in the past or less than 4 hours away
        if (date != null) {
          final DateTime now = DateTime.now();
          final Duration timeDifference = date!.difference(now);

          // If date is in the past or less than 4 hours from now
          if (timeDifference.isNegative || timeDifference.inHours < 4) {
            return PropertyScheduleStatus.cancelled;
          }
        }
        return PropertyScheduleStatus.pending;
      case 'confirmed':
        return PropertyScheduleStatus.confirmed;
      case 'completed':
        return PropertyScheduleStatus.completed;
      case 'cancelled':
        return PropertyScheduleStatus.cancelled;
      default:
        return PropertyScheduleStatus.pending;
    }
  }

  ConsultationType get meetingTypeStatus {
    switch (meetingType?.toLowerCase()) {
      case 'financing':
        // Check if date is in the past or less than 4 hours away
        //   if (date != null) {
        //     final DateTime now = DateTime.now();
        //     final Duration timeDifference = date!.difference(now);
        //
        //     // If date is in the past or less than 4 hours from now
        //     if (timeDifference.isNegative || timeDifference.inHours < 4) {
        //       return ConsultationType.financing;
        //     }
        //   }
        return ConsultationType.financing;
      case 'insurance':
        return ConsultationType.insurance;
      case 'legal':
        return ConsultationType.legal;
      case 'management':
        return ConsultationType.management;
      case 'rental guarantee':
        return ConsultationType.rentalGuarantee;
      case 'tenant placement':
        return ConsultationType.tenantPlacement;
      default:
        return ConsultationType.financing;
    }
  }

  TaskData({
    this.id,
    this.propertyId,
    this.tenantId,
    this.agentId,
    this.consultation,
    this.meetingType,
    this.meetingPlace,
    this.location,
    this.streetAddress,
    this.unitNumber,
    this.city,
    this.postalCode,
    this.province,
    this.country,
    this.latitude,
    this.longitude,
    this.date,
    this.time,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.property,
  });

  factory TaskData.fromJson(Map<String, dynamic> json) => TaskData(
    id: json["id"],
    propertyId: json["property_id"],
    tenantId: json["tenant_id"],
    agentId: json["agent_id"],
    consultation: json["consultation"],
    meetingType: json["meeting_type"],
    meetingPlace: json["meeting_place"],
    location: json["location"],
    streetAddress: json["street_address"],
    unitNumber: json["unit_number"],
    city: json["city"],
    postalCode: json["postal_code"],
    province: json["province"],
    country: json["country"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    date: json["date"] == null ? null : DateTime.parse(json["date"]),
    time: json["time"] == null ? null : DateTime.parse(json["time"]),
    status: json["status"],
    createdAt:
        json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt:
        json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    property: json["property"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "property_id": propertyId,
    "tenant_id": tenantId,
    "agent_id": agentId,
    "consultation": consultation,
    "meeting_type": meetingType,
    "meeting_place": meetingPlace,
    "location": location,
    "street_address": streetAddress,
    "unit_number": unitNumber,
    "city": city,
    "postal_code": postalCode,
    "province": province,
    "country": country,
    "latitude": latitude,
    "longitude": longitude,
    "date": date?.toIso8601String(),
    "time": time?.toIso8601String(),
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "property": property,
  };
}

class Property {
  String? id;
  String? name;
  String? address;
  String? city;
  String? province;
  String? postalCode;
  String? thumbnailImage;
  String? latitude;
  String? longitude;
  String? bedrooms;
  num? bathrooms;
  int? kitchen;
  int? squareFeet;
  int? parkingGarage;
  int? lockerStorage;
  String? propertyType;
  String? houseType;
  String? description;
  DateTime? availableDate;
  String? community;
  bool isTaskScheduled;

  Property({
    this.id,
    this.name,
    this.address,
    this.city,
    this.province,
    this.postalCode,
    this.thumbnailImage,
    this.latitude,
    this.longitude,
    this.bedrooms,
    this.bathrooms,
    this.kitchen,
    this.squareFeet,
    this.parkingGarage,
    this.lockerStorage,
    this.propertyType,
    this.houseType,
    this.description,
    this.availableDate,
    this.community,
    this.isTaskScheduled = false,
  });

  factory Property.fromJson(Map<String, dynamic> json) => Property(
    id: json["id"],
    name: json["name"],
    address: json["address"],
    city: json["city"],
    province: json["province"],
    postalCode: json["postal_code"],
    thumbnailImage: json["thumbnail_image"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    bedrooms: json["bedrooms"]?.toString(),
    bathrooms: json["bathrooms"] as num?,
    kitchen: (json["kitchen"] as num?)?.toInt(),
    squareFeet: (json["square_feet"] as num?)?.toInt(),
    parkingGarage: (json["parking_garage"] as num?)?.toInt(),
    lockerStorage: (json["locker_storage"] as num?)?.toInt(),
    propertyType: json["property_type"],
    houseType: json["house_type"],
    description: json["description"],
    availableDate: json["available_date"] == null
        ? null
        : DateTime.tryParse(json["available_date"].toString())?.toLocal(),
    community: json["community"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "address": address,
    "city": city,
    "province": province,
    "postal_code": postalCode,
    "thumbnail_image": thumbnailImage,
    "latitude": latitude,
    "longitude": longitude,
    "bedrooms": bedrooms,
    "bathrooms": bathrooms,
    "kitchen": kitchen,
    "square_feet": squareFeet,
    "parking_garage": parkingGarage,
    "locker_storage": lockerStorage,
    "property_type": propertyType,
    "house_type": houseType,
    "description": description,
    "available_date": availableDate?.toIso8601String(),
    "community": community,
  };
}

class UpdatedTourResponse {
  int? statusCode;
  bool? success;
  String? message;
  Tour? data;

  UpdatedTourResponse({this.statusCode, this.success, this.message, this.data});

  factory UpdatedTourResponse.fromJson(Map<String, dynamic> json) =>
      UpdatedTourResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Tour.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}
