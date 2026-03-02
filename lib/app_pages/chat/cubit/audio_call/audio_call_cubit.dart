import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/chat/cubit/incoming_call/incoming_call_cubit.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream_chat;
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'audio_call_state.dart';

class AudioCallCubit extends Cubit<AudioCallState> {
  final StreamVideo videoClient;
  final bool isOutgoing;
  final Call? existingCall;
  final bool autoAccept;
  final IncomingCallCubit? incomingCallCubit;
  final stream_chat.Channel? chatChannel;

  Timer? _callTimer;
  StreamSubscription<CallState>? _callStateSubscription;
  StreamSubscription<StreamCallEvent>? _callEventsSubscription;
  bool _callHistorySent = false;

  AudioCallCubit({
    required AudioCallParticipant participant,
    required String callId,
    required this.videoClient,
    required this.isOutgoing,
    this.existingCall,
    bool isVideoCall = false,
    bool isGroupCall = false,
    String? groupName,
    List<AudioCallParticipant> groupParticipants = const [],
    this.autoAccept = false,
    this.incomingCallCubit,
    int initialDurationSeconds = 0,
    this.chatChannel,
  }) : super(
         AudioCallState(
           participant: participant,
           callId: callId,
           phase: CallPhase.initial,
           isVideoCall: isVideoCall,
           isVideoOn: false,
           isGroupCall: isGroupCall,
           groupName: groupName,
           groupParticipants: groupParticipants,
           callDurationSeconds: initialDurationSeconds,
         ),
       );

  /// Safe emit that checks if cubit is closed
  void _safeEmit(AudioCallState newState) {
    if (!isClosed) {
      emit(newState);
    }
  }

  /// Initialize the call
  Future<void> initializeCall() async {
    _safeEmit(state.copyWith(phase: CallPhase.initializing));

    try {
      Call call;

      if (isOutgoing) {
        debugPrint("Call ID: ${state.callId}");

        // Outgoing call: create a new call
        call = videoClient.makeCall(
          callType: StreamCallType.defaultType(),
          id: state.callId,
        );

        final currentUserId = videoClient.currentUser.id;

        // Build member IDs list: for group calls use all participants, otherwise just the single participant
        final List<String> memberIds;
        if (state.isGroupCall && state.groupParticipants.isNotEmpty) {
          memberIds = state.groupParticipants.map((p) => p.id).toList();
        } else {
          memberIds = [state.participant.id];
        }

        // Create the call with ringing enabled and set the current user as host
        final result = await call.getOrCreate(
          memberIds: memberIds,
          ringing: true,
          members: [MemberRequest(userId: currentUserId, role: 'host')],
          custom: {
            if (chatChannel?.id != null) 'chatChannelId': chatChannel!.id!,
          },
        );

        if (isClosed) return;

        if (result.isSuccess) {
          debugPrint("Call created successfully, ringing recipient...");

          // Subscribe to call state changes to detect when callee accepts
          _subscribeToCallState(call);

          // Also subscribe to call events for ringing-specific events
          _subscribeToCallEvents(call);

          // Stay in outgoing phase - DO NOT call join() here!
          // For ringing calls, the caller should NOT call join() after getOrCreate().
          // The SDK handles the connection automatically when the callee accepts.
          // Calling join() here will block/hang indefinitely.
          _safeEmit(state.copyWith(phase: CallPhase.outgoing, call: call));

          debugPrint("Waiting for other party to accept...");
        } else {
          debugPrint('${result}');
          debugPrint('Failed to create call: ${result.getDataOrNull()}');
          _safeEmit(
            state.copyWith(
              phase: CallPhase.error,
              errorMessage: 'Failed to create call',
            ),
          );
        }
      } else {
        // Incoming call: use existing call from SDK or get it
        if (existingCall != null) {
          call = existingCall!;
          debugPrint('Using existing incoming call: ${call.id}');
        } else {
          debugPrint("Fallback: try to get the call from SDK");

          call = videoClient.makeCall(
            callType: StreamCallType.defaultType(),
            id: state.callId,
          );
          // For incoming calls, we need to get the call info without creating
          await call.get();
        }

        if (isClosed) return;

        // Subscribe to state changes and call events for incoming calls too
        _subscribeToCallState(call);
        _subscribeToCallEvents(call);

        _safeEmit(state.copyWith(phase: CallPhase.incoming, call: call));

        // Auto-accept if requested (e.g. when accepting from in-chat banner)
        if (autoAccept) {
          // Check if the call is already connected (re-entering from active call banner)
          final currentStatus = call.state.value.status;
          if (currentStatus.isConnected) {
            debugPrint('Call already connected, resuming active state');
            _safeEmit(state.copyWith(phase: CallPhase.active, call: call));
            _startCallTimer();
            _notifyActiveCall();
            return;
          }
          await acceptCall();
        }
      }
    } catch (e) {
      debugPrint('Error initializing call: $e');
      _safeEmit(
        state.copyWith(
          phase: CallPhase.error,
          errorMessage: 'Failed to initialize call: $e',
        ),
      );
    }
  }

