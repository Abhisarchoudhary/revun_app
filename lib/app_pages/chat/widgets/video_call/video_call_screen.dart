import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_cubit.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:rypm_app/app_pages/chat/utils.dart';
import 'package:rypm_app/app_pages/chat/widgets/audio_call/audio_call_screen.dart'
    show showDeclineMessageDialog;
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

/// Video call screen that handles incoming, outgoing, and active video call states.
/// Reuses AudioCallCubit with isVideoCall: true for call lifecycle management.
class VideoCallScreen extends StatelessWidget {
  final AudioCallParticipant participant;
  final bool isOutgoing;
  final StreamVideo videoClient;
  final String callId;
  final Call? existingCall;
  final ValueChanged<String>? onDeclineWithMessage;

  const VideoCallScreen({
    super.key,
    required this.participant,
    required this.isOutgoing,
    required this.videoClient,
    required this.callId,
    this.existingCall,
    this.onDeclineWithMessage,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => AudioCallCubit(
            participant: participant,
            callId: callId,
            videoClient: videoClient,
            isOutgoing: isOutgoing,
            existingCall: existingCall,
            isVideoCall: true,
          )..initializeCall(),
      child: _VideoCallScreenBody(onDeclineWithMessage: onDeclineWithMessage),
    );
  }
}

class _VideoCallScreenBody extends StatelessWidget {
  final ValueChanged<String>? onDeclineWithMessage;

  const _VideoCallScreenBody({this.onDeclineWithMessage});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AudioCallCubit, AudioCallState>(
      listener: (context, state) {
        if (state.phase == CallPhase.ended) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        if (state.phase == CallPhase.initial ||
            state.phase == CallPhase.initializing) {
          return _buildLoadingScreen();
        }

        if (state.hasError) {
          return _buildErrorScreen(context, state.errorMessage!);
        }

        return Scaffold(
          body: SafeArea(
            child:
                state.phase == CallPhase.incoming
                    ? _IncomingVideoCallUI(
                      onDeclineWithMessage: onDeclineWithMessage,
                    )
                    : state.phase == CallPhase.active
                    ? const _ActiveVideoCallUI()
                    : const _OutgoingVideoCallUI(),
          ),
        );
      },
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String errorMessage) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AppColors.errorColor, size: 48.sp),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                errorMessage,
                style: AppTextStyleSU.regular14(Colors.white70),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
              ),
              child: Text(
                'Go Back',
                style: AppTextStyleSU.medium14(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// UI for incoming video calls
class _IncomingVideoCallUI extends StatelessWidget {
  final ValueChanged<String>? onDeclineWithMessage;

  const _IncomingVideoCallUI({this.onDeclineWithMessage});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AudioCallCubit>().state;
    final cubit = context.read<AudioCallCubit>();

    return Column(
      children: [
        const Spacer(flex: 2),
        Text(
          'Incoming video call',
          style: AppTextStyleSU.medium16(AppColors.textBlackColor),
        ),
        SizedBox(height: 24.h),
        _CallAvatar(
          name: state.participant.name,
          avatarUrl: state.participant.avatarUrl,
          size: 160,
        ),
        SizedBox(height: 24.h),
        Text(
          state.participant.name,
          style: AppTextStyleSU.bold24(AppColors.textBlackColor),
        ),
        const Spacer(flex: 3),
        // Decline with message
        GestureDetector(
          onTap: () async {
            final message = await showDeclineMessageDialog(context);
            if (message != null && context.mounted) {
              cubit.rejectCall();
              onDeclineWithMessage?.call(message);
              Navigator.of(context).pop();
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.backButtonBGColor,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.message_outlined,
                  color: Colors.black45,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Decline with a message',
                  style: AppTextStyleSU.medium14(Colors.black),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 32.h),
        // Accept / Reject buttons
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 48.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CallActionButton(
                onTap: cubit.endCall,
                icon: Icons.call_end_outlined,
                backgroundColor: AppColors.errorColor,
                iconColor: Colors.white,
                size: 80,
              ),
              _CallActionButton(
                onTap: cubit.acceptCall,
                icon: Icons.call_outlined,
                backgroundColor: AppColors.verifyColor,
                iconColor: Colors.white,
                size: 80,
              ),
            ],
          ),
        ),
        SizedBox(height: 48.h),
      ],
    );
  }
}

