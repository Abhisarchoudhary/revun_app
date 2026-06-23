class MeAPIDataModel {
    final int? statusCode;
    final bool? status;
    final String? message;
    final MeData? data;

    MeAPIDataModel({
        this.statusCode,
        this.status,
        this.message,
        this.data,
    });

    factory MeAPIDataModel.fromJson(Map<String, dynamic> json) => MeAPIDataModel(
        statusCode: json["statusCode"],
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : MeData.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "status": status,
        "message": message,
        "data": data?.toJson(),
    };
}

class MeData {
    final String? id;
    final String? firstName;
    final String? lastName;
    final String? email;
    final String? phoneNumber;
    final String? countryCode;
    final String? countryISOCode;
    final bool? isEmailVerified;
    final bool? isPhoneVerified;
    final bool? notificationsEnabled;
    final String? profilePhoto;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final String? recoveryPhoneNumber;
    final String? recoveryCountryCode;
    final String? recoveryCountryISOCode;
    final bool? recoveryPhoneEnabled;
    final String? role;
    final bool? termsAccepted;
    final String? preferredLanguage;
    final bool? hasPassword;
    final bool? trrebAgreement;
    final bool? isVerified;

    MeData({
        this.id,
        this.firstName,
        this.lastName,
        this.email,
        this.phoneNumber,
        this.countryCode,
        this.countryISOCode,
        this.isEmailVerified,
        this.isPhoneVerified,
        this.notificationsEnabled,
        this.profilePhoto,
        this.createdAt,
        this.updatedAt,
        this.recoveryPhoneNumber,
        this.recoveryCountryCode,
        this.recoveryCountryISOCode,
        this.recoveryPhoneEnabled,
        this.role,
        this.termsAccepted,
        this.preferredLanguage,
        this.hasPassword,
        this.trrebAgreement,
        this.isVerified,
    });

    factory MeData.fromJson(Map<String, dynamic> json) => MeData(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phoneNumber: json["phone_number"],
        countryCode: json["country_code"],
        countryISOCode: json["country_iso_code"],
        isEmailVerified: json["is_email_verified"],
        isPhoneVerified: json["is_phone_verified"],
        notificationsEnabled: json["notifications_enabled"],
        profilePhoto: json["profile_photo"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        recoveryPhoneNumber: json["recovery_phone_number"],
        recoveryCountryCode: json["recovery_country_code"],
        recoveryCountryISOCode: json["recovery_country_iso_code"],
        recoveryPhoneEnabled: json["recovery_phone_enabled"],
        role: json["role"],
        termsAccepted: json["terms_accepted"],
        preferredLanguage: json["preferred_language"],
        hasPassword: json["hasPassword"],
        trrebAgreement: json["trreb_agreement"],
        isVerified: json["is_verified"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone_number": phoneNumber,
        "country_code": countryCode,
        "country_iso_code": countryISOCode,
        "is_email_verified": isEmailVerified,
        "is_phone_verified": isPhoneVerified,
        "notifications_enabled": notificationsEnabled,
        "profile_photo": profilePhoto,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "recovery_phone_number": recoveryPhoneNumber,
        "recovery_country_code": recoveryCountryCode,
        "recovery_country_iso_code": recoveryCountryISOCode,
        "recovery_phone_enabled": recoveryPhoneEnabled,
        "role": role,
        "terms_accepted": termsAccepted,
        "preferred_language": preferredLanguage,
        "hasPassword": hasPassword,
        "trreb_agreement": trrebAgreement,
        "is_verified": isVerified,
    };
    MeData copyWith({
        String? id,
        String? firstName,
        String? lastName,
        String? email,
        String? phoneNumber,
        String? countryCode,
        String? countryISOCode,
        bool? isEmailVerified,
        bool? isPhoneVerified,
        bool? notificationsEnabled,
        String? profilePhoto,
        DateTime? createdAt,
        DateTime? updatedAt,
        String? recoveryPhoneNumber,
        String? recoveryCountryCode,
        String? recoveryCountryISOCode,
        bool? recoveryPhoneEnabled,
        String? role,
        bool? termsAccepted,
        String? preferredLanguage,
        bool? hasPassword,
        bool? trrebAgreement,
        bool? isVerified,
    }) {
        return MeData(
            id: id ?? this.id,
            firstName: firstName ?? this.firstName,
            lastName: lastName ?? this.lastName,
            email: email ?? this.email,
            phoneNumber: phoneNumber ?? this.phoneNumber,
            countryCode: countryCode ?? this.countryCode,
            countryISOCode: countryISOCode ?? this.countryISOCode,
            isEmailVerified: isEmailVerified ?? this.isEmailVerified,
            isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
            notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
            profilePhoto: profilePhoto ?? this.profilePhoto,
            createdAt: createdAt ?? this.createdAt,
            updatedAt: updatedAt ?? this.updatedAt,
            recoveryPhoneNumber: recoveryPhoneNumber ?? this.recoveryPhoneNumber,
            recoveryCountryCode: recoveryCountryCode ?? this.recoveryCountryCode,
            recoveryCountryISOCode: recoveryCountryISOCode ?? this.recoveryCountryISOCode,
            recoveryPhoneEnabled: recoveryPhoneEnabled ?? this.recoveryPhoneEnabled,
            role: role ?? this.role,
            termsAccepted: termsAccepted ?? this.termsAccepted,
            preferredLanguage: preferredLanguage ?? this.preferredLanguage,
            hasPassword: hasPassword ?? this.hasPassword,
            trrebAgreement: trrebAgreement ?? this.trrebAgreement,
            isVerified: isVerified ?? this.isVerified,
        );
    }
}
