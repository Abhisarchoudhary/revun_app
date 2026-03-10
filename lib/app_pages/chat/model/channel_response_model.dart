class CreateChannelResponseModel {
  final bool success;
  final String message;
  final CreateChannelData? data;

  CreateChannelResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory CreateChannelResponseModel.fromJson(Map<String, dynamic> json) {
    return CreateChannelResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? CreateChannelData.fromJson(json['data'])
          : null,
    );
  }
}

class CreateChannelData {
  final String id;
  final String streamChannelId;
  final String channelType;
  final String channelId;
  final String streamChannelType;
  final List<String> members;

  CreateChannelData({
    required this.id,
    required this.streamChannelId,
    required this.channelType,
    required this.channelId,
    required this.streamChannelType,
    required this.members,
  });

  factory CreateChannelData.fromJson(Map<String, dynamic> json) {
    return CreateChannelData(
      id: json['id'] ?? '',
      streamChannelId: json['streamChannelId'] ?? '',
      channelType: json['channelType'] ?? '',
      channelId: json['channelId'] ?? '',
      streamChannelType: json['streamChannelType'] ?? '',
      members: List<String>.from(json['members'] ?? []),
    );
  }
}

class ChannelListResponseModel {
  final bool success;
  final String message;
  final List<ChannelItemData> data;
  final int totalCount;
  final int pageNumber;
  final int pageSize;

  ChannelListResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
  });

  factory ChannelListResponseModel.fromJson(Map<String, dynamic> json) {
    return ChannelListResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => ChannelItemData.fromJson(e))
              .toList() ??
          [],
      totalCount: json['total_count'] ?? 0,
      pageNumber: json['page_number'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}

class ChannelItemData {
  final String id;
  final String streamChannelId;
  final String channelType;
  final String? name;
  final String? image;
  final String? tenantId;
  final String? userId;
  final String? propertyId;
  final bool isActive;
  final ChannelLastMessage? lastMessage;
  final int unreadCount;
  final List<ChannelMember> members;
  final int memberCount;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  ChannelItemData({
    required this.id,
    required this.streamChannelId,
    required this.channelType,
    this.name,
    this.image,
    this.tenantId,
    this.userId,
    this.propertyId,
    required this.isActive,
    this.lastMessage,
    required this.unreadCount,
    required this.members,
    required this.memberCount,
    this.lastMessageAt,
    this.createdAt,
  });

  factory ChannelItemData.fromJson(Map<String, dynamic> json) {
    return ChannelItemData(
      id: json['id'] ?? '',
      streamChannelId: json['stream_channel_id'] ?? '',
      channelType: json['channel_type'] ?? '',
      name: json['name'],
      image: json['image'],
      tenantId: json['tenant_id'],
      userId: json['user_id'],
      propertyId: json['property_id'],
      isActive: json['is_active'] ?? true,
      lastMessage: json['lastMessage'] != null
          ? ChannelLastMessage.fromJson(json['lastMessage'])
          : null,
      unreadCount: json['unreadCount'] ?? 0,
      members: (json['members'] as List<dynamic>?)
              ?.map((e) => ChannelMember.fromJson(e))
              .toList() ??
          [],
      memberCount: json['memberCount'] ?? 0,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.tryParse(json['last_message_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }
}

class ChannelLastMessage {
  final String id;
  final String? text;
  final String? createdAt;
  final String? userId;
  final String? userName;
  final String? type;

  ChannelLastMessage({
    required this.id,
    this.text,
    this.createdAt,
    this.userId,
    this.userName,
    this.type,
  });

  factory ChannelLastMessage.fromJson(Map<String, dynamic> json) {
    return ChannelLastMessage(
      id: json['id'] ?? '',
      text: json['text'],
      createdAt: json['createdAt'],
      userId: json['userId'],
      userName: json['userName'],
      type: json['type'],
    );
  }
}

class ChannelMember {
  final String? userId;
  final String? name;
  final String? image;
  final String? role;

  ChannelMember({
    this.userId,
    this.name,
    this.image,
    this.role,
  });

  factory ChannelMember.fromJson(Map<String, dynamic> json) {
    return ChannelMember(
      userId: json['userId'],
      name: json['name'],
      image: json['image'],
      role: json['role'],
    );
  }
}

class AgentListResponseModel {
  final bool success;
  final String message;
  final List<AgentData> data;

  AgentListResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AgentListResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    List<AgentData> agents = [];
    if (rawData is List) {
      agents = rawData.map((e) => AgentData.fromJson(e)).toList();
    }
    return AgentListResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: agents,
    );
  }
}

class AgentData {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phoneNumber;

  AgentData({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
  });

  String get fullName {
    final first = firstName ?? '';
    final last = lastName ?? '';
    return '$first $last'.trim();
  }

  factory AgentData.fromJson(Map<String, dynamic> json) {
    return AgentData(
      id: json['id'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      phoneNumber: json['phone_number'],
    );
  }
}