  /// Subscribe to call state changes
  void _subscribeToCallState(Call call) {
    _callStateSubscription?.cancel();
    _callStateSubscription = call.state.valueStream.listen((callState) {
      debugPrint("AudioCallCubit: Call State: ${callState.status}");
      _handleCallStateChange(callState);
    });
  }

  /// Subscribe to call events (for ringing calls)
  void _subscribeToCallEvents(Call call) {
    _callEventsSubscription?.cancel();
    _callEventsSubscription = call.callEvents.asStream().listen((event) {
      debugPrint("Call Event: ${event.runtimeType}");
      _handleCallEvent(event);
    });
  }

  /// Handle call events from Stream Video SDK
  void _handleCallEvent(StreamCallEvent event) {
    if (isClosed) return;

    debugPrint('Call event received: ${event.runtimeType}');

    if (event is StreamCallAcceptedEvent) {
      // Callee accepted the call - now we need to join
      debugPrint('Call accepted by recipient, joining call...');
      _joinCallAfterAccepted();
    } else if (event is StreamCallRejectedEvent) {
      // Callee rejected the call
      debugPrint('Call rejected by recipient');
      _handleCallEnded();
    } else if (event is StreamCallEndedEvent) {
      // Call ended
      debugPrint('Call ended event received');
      _handleCallEnded();
    }
  }

  /// Join the call after callee accepts (for outgoing ringing calls)
  Future<void> _joinCallAfterAccepted() async {
    if (state.call == null || isClosed) return;

    try {
      _safeEmit(state.copyWith(phase: CallPhase.connecting));

      final connectOptions = CallConnectOptions(
        microphone: TrackOption.enabled(),
        camera: TrackOption.disabled(),
      );

      await state.call!.join(connectOptions: connectOptions);

      if (isClosed) return;

      debugPrint('Caller joined after acceptance');

      // Check current status
      final currentStatus = state.call!.state.value.status;
      if (currentStatus.isConnected && state.phase != CallPhase.active) {
        _safeEmit(state.copyWith(phase: CallPhase.active));
        _startCallTimer();
        _notifyActiveCall();
      }
    } catch (e) {
      debugPrint('Error joining call after acceptance: $e');
      _safeEmit(
        state.copyWith(
          phase: CallPhase.error,
          errorMessage: 'Failed to join call: $e',
        ),
      );
    }
  }

  /// Handle call state changes from Stream Video SDK
  void _handleCallStateChange(CallState callState) {
    if (isClosed) return;

    final status = callState.status;

    log('Call status changed: $status');

    if (status.isConnected) {
      // Call is connected - transition to active state
      if (state.phase != CallPhase.active) {
        _safeEmit(state.copyWith(phase: CallPhase.active));
        _startCallTimer();
        _notifyActiveCall();
      }
    } else if (status.isDisconnected) {
      // Call disconnected - end the call
      _handleCallEnded();
    } else if (status.isReconnecting) {
      // Reconnecting - could show UI indicator
      log('Call reconnecting...');
    }

    // Update participant count if needed
    final participants = callState.callParticipants;
    log('Participants count: ${participants.length}');
  }

  /// Accept an incoming call
  Future<void> acceptCall() async {
    if (state.call == null || isClosed) return;

    try {
      _safeEmit(state.copyWith(phase: CallPhase.connecting));

      // Accept the incoming call
      await state.call!.accept();

      // Join the call with camera off — user can toggle it on during the call
      final connectOptions = CallConnectOptions(
        microphone: TrackOption.enabled(),
        camera: TrackOption.disabled(),
      );
      await state.call!.join(connectOptions: connectOptions);

      if (isClosed) return;

      log('Call accepted and joined');

      // Check if call is already connected after join completes
      // This handles cases where the state change event was missed
      final currentStatus = state.call!.state.value.status;
      log('Current call status after join: $currentStatus');

      if (currentStatus.isConnected && state.phase != CallPhase.active) {
        log('Call already connected, transitioning to active');
        _safeEmit(state.copyWith(phase: CallPhase.active));
        _startCallTimer();
        _notifyActiveCall();
      }
    } catch (e) {
      debugPrint('Error accepting call: $e');
      _safeEmit(
        state.copyWith(
          phase: CallPhase.error,
          errorMessage: 'Failed to accept call: $e',
        ),
      );
    }
  }

