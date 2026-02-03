import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';
import 'package:rypm_app/app_pages/chat/model/chat_token_response_model.dart';

class ChatService {
  static Future<ChatTokenResponseModel?> chatToken() async {
    var data = await BaseService().get(ApiUrl.chatToken);

    if (data != null) {
      return ChatTokenResponseModel.fromJson(data);
    }
    return null;
  }
}
