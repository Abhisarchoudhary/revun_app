class OccupantsModel {
  final String firstName;
  final String middleName;
  final String surName;
  final String? email;
  final String? phoneNumber;
  final String countryCode;

  final String rentContribution;
  final String relationship;

  OccupantsModel({
    required this.firstName,
    required this.middleName,
    required this.surName,
    this.email,
    this.phoneNumber,
    required this.countryCode,

    required this.rentContribution,
    required this.relationship,
  });

  factory OccupantsModel.fromJson(Map<String, dynamic> json) {
    return OccupantsModel(
      firstName: json['first_name'] ?? '',
      middleName: json['middle_name'] ?? '',
      surName: json['sur_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      countryCode: json['country_code'] ?? '',

      rentContribution: json['rent_contribution'] ?? '',
      relationship: json['relationship'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'middle_name': middleName,
      'sur_name': surName,
      'email': email,
      'phone_number': phoneNumber,
      'country_code': countryCode,

      'rent_contribution': rentContribution,
      'relationship': relationship,
    };
  }

  @override
  String toString() {
    return 'OccupantsModel(firstName: $firstName, middleName: $middleName, surName: $surName, email: $email, phoneNumber: $phoneNumber, countryCode: $countryCode, rentContribution: $rentContribution, relationship: $relationship)';
  }

  OccupantsModel copyWith({
    String? firstName,
    String? middleName,
    String? surName,
    String? email,
    String? phoneNumber,
    String? countryCode,

    String? rentContribution,
    String? relationship,
  }) {
    return OccupantsModel(
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      surName: surName ?? this.surName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,

      rentContribution: rentContribution ?? this.rentContribution,
      relationship: relationship ?? this.relationship,
    );
  }
}
