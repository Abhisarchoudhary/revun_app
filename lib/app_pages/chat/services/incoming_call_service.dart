import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:rypm_app/app_pages/chat/widgets/audio_call/audio_call_screen.dart';
import 'package:rypm_app/app_pages/chat/widgets/video_call/video_call_screen.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as chat;
import 'package:stream_video_flutter/stream_video_flutter.dart';

/// Service to handle incoming calls globally
/// This service listens to the StreamVideo client for incoming calls
/// and shows the incoming call screen when a call is received.
/// Also listens for rejoin-request custom events for group calls.
class IncomingCallService {
  static IncomingCallService? _instance;

  StreamSubscription<Call?>? _incomingCallSubscription;
  StreamSubscription<CoordinatorEvent>? _customEventSubscription;
  StreamVideo? _videoClient;
  chat.StreamChatClient? _chatClient;
  bool _isShowingIncomingCall = false;
  bool _isShowingRejoinDialog = false;

  IncomingCallService._();

  static IncomingCallService get instance {
    _instance ??= IncomingCallService._();
    return _instance!;
  }

  /// Initialize the service with the StreamVideo client and chat client
  void initialize(
    StreamVideo videoClient, {
    chat.StreamChatClient? chatClient,
  }) {
    _videoClient = videoClient;
    _chatClient = chatClient;
    _startListening();
    log('IncomingCallService initialized');
  }

  /// Start listening for incoming calls and custom events
  void _startListening() {
    _incomingCallSubscription?.cancel();
    _customEventSubscription?.cancel();

    if (_videoClient == null) {
      log('IncomingCallService: VideoClient is null, cannot start listening');
      return;
    }

    // Listen to incoming call state changes
    _incomingCallSubscription = _videoClient!.state.incomingCall.listen(
      _handleIncomingCall,
    );

    // Listen for custom events (rejoin requests) globally
    _customEventSubscription = _videoClient!.events.listen((event) {
      if (event is CoordinatorCallCustomEvent &&
          event.eventType == 'rejoin_request') {
        _handleRejoinRequest(event);
      }
    });

    log('IncomingCallService: Started listening for incoming calls');
  }

  /// Handle incoming call
  void _handleIncomingCall(Call? call) {
    if (call == null) {
      log('IncomingCallService: Incoming call cleared');
      _isShowingIncomingCall = false;
      return;
    }

    log('IncomingCallService: Received incoming call: ${call.id}');

    // Prevent showing multiple incoming call screens
    if (_isShowingIncomingCall) {
      log('IncomingCallService: Already showing incoming call screen');
      return;
    }

    _showIncomingCallScreen(call);
  }

  /// Detect if an incoming call is a video call
  bool _isVideoCall(CallState callState) {
    // Check if the call settings have video enabled
    final videoSettings = callState.settings.video;
    if (videoSettings.cameraDefaultOn) {
      return true;
    }

    // Check if any remote participant has video enabled
    final participants = callState.callParticipants;
    for (final participant in participants) {
      if (!participant.isLocal && participant.isVideoEnabled) {
        return true;
      }
    }

    return false;
  }

  /// Detect if an incoming call is a group call (more than 2 members)
  bool _isGroupCall(CallState callState) {
    return callState.callMembers.length > 2;
  }

  /// Get the group/channel name from the call state
  String? _getGroupName(CallState callState) {
    // Try to get from custom data if available
    final custom = callState.custom;
    if (custom.containsKey('channelName')) {
      return custom['channelName'] as String?;
    }
    return null;
  }

