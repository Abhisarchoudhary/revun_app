class ReferenceData {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNumber;
  final String? relationship;

  ReferenceData({
    this.firstName,
    this.lastName,
    this.email,
    this.mobileNumber,
    this.relationship,
  });

  factory ReferenceData.fromJson(Map<String, dynamic> json) {
    return ReferenceData(
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      mobileNumber: json['mobile_number'],
      relationship: json['relationship'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile_number': mobileNumber,
      'relationship': relationship,
    };
  }
}
class ReferenceModel {
  final String type;
  final ReferenceData data;

  ReferenceModel({required this.type, required this.data});

  factory ReferenceModel.fromJson(Map<String, dynamic> json) {
    return ReferenceModel(
      type: json['type'],
      data: ReferenceData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'data': data.toJson(),
    };
  }
}
