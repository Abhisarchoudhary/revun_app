import 'package:equatable/equatable.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

class IncomingCallState extends Equatable {
  // Incoming call fields
  final Call? call;
  final AudioCallParticipant? caller;

  // Active call fields
  final Call? activeCall;
  final AudioCallParticipant? activeCallParticipant;
  final int activeCallDurationSeconds;
  final bool isActiveCallGroup;
  final String? activeCallGroupName;
  final String? activeCallId;

  const IncomingCallState({
    this.call,
    this.caller,
    this.activeCall,
    this.activeCallParticipant,
    this.activeCallDurationSeconds = 0,
    this.isActiveCallGroup = false,
    this.activeCallGroupName,
    this.activeCallId,
  });

  bool get hasIncomingCall => call != null;
  bool get hasActiveCall => activeCall != null;

  String get activeCallFormattedDuration {
    final minutes = activeCallDurationSeconds ~/ 60;
    final seconds = activeCallDurationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  IncomingCallState copyWith({
    Call? call,
    AudioCallParticipant? caller,
    Call? activeCall,
    AudioCallParticipant? activeCallParticipant,
    int? activeCallDurationSeconds,
    bool? isActiveCallGroup,
    String? activeCallGroupName,
    String? activeCallId,
    bool clearActiveCall = false,
  }) {
    return IncomingCallState(
      call: call ?? this.call,
      caller: caller ?? this.caller,
      activeCall: clearActiveCall ? null : (activeCall ?? this.activeCall),
      activeCallParticipant: clearActiveCall
          ? null
          : (activeCallParticipant ?? this.activeCallParticipant),
      activeCallDurationSeconds: clearActiveCall
          ? 0
          : (activeCallDurationSeconds ?? this.activeCallDurationSeconds),
      isActiveCallGroup: clearActiveCall
          ? false
          : (isActiveCallGroup ?? this.isActiveCallGroup),
      activeCallGroupName: clearActiveCall
          ? null
          : (activeCallGroupName ?? this.activeCallGroupName),
      activeCallId:
          clearActiveCall ? null : (activeCallId ?? this.activeCallId),
    );
  }

  const IncomingCallState.none()
      : call = null,
        caller = null,
        activeCall = null,
        activeCallParticipant = null,
        activeCallDurationSeconds = 0,
        isActiveCallGroup = false,
        activeCallGroupName = null,
        activeCallId = null;

  @override
  List<Object?> get props => [
        call?.id,
        caller,
        activeCall?.id,
        activeCallParticipant,
        activeCallDurationSeconds,
        isActiveCallGroup,
        activeCallGroupName,
        activeCallId,
      ];
}
