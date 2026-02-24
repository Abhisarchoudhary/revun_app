// 1. Model for a single toggle option (e.g., "Match")
class NotificationOption {
  final String title;
  final String subtitle;
  bool value;

  NotificationOption({
    required this.title,
    required this.subtitle,
    this.value = true,
  });
}

class SelectionOption {
  final String id; // Unique ID to send to API (e.g., "verified_only")
  final String title;
  final String subtitle;

  SelectionOption({
    required this.id,
    required this.title,
    required this.subtitle,
  });
}

// API Response Models

/// Root response model for notification settings API
class NotificationSettingsResponse {
  int? statusCode;
  bool? success;
  String? message;
  NotificationSettingsData? data;

  NotificationSettingsResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  NotificationSettingsResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data =
        json['data'] != null
            ? NotificationSettingsData.fromJson(json['data'])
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

/// Main data model containing all notification settings
class NotificationSettingsData {
  bool? notification;
  bool? sms;
  bool? email;
  PropertySearchSettings? propertySearch;
  bool? propertyWishlist;
  RoommatesSettings? roommates;
  MyStaysSettings? myStays;
  MyInvestmentSettings? myInvestment;
  bool? calendar;
  bool? myDetails;
  ChatSettings? chats;

  NotificationSettingsData({
    this.notification,
    this.sms,
    this.email,
    this.propertySearch,
    this.propertyWishlist,
    this.roommates,
    this.myStays,
    this.myInvestment,
    this.calendar,
    this.myDetails,
    this.chats,
  });

  NotificationSettingsData.fromJson(Map<String, dynamic> json) {
    notification = json['notification'];
    sms = json['sms'];
    email = json['email'];
    propertySearch =
        json['property_search'] != null
            ? PropertySearchSettings.fromJson(json['property_search'])
            : null;
    propertyWishlist = json['property_wishlist'];
    roommates =
        json['roommates'] != null
            ? RoommatesSettings.fromJson(json['roommates'])
            : null;
    myStays =
        json['my_stays'] != null
            ? MyStaysSettings.fromJson(json['my_stays'])
            : null;
    myInvestment =
        json['my_investment'] != null
            ? MyInvestmentSettings.fromJson(json['my_investment'])
            : null;
    calendar = json['calendar'];
    myDetails = json['my_details'];
    chats = json['chats'] != null ? ChatSettings.fromJson(json['chats']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['notification'] = notification;
    data['sms'] = sms;
    data['email'] = email;
    if (propertySearch != null) {
      data['property_search'] = propertySearch!.toJson();
    }
    data['property_wishlist'] = propertyWishlist;
    if (roommates != null) {
      data['roommates'] = roommates!.toJson();
    }
    if (myStays != null) {
      data['my_stays'] = myStays!.toJson();
    }
    if (myInvestment != null) {
      data['my_investment'] = myInvestment!.toJson();
    }
    data['calendar'] = calendar;
    data['my_details'] = myDetails;
    if (chats != null) {
      data['chats'] = chats!.toJson();
    }
    return data;
  }
}

/// Property search notification settings
class PropertySearchSettings {
  bool? match;
  bool? recommendations;

  PropertySearchSettings({this.match, this.recommendations});

  PropertySearchSettings.fromJson(Map<String, dynamic> json) {
    match = json['match'];
    recommendations = json['recommendations'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['match'] = match;
    data['recommendations'] = recommendations;
    return data;
  }
}

/// Roommates notification settings
class RoommatesSettings {
  bool? match;
  bool? recommendations;

  RoommatesSettings({this.match, this.recommendations});

  RoommatesSettings.fromJson(Map<String, dynamic> json) {
    match = json['match'];
    recommendations = json['recommendations'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['match'] = match;
    data['recommendations'] = recommendations;
    return data;
  }
}

/// My stays notification settings
class MyStaysSettings {
  bool? payments;
  bool? rentDue;
  bool? maintenance;

  MyStaysSettings({this.payments, this.rentDue, this.maintenance});

  MyStaysSettings.fromJson(Map<String, dynamic> json) {
    payments = json['payments'];
    rentDue = json['rent_due'];
    maintenance = json['maintenance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['payments'] = payments;
    data['rent_due'] = rentDue;
    data['maintenance'] = maintenance;
    return data;
  }
}

/// My investment notification settings
class MyInvestmentSettings {
  bool? payments;
  bool? rentDue;
  bool? maintenance;
  bool? schedules;

  MyInvestmentSettings({
    this.payments,
    this.rentDue,
    this.maintenance,
    this.schedules,
  });

  MyInvestmentSettings.fromJson(Map<String, dynamic> json) {
    payments = json['payments'];
    rentDue = json['rent_due'];
    maintenance = json['maintenance'];
    schedules = json['schedules'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['payments'] = payments;
    data['rent_due'] = rentDue;
    data['maintenance'] = maintenance;
    data['schedules'] = schedules;
    return data;
  }
}

/// Chat notification settings
class ChatSettings {
  bool? calls;
  bool? message;
  bool? schedules;
  bool? support;

  ChatSettings({this.calls, this.message, this.schedules, this.support});

  ChatSettings.fromJson(Map<String, dynamic> json) {
    calls = json['calls'];
    message = json['message'];
    schedules = json['schedules'];
    support = json['support'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['calls'] = calls;
    data['message'] = message;
    data['schedules'] = schedules;
    data['support'] = support;
    return data;
  }
}