/// UI for outgoing video calls (ringing)
class _OutgoingVideoCallUI extends StatelessWidget {
  const _OutgoingVideoCallUI();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AudioCallCubit>().state;
    final cubit = context.read<AudioCallCubit>();
    final isConnecting = state.phase == CallPhase.connecting;

    return Column(
      children: [
        const Spacer(flex: 2),
        Text(
          isConnecting ? 'Connecting...' : 'Calling...',
          style: AppTextStyleSU.medium16(Colors.white70),
        ),
        SizedBox(height: 24.h),
        _CallAvatar(
          name: state.participant.name,
          avatarUrl: state.participant.avatarUrl,
          size: 180,
        ),
        SizedBox(height: 24.h),
        Text(
          state.participant.name,
          style: AppTextStyleSU.bold24(Colors.white),
        ),
        const Spacer(flex: 3),
        _CallActionButton(
          onTap: cubit.cancelCall,
          icon: Icons.call_end,
          backgroundColor: AppColors.errorColor,
          iconColor: Colors.white,
          size: 72,
        ),
        SizedBox(height: 48.h),
      ],
    );
  }
}

/// UI for active video calls with live video feeds
class _ActiveVideoCallUI extends StatelessWidget {
  const _ActiveVideoCallUI();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AudioCallCubit>().state;
    final cubit = context.read<AudioCallCubit>();
    final call = state.call;

    if (call == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Stack(
      children: [
        // Remote participant video (full screen)
        Positioned.fill(
          child: _RemoteVideoView(call: call, participant: state.participant),
        ),

        // Local video preview (picture-in-picture)
        if (state.isVideoOn)
          Positioned(
            top: 16.h,
            right: 16.w,
            child: _LocalVideoPreview(call: call),
          ),

        // Top bar with duration
        Positioned(
          top: 16.h,
          left: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: const BoxDecoration(
                    color: AppColors.errorColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  state.formattedDuration,
                  style: AppTextStyleSU.medium14(Colors.white),
                ),
              ],
            ),
          ),
        ),

        // Bottom controls
        Positioned(
          bottom: 32.h,
          left: 0,
          right: 0,
          child: _VideoCallControls(
            isMuted: state.isMuted,
            isSpeakerOn: state.isSpeakerOn,
            isVideoOn: state.isVideoOn,
            onMuteToggle: cubit.toggleMute,
            onSpeakerToggle: cubit.toggleSpeaker,
            onVideoToggle: cubit.toggleVideo,
            onFlipCamera: cubit.flipCamera,
            onEndCall: cubit.endCall,
          ),
        ),
      ],
    );
  }
}

/// Renders the remote participant's video or avatar fallback
class _RemoteVideoView extends StatelessWidget {
  final Call call;
  final AudioCallParticipant participant;

