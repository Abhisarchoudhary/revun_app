class AddTourScheduleRequest {
  String? propertyId;
  String? ownerId;
  List<AvailableDay>? availableDays;

  AddTourScheduleRequest({
    this.propertyId,
    this.ownerId,
    this.availableDays,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (propertyId != null) {
      data["property_id"] = propertyId;
    }
    if (ownerId != null) {
      data["owner_id"] = ownerId;
    }
    if (availableDays != null) {
      data["available_days"] = availableDays?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AvailableDay {
  String? weekday;
  String? openTime;
  String? closeTime;

  AvailableDay({
    this.weekday,
    this.openTime,
    this.closeTime,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (weekday != null) {
      data["weekday"] = weekday;
    }
    if (openTime != null) {
      data["open_time"] = openTime;
    }
    if (closeTime != null) {
      data["close_time"] = closeTime;
    }
    return data;
  }
}