  /// Show the incoming call screen
  void _showIncomingCallScreen(Call call) {
    final context = NavigationService.context;
    if (context == null) {
      log('IncomingCallService: No context available to show incoming call');
      return;
    }

    _isShowingIncomingCall = true;

    // Get caller information from the call
    final callState = call.state.value;
    final callerInfo = _getCallerInfo(callState);
    final isVideo = _isVideoCall(callState);
    final isGroup = _isGroupCall(callState);
    final groupName = _getGroupName(callState);

    log(
      'IncomingCallService: Showing incoming ${isVideo ? 'video' : 'audio'} ${isGroup ? 'group ' : ''}call from ${callerInfo.name}',
    );

    final participant = AudioCallParticipant(
      id: callerInfo.id,
      name: callerInfo.name,
      avatarUrl: callerInfo.avatarUrl,
    );

    // Extract channel ID from call ID (format: call_<channelId>_<timestamp> or vcall_<channelId>_<timestamp>)
    String? channelId;
    final parts = call.id.split('_');
    if (parts.length >= 3) {
      // Skip the prefix (call or vcall) and drop the last part (timestamp)
      channelId = parts.sublist(1, parts.length - 1).join('_');
    }

    void sendDeclineMessage(String message) {
      if (_chatClient == null || channelId == null) {
        log(
          'IncomingCallService: Cannot send decline message – no chat client or channel ID',
        );
        return;
      }
      final channel = _chatClient!.channel('messaging', id: channelId);
      channel.sendMessage(chat.Message(text: message));
      log('IncomingCallService: Sent decline message to channel $channelId');
    }

    final Widget screen;
    if (isVideo) {
      screen = VideoCallScreen(
        participant: participant,
        isOutgoing: false,
        videoClient: _videoClient!,
        callId: call.id,
        existingCall: call,
        isGroupCall: isGroup,
        groupName: groupName,
        onDeclineWithMessage: (message) {
          log('IncomingCallService: Video call declined with message');
          sendDeclineMessage(message);
        },
      );
    } else {
      screen = AudioCallScreen(
        participant: participant,
        isOutgoing: false,
        videoClient: _videoClient!,
        callId: call.id,
        existingCall: call,
        isGroupCall: isGroup,
        groupName: groupName,
        onDeclineWithMessage: (message) {
          log('IncomingCallService: Call declined with message');
          sendDeclineMessage(message);
        },
      );
    }

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (ctx) => screen)).then((_) {
      _isShowingIncomingCall = false;
    });
  }

  /// Handle a rejoin-request custom event
  void _handleRejoinRequest(CoordinatorCallCustomEvent event) {
    final custom = event.custom;
    if (custom == null) return;

    final toUserId = custom['toUserId'] as String?;
    final currentUserId = _videoClient?.currentUser.id;

    // Only handle if this request is for the current user
    if (toUserId == null || toUserId != currentUserId) return;

    // Don't show if already showing an incoming call or rejoin dialog
    if (_isShowingIncomingCall || _isShowingRejoinDialog) return;

    final callId = custom['callId'] as String? ?? '';
    final callType = custom['callType'] as String? ?? 'default';
    final fromUserName = custom['fromUserName'] as String? ?? 'Someone';
    final isVideoCall = custom['isVideoCall'] == true;
    final groupName = custom['groupName'] as String? ?? 'Group Call';

    log(
      'IncomingCallService: Received rejoin request from $fromUserName for call $callId',
    );

    _showRejoinDialog(
      callId: callId,
      callType: callType,
      fromUserName: fromUserName,
      isVideoCall: isVideoCall,
      groupName: groupName,
    );
  }

  /// Show a dialog asking the user to rejoin a group call
  void _showRejoinDialog({
    required String callId,
    required String callType,
    required String fromUserName,
    required bool isVideoCall,
    required String groupName,
  }) {
    final context = NavigationService.context;
    if (context == null) {
      log('IncomingCallService: No context available for rejoin dialog');
      return;
    }

    _isShowingRejoinDialog = true;

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isVideoCall ? Icons.videocam : Icons.call,
                color: const Color(0xFF4CAF50),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  groupName,
                  style: const TextStyle(fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: Text(
            '$fromUserName is inviting you to rejoin the ${isVideoCall ? 'video' : 'audio'} call',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Decline'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
              ),
              child: const Text(
                'Rejoin',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    ).then((accepted) {
      _isShowingRejoinDialog = false;
      if (accepted == true) {
        _rejoinCall(
          callId: callId,
          isVideoCall: isVideoCall,
          groupName: groupName,
        );
      }
    });
  }

  /// Rejoin a call after accepting a rejoin request
  Future<void> _rejoinCall({
    required String callId,
    required bool isVideoCall,
    required String groupName,
  }) async {
    if (_videoClient == null) return;

    final context = NavigationService.context;
    if (context == null) return;

    try {
      final call = _videoClient!.makeCall(
        callType: StreamCallType.defaultType(),
        id: callId,
      );

      // Fetch the call state
      await call.get();

      final callState = call.state.value;
      final callerInfo = _getCallerInfo(callState);

      final participant = AudioCallParticipant(
        id: callerInfo.id,
        name: callerInfo.name,
        avatarUrl: callerInfo.avatarUrl,
      );

      _isShowingIncomingCall = true;

      final Widget screen;
      if (isVideoCall) {
        screen = VideoCallScreen(
          participant: participant,
          isOutgoing: false,
          videoClient: _videoClient!,
          callId: callId,
          existingCall: call,
          isGroupCall: true,
          groupName: groupName,
        );
      } else {
        screen = AudioCallScreen(
          participant: participant,
          isOutgoing: false,
          videoClient: _videoClient!,
          callId: callId,
          existingCall: call,
          isGroupCall: true,
          groupName: groupName,
        );
      }

      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => screen)).then((_) {
        _isShowingIncomingCall = false;
      });
    } catch (e) {
      log('IncomingCallService: Error rejoining call: $e');
    }
  }

  /// Extract caller information from call state
  _CallerInfo _getCallerInfo(CallState callState) {
    final currentUserId = _videoClient?.currentUser?.id;

    // Try to get the caller from createdByUser
    final createdByUser = callState.createdByUser;
    if (createdByUser.id.isNotEmpty && createdByUser.id != currentUserId) {
      return _CallerInfo(
        id: createdByUser.id,
        name:
            createdByUser.name.isNotEmpty
                ? createdByUser.name
                : createdByUser.id,
        avatarUrl: createdByUser.image,
      );
    }

    // Try to get from participants (exclude current user)
    final participants = callState.callParticipants;
    for (final participant in participants) {
      if (participant.userId != currentUserId) {
        return _CallerInfo(
          id: participant.userId,
          name:
              participant.name.isNotEmpty
                  ? participant.name
                  : participant.userId,
          avatarUrl: participant.image,
        );
      }
    }

    // Fallback to callMembers
    final members = callState.callMembers;
    for (final member in members) {
      if (member.userId != currentUserId) {
        return _CallerInfo(
          id: member.userId,
          name: member.name.isNotEmpty ? member.name : member.userId,
          avatarUrl: member.image,
        );
      }
    }

    // Default fallback
    return _CallerInfo(id: 'unknown', name: 'Unknown Caller', avatarUrl: null);
  }

  /// Stop listening and clean up
  void dispose() {
    _incomingCallSubscription?.cancel();
    _incomingCallSubscription = null;
    _customEventSubscription?.cancel();
    _customEventSubscription = null;
    _videoClient = null;
    _chatClient = null;
    _isShowingIncomingCall = false;
    _isShowingRejoinDialog = false;
    log('IncomingCallService disposed');
  }
}

class _CallerInfo {
  final String id;
  final String name;
  final String? avatarUrl;

  _CallerInfo({required this.id, required this.name, this.avatarUrl});
}
