import 'package:equatable/equatable.dart';

enum TwilioDeviceStatus { offline, initializing, registered, error }

enum TwilioCallStatus { idle, connecting, ringing, connected, disconnected }

class TwilioVoiceState extends Equatable {
  final TwilioDeviceStatus deviceStatus;
  final TwilioCallStatus callStatus;
  final String callingNumber;
  final bool isMuted;
  final bool isSpeakerOn;
  final int callDurationSeconds;
  final String? assignedPhoneNumber;
  final String? errorMessage;
  final bool hasIncomingCall;
  final String incomingCallerNumber;

  const TwilioVoiceState({
    this.deviceStatus = TwilioDeviceStatus.offline,
    this.callStatus = TwilioCallStatus.idle,
    this.callingNumber = '',
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.callDurationSeconds = 0,
    this.assignedPhoneNumber,
    this.errorMessage,
    this.hasIncomingCall = false,
    this.incomingCallerNumber = '',
  });

  bool get isOnCall => callStatus != TwilioCallStatus.idle;

  bool get isDeviceReady => deviceStatus == TwilioDeviceStatus.registered;

  String get formattedDuration {
    final minutes = callDurationSeconds ~/ 60;
    final seconds = callDurationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get statusLabel {
    switch (callStatus) {
      case TwilioCallStatus.connecting:
        return 'Connecting...';
      case TwilioCallStatus.ringing:
        return 'Ringing...';
      case TwilioCallStatus.connected:
        return formattedDuration;
      case TwilioCallStatus.disconnected:
        return 'Call Ended';
      case TwilioCallStatus.idle:
        return '';
    }
  }

  TwilioVoiceState copyWith({
    TwilioDeviceStatus? deviceStatus,
    TwilioCallStatus? callStatus,
    String? callingNumber,
    bool? isMuted,
    bool? isSpeakerOn,
    int? callDurationSeconds,
    String? assignedPhoneNumber,
    String? errorMessage,
    bool? hasIncomingCall,
    String? incomingCallerNumber,
  }) {
    return TwilioVoiceState(
      deviceStatus: deviceStatus ?? this.deviceStatus,
      callStatus: callStatus ?? this.callStatus,
      callingNumber: callingNumber ?? this.callingNumber,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      callDurationSeconds: callDurationSeconds ?? this.callDurationSeconds,
      assignedPhoneNumber: assignedPhoneNumber ?? this.assignedPhoneNumber,
      errorMessage: errorMessage,
      hasIncomingCall: hasIncomingCall ?? this.hasIncomingCall,
      incomingCallerNumber: incomingCallerNumber ?? this.incomingCallerNumber,
    );
  }

  @override
  List<Object?> get props => [
    deviceStatus,
    callStatus,
    callingNumber,
    isMuted,
    isSpeakerOn,
    callDurationSeconds,
    assignedPhoneNumber,
    errorMessage,
    hasIncomingCall,
    incomingCallerNumber,
  ];
}
