/// Response model for GET /auth/sessions (list of sessions)
class SessionsResponse {
  int? statusCode;
  bool? success;
  String? message;
  List<Session>? data;

  SessionsResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  SessionsResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Session>[];
      for (final e in json['data'] as List) {
        if (e is Map<String, dynamic>) {
          data!.add(Session.fromJson(e));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['statusCode'] = statusCode;
    map['success'] = success;
    map['message'] = message;
    if (data != null) {
      map['data'] = data!.map((e) => e.toJson()).toList();
    }
    return map;
  }
}

/// Single session (device) model
class Session {
  String? id;
  String? deviceId;
  String? deviceName;
  String? deviceType;
  bool? isCurrent;
  String? lastActiveAt;
  String? createdAt;
  String? loginTime;
  String? ipAddress;
  String? location;

  Session({
    this.id,
    this.deviceId,
    this.deviceName,
    this.deviceType,
    this.isCurrent,
    this.lastActiveAt,
    this.createdAt,
    this.loginTime,
    this.ipAddress,
    this.location,
  });

  Session.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    deviceId = json['device_id']?.toString();
    deviceName = json['device_name']?.toString();
    deviceType = json['device_type']?.toString();
    isCurrent = json['is_current'] as bool?;
    lastActiveAt = json['last_active_at']?.toString();
    createdAt = json['created_at']?.toString();
    loginTime = json['login_time']?.toString();
    ipAddress = json['ip_address']?.toString();
    location = json['location']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['id'] = id;
    map['device_id'] = deviceId;
    map['device_name'] = deviceName;
    map['device_type'] = deviceType;
    map['is_current'] = isCurrent;
    map['last_active_at'] = lastActiveAt;
    map['created_at'] = createdAt;
    map['login_time'] = loginTime;
    map['ip_address'] = ipAddress;
    map['location'] = location;
    return map;
  }
}
