/// Response wrapper for privacy security settings API
class PrivacySecuritySettingsResponse {
  int? statusCode;
  bool? success;
  String? message;
  PrivacySecuritySettingsData? data;

  PrivacySecuritySettingsResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  PrivacySecuritySettingsResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null
        ? PrivacySecuritySettingsData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

/// Data payload: privacy + account_security
class PrivacySecuritySettingsData {
  PrivacySettings? privacy;
  AccountSecuritySettings? accountSecurity;

  PrivacySecuritySettingsData({
    this.privacy,
    this.accountSecurity,
  });

  PrivacySecuritySettingsData.fromJson(Map<String, dynamic> json) {
    privacy = json['privacy'] != null
        ? PrivacySettings.fromJson(json['privacy'])
        : null;
    accountSecurity = json['account_security'] != null
        ? AccountSecuritySettings.fromJson(json['account_security'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (privacy != null) {
      data['privacy'] = privacy!.toJson();
    }
    if (accountSecurity != null) {
      data['account_security'] = accountSecurity!.toJson();
    }
    return data;
  }
}

/// Privacy subsection
class PrivacySettings {
  String? profilePictureVisibility;
  String? profileIntroductionVisibility;
  String? addToGroup;
  HowPeopleFindYou? howPeopleFindYou;
  bool? readReceipts;

  PrivacySettings({
    this.profilePictureVisibility,
    this.profileIntroductionVisibility,
    this.addToGroup,
    this.howPeopleFindYou,
    this.readReceipts,
  });

  PrivacySettings.fromJson(Map<String, dynamic> json) {
    profilePictureVisibility = json['profile_picture_visibility'];
    profileIntroductionVisibility = json['profile_introduction_visibility'];
    addToGroup = json['add_to_group'];
    howPeopleFindYou = json['how_people_find_you'] != null
        ? HowPeopleFindYou.fromJson(json['how_people_find_you'])
        : null;
    readReceipts = json['read_receipts'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['profile_picture_visibility'] = profilePictureVisibility;
    data['profile_introduction_visibility'] = profileIntroductionVisibility;
    data['add_to_group'] = addToGroup;
    if (howPeopleFindYou != null) {
      data['how_people_find_you'] = howPeopleFindYou!.toJson();
    }
    data['read_receipts'] = readReceipts;
    return data;
  }
}

/// How people find you options
class HowPeopleFindYou {
  bool? phoneNumber;
  bool? emailAddress;
  bool? peopleYouMayKnow;

  HowPeopleFindYou({
    this.phoneNumber,
    this.emailAddress,
    this.peopleYouMayKnow,
  });

  HowPeopleFindYou.fromJson(Map<String, dynamic> json) {
    phoneNumber = json['phone_number'];
    emailAddress = json['email_address'];
    peopleYouMayKnow = json['people_you_may_know'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phone_number'] = phoneNumber;
    data['email_address'] = emailAddress;
    data['people_you_may_know'] = peopleYouMayKnow;
    return data;
  }
}

/// Account security subsection
class AccountSecuritySettings {
  bool? appLock;

  AccountSecuritySettings({this.appLock});

  AccountSecuritySettings.fromJson(Map<String, dynamic> json) {
    appLock = json['app_lock'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['app_lock'] = appLock;
    return data;
  }
}

/// Display label for visibility enum (e.g. EVERYONE -> "Everyone")
String privacyVisibilityDisplayLabel(String? value) {
  if (value == null || value.isEmpty) return 'Everyone';
  switch (value.toUpperCase()) {
    case 'EVERYONE':
      return 'Everyone';
    case 'VERIFIED_USERS':
      return 'Verified users';
    case 'ASSOCIATED':
      return 'Associated';
    case 'NOBODY':
      return 'Nobody';
    default:
      return value;
  }
}

/// Option id used in UI (e.g. 'verified') -> API value (e.g. VERIFIED_USERS)
String privacyVisibilityOptionIdToApiValue(String optionId) {
  switch (optionId.toLowerCase()) {
    case 'everyone':
      return 'EVERYONE';
    case 'verified':
      return 'VERIFIED_USERS';
    case 'associated':
      return 'ASSOCIATED';
    case 'nobody':
      return 'NOBODY';
    default:
      return optionId.toUpperCase();
  }
}

/// API value -> option id for initial selection
String privacyVisibilityApiValueToOptionId(String? value) {
  if (value == null || value.isEmpty) return 'everyone';
  switch (value.toUpperCase()) {
    case 'EVERYONE':
      return 'everyone';
    case 'VERIFIED_USERS':
      return 'verified';
    case 'ASSOCIATED':
      return 'associated';
    case 'NOBODY':
      return 'nobody';
    default:
      return 'everyone';
  }
}
