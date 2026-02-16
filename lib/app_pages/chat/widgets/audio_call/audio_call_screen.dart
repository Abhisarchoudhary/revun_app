import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_cubit.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:rypm_app/app_pages/chat/utils.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

/// Audio call screen that handles incoming, outgoing, and active call states
/// Uses Stream Video SDK for real-time audio calling with Bloc state management
class AudioCallScreen extends StatelessWidget {
  /// The participant on the other end of the call
  final AudioCallParticipant participant;

  /// Whether this is an outgoing call (true) or incoming call (false)
  final bool isOutgoing;

  /// Stream Video client instance
  final StreamVideo videoClient;

  /// The call ID (channel ID can be used)
  final String callId;

  /// Existing call object (for incoming calls)
  final Call? existingCall;

  /// Callback when user declines with a message – receives the selected text
  final ValueChanged<String>? onDeclineWithMessage;

  /// Whether this is a group call
  final bool isGroupCall;

  /// Display name for group calls
  final String? groupName;

  /// All participants for group calls
  final List<AudioCallParticipant> groupParticipants;

  const AudioCallScreen({
    super.key,
    required this.participant,
    required this.isOutgoing,
    required this.videoClient,
    required this.callId,
    this.existingCall,
    this.onDeclineWithMessage,
    this.isGroupCall = false,
    this.groupName,
    this.groupParticipants = const [],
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
            isGroupCall: isGroupCall,
            groupName: groupName,
            groupParticipants: groupParticipants,
          )..initializeCall(),
      child: _AudioCallScreenBody(onDeclineWithMessage: onDeclineWithMessage),
    );
  }
}

class _AudioCallScreenBody extends StatelessWidget {
  final ValueChanged<String>? onDeclineWithMessage;

  const _AudioCallScreenBody({this.onDeclineWithMessage});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AudioCallCubit, AudioCallState>(
      listener: (context, state) {
        // Auto-pop when call ends
        if (state.phase == CallPhase.ended) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        // Show loading only for initial/initializing states
        if (state.phase == CallPhase.initial ||
            state.phase == CallPhase.initializing) {
          return _buildLoadingScreen();
        }

        if (state.hasError) {
          return _buildErrorScreen(context, state.errorMessage!);
        }

        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child:
                state.phase == CallPhase.incoming
                    ? _IncomingCallUI(
                      onDeclineWithMessage: onDeclineWithMessage,
                    )
                    : const _OutgoingOrActiveCallUI(),
          ),
        );
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primaryColor),
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String errorMessage) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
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

/// UI for incoming calls
class _IncomingCallUI extends StatelessWidget {
  final ValueChanged<String>? onDeclineWithMessage;

  const _IncomingCallUI({this.onDeclineWithMessage});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AudioCallCubit>().state;
    final cubit = context.read<AudioCallCubit>();

    final displayName =
        state.isGroupCall
            ? (state.groupName ?? 'Group Call')
            : state.participant.name;

