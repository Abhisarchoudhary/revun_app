import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:revun/app_pages/chat/widgets/video_call/video_call_screen.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/platform_helper.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'incoming_call_state.dart';

class IncomingCallCubit extends Cubit<IncomingCallState> {
  StreamSubscription<Call?>? _incomingCallSubscription;
  Timer? _activeCallTimer;
  StreamSubscription<CallState>? _activeCallSubscription;

  IncomingCallCubit() : super(const IncomingCallState.none());

  /// Start listening for incoming calls from StreamVideo
  void startListening(StreamVideo videoClient) {
    if (isIosSimulator) {
      log(
        'IncomingCallCubit: Skipped on iOS simulator '
        '(StreamWebRTC framework incompatible with x86_64 Rosetta sim).',
      );
      return;
    }
    _incomingCallSubscription?.cancel();
    _incomingCallSubscription = videoClient.state.incomingCall.listen(
      _handleIncomingCall,
    );
    log('IncomingCallCubit: Started listening for incoming calls');
  }

  void _handleIncomingCall(Call? call) {
    if (call == null) {
      // Only clear incoming call fields, preserve active call state
      emit(
        IncomingCallState(
          activeCall: state.activeCall,
          activeCallParticipant: state.activeCallParticipant,
          activeCallDurationSeconds: state.activeCallDurationSeconds,
          isActiveCallGroup: state.isActiveCallGroup,
          activeCallGroupName: state.activeCallGroupName,
          activeCallId: state.activeCallId,
        ),
      );
      return;
    }

    final callState = call.state.value;
    final caller = _extractCaller(callState);

    emit(state.copyWith(call: call, caller: caller));
  }

  /// Extract caller info from call state
  AudioCallParticipant _extractCaller(CallState callState) {
    String? currentUserId;
    try {
      currentUserId = StreamVideo.instance.currentUser.id;
    } catch (_) {}

    // Try createdByUser first
    final createdBy = callState.createdByUser;
    if (createdBy.id.isNotEmpty && createdBy.id != currentUserId) {
      return AudioCallParticipant(
        id: createdBy.id,
        name: createdBy.name.isNotEmpty ? createdBy.name : createdBy.id,
        avatarUrl: createdBy.image,
      );
    }

    // Try participants
    for (final p in callState.callParticipants) {
      if (p.userId != currentUserId) {
        return AudioCallParticipant(
          id: p.userId,
          name: p.name.isNotEmpty ? p.name : p.userId,
          avatarUrl: p.image,
        );
      }
    }

    // Fallback to members
    for (final m in callState.callMembers) {
      if (m.userId != currentUserId) {
        return AudioCallParticipant(
          id: m.userId,
          name: m.name.isNotEmpty ? m.name : m.userId,
          avatarUrl: m.image,
        );
      }
    }

    return const AudioCallParticipant(id: 'unknown', name: 'Unknown Caller');
  }

  /// Accept the incoming call and navigate to VideoCallScreen
  void acceptCall({ValueChanged<String>? onDeclineWithMessage}) {
    final call = state.call;
    final caller = state.caller;
    if (call == null || caller == null) return;

    // Clear incoming call state, preserve active call state
    emit(
      IncomingCallState(
        activeCall: state.activeCall,
        activeCallParticipant: state.activeCallParticipant,
        activeCallDurationSeconds: state.activeCallDurationSeconds,
        isActiveCallGroup: state.isActiveCallGroup,
        activeCallGroupName: state.activeCallGroupName,
        activeCallId: state.activeCallId,
      ),
    );

    final context = NavigationService.context;
    if (context == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => VideoCallScreen(
              participant: caller,
              isOutgoing: false,
              videoClient: StreamVideo.instance,
              callId: call.id,
              existingCall: call,
              autoAccept: true,
              onDeclineWithMessage: onDeclineWithMessage,
            ),
      ),
    );
  }

  /// Reject the incoming call
  Future<void> rejectCall() async {
    final call = state.call;
    if (call == null) return;

    // Clear incoming call state, preserve active call state
    emit(
      IncomingCallState(
        activeCall: state.activeCall,
        activeCallParticipant: state.activeCallParticipant,
        activeCallDurationSeconds: state.activeCallDurationSeconds,
        isActiveCallGroup: state.isActiveCallGroup,
        activeCallGroupName: state.activeCallGroupName,
        activeCallId: state.activeCallId,
      ),
    );

    try {
      await call.reject(reason: CallRejectReason.decline());
      log('IncomingCallCubit: Call rejected');
    } catch (e) {
      log('IncomingCallCubit: Error rejecting call: $e');
    }
  }

  /// Set the active call when AudioCallCubit transitions to active
  void setActiveCall({
    required Call call,
    required AudioCallParticipant participant,
    required String callId,
    int initialDurationSeconds = 0,
    bool isGroup = false,
    String? groupName,
  }) {
    _activeCallTimer?.cancel();
    _activeCallSubscription?.cancel();

    emit(
      state.copyWith(
        activeCall: call,
        activeCallParticipant: participant,
        activeCallId: callId,
        activeCallDurationSeconds: initialDurationSeconds,
        isActiveCallGroup: isGroup,
        activeCallGroupName: groupName,
      ),
    );

    // Start the banner timer
    _activeCallTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      emit(
        state.copyWith(
          activeCallDurationSeconds: state.activeCallDurationSeconds + 1,
        ),
      );
    });

    // Monitor call state for remote hangup
    _activeCallSubscription = call.state.valueStream.listen((callState) {
      if (callState.status.isDisconnected) {
        clearActiveCall();
      }
    });

    log('IncomingCallCubit: Active call set: ${call.id}');
  }

  /// Clear the incoming call state while preserving active call state
  void clearIncomingCall() {
    emit(
      IncomingCallState(
        activeCall: state.activeCall,
        activeCallParticipant: state.activeCallParticipant,
        activeCallDurationSeconds: state.activeCallDurationSeconds,
        isActiveCallGroup: state.isActiveCallGroup,
        activeCallGroupName: state.activeCallGroupName,
        activeCallId: state.activeCallId,
      ),
    );
  }

  /// Clear the active call (when call ends)
  void clearActiveCall() {
    _activeCallTimer?.cancel();
    _activeCallTimer = null;
    _activeCallSubscription?.cancel();
    _activeCallSubscription = null;
    emit(state.copyWith(clearActiveCall: true));
    log('IncomingCallCubit: Active call cleared');
  }

  /// Manually clear the incoming call state
  void clear() {
    emit(const IncomingCallState.none());
  }

  @override
  Future<void> close() {
    _incomingCallSubscription?.cancel();
    _activeCallTimer?.cancel();
    _activeCallSubscription?.cancel();
    return super.close();
  }
}
