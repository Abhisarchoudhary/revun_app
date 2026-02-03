class TourSlotsResponse {
  final int? statusCode;
  final bool? success;
  final Error? error;
  final TourSlotsData? data;

  TourSlotsResponse({this.statusCode, this.success, this.data, this.error});

  factory TourSlotsResponse.fromJson(Map<String, dynamic> json) =>
      TourSlotsResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        error: json["error"] == null ? null : Error.fromJson(json["error"]),
        data:
            json["data"] == null ? null : TourSlotsData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "error": error?.toJson(),
    "data": data?.toJson(),
  };
}

class Error {
  final Response? response;
  final int? status;
  final String? message;
  final String? name;

  Error({this.response, this.status, this.message, this.name});

  factory Error.fromJson(Map<String, dynamic> json) => Error(
    response:
        json["response"] == null ? null : Response.fromJson(json["response"]),
    status: json["status"],
    message: json["message"],
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "response": response?.toJson(),
    "status": status,
    "message": message,
    "name": name,
  };
}

class Response {
  final String? message;
  final String? error;
  final int? statusCode;

  Response({this.message, this.error, this.statusCode});

  factory Response.fromJson(Map<String, dynamic> json) => Response(
    message: json["message"],
    error: json["error"],
    statusCode: json["statusCode"],
  );

  Map<String, dynamic> toJson() => {
    "message": message,
    "error": error,
    "statusCode": statusCode,
  };
}

class TourSlotsData {
  final String? propertyUnitId;
  final int? totalAvailableDates;
  final int? totalAvailableTimeSlots;
  final List<AvailableDate>? availableDatesList;

  TourSlotsData({
    this.propertyUnitId,
    this.totalAvailableDates,
    this.totalAvailableTimeSlots,
    this.availableDatesList,
  });

  factory TourSlotsData.fromJson(Map<String, dynamic> json) => TourSlotsData(
    propertyUnitId: json["propertyUnitId"],
    totalAvailableDates: json["totalAvailableDates"],
    totalAvailableTimeSlots: json["totalAvailableTimeSlots"],
    availableDatesList:
        json["availableDatesList"] == null
            ? []
            : List<AvailableDate>.from(
              json["availableDatesList"]!.map((x) => AvailableDate.fromJson(x)),
            ),
  );

  Map<String, dynamic> toJson() => {
    "propertyUnitId": propertyUnitId,
    "totalAvailableDates": totalAvailableDates,
    "totalAvailableTimeSlots": totalAvailableTimeSlots,
    "availableDatesList":
        availableDatesList == null
            ? []
            : List<dynamic>.from(availableDatesList!.map((x) => x.toJson())),
  };
}

class AvailableDate {
  final DateTime? availableDate;
  final String? formattedDateDisplay;
  final String? dayNameOfWeek;
  final int? totalSlotsForDate;
  final List<AvailableTimeSlot>? availableTimeSlotsList;

  AvailableDate({
    this.availableDate,
    this.formattedDateDisplay,
    this.dayNameOfWeek,
    this.totalSlotsForDate,
    this.availableTimeSlotsList,
  });

  factory AvailableDate.fromJson(Map<String, dynamic> json) => AvailableDate(
    availableDate:
        json["availableDate"] == null
            ? null
            : DateTime.parse(json["availableDate"]).toLocal(),
    formattedDateDisplay: json["formattedDateDisplay"],
    dayNameOfWeek: json["dayNameOfWeek"],
    totalSlotsForDate: json["totalSlotsForDate"],
    availableTimeSlotsList:
        json["availableTimeSlotsList"] == null
            ? []
            : List<AvailableTimeSlot>.from(
              json["availableTimeSlotsList"]!.map(
                (x) => AvailableTimeSlot.fromJson(x),
              ),
            ),
  );

  Map<String, dynamic> toJson() => {
    "availableDate":
        "${availableDate!.year.toString().padLeft(4, '0')}-${availableDate!.month.toString().padLeft(2, '0')}-${availableDate!.day.toString().padLeft(2, '0')}",
    "formattedDateDisplay": formattedDateDisplay,
    "dayNameOfWeek": dayNameOfWeek,
    "totalSlotsForDate": totalSlotsForDate,
    "availableTimeSlotsList":
        availableTimeSlotsList == null
            ? []
            : List<dynamic>.from(
              availableTimeSlotsList!.map((x) => x.toJson()),
            ),
  };
}

class AvailableTimeSlot {
  final String? assignedAgentId;
  final String? slotStartTime;
  final String? formattedTimeDisplay;
  final DateTime? slotDatetime;

  AvailableTimeSlot({
    this.assignedAgentId,
    this.slotStartTime,
    this.formattedTimeDisplay,
    this.slotDatetime,
  });

  factory AvailableTimeSlot.fromJson(Map<String, dynamic> json) =>
      AvailableTimeSlot(
        assignedAgentId: json["assignedAgentId"],
        slotStartTime: json["slotStartTime"],
        formattedTimeDisplay: json["formattedTimeDisplay"],
        slotDatetime:
            json["slotDatetime"] == null
                ? null
                : DateTime.parse(json["slotDatetime"]).toLocal(),
      );

  Map<String, dynamic> toJson() => {
    "assignedAgentId": assignedAgentId,
    "slotStartTime": slotStartTime,
    "formattedTimeDisplay": formattedTimeDisplay,
    "slotDatetime": slotDatetime?.toIso8601String(),
  };
}
