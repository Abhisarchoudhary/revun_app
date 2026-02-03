class GetAllAccountDeatils {
  int? statusCode;
  bool? success;
  String? message;
  Data? data;

  GetAllAccountDeatils({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  GetAllAccountDeatils.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = this.statusCode;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  PersonalInformation? personalInformation;

  Data({this.personalInformation});

  Data.fromJson(Map<String, dynamic> json) {
    personalInformation =
        json['personal_information'] != null
            ? new PersonalInformation.fromJson(json['personal_information'])
            : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.personalInformation != null) {
      data['personal_information'] = this.personalInformation!.toJson();
    }
    return data;
  }
}

class PersonalInformation {
  String? id;
  String? tenantId;
  String? firstName;
  String? middleName;
  String? surName;
  String? email;
  String? mobileNumber;
  String? countryCode;
  String? gender;
  String? maritalStatus;
  String? creditScore;
  String? governmentIdName;
  String? governmentIdNumber;
  String? socialInsuranceNumber;
  String? createdAt;
  String? updatedAt;

  PersonalInformation({
    this.id,
    this.tenantId,
    this.firstName,
    this.middleName,
    this.surName,
    this.email,
    this.mobileNumber,
    this.countryCode,
    this.gender,
    this.maritalStatus,
    this.creditScore,
    this.governmentIdName,
    this.governmentIdNumber,
    this.socialInsuranceNumber,
    this.createdAt,
    this.updatedAt,
  });

  PersonalInformation.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tenantId = json['tenant_id'];
    firstName = json['first_name'];
    middleName = json['middle_name'];
    surName = json['sur_name'];
    email = json['email'];
    mobileNumber = json['mobile_number'];
    countryCode = json['country_code'];
    gender = json['gender'];
    maritalStatus = json['marital_status'];
    creditScore = json['credit_score'];
    governmentIdName = json['government_id_name'];
    governmentIdNumber = json['government_id_number'];
    socialInsuranceNumber = json['social_insurance_number'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['tenant_id'] = this.tenantId;
    data['first_name'] = this.firstName;
    data['middle_name'] = this.middleName;
    data['sur_name'] = this.surName;
    data['email'] = this.email;
    data['mobile_number'] = this.mobileNumber;
    data['country_code'] = this.countryCode;
    data['gender'] = this.gender;
    data['marital_status'] = this.maritalStatus;
    data['credit_score'] = this.creditScore;
    data['government_id_name'] = this.governmentIdName;
    data['government_id_number'] = this.governmentIdNumber;
    data['social_insurance_number'] = this.socialInsuranceNumber;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
