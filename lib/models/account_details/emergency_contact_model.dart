class EmergencyContactData {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNumber;
  final String? relationship;
  final String? timeKnown;

  EmergencyContactData({
    this.firstName,
    this.lastName,
    this.email,
    this.mobileNumber,
    this.relationship,
    this.timeKnown,
  });

  factory EmergencyContactData.fromJson(Map<String, dynamic> json) {
    return EmergencyContactData(
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      mobileNumber: json['mobile_number'],
      relationship: json['relationship'],
      timeKnown: json['time_known'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "first_name": firstName,
      "last_name": lastName,
      "email": email,
      "mobile_number": mobileNumber,
      "relationship": relationship,
      "time_known": timeKnown,
    };
  }
}

class EmergencyContactModel {
  final String type;
  final EmergencyContactData data;

  EmergencyContactModel({required this.type, required this.data});

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      type: json['type'],
      data: EmergencyContactData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "data": data.toJson(),
    };
  }
}