  /// End or decline the call
  Future<void> endCall() async {
    _stopCallTimer();
    incomingCallCubit?.clearIncomingCall();
    incomingCallCubit?.clearActiveCall();

    // Send call history message for completed calls
    if (state.callDurationSeconds > 0) {
      _sendCallHistoryMessage(status: 'completed');
    }

    try {
      // Stop screen share foreground service if active
      if (state.isScreenSharing &&
          CurrentPlatform.isAndroid &&
          state.call != null) {
        await StreamBackgroundService().stopScreenSharingNotificationService(
          state.call!.callCid.value,
        );
      }
      if (state.call != null) {
        // Leave the call
        await state.call!.leave();
      }
      _safeEmit(state.copyWith(phase: CallPhase.ended));
      log('Call ended');
    } catch (e) {
      debugPrint('Error ending call: $e');
      // Still mark as ended even if there's an error
      _safeEmit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Reject the call (for incoming calls)
  Future<void> rejectCall() async {
    incomingCallCubit?.clearIncomingCall();
    try {
      if (state.call != null) {
        await state.call!.reject(reason: CallRejectReason.decline());
      }
      _safeEmit(state.copyWith(phase: CallPhase.ended));
      log('Call rejected');
    } catch (e) {
      debugPrint('Error rejecting call: $e');
      _safeEmit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Cancel outgoing call
  Future<void> cancelCall() async {
    _sendCallHistoryMessage(status: 'no_answer');
    try {
      if (state.call != null) {
        await state.call!.reject(reason: CallRejectReason.cancel());
        await state.call!.leave();
      }
      _safeEmit(state.copyWith(phase: CallPhase.ended));
      log('Call cancelled');
    } catch (e) {
      debugPrint('Error cancelling call: $e');
      _safeEmit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Handle call ended event
  void _handleCallEnded() {
    _stopCallTimer();
    incomingCallCubit?.clearActiveCall();

    // Send call history based on whether the call was active
    if (state.callDurationSeconds > 0) {
      _sendCallHistoryMessage(status: 'completed');
    } else if (state.phase == CallPhase.outgoing) {
      _sendCallHistoryMessage(status: 'no_answer');
    } else if (!isOutgoing && state.phase != CallPhase.active) {
      _sendCallHistoryMessage(status: 'missed');
    }

    if (state.phase != CallPhase.ended) {
      _safeEmit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Toggle microphone mute state
  Future<void> toggleMute() async {
    if (state.call == null || isClosed) return;

    try {
      final newMuteState = !state.isMuted;
      await state.call!.setMicrophoneEnabled(enabled: !newMuteState);
      _safeEmit(state.copyWith(isMuted: newMuteState));
      log('Mute toggled: $newMuteState');
    } catch (e) {
      debugPrint('Error toggling mute: $e');
    }
  }

  /// Toggle speaker state
  Future<void> toggleSpeaker() async {
    if (isClosed) return;

    try {
      final newSpeakerState = !state.isSpeakerOn;

      // Toggle speaker using RtcMediaDevice
      final result = await RtcMediaDeviceNotifier.instance.audioOutputs();
      final audioOutputs = result.getDataOrNull();

      if (audioOutputs != null && audioOutputs.isNotEmpty) {
        // Find speaker or earpiece based on current state
        RtcMediaDevice? targetDevice;

        if (newSpeakerState) {
          // Looking for speaker
          for (final device in audioOutputs) {
            if (device.label.toLowerCase().contains('speaker')) {
              targetDevice = device;
              break;
            }
          }
        } else {
          // Looking for earpiece/receiver
          for (final device in audioOutputs) {
            if (!device.label.toLowerCase().contains('speaker')) {
              targetDevice = device;
              break;
            }
          }
        }

        if (targetDevice != null) {
          await state.call?.setAudioOutputDevice(targetDevice);
        }
      }

      _safeEmit(state.copyWith(isSpeakerOn: newSpeakerState));
      log('Speaker toggled: $newSpeakerState');
    } catch (e) {
      debugPrint('Error toggling speaker: $e');
      // Still toggle the UI state
      _safeEmit(state.copyWith(isSpeakerOn: !state.isSpeakerOn));
    }
  }

  /// Toggle video state
  Future<void> toggleVideo() async {
    if (state.call == null || isClosed) return;

    try {
      final newVideoState = !state.isVideoOn;
      await state.call!.setCameraEnabled(enabled: newVideoState);
      _safeEmit(state.copyWith(isVideoOn: newVideoState));
      log('Video toggled: $newVideoState');
    } catch (e) {
      debugPrint('Error toggling video: $e');
    }
  }

  /// Send a rejoin request custom event to a user who left the group call
  Future<void> sendRejoinRequest({required String toUserId}) async {
    if (state.call == null || isClosed) return;

    try {
      final currentUserId = videoClient.currentUser.id;
      final callerName = state.participant.name;
      final isVideoCall = state.isVideoCall;
      final groupName = state.groupName ?? 'Group Call';

      await state.call!.sendCustomEvent(
        eventType: 'rejoin_request',
        custom: {
          'callId': state.call!.id,
          'callType': 'default',
          'fromUserId': currentUserId,
          'fromUserName': callerName,
          'toUserId': toUserId,
          'isVideoCall': isVideoCall,
          'groupName': groupName,
        },
      );

      log('Rejoin request sent to $toUserId');
    } catch (e) {
      debugPrint('Error sending rejoin request: $e');
    }
  }

  /// Toggle screen sharing
  Future<void> toggleScreenShare() async {
    if (state.call == null || isClosed) return;

    try {
      if (state.isScreenSharing) {
        // Stop screen sharing
        await state.call!.setScreenShareEnabled(enabled: false);
        if (CurrentPlatform.isAndroid) {
          await StreamBackgroundService().stopScreenSharingNotificationService(
            state.call!.callCid.value,
          );
        }
        _safeEmit(state.copyWith(isScreenSharing: false));
        log('Screen share stopped');
      } else {
        // Start screen sharing
        if (CurrentPlatform.isAndroid) {
          // Request permission (required on Android 14+)
          final granted = await state.call!.requestScreenSharePermission();
          if (!granted) {
            log('Screen share permission denied');
            return;
          }
          // Start the foreground service before enabling screen share
          await StreamBackgroundService().startScreenSharingNotificationService(
            state.call!,
          );
        }

        final result = await state.call!.setScreenShareEnabled(enabled: true);

        if (result.isFailure) {
          // Clean up foreground service if screen share failed
          if (CurrentPlatform.isAndroid) {
            await StreamBackgroundService()
                .stopScreenSharingNotificationService(
                  state.call!.callCid.value,
                );
          }
          log(
            'Screen share failed: ${result.fold(success: (_) => '', failure: (e) => e)}',
          );
          return;
        }

        _safeEmit(state.copyWith(isScreenSharing: true));
        log('Screen share started');
      }
    } catch (e) {
      debugPrint('Error toggling screen share: $e');
      // Clean up foreground service on error
      if (CurrentPlatform.isAndroid) {
        await StreamBackgroundService().stopScreenSharingNotificationService(
          state.call!.callCid.value,
        );
      }
    }
  }

  /// Flip between front and back camera
  Future<void> flipCamera() async {
    if (state.call == null || isClosed) return;

    try {
      await state.call!.flipCamera();
      _safeEmit(state.copyWith(isCameraFlipped: !state.isCameraFlipped));
      log('Camera flipped: ${!state.isCameraFlipped}');
    } catch (e) {
      debugPrint('Error flipping camera: $e');
    }
  }

  /// Send a call history message to the chat channel
  void _sendCallHistoryMessage({required String status}) {
    if (chatChannel == null || _callHistorySent) return;
    _callHistorySent = true;

    chatChannel!.sendMessage(
      stream_chat.Message(
        extraData: {
          'custom': {
            'callType': state.isVideoCall ? 'video' : 'audio',
            'callStatus': status,
            if (state.callDurationSeconds > 0)
              'durationSeconds': state.callDurationSeconds,
          },
        },
      ),
    );
  }

  /// Notify the global IncomingCallCubit that a call is active
  void _notifyActiveCall() {
    if (state.call == null) return;
    incomingCallCubit?.setActiveCall(
      call: state.call!,
      participant: state.participant,
      callId: state.callId,
      initialDurationSeconds: state.callDurationSeconds,
      isGroup: state.isGroupCall,
      groupName: state.groupName,
    );
  }

  /// Start the call duration timer
  void _startCallTimer() {
    if (isClosed) return;
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      _safeEmit(
        state.copyWith(callDurationSeconds: state.callDurationSeconds + 1),
      );
    });
  }

  /// Stop the call duration timer
  void _stopCallTimer() {
    _callTimer?.cancel();
    _callTimer = null;
  }

  @override
  Future<void> close() {
    _stopCallTimer();
    _callStateSubscription?.cancel();
    _callEventsSubscription?.cancel();
    return super.close();
  }
}
