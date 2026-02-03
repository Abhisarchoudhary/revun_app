import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

enum ChatStatus { initial, loading, connected, error }

class ChatState {
  final ChatStatus status;
  final StreamChatClient? client;
  final StreamVideo? videoClient;
  final String? userId;
  final String? apiKey;
  final String? token;
  final String? errorMessage;

  ChatState({
    this.status = ChatStatus.initial,
    this.client,
    this.videoClient,
    this.userId,
    this.apiKey,
    this.token,
    this.errorMessage,
  });

  bool get isConnected => status == ChatStatus.connected && client != null;

  ChatState copyWith({
    ChatStatus? status,
    StreamChatClient? client,
    StreamVideo? videoClient,
    String? userId,
    String? apiKey,
    String? token,
    String? errorMessage,
  }) {
    return ChatState(
      status: status ?? this.status,
      client: client ?? this.client,
      videoClient: videoClient ?? this.videoClient,
      userId: userId ?? this.userId,
      apiKey: apiKey ?? this.apiKey,
      token: token ?? this.token,
      errorMessage: errorMessage,
    );
  }
}