  const _RemoteVideoView({required this.call, required this.participant});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CallState>(
      stream: call.state.valueStream,
      initialData: call.state.value,
      builder: (context, snapshot) {
        final callState = snapshot.data;
        if (callState == null) {
          return _buildAvatarFallback();
        }

        // Find the remote participant
        final participants = callState.callParticipants;
        final remoteParticipant = participants
            .cast<CallParticipantState?>()
            .firstWhere((p) => p != null && !p.isLocal, orElse: () => null);

        if (remoteParticipant == null || !remoteParticipant.isVideoEnabled) {
          return _buildAvatarFallback();
        }

        return StreamVideoRenderer(
          call: call,
          participant: remoteParticipant,
          videoTrackType: SfuTrackType.video,
          videoFit: VideoFit.cover,
          placeholderBuilder: (_) => _buildAvatarFallback(),
        );
      },
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CallAvatar(
              name: participant.name,
              avatarUrl: participant.avatarUrl,
              size: 160,
            ),
            SizedBox(height: 16.h),
            Text(participant.name, style: AppTextStyleSU.bold20(Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// Floating local video preview (picture-in-picture)
class _LocalVideoPreview extends StatelessWidget {
  final Call call;

  const _LocalVideoPreview({required this.call});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CallState>(
      stream: call.state.valueStream,
      initialData: call.state.value,
      builder: (context, snapshot) {
        final callState = snapshot.data;
        if (callState == null) return const SizedBox.shrink();

        final localParticipant = callState.callParticipants
            .cast<CallParticipantState?>()
            .firstWhere((p) => p != null && p.isLocal, orElse: () => null);

        if (localParticipant == null) return const SizedBox.shrink();

        return Container(
          width: 120.w,
          height: 160.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white24, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: StreamVideoRenderer(
            call: call,
            participant: localParticipant,
            videoTrackType: SfuTrackType.video,
            videoFit: VideoFit.cover,
            placeholderBuilder:
                (_) => Container(
                  color: Colors.grey[800],
                  child: const Center(
                    child: Icon(Icons.person, color: Colors.white54, size: 40),
                  ),
                ),
          ),
        );
      },
    );
  }
}

/// Video call control buttons
class _VideoCallControls extends StatelessWidget {
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isVideoOn;
  final VoidCallback onMuteToggle;
  final VoidCallback onSpeakerToggle;
  final VoidCallback onVideoToggle;
  final VoidCallback onFlipCamera;
  final VoidCallback onEndCall;

  const _VideoCallControls({
    required this.isMuted,
    required this.isSpeakerOn,
    required this.isVideoOn,
    required this.onMuteToggle,
    required this.onSpeakerToggle,
    required this.onVideoToggle,
    required this.onFlipCamera,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: isSpeakerOn ? Icons.volume_up : Icons.volume_up_outlined,
            isActive: isSpeakerOn,
            onTap: onSpeakerToggle,
          ),
          _ControlButton(
            icon: isVideoOn ? Icons.videocam : Icons.videocam_off,
            isActive: isVideoOn,
            onTap: onVideoToggle,
          ),
          _ControlButton(
            icon: Icons.flip_camera_ios,
            isActive: false,
            onTap: onFlipCamera,
          ),
          _ControlButton(
            icon: isMuted ? Icons.mic_off : Icons.mic,
            isActive: isMuted,
            onTap: onMuteToggle,
          ),
          GestureDetector(
            onTap: onEndCall,
            child: Container(
              width: 56.r,
              height: 56.r,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.errorColor,
              ),
              child: Icon(Icons.call_end, color: Colors.white, size: 28.sp),
            ),
          ),
        ],
      ),
    );
  }
}

/// Control button for video call
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? Colors.white : Colors.white24,
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black : Colors.white,
          size: 24.sp,
        ),
      ),
    );
  }
}

/// Avatar for call screens (white theme for dark backgrounds)
class _CallAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final double size;

  const _CallAvatar({required this.name, this.avatarUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final initials = getInitials(name);

    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 4.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: (size / 2).r,
        backgroundColor: AppColors.secondaryText,
        backgroundImage:
            avatarUrl != null ? CachedNetworkImageProvider(avatarUrl!) : null,
        child:
            avatarUrl == null
                ? Text(
                  initials,
                  style: TextStyle(
                    fontSize: (size / 3).sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                )
                : null,
      ),
    );
  }
}

/// Call action button (accept/decline/end)
class _CallActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  const _CallActionButton({
    required this.onTap,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor,
        ),
        child: Icon(icon, color: iconColor, size: (size * 0.4).sp),
      ),
    );
  }
}
