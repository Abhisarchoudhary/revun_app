import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/voice_service.dart';
import 'package:rypm_app/app_pages/chat/cubit/twilio_voice/twilio_voice_state.dart';
import 'package:twilio_voice/twilio_voice.dart';

class TwilioVoiceCubit extends Cubit<TwilioVoiceState> {
  Timer? _heartbeatTimer;
  Timer? _callDurationTimer;
  StreamSubscription? _callEventsSubscription;

  TwilioVoiceCubit() : super(const TwilioVoiceState());

  void _safeEmit(TwilioVoiceState newState) {
    if (!isClosed) emit(newState);
  }

  /// Initialize Twilio Voice device: fetch token, register, start heartbeat
  Future<void> initialize() async {
    _safeEmit(state.copyWith(deviceStatus: TwilioDeviceStatus.initializing));

    try {
      final tokenResponse = await VoiceService.getVoiceToken();
      if (tokenResponse == null) {
        _safeEmit(
          state.copyWith(
            deviceStatus: TwilioDeviceStatus.error,
            errorMessage: 'Failed to fetch voice token',
          ),
        );
        return;
      }

      final accessToken =
          tokenResponse['data']?['token'] ?? tokenResponse['token'];
      if (accessToken == null) {
        _safeEmit(
          state.copyWith(
            deviceStatus: TwilioDeviceStatus.error,
            errorMessage: 'No token in response',
          ),
        );
        return;
      }

      // Set tokens on TwilioVoice
      await TwilioVoice.instance.setTokens(accessToken: accessToken);

      // Listen for call events
      _callEventsSubscription?.cancel();
      _callEventsSubscription = TwilioVoice.instance.callEventsListener.listen(
        _handleCallEvent,
      );

      _safeEmit(state.copyWith(deviceStatus: TwilioDeviceStatus.registered));

      // Start heartbeat (every 5 minutes)
      _heartbeatTimer?.cancel();
      _heartbeatTimer = Timer.periodic(
        const Duration(minutes: 5),
        (_) => VoiceService.sendHeartbeat(),
      );

      debugPrint('[TwilioVoice] Device registered and ready');
    } catch (e) {
      log('[TwilioVoice] Init error: $e');
      _safeEmit(
        state.copyWith(
          deviceStatus: TwilioDeviceStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Handle call events from the Twilio SDK
  void _handleCallEvent(CallEvent event) {
    debugPrint('[TwilioVoice] Call event: $event');

    switch (event) {
      case CallEvent.incoming:
        final activeCall = TwilioVoice.instance.call.activeCall;
        _safeEmit(
          state.copyWith(
            hasIncomingCall: true,
            incomingCallerNumber: activeCall?.from ?? 'Unknown',
            callStatus: TwilioCallStatus.idle,
          ),
        );
        break;

      case CallEvent.ringing:
        _safeEmit(state.copyWith(callStatus: TwilioCallStatus.ringing));
        break;

      case CallEvent.answer:
      case CallEvent.connected:
        _safeEmit(
          state.copyWith(
            callStatus: TwilioCallStatus.connected,
            hasIncomingCall: false,
          ),
        );
        _startDurationTimer();
        break;

      case CallEvent.callEnded:
        _stopDurationTimer();
        _safeEmit(
          state.copyWith(
            callStatus: TwilioCallStatus.disconnected,
            hasIncomingCall: false,
            isMuted: false,
            isSpeakerOn: false,
          ),
        );
        // Reset to idle after brief display
        Future.delayed(const Duration(milliseconds: 1500), () {
          _safeEmit(
            state.copyWith(
              callStatus: TwilioCallStatus.idle,
              callingNumber: '',
              callDurationSeconds: 0,
            ),
          );
        });
        break;

      case CallEvent.declined:
      case CallEvent.missedCall:
        _stopDurationTimer();
        _safeEmit(
          state.copyWith(
            callStatus: TwilioCallStatus.idle,
            hasIncomingCall: false,
            callingNumber: '',
            callDurationSeconds: 0,
            isMuted: false,
            isSpeakerOn: false,
          ),
        );
        break;

      case CallEvent.mute:
        _safeEmit(state.copyWith(isMuted: true));
        break;

      case CallEvent.unmute:
        _safeEmit(state.copyWith(isMuted: false));
        break;

      case CallEvent.speakerOn:
        _safeEmit(state.copyWith(isSpeakerOn: true));
        break;

      case CallEvent.speakerOff:
        _safeEmit(state.copyWith(isSpeakerOn: false));
        break;

      case CallEvent.reconnecting:
        _safeEmit(state.copyWith(callStatus: TwilioCallStatus.connecting));
        break;

      case CallEvent.reconnected:
        _safeEmit(state.copyWith(callStatus: TwilioCallStatus.connected));
        break;

      default:
        break;
    }
  }

  /// Make an outgoing call
  Future<bool> makeCall(String phoneNumber) async {
    debugPrint("${!state.isDeviceReady}");

    // if (!state.isDeviceReady) {
    //   _safeEmit(
    //     state.copyWith(errorMessage: 'Voice device not ready. Please wait.'),
    //   );
    //   return false;
    // }

    // if (state.isOnCall) {
    //   _safeEmit(state.copyWith(errorMessage: 'Already on a call'));
    //   return false;
    // }

    try {
      // Pre-check: verify user has an assigned Twilio number
      final assignedNumber = await VoiceService.getMyNumber();

      if (assignedNumber == null) {
        _safeEmit(
          state.copyWith(
            errorMessage: 'No Twilio number assigned to your account.',
          ),
        );
        return false;
      }

      _safeEmit(
        state.copyWith(
          callingNumber: phoneNumber,
          callStatus: TwilioCallStatus.connecting,
          assignedPhoneNumber: assignedNumber,
        ),
      );

      final placed = await TwilioVoice.instance.call.place(
        to: phoneNumber,
        from: assignedNumber,
      );

      if (placed != true) {
        _safeEmit(
          state.copyWith(
            callStatus: TwilioCallStatus.idle,
            callingNumber: '',
            errorMessage: 'Failed to place call',
          ),
        );
        return false;
      }

      return true;
    } catch (e) {
      log('[TwilioVoice] Make call error: $e');
      _safeEmit(
        state.copyWith(
          callStatus: TwilioCallStatus.idle,
          callingNumber: '',
          errorMessage: 'Call failed: $e',
        ),
      );
      return false;
    }
  }

  /// Hang up the current call
  void hangup() {
    TwilioVoice.instance.call.hangUp();
  }

  /// Accept an incoming call
  void acceptCall() {
    TwilioVoice.instance.call.answer();
    final activeCall = TwilioVoice.instance.call.activeCall;
    _safeEmit(
      state.copyWith(
        hasIncomingCall: false,
        callingNumber: activeCall?.from ?? state.incomingCallerNumber,
        callStatus: TwilioCallStatus.connected,
      ),
    );
    _startDurationTimer();
  }

  /// Reject an incoming call
  void rejectCall() {
    TwilioVoice.instance.call.hangUp();
    _safeEmit(state.copyWith(hasIncomingCall: false, incomingCallerNumber: ''));
  }

  /// Toggle mute
  void toggleMute() {
    final newMuted = !state.isMuted;
    TwilioVoice.instance.call.toggleMute(newMuted);
  }

  /// Toggle speaker
  void toggleSpeaker() {
    final newSpeaker = !state.isSpeakerOn;
    TwilioVoice.instance.call.toggleSpeaker(newSpeaker);
  }

  /// Send DTMF digits during a call
  void sendDigits(String digits) {
    TwilioVoice.instance.call.sendDigits(digits);
  }

  void _startDurationTimer() {
    _stopDurationTimer();
    _callDurationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _safeEmit(
        state.copyWith(callDurationSeconds: state.callDurationSeconds + 1),
      );
    });
  }

  void _stopDurationTimer() {
    _callDurationTimer?.cancel();
    _callDurationTimer = null;
  }

  /// Clear any error message
  void clearError() {
    _safeEmit(state.copyWith(errorMessage: null));
  }

  @override
  Future<void> close() async {
    _stopDurationTimer();
    _heartbeatTimer?.cancel();
    _callEventsSubscription?.cancel();
    VoiceService.logout();
    return super.close();
  }
}
