import 'dart:math';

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
/// Supports both 1-on-1 and group video calls with dynamic grid layout.
class VideoCallScreen extends StatelessWidget {
  final AudioCallParticipant participant;
  final bool isOutgoing;
  final StreamVideo videoClient;
  final String callId;
  final Call? existingCall;
  final ValueChanged<String>? onDeclineWithMessage;
  final bool isGroupCall;
  final String? groupName;
  final List<AudioCallParticipant> groupParticipants;

  const VideoCallScreen({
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
            isVideoCall: true,
            isGroupCall: isGroupCall,
            groupName: groupName,
            groupParticipants: groupParticipants,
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
          backgroundColor: const Color(0xFF111111),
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
      backgroundColor: Color(0xFF111111),
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String errorMessage) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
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

// ---------------------------------------------------------------------------
// Incoming / Outgoing UI (unchanged logic)
// ---------------------------------------------------------------------------

class _IncomingVideoCallUI extends StatelessWidget {
  final ValueChanged<String>? onDeclineWithMessage;

  const _IncomingVideoCallUI({this.onDeclineWithMessage});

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
        Text(
          state.isGroupCall
              ? 'Incoming group video call'
              : 'Incoming video call',
          style: AppTextStyleSU.medium16(AppColors.textBlackColor),
        ),
        SizedBox(height: 24.h),
        _CallAvatar(
          name: displayName,
          avatarUrl: state.isGroupCall ? null : state.participant.avatarUrl,
          size: 160,
        ),
        SizedBox(height: 24.h),
        Text(
          displayName,
          style: AppTextStyleSU.bold24(AppColors.textBlackColor),
        ),
        if (state.isGroupCall) ...[
          SizedBox(height: 8.h),
          Text(
            'from ${state.participant.name}',
            style: AppTextStyleSU.regular14(AppColors.textBlackColor),
          ),
        ],
        const Spacer(flex: 3),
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

class _OutgoingVideoCallUI extends StatelessWidget {
  const _OutgoingVideoCallUI();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AudioCallCubit>().state;
    final cubit = context.read<AudioCallCubit>();
    final isConnecting = state.phase == CallPhase.connecting;

    final displayName =
        state.isGroupCall
            ? (state.groupName ?? 'Group Call')
            : state.participant.name;

    return Column(
      children: [
        const Spacer(flex: 2),
        Text(
          isConnecting ? 'Connecting...' : 'Calling...',
          style: AppTextStyleSU.medium16(Colors.white70),
        ),
        SizedBox(height: 24.h),
        if (state.isGroupCall) ...[
          _GroupAvatarRow(participants: state.groupParticipants),
        ] else ...[
          _CallAvatar(
            name: state.participant.name,
            avatarUrl: state.participant.avatarUrl,
            size: 180,
          ),
        ],
        SizedBox(height: 24.h),
        Text(displayName, style: AppTextStyleSU.bold24(Colors.white)),
        if (state.isGroupCall) ...[
          SizedBox(height: 8.h),
          Text(
            '${state.groupParticipants.length} participants',
            style: AppTextStyleSU.regular14(Colors.white70),
          ),
        ],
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

class _GroupAvatarRow extends StatelessWidget {
  final List<AudioCallParticipant> participants;
  const _GroupAvatarRow({required this.participants});

  @override
  Widget build(BuildContext context) {
    final display = participants.take(4).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children:
          display
              .map(
                (p) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: _CallAvatar(
                    name: p.name,
                    avatarUrl: p.avatarUrl,
                    size: 72,
                  ),
                ),
              )
              .toList(),
    );
  }
}

// ---------------------------------------------------------------------------
// Active Video Call UI
// ---------------------------------------------------------------------------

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

    return Column(
      children: [
        // ── Top bar ──
        _TopBar(state: state, call: call),

        // ── Video area (takes all remaining space) ──
        Expanded(
          child: _VideoContentArea(
            call: call,
            participant: state.participant,
            isGroupCall: state.isGroupCall,
            groupName: state.groupName,
            isVideoOn: state.isVideoOn,
            isMuted: state.isMuted,
          ),
        ),

        // ── Bottom controls ──
        Padding(
          padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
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

/// Duration badge + participant count
class _TopBar extends StatelessWidget {
  final AudioCallState state;
  final Call call;
  const _TopBar({required this.state, required this.call});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          // Duration pill
          Container(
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
          const Spacer(),
          // Participant count (group only)
          if (state.isGroupCall)
            StreamBuilder<CallState>(
              stream: call.state.valueStream,
              initialData: call.state.value,
              builder: (context, snapshot) {
                final count = snapshot.data?.callParticipants.length ?? 0;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people, color: Colors.white, size: 16.sp),
                      SizedBox(width: 6.w),
                      Text(
                        '$count',
                        style: AppTextStyleSU.medium14(Colors.white),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Video content area – decides 1-on-1 vs group layout
// ---------------------------------------------------------------------------

class _VideoContentArea extends StatelessWidget {
  final Call call;
  final AudioCallParticipant participant;
  final bool isGroupCall;
  final String? groupName;
  final bool isVideoOn;
  final bool isMuted;

  const _VideoContentArea({
    required this.call,
    required this.participant,
    required this.isGroupCall,
    this.groupName,
    required this.isVideoOn,
    required this.isMuted,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CallState>(
      stream: call.state.valueStream,
      initialData: call.state.value,
      builder: (context, snapshot) {
        final callState = snapshot.data;
        if (callState == null) return _buildWaitingScreen();

        final allParticipants = callState.callParticipants;
        final remoteParticipants =
            allParticipants.where((p) => !p.isLocal).toList();
        final localParticipant = allParticipants
            .cast<CallParticipantState?>()
            .firstWhere((p) => p != null && p.isLocal, orElse: () => null);

        if (remoteParticipants.isEmpty) return _buildWaitingScreen();

        // Group call OR multiple remote participants → grid
        if (remoteParticipants.length > 1 || isGroupCall) {
          return _GroupVideoGrid(
            call: call,
            remoteParticipants: remoteParticipants,
            localParticipant: localParticipant,
            isMuted: isMuted,
          );
        }

        // 1-on-1: full-screen remote + floating PIP
        return Stack(
          children: [
            Positioned.fill(
              child: _RemoteVideoView(call: call, participant: participant),
            ),
            if (isVideoOn && localParticipant != null)
              Positioned(
                top: 8.h,
                right: 12.w,
                child: _LocalVideoPreview(call: call),
              ),
          ],
        );
      },
    );
  }

  Widget _buildWaitingScreen() {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isGroupCall) ...[
              Icon(Icons.videocam, color: Colors.white38, size: 48.sp),
              SizedBox(height: 16.h),
              Text(
                groupName ?? 'Group Call',
                style: AppTextStyleSU.bold20(Colors.white),
              ),
              SizedBox(height: 8.h),
              Text(
                'Waiting for participants to join...',
                style: AppTextStyleSU.regular14(Colors.white54),
              ),
            ] else ...[
              _CallAvatar(
                name: participant.name,
                avatarUrl: participant.avatarUrl,
                size: 120,
              ),
              SizedBox(height: 16.h),
              Text(
                participant.name,
                style: AppTextStyleSU.bold20(Colors.white),
              ),
              SizedBox(height: 8.h),
              Text(
                'Connecting...',
                style: AppTextStyleSU.regular14(Colors.white54),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Group video grid – proper row/column layout
// ---------------------------------------------------------------------------

/// Calculates (columns, rows) for [count] participants.
(int cols, int rows) _gridDimensions(int count) {
  if (count <= 1) return (1, 1);
  if (count == 2) return (2, 1);
  if (count <= 4) return (2, 2);
  if (count <= 6) return (3, 2);
  if (count <= 9) return (3, 3);
  // 10+: 4 columns
  return (4, (count / 4).ceil());
}

class _GroupVideoGrid extends StatelessWidget {
  final Call call;
  final List<CallParticipantState> remoteParticipants;
  final CallParticipantState? localParticipant;
  final bool isMuted;

  const _GroupVideoGrid({
    required this.call,
    required this.remoteParticipants,
    this.localParticipant,
    required this.isMuted,
  });

  @override
  Widget build(BuildContext context) {
    final allParticipants = <CallParticipantState>[
      ...remoteParticipants,
      if (localParticipant != null) localParticipant!,
    ];
    final total = allParticipants.length;
    final (cols, rows) = _gridDimensions(total);
    const double gap = 6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final tileW = (w - gap * (cols + 1)) / cols;
        final tileH = (h - gap * (rows + 1)) / rows;

        // Build row-by-row so we can center the last (possibly incomplete) row
        final List<Widget> rowWidgets = [];
        for (var r = 0; r < rows; r++) {
          final start = r * cols;
          final end = min(start + cols, total);
          final rowItems = allParticipants.sublist(start, end);
          final isLastRow = r == rows - 1;
          final isIncomplete = rowItems.length < cols;

          final tiles =
              rowItems.map((p) {
                final isLocal = p.isLocal;
                final name =
                    isLocal ? 'You' : (p.name.isNotEmpty ? p.name : p.userId);

                return SizedBox(
                  width: tileW,
                  height: tileH,
                  child: _ParticipantTile(
                    call: call,
                    participant: p,
                    name: name,
                    isLocal: isLocal,
                    isAudioMuted: !p.isAudioEnabled,
                    isSelfMuted: isLocal && isMuted,
                  ),
                );
              }).toList();

          rowWidgets.add(
            Row(
              mainAxisAlignment:
                  isLastRow && isIncomplete
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.center,
              children: _interleave(tiles, SizedBox(width: gap)),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.all(gap),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _interleave(rowWidgets, SizedBox(height: gap)),
          ),
        );
      },
    );
  }

  /// Inserts [separator] between every element of [items].
  List<Widget> _interleave(List<Widget> items, Widget separator) {
    if (items.length <= 1) return items;
    final result = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      result.add(items[i]);
      if (i < items.length - 1) result.add(separator);
    }
    return result;
  }
}

// ---------------------------------------------------------------------------
// Participant tile
// ---------------------------------------------------------------------------

class _ParticipantTile extends StatelessWidget {
  final Call call;
  final CallParticipantState participant;
  final String name;
  final bool isLocal;
  final bool isAudioMuted;
  final bool isSelfMuted;

  const _ParticipantTile({
    required this.call,
    required this.participant,
    required this.name,
    required this.isLocal,
    required this.isAudioMuted,
    required this.isSelfMuted,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        color: const Color(0xFF1E1E2E),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video or avatar fallback
            if (participant.isVideoEnabled)
              StreamVideoRenderer(
                call: call,
                participant: participant,
                videoTrackType: SfuTrackType.video,
                videoFit: VideoFit.cover,
                placeholderBuilder: (_) => _buildAvatarFallback(),
              )
            else
              _buildAvatarFallback(),

            // Name + mute badge
            Positioned(
              bottom: 6.r,
              left: 6.r,
              right: 6.r,
              child: Row(
                children: [
                  if (isAudioMuted || isSelfMuted)
                    Container(
                      padding: EdgeInsets.all(3.r),
                      margin: EdgeInsets.only(right: 4.w),
                      decoration: const BoxDecoration(
                        color: AppColors.errorColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.mic_off,
                        color: Colors.white,
                        size: 10.sp,
                      ),
                    ),
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarFallback() {
    final initials = getInitials(
      participant.name.isNotEmpty ? participant.name : participant.userId,
    );

    return Container(
      color: const Color(0xFF1E1E2E),
      child: Center(
        child: CircleAvatar(
          radius: 28.r,
          backgroundColor: AppColors.secondaryText,
          backgroundImage:
              (participant.image ?? '').isNotEmpty
                  ? CachedNetworkImageProvider(participant.image!)
                  : null,
          child:
              (participant.image ?? '').isEmpty
                  ? Text(
                    initials,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  )
                  : null,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1-on-1 helpers (remote full-screen + local PIP)
// ---------------------------------------------------------------------------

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
        if (callState == null) return _buildAvatarFallback();

        final remoteParticipant = callState.callParticipants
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
          width: 100.w,
          height: 140.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white24, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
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
                    child: Icon(Icons.person, color: Colors.white54, size: 36),
                  ),
                ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Controls
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Shared small widgets
// ---------------------------------------------------------------------------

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
        border: Border.all(color: Colors.white24, width: 3.r),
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