    return Column(
      children: [
        const Spacer(flex: 2),
        // Incoming call text
        Text(
          state.isGroupCall
              ? 'Incoming group voice call'
              : 'Incoming voice call',
          style: AppTextStyleSU.medium16(AppColors.backButtonBGColor),
        ),
        SizedBox(height: 24.h),
        // Avatar
        _CallAvatar(
          name: displayName,
          avatarUrl: state.isGroupCall ? null : state.participant.avatarUrl,
          size: 160,
        ),
        SizedBox(height: 24.h),
        // Name
        Text(
          displayName,
          style: AppTextStyleSU.bold24(AppColors.backButtonBGColor),
        ),
        if (state.isGroupCall) ...[
          SizedBox(height: 8.h),
          Text(
            'from ${state.participant.name}',
            style: AppTextStyleSU.regular14(AppColors.backButtonBGColor),
          ),
        ],
        const Spacer(flex: 3),
        // Decline with message button
        _DeclineWithMessageButton(
          onTap: () async {
            final message = await showDeclineMessageDialog(context);
            if (message != null && context.mounted) {
              cubit.rejectCall();
              onDeclineWithMessage?.call(message);
              Navigator.of(context).pop();
            }
          },
        ),
        SizedBox(height: 32.h),
        // Accept/Decline buttons
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 48.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CallActionButton(
                onTap: cubit.endCall,
                icon: Icons.call_end,
                backgroundColor: AppColors.errorColor,
                iconColor: Colors.white,
                size: 80,
              ),
              _CallActionButton(
                onTap: cubit.acceptCall,
                icon: Icons.call,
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

/// UI for outgoing and active calls
class _OutgoingOrActiveCallUI extends StatelessWidget {
  const _OutgoingOrActiveCallUI();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AudioCallCubit>().state;
    final cubit = context.read<AudioCallCubit>();
    final isActive = state.isActive;
    final isConnecting = state.phase == CallPhase.connecting;
    final isOutgoing = state.phase == CallPhase.outgoing;

    final displayName =
        state.isGroupCall
            ? (state.groupName ?? 'Group Call')
            : state.participant.name;

    return Column(
      children: [
        // Top bar with participants icon (only in active state)
        if (isActive)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.people_outline,
                  color: AppColors.primaryColor,
                  size: 24.sp,
                ),
                if (state.isGroupCall && state.call != null) ...[
                  SizedBox(width: 4.w),
                  StreamBuilder<CallState>(
                    stream: state.call!.state.valueStream,
                    initialData: state.call!.state.value,
                    builder: (context, snapshot) {
                      final count = snapshot.data?.callParticipants.length ?? 0;
                      return Text(
                        '$count',
                        style: AppTextStyleSU.medium14(AppColors.primaryColor),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        const Spacer(flex: 2),
        // Call status / Duration
        if (isActive)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
                style: AppTextStyleSU.medium16(AppColors.primaryColor),
              ),
            ],
          )
        else if (isConnecting)
          Text(
            'Connecting...',
            style: AppTextStyleSU.medium16(AppColors.primaryColor),
          )
        else
          Text(
            'Calling...',
            style: AppTextStyleSU.medium16(AppColors.primaryColor),
          ),
        SizedBox(height: 24.h),
        // Avatar(s) - show group avatars for active group calls, single for 1-on-1
        if (state.isGroupCall && isActive && state.call != null)
          _GroupAudioAvatars(call: state.call!)
        else if (state.isGroupCall && state.groupParticipants.isNotEmpty)
          _GroupAvatarRow(participants: state.groupParticipants)
        else
          _CallAvatar(
            name: state.participant.name,
            avatarUrl: state.participant.avatarUrl,
            size: 180,
          ),
        SizedBox(height: 24.h),
        // Name
        Text(displayName, style: AppTextStyleSU.bold24(AppColors.primaryColor)),
        if (state.isGroupCall && isActive && state.call != null) ...[
          SizedBox(height: 8.h),
          StreamBuilder<CallState>(
            stream: state.call!.state.valueStream,
            initialData: state.call!.state.value,
            builder: (context, snapshot) {
              final count = snapshot.data?.callParticipants.length ?? 0;
              return Text(
                '$count participants',
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              );
            },
          ),
        ],
        const Spacer(flex: 3),
        // Call controls
        _CallControls(
          isMuted: state.isMuted,
          isSpeakerOn: state.isSpeakerOn,
          onMuteToggle: cubit.toggleMute,
          onSpeakerToggle: cubit.toggleSpeaker,
          onEndCall: isOutgoing ? cubit.cancelCall : cubit.endCall,
        ),
        SizedBox(height: 48.h),
      ],
    );
  }
}

/// Shows a row of participant avatars for outgoing group calls
class _GroupAvatarRow extends StatelessWidget {
  final List<AudioCallParticipant> participants;

  const _GroupAvatarRow({required this.participants});

  @override
  Widget build(BuildContext context) {
    final displayParticipants = participants.take(4).toList();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children:
          displayParticipants.map((p) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: _CallAvatar(
                name: p.name,
                avatarUrl: p.avatarUrl,
                size: 72,
              ),
            );
          }).toList(),
    );
  }
}

/// Shows avatars of active participants in a group audio call
class _GroupAudioAvatars extends StatelessWidget {
  final Call call;

