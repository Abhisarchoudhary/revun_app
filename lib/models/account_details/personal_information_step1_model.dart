class PersonalInformationStep1Model {
  final String type;
  final PersonalInformationData data;

  PersonalInformationStep1Model({required this.type, required this.data});

  factory PersonalInformationStep1Model.fromJson(Map<String, dynamic> json) {
    return PersonalInformationStep1Model(
      type: json['type'],
      data: PersonalInformationData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'data': data.toJson()};
  }

  @override
  String toString() {
    return 'PersonalInformationStep1Model(type: $type, data: $data)';
  }

  PersonalInformationStep1Model copyWith({
    String? type,
    PersonalInformationData? data,
  }) {
    return PersonalInformationStep1Model(
      type: type ?? this.type,
      data: data ?? this.data,
    );
  }
}

class PersonalInformationData {
  final String? firstName;
  final String? middleName;
  final String? surName;
  final String? email;
  final String? mobileNumber;
  final String? countryCode;
  final int? age;

  PersonalInformationData({
    this.firstName,
    this.middleName,
    this.surName,
    this.email,
    this.mobileNumber,
    this.countryCode,
    this.age,
  });

  factory PersonalInformationData.fromJson(Map<String, dynamic> json) {
    return PersonalInformationData(
      firstName: json['first_name'],
      middleName: json['middle_name'],
      surName: json['sur_name'],
      email: json['email'],
      mobileNumber: json['mobile_number'],
      countryCode: json['country_code'],
      age: json['age'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'middle_name': middleName,
      'sur_name': surName,
      'email': email,
      'mobile_number': mobileNumber,
      'country_code': countryCode,
      'age': age,
    };
  }

  @override
  String toString() {
    return 'PersonalInformationData(firstName: $firstName, middleName: $middleName, surName: $surName, email: $email, mobileNumber: $mobileNumber, countryCode: $countryCode, age: $age)';
  }

  PersonalInformationData copyWith({
    String? firstName,
    String? middleName,
    String? surName,
    String? email,
    String? mobileNumber,
    String? countryCode,
    int? age,
  }) {
    return PersonalInformationData(
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      surName: surName ?? this.surName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      countryCode: countryCode ?? this.countryCode,
      age: age ?? this.age,
    );
  }
}
