class AddPropertyOccupancyRequest {
  String? propertyId;
  String? occupancyStatus;
  String? whoOccupied;
  String? noticePeriod;
  String? occupantFirstName;
  String? occupantLastName;
  String? occupantPhone;
  String? occupantEmail;

  AddPropertyOccupancyRequest({
    this.propertyId,
    this.occupancyStatus,
    this.whoOccupied,
    this.noticePeriod,
    this.occupantFirstName,
    this.occupantLastName,
    this.occupantPhone,
    this.occupantEmail,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (propertyId != null) {
      data["property_id"] = propertyId;
    }
    if (occupancyStatus != null) {
      data["occupancy_status"] = occupancyStatus;
    }
    if (whoOccupied != null) {
      data["who_occupied"] = whoOccupied;
    }
    if (noticePeriod != null) {
      data["notice_period"] = noticePeriod;
    }
    if (occupantFirstName != null) {
      data["occupant_first_name"] = occupantFirstName;
    }
    if (occupantLastName != null) {
      data["occupant_last_name"] = occupantLastName;
    }
    if (occupantPhone != null) {
      data["occupant_phone"] = occupantPhone;
    }
    if (occupantEmail != null) {
      data["occupant_email"] = occupantEmail;
    }
    return data;
  }
}
