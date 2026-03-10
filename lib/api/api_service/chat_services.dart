import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';
import 'package:rypm_app/app_pages/chat/model/chat_token_response_model.dart';
import 'package:rypm_app/app_pages/chat/model/channel_response_model.dart';

class ChatService {
  static Future<ChatTokenResponseModel?> chatToken() async {
    var data = await BaseService().get(ApiUrl.chatToken);

    if (data != null) {
      return ChatTokenResponseModel.fromJson(data);
    }
    return null;
  }

  static Future<CreateChannelResponseModel?> createChannel({
    required String channelType,
    String? tenantId,
    String? userId,
    List<String>? memberIds,
    String? name,
    String? propertyId,
    String? maintenanceId,
    String? tourId,
    String? leaseId,
  }) async {
    final body = <String, dynamic>{
      'channelType': channelType,
    };
    if (tenantId != null) body['tenantId'] = tenantId;
    if (userId != null) body['userId'] = userId;
    if (memberIds != null) body['memberIds'] = memberIds;
    if (name != null) body['name'] = name;
    if (propertyId != null) body['propertyId'] = propertyId;
    if (maintenanceId != null) body['maintenanceId'] = maintenanceId;
    if (tourId != null) body['tourId'] = tourId;
    if (leaseId != null) body['leaseId'] = leaseId;

    var data = await BaseService().post(ApiUrl.chatChannels, data: body);

    if (data != null) {
      return CreateChannelResponseModel.fromJson(data);
    }
    return null;
  }

  static Future<ChannelListResponseModel?> getChannels({
    String? channelType,
    String? propertyId,
    bool? isActive,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (channelType != null) queryParams['channelType'] = channelType;
    if (propertyId != null) queryParams['propertyId'] = propertyId;
    if (isActive != null) queryParams['isActive'] = isActive.toString();

    var data = await BaseService().get(
      ApiUrl.chatChannels,
      queryParameters: queryParams,
    );

    if (data != null) {
      return ChannelListResponseModel.fromJson(data);
    }
    return null;
  }

  static Future<CreateChannelResponseModel?> getOrCreateOneToOneChannel({
    required String otherUserId,
    required String otherUserType,
  }) async {
    final body = <String, dynamic>{
      'otherUserId': otherUserId,
      'otherUserType': otherUserType,
    };

    var data = await BaseService().post(ApiUrl.chatChannelsOneToOne, data: body);

    if (data != null) {
      return CreateChannelResponseModel.fromJson(data);
    }
    return null;
  }

  static Future<AgentListResponseModel?> getMyAgents() async {
    var data = await BaseService().get(ApiUrl.chatMyAgents);

    if (data != null) {
      return AgentListResponseModel.fromJson(data);
    }
    return null;
  }
}
