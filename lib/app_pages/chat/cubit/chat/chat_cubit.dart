import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/chat/cubit/incoming_call/incoming_call_cubit.dart';
import 'package:revun/app_pages/chat/services/incoming_call_service.dart';
import 'package:revun/utils/platform_helper.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' as stream_video;
import 'package:stream_video_flutter/stream_video_flutter_background.dart';

import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatState());

  Future<void> initializeChat(BuildContext context) async {
    emit(state.copyWith(status: ChatStatus.loading, errorMessage: null));

    try {
      final response = await ChatService.chatToken();

      if (response == null || response.tokenData == null) {
        emit(
          state.copyWith(
            status: ChatStatus.error,
            errorMessage: response?.message ?? 'Failed to get chat token',
          ),
        );
        return;
      }

      final tokenData = response.tokenData!;
      log('Received token data: $tokenData');
      final client = StreamChatClient(tokenData.apiKey);

      log('Initialized chat client: $client');

      // Get user name from AuthCubit
      final authState = context.read<AuthCubit>().state;

      final firstName =
          authState.userData?.firstName ?? authState.firstName ?? '';
      final lastName = authState.userData?.lastName ?? authState.lastName ?? '';
      final name = '$firstName $lastName'.trim();
      final displayName = name.isNotEmpty ? name : 'User';

      await client.connectUser(
        User(id: tokenData.userId, name: displayName),
        tokenData.token,
      );

      // Initialize Stream Video client with background mode options
      // Reset any existing instance first to avoid "already initialized" error
      // await stream_video.StreamVideo.reset(disconnect: true);

      stream_video.StreamVideo? videoClient;

      if (isIosSimulator) {
        log(
          'ChatCubit: Skipping StreamVideo init on iOS simulator '
          '(framework crashes during codec enumeration). Video calls disabled.',
        );
      } else {
        videoClient = stream_video.StreamVideo(
          tokenData.apiKey,
          user: stream_video.User(
            info: stream_video.UserInfo(
              id: tokenData.userId,
              name: displayName,
            ),
          ),
          userToken: tokenData.token,
          options: stream_video.StreamVideoOptions(
            keepConnectionsAliveWhenInBackground: true,
          ),
        );

        // TODO: Initialize background service for handling calls in background
        stream_video.StreamBackgroundService.init(
          videoClient,
          onNotificationClick: (call) async {
            // Handle notification tap - navigation should be handled by the app
            log('Call notification tapped: ${call.id}');
          },
          onButtonClick: (call, type, serviceType) async {
            // Handle notification button actions
            if (serviceType == stream_video.ServiceType.call) {
              if (type == 'hangup' || type == 'decline') {
                await call.leave();
                await call.reject(
                  reason: stream_video.CallRejectReason.cancel(),
                );
              }
            } else if (serviceType == stream_video.ServiceType.screenSharing) {
              StreamVideoFlutterBackground.stopService(
                stream_video.ServiceType.screenSharing,
              );
              call.setScreenShareEnabled(enabled: false);
            }
          },
        );

        // Initialize incoming call service to listen for incoming calls
        IncomingCallService.instance.initialize(
          videoClient,
          chatClient: client,
        );

        // Start incoming call cubit listener
        context.read<IncomingCallCubit>().startListening(videoClient);
      }

      emit(
        state.copyWith(
          status: ChatStatus.connected,
          client: client,
          videoClient: videoClient,
          userId: tokenData.userId,
          apiKey: tokenData.apiKey,
          token: tokenData.token,
        ),
      );
    } catch (e) {
      debugPrint('Chat initialization error: $e');
      emit(
        state.copyWith(status: ChatStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> disconnectChat() async {
    try {
      // Clean up incoming call service
      IncomingCallService.instance.dispose();
      // Reset video client (skip on iOS simulator — StreamVideo never initialized)
      if (!isIosSimulator) {
        await stream_video.StreamVideo.reset(disconnect: true);
      }
      // Disconnect chat client
      await state.client?.disconnectUser();
      emit(ChatState());
    } catch (e) {
      debugPrint('Chat disconnect error: $e');
    }
  }

  @override
  Future<void> close() async {
    IncomingCallService.instance.dispose();
    if (!isIosSimulator) {
      await stream_video.StreamVideo.reset(disconnect: true);
    }
    await state.client?.disconnectUser();
    return super.close();
  }
}
