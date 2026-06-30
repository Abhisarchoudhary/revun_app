class PersonalInformationStep2Model {
  final String type;
  final PersonalInformationStep2Data data;

  PersonalInformationStep2Model({
    required this.type,
    required this.data,
  });

  factory PersonalInformationStep2Model.fromJson(Map<String, dynamic> json) {
    return PersonalInformationStep2Model(
      type: json['type'],
      data: PersonalInformationStep2Data.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'data': data.toJson()};
  }

  @override
  String toString() {
    return 'PersonalInformationStep2Model(type: $type, data: $data)';
  }

  PersonalInformationStep2Model copyWith({
    String? type,
    PersonalInformationStep2Data? data,
  }) {
    return PersonalInformationStep2Model(
      type: type ?? this.type,
      data: data ?? this.data,
    );
  }
}

class PersonalInformationStep2Data {
  final String? gender;
  final String? maritalStatus;
  final String? creditScore;
  final String? governmentIdName;
  final String? governmentIdNumber;
  final String? socialInsuranceNumber;
  final String? dateOfBirth;

  PersonalInformationStep2Data({
    this.gender,
    this.maritalStatus,
    this.creditScore,
    this.governmentIdName,
    this.governmentIdNumber,
    this.socialInsuranceNumber,
    this.dateOfBirth,
  });

  factory PersonalInformationStep2Data.fromJson(Map<String, dynamic> json) {
    return PersonalInformationStep2Data(
      gender: json['gender'],
      maritalStatus: json['marital_status'],
      creditScore: json['credit_score'],
      governmentIdName: json['government_id_name'],
      governmentIdNumber: json['government_id_number'],
      socialInsuranceNumber: json['social_insurance_number'],
      dateOfBirth: json['date_of_birth'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gender': gender,
      'marital_status': maritalStatus,
      'credit_score': creditScore,
      'government_id_name': governmentIdName,
      'government_id_number': governmentIdNumber,
      'social_insurance_number': socialInsuranceNumber,
      'date_of_birth': dateOfBirth,
    };
  }

  @override
  String toString() {
    return 'PersonalInformationStep2Data(gender: $gender, maritalStatus: $maritalStatus, creditScore: $creditScore, governmentIdName: $governmentIdName, governmentIdNumber: $governmentIdNumber, socialInsuranceNumber: $socialInsuranceNumber, dateOfBirth: $dateOfBirth)';
  }

  PersonalInformationStep2Data copyWith({
    String? gender,
    String? maritalStatus,
    String? creditScore,
    String? governmentIdName,
    String? governmentIdNumber,
    String? socialInsuranceNumber,
    String? dateOfBirth,
  }) {
    return PersonalInformationStep2Data(
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      creditScore: creditScore ?? this.creditScore,
      governmentIdName: governmentIdName ?? this.governmentIdName,
      governmentIdNumber: governmentIdNumber ?? this.governmentIdNumber,
      socialInsuranceNumber: socialInsuranceNumber ?? this.socialInsuranceNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }
}
