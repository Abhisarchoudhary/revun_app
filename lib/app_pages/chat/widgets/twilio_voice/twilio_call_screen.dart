import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/cubit/twilio_voice/twilio_voice_cubit.dart';
import 'package:revun/app_pages/chat/cubit/twilio_voice/twilio_voice_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class TwilioCallScreen extends StatelessWidget {
  const TwilioCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TwilioVoiceCubit, TwilioVoiceState>(
      listener: (context, state) {
        // Auto-pop when call ends and transitions back to idle
        if (state.callStatus == TwilioCallStatus.idle &&
            !state.hasIncomingCall) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.primaryColor,
          body: SafeArea(
            child: Column(
              children: [
                SizedBox(height: 60.h),
                _buildCallerInfo(context, state),
                const Spacer(),
                if (state.hasIncomingCall &&
                    state.callStatus == TwilioCallStatus.idle)
                  _buildIncomingActions(context)
                else if (state.callStatus != TwilioCallStatus.disconnected)
                  _buildActiveCallControls(context, state),
                SizedBox(height: 60.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCallerInfo(BuildContext context, TwilioVoiceState state) {
    final number =
        state.hasIncomingCall
            ? state.incomingCallerNumber
            : state.callingNumber;
    final statusText =
        state.hasIncomingCall
            ? AppLocalizations.of(context).twilioCallIncomingCall
            : state.statusLabel;

    return Column(
      children: [
        // Avatar circle
        Container(
          width: 80.r,
          height: 80.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.15),
          ),
          child: Icon(
            Icons.person,
            size: 40.r,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        SizedBox(height: 20.h),
        // Phone number
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Text(
            number.isNotEmpty
                ? number
                : AppLocalizations.of(context).twilioCallUnknown,
            style: AppTextStyleSU.semiBold24(Colors.white),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(height: 8.h),
        // Status
        Text(
          statusText,
          style: AppTextStyleSU.regular16(Colors.white.withValues(alpha: 0.7)),
        ),
      ],
    );
  }

  Widget _buildActiveCallControls(
    BuildContext context,
    TwilioVoiceState state,
  ) {
    final cubit = context.read<TwilioVoiceCubit>();
    final isConnected = state.callStatus == TwilioCallStatus.connected;

    return Column(
      children: [
        // Mute & Speaker toggles (only visible when connected)
        if (isConnected)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 60.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  icon: state.isMuted ? Icons.mic_off : Icons.mic,
                  label:
                      state.isMuted
                          ? AppLocalizations.of(context).twilioCallUnmute
                          : AppLocalizations.of(context).twilioCallMute,
                  isActive: state.isMuted,
                  onTap: cubit.toggleMute,
                ),
                _buildControlButton(
                  icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                  label: AppLocalizations.of(context).twilioCallSpeaker,
                  isActive: state.isSpeakerOn,
                  onTap: cubit.toggleSpeaker,
                ),
              ],
            ),
          ),
        if (isConnected) SizedBox(height: 40.h),
        // Hangup button
        GestureDetector(
          onTap: cubit.hangup,
          child: Container(
            width: 72.r,
            height: 72.r,
            decoration: const BoxDecoration(
              color: AppColors.errorColor,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.call_end, size: 32.r, color: Colors.white),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          AppLocalizations.of(context).twilioCallEndCall,
          style: AppTextStyleSU.regular14(Colors.white.withValues(alpha: 0.7)),
        ),
      ],
    );
  }

  Widget _buildIncomingActions(BuildContext context) {
    final cubit = context.read<TwilioVoiceCubit>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 60.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Reject
          Column(
            children: [
              GestureDetector(
                onTap: () {
                  cubit.rejectCall();
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 72.r,
                  height: 72.r,
                  decoration: const BoxDecoration(
                    color: AppColors.errorColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.call_end, size: 32.r, color: Colors.white),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                AppLocalizations.of(context).twilioCallDecline,
                style: AppTextStyleSU.regular14(
                  Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          // Accept
          Column(
            children: [
              GestureDetector(
                onTap: cubit.acceptCall,
                child: Container(
                  width: 72.r,
                  height: 72.r,
                  decoration: const BoxDecoration(
                    color: AppColors.verifyColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.call, size: 32.r, color: Colors.white),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                AppLocalizations.of(context).twilioCallAccept,
                style: AppTextStyleSU.regular14(
                  Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  isActive
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.15),
            ),
            child: Icon(
              icon,
              size: 24.r,
              color: isActive ? AppColors.primaryColor : Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: AppTextStyleSU.regular12(
              Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