  const _GroupAudioAvatars({required this.call});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CallState>(
      stream: call.state.valueStream,
      initialData: call.state.value,
      builder: (context, snapshot) {
        final callState = snapshot.data;
        if (callState == null) return const SizedBox.shrink();

        final remoteParticipants =
            callState.callParticipants
                .where((p) => !p.isLocal)
                .take(4)
                .toList();

        if (remoteParticipants.isEmpty) {
          return Icon(Icons.phone, color: AppColors.secondaryText, size: 48.sp);
        }

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 12.w,
          runSpacing: 12.h,
          children:
              remoteParticipants.map((p) {
                final name = p.name.isNotEmpty ? p.name : p.userId;
                final isMuted = !p.isAudioEnabled;

                return Stack(
                  children: [
                    _CallAvatar(
                      name: name,
                      avatarUrl: (p.image ?? '').isNotEmpty ? p.image : null,
                      size: 80,
                    ),
                    if (isMuted)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: const BoxDecoration(
                            color: AppColors.errorColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.mic_off,
                            color: Colors.white,
                            size: 12.sp,
                          ),
                        ),
                      ),
                  ],
                );
              }).toList(),
        );
      },
    );
  }
}

/// Avatar widget for call screens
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
        border: Border.all(color: AppColors.outlineBorderColor, width: 4.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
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

/// Decline with message button
class _DeclineWithMessageButton extends StatelessWidget {
  final VoidCallback onTap;

  const _DeclineWithMessageButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.searchFieldBGColor,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.message_outlined,
              color: AppColors.primaryColor,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'Decline with a message',
              style: AppTextStyleSU.medium14(AppColors.primaryColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// Call controls widget
class _CallControls extends StatelessWidget {
  final bool isMuted;
  final bool isSpeakerOn;
  final VoidCallback onMuteToggle;
  final VoidCallback onSpeakerToggle;
  final VoidCallback onEndCall;

  const _CallControls({
    required this.isMuted,
    required this.isSpeakerOn,
    required this.onMuteToggle,
    required this.onSpeakerToggle,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 48.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: isSpeakerOn ? Icons.volume_up : Icons.volume_up_outlined,
            isActive: isSpeakerOn,
            onTap: onSpeakerToggle,
          ),
          _CallActionButton(
            onTap: onEndCall,
            icon: Icons.call_end,
            backgroundColor: AppColors.errorColor,
            iconColor: Colors.white,
            size: 72,
          ),
          _ControlButton(
            icon: isMuted ? Icons.mic_off : Icons.mic_off_outlined,
            isActive: isMuted,
            onTap: onMuteToggle,
          ),
        ],
      ),
    );
  }
}

/// Control button widget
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
        width: 64.r,
        height: 64.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              isActive ? AppColors.primaryColor : AppColors.searchFieldBGColor,
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.white : AppColors.primaryColor,
          size: 28.sp,
        ),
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

/// Shows a bottom-sheet dialog for selecting a decline message.
/// Returns the selected/typed message, or null if the user dismissed it.
Future<String?> showDeclineMessageDialog(BuildContext context) {
  const presetMessages = [
    "I'll call you right back.",
    "Can't talk now. Call me later?",
    "I'm in a meeting.",
    "I'm busy right now.",
  ];

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
    ),
    isScrollControlled: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 24.w,
          right: 24.w,
          top: 24.h,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Select a message',
                style: AppTextStyleSU.bold18(AppColors.primaryColor),
              ),
            ),
            SizedBox(height: 16.h),
            for (final msg in presetMessages)
              InkWell(
                onTap: () => Navigator.of(ctx).pop(msg),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Text(
                    msg,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
              ),
            SizedBox(height: 4.h),
            InkWell(
              onTap: () async {
                final custom = await _showCustomMessageInput(ctx);
                if (custom != null && ctx.mounted) {
                  Navigator.of(ctx).pop(custom);
                }
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 20.sp,
                      color: AppColors.primaryColor,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'Write a custom message',
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<String?> _showCustomMessageInput(BuildContext context) {
  final controller = TextEditingController();

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
    ),
    isScrollControlled: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 24.w,
          right: 24.w,
          top: 24.h,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Write a message',
              style: AppTextStyleSU.bold18(AppColors.primaryColor),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.outlineBorderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final text = controller.text.trim();
                  if (text.isNotEmpty) {
                    Navigator.of(ctx).pop(text);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Send',
                  style: AppTextStyleSU.medium14(Colors.white),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
