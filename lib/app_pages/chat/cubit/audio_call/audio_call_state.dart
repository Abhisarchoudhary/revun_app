import 'package:equatable/equatable.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

/// Enum representing the different phases of an audio call
enum CallPhase {
  /// Initial state before call is set up
  initial,

  /// Call is being initialized
  initializing,

  /// Caller is waiting for the receiver to pick up
  outgoing,

  /// Receiver sees incoming call
  incoming,

  /// Call is connecting after being accepted
  connecting,

  /// Call is active and connected
  active,

  /// Call has ended
  ended,

  /// Call failed with an error
  error,
}

/// Model containing information about a call participant
class AudioCallParticipant extends Equatable {
  final String id;
  final String name;
  final String? avatarUrl;

  const AudioCallParticipant({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [id, name, avatarUrl];
}

/// State class for audio/video call
class AudioCallState extends Equatable {
  final CallPhase phase;
  final AudioCallParticipant participant;
  final String callId;
  final Call? call;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isVideoOn;
  final bool isVideoCall;
  final bool isCameraFlipped;
  final bool isScreenSharing;
  final int callDurationSeconds;
  final String? errorMessage;

  /// Whether this is a group call (more than 2 participants)
  final bool isGroupCall;

  /// Display name for the group call (channel name)
  final String? groupName;

  /// All participants in the group call (used for outgoing group calls)
  final List<AudioCallParticipant> groupParticipants;

  const AudioCallState({
    this.phase = CallPhase.initial,
    required this.participant,
    required this.callId,
    this.call,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.isVideoOn = false,
    this.isVideoCall = false,
    this.isCameraFlipped = false,
    this.isScreenSharing = false,
    this.callDurationSeconds = 0,
    this.errorMessage,
    this.isGroupCall = false,
    this.groupName,
    this.groupParticipants = const [],
  });

  /// Whether the call is in an active/connected state
  bool get isActive => phase == CallPhase.active;

  /// Whether the call is loading/initializing
  bool get isLoading =>
      phase == CallPhase.initial ||
      phase == CallPhase.initializing ||
      phase == CallPhase.connecting;

  /// Whether the call has an error
  bool get hasError => phase == CallPhase.error && errorMessage != null;

  /// Formatted call duration string (MM:SS)
  String get formattedDuration {
    final minutes = callDurationSeconds ~/ 60;
    final remainingSeconds = callDurationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  AudioCallState copyWith({
    CallPhase? phase,
    AudioCallParticipant? participant,
    String? callId,
    Call? call,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isVideoOn,
    bool? isVideoCall,
    bool? isCameraFlipped,
    bool? isScreenSharing,
    int? callDurationSeconds,
    String? errorMessage,
    bool? isGroupCall,
    String? groupName,
    List<AudioCallParticipant>? groupParticipants,
  }) {
    return AudioCallState(
      phase: phase ?? this.phase,
      participant: participant ?? this.participant,
      callId: callId ?? this.callId,
      call: call ?? this.call,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isVideoOn: isVideoOn ?? this.isVideoOn,
      isVideoCall: isVideoCall ?? this.isVideoCall,
      isCameraFlipped: isCameraFlipped ?? this.isCameraFlipped,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
      callDurationSeconds: callDurationSeconds ?? this.callDurationSeconds,
      errorMessage: errorMessage,
      isGroupCall: isGroupCall ?? this.isGroupCall,
      groupName: groupName ?? this.groupName,
      groupParticipants: groupParticipants ?? this.groupParticipants,
    );
  }

  @override
  List<Object?> get props => [
    phase,
    participant,
    callId,
    call,
    isMuted,
    isSpeakerOn,
    isVideoOn,
    isVideoCall,
    isCameraFlipped,
    isScreenSharing,
    callDurationSeconds,
    errorMessage,
    isGroupCall,
    groupName,
    groupParticipants,
  ];
}
