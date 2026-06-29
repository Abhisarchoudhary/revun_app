class CurrentResidenceModel {
  final String type;
  final List<CurrentResidenceData> data;

  CurrentResidenceModel({required this.type, required this.data});

  factory CurrentResidenceModel.fromJson(Map<String, dynamic> json) {
    return CurrentResidenceModel(
      type: json['type'],
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => CurrentResidenceData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'data': data.map((e) => e.toJson()).toList()};
  }

  @override
  String toString() {
    return 'CurrentResidenceModel(type: $type, data: $data)';
  }

  CurrentResidenceModel copyWith({
    String? type,
    List<CurrentResidenceData>? data,
  }) {
    return CurrentResidenceModel(
      type: type ?? this.type,
      data: data ?? this.data,
    );
  }
}

class CurrentResidenceData {
  /// Server id of an existing residence. Sent only when UPDATING (PUT) so the
  /// backend edits that record instead of creating a new one; null on create.
  final String? id;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String? housingStatus;
  final String? livingSince;
  final String? landlordFirstName;
  final String? landlordLastName;
  final String? landlordPhoneNumber;
  final String? landlordEmail;
  final double? rentAmount;
  final double? mortgageAmount;
  final bool? paymentObligation;
  final int? bedroom;
  final int? bathroom;
  final String? propertyType;
  final String? houseType;

  CurrentResidenceData({
    this.id,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.housingStatus,
    this.livingSince,
    this.landlordFirstName,
    this.landlordLastName,
    this.landlordPhoneNumber,
    this.landlordEmail,
    this.rentAmount,
    this.mortgageAmount,
    this.paymentObligation,
    this.bedroom,
    this.bathroom,
    this.propertyType,
    this.houseType,
  });

  factory CurrentResidenceData.fromJson(Map<String, dynamic> json) {
    return CurrentResidenceData(
      id: json['id'],
      addressLine1: json['address_line_1'],
      addressLine2: json['address_line_2'],
      city: json['city'],
      province: json['province'],
      postalCode: json['postal_code'],
      country: json['country'],
      housingStatus: json['housing_status'],
      livingSince: json['living_since'],
      landlordFirstName: json['landlord_first_name'],
      landlordLastName: json['landlord_Last_name'],
      landlordPhoneNumber: json['landlord_phone_number'],
      landlordEmail: json['landlord_email'],
      rentAmount: json['rent_amount']?.toDouble(),
      mortgageAmount: json['mortgage_amount']?.toDouble(),
      paymentObligation: json['payment_obligation'] as bool?,
      bedroom: json['bedroom'],
      bathroom: json['bathroom'],
      propertyType: json['property_type'],
      houseType: json['house_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'address_line_1': addressLine1,
      'address_line_2': addressLine2,
      'city': city,
      'province': province,
      'postal_code': postalCode,
      'country': country,
      'housing_status': housingStatus,
      'living_since': livingSince,
      'landlord_first_name': landlordFirstName,
      'landlord_Last_name': landlordLastName,
      'landlord_phone_number': landlordPhoneNumber,
      'landlord_email': landlordEmail,
      'rent_amount': rentAmount,
      'mortgage_amount': mortgageAmount,
      'payment_obligation': paymentObligation,
      'bedroom': bedroom,
      'bathroom': bathroom,
      'property_type': propertyType,
      'house_type': houseType,
    };
  }

  @override
  String toString() {
    return 'CurrentResidenceData(addressLine1: $addressLine1, addressLine2: $addressLine2, city: $city, province: $province, postalCode: $postalCode, country: $country, housingStatus: $housingStatus, livingSince: $livingSince, landlordFirstName: $landlordFirstName, landlordLastName: $landlordLastName, landlordPhoneNumber: $landlordPhoneNumber, landlordEmail: $landlordEmail, rentAmount: $rentAmount, mortgageAmount: $mortgageAmount, paymentObligation: $paymentObligation, bedroom: $bedroom, bathroom: $bathroom)';
  }

  CurrentResidenceData copyWith({
    String? id,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? province,
    String? postalCode,
    String? country,
    String? housingStatus,
    String? livingSince,
    String? landlordFirstName,
    String? landlordLastName,
    String? landlordPhoneNumber,
    String? landlordEmail,
    double? rentAmount,
    double? mortgageAmount,
    bool? paymentObligation,
    int? bedroom,
    int? bathroom,
    String? propertyType,
    String? houseType,
  }) {
    return CurrentResidenceData(
      id: id ?? this.id,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      housingStatus: housingStatus ?? this.housingStatus,
      livingSince: livingSince ?? this.livingSince,
      landlordFirstName: landlordFirstName ?? this.landlordFirstName,
      landlordLastName: landlordLastName ?? this.landlordLastName,
      landlordPhoneNumber: landlordPhoneNumber ?? this.landlordPhoneNumber,
      landlordEmail: landlordEmail ?? this.landlordEmail,
      rentAmount: rentAmount ?? this.rentAmount,
      mortgageAmount: mortgageAmount ?? this.mortgageAmount,
      paymentObligation: paymentObligation ?? this.paymentObligation,
      bedroom: bedroom ?? this.bedroom,
      bathroom: bathroom ?? this.bathroom,
      propertyType: propertyType ?? this.propertyType,
      houseType: houseType ?? this.houseType,
    );
  }
}
