import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'audio_call_state.dart';

class AudioCallCubit extends Cubit<AudioCallState> {
  final StreamVideo videoClient;
  final bool isOutgoing;
  final Call? existingCall;

  Timer? _callTimer;
  StreamSubscription<CallState>? _callStateSubscription;

  AudioCallCubit({
    required AudioCallParticipant participant,
    required String callId,
    required this.videoClient,
    required this.isOutgoing,
    this.existingCall,
  }) : super(
         AudioCallState(
           participant: participant,
           callId: callId,
           phase: CallPhase.initial,
         ),
       );

  /// Initialize the call
  Future<void> initializeCall() async {
    final uuid = Uuid().v4();
    emit(
      state.copyWith(phase: CallPhase.initializing, callId: uuid.toString()),
    );

    try {
      Call call;

      if (isOutgoing) {
        // Random UUID Generator

        // Outgoing call: create a new call
        call = videoClient.makeCall(
          callType: StreamCallType.defaultType(),
          id: state.callId,
        );

        // Subscribe to call state changes BEFORE joining
        // to ensure we don't miss any state change events
        _subscribeToCallState(call);

        final currentUserId = videoClient.currentUser.id;

        // Create the call with ringing enabled
        await call.getOrCreate(
          memberIds: [currentUserId, state.participant.id],
          ringing: true,
          video: false, // Audio call only
        );

        debugPrint("Call created");

        // Join the call after creating
        await call.join();

        debugPrint("Joined call... Waiting for other party to accept");

        // Check if call is already connected (other party already accepted)
        final currentStatus = call.state.value.status;
        debugPrint('Outgoing call status after join: $currentStatus');

        if (currentStatus.isConnected) {
          debugPrint('Call already connected, transitioning to active');
          emit(state.copyWith(phase: CallPhase.active, call: call));
          _startCallTimer();
        } else {
          emit(state.copyWith(phase: CallPhase.outgoing, call: call));
        }
      } else {
        // Incoming call: use existing call from SDK or get it
        if (existingCall != null) {
          call = existingCall!;
          log('Using existing incoming call: ${call.id}');
        } else {
          // Fallback: try to get the call from SDK
          call = videoClient.makeCall(
            callType: StreamCallType.defaultType(),
            id: state.callId,
          );
          // For incoming calls, we need to get the call info without creating
          await call.get();
        }

        emit(state.copyWith(phase: CallPhase.incoming, call: call));
      }

      log('Call initialized: ${call.id}');
    } catch (e) {
      debugPrint('Error initializing call: $e');
      emit(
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
      debugPrint("Call State: ${callState.status}");
      _handleCallStateChange(callState);
    });
  }

  /// Handle call state changes from Stream Video SDK
  void _handleCallStateChange(CallState callState) {
    final status = callState.status;

    log('Call status changed: $status');

    if (status.isConnected) {
      // Call is connected - transition to active state
      if (state.phase != CallPhase.active) {
        emit(state.copyWith(phase: CallPhase.active));
        _startCallTimer();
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
    if (state.call == null) return;

    try {
      emit(state.copyWith(phase: CallPhase.connecting));

      // Accept the incoming call
      await state.call!.accept();

      // Join the call
      await state.call!.join();

      log('Call accepted and joined');

      // Check if call is already connected after join completes
      // This handles cases where the state change event was missed
      final currentStatus = state.call!.state.value.status;
      log('Current call status after join: $currentStatus');

      if (currentStatus.isConnected && state.phase != CallPhase.active) {
        log('Call already connected, transitioning to active');
        emit(state.copyWith(phase: CallPhase.active));
        _startCallTimer();
      }
    } catch (e) {
      debugPrint('Error accepting call: $e');
      emit(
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

    try {
      if (state.call != null) {
        // Leave the call
        await state.call!.leave();
      }
      emit(state.copyWith(phase: CallPhase.ended));
      log('Call ended');
    } catch (e) {
      debugPrint('Error ending call: $e');
      // Still mark as ended even if there's an error
      emit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Reject the call (for incoming calls)
  Future<void> rejectCall() async {
    try {
      if (state.call != null) {
        await state.call!.reject(reason: CallRejectReason.decline());
      }
      emit(state.copyWith(phase: CallPhase.ended));
      log('Call rejected');
    } catch (e) {
      debugPrint('Error rejecting call: $e');
      emit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Cancel outgoing call
  Future<void> cancelCall() async {
    try {
      if (state.call != null) {
        await state.call!.reject(reason: CallRejectReason.cancel());
        await state.call!.leave();
      }
      emit(state.copyWith(phase: CallPhase.ended));
      log('Call cancelled');
    } catch (e) {
      debugPrint('Error cancelling call: $e');
      emit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Handle call ended event
  void _handleCallEnded() {
    _stopCallTimer();
    if (state.phase != CallPhase.ended) {
      emit(state.copyWith(phase: CallPhase.ended));
    }
  }

  /// Toggle microphone mute state
  Future<void> toggleMute() async {
    if (state.call == null) return;

    try {
      final newMuteState = !state.isMuted;
      await state.call!.setMicrophoneEnabled(enabled: !newMuteState);
      emit(state.copyWith(isMuted: newMuteState));
      log('Mute toggled: $newMuteState');
    } catch (e) {
      debugPrint('Error toggling mute: $e');
    }
  }

  /// Toggle speaker state
  Future<void> toggleSpeaker() async {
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

      emit(state.copyWith(isSpeakerOn: newSpeakerState));
      log('Speaker toggled: $newSpeakerState');
    } catch (e) {
      debugPrint('Error toggling speaker: $e');
      // Still toggle the UI state
      emit(state.copyWith(isSpeakerOn: !state.isSpeakerOn));
    }
  }

  /// Toggle video state
  Future<void> toggleVideo() async {
    if (state.call == null) return;

    try {
      final newVideoState = !state.isVideoOn;
      await state.call!.setCameraEnabled(enabled: newVideoState);
      emit(state.copyWith(isVideoOn: newVideoState));
      log('Video toggled: $newVideoState');
    } catch (e) {
      debugPrint('Error toggling video: $e');
    }
  }

  /// Start the call duration timer
  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      emit(state.copyWith(callDurationSeconds: state.callDurationSeconds + 1));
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
    return super.close();
  }
}
