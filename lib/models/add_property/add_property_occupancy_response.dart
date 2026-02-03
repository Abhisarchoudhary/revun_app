class AddPropertyOccupancyResponse {
  int? statusCode;
  bool? success;
  String? message;
  Data? data;

  AddPropertyOccupancyResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory AddPropertyOccupancyResponse.fromJson(Map<String, dynamic> json) =>
      AddPropertyOccupancyResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  String? id;
  String? property2Id;
  String? ownerId;
  String? whoOccupied;
  String? occupancyStatus;
  String? noticePeriod;
  String? occupantFirstName;
  String? occupantLastName;
  String? occupantPhone;
  String? occupantEmail;
  DateTime? createdAt;
  DateTime? updatedAt;

  Data({
    this.id,
    this.property2Id,
    this.ownerId,
    this.whoOccupied,
    this.occupancyStatus,
    this.noticePeriod,
    this.occupantFirstName,
    this.occupantLastName,
    this.occupantPhone,
    this.occupantEmail,
    this.createdAt,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    property2Id: json["property2_id"],
    ownerId: json["owner_id"],
    whoOccupied: json["who_occupied"],
    occupancyStatus: json["occupancy_status"],
    noticePeriod: json["notice_period"],
    occupantFirstName: json["occupant_first_name"],
    occupantLastName: json["occupant_last_name"],
    occupantPhone: json["occupant_phone"],
    occupantEmail: json["occupant_email"],
    createdAt:
        json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt:
        json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "property2_id": property2Id,
    "owner_id": ownerId,
    "who_occupied": whoOccupied,
    "occupancy_status": occupancyStatus,
    "notice_period": noticePeriod,
    "occupant_first_name": occupantFirstName,
    "occupant_last_name": occupantLastName,
    "occupant_phone": occupantPhone,
    "occupant_email": occupantEmail,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
