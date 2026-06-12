import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/cubit/audio_call/audio_call_cubit.dart';
import 'package:revun/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:revun/app_pages/chat/cubit/incoming_call/incoming_call_cubit.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream_chat;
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
  final bool autoAccept;
  final int initialDurationSeconds;
  final stream_chat.Channel? chatChannel;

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
    this.autoAccept = false,
    this.initialDurationSeconds = 0,
    this.chatChannel,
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
            autoAccept: autoAccept,
            incomingCallCubit: context.read<IncomingCallCubit>(),
            initialDurationSeconds: initialDurationSeconds,
            chatChannel: chatChannel,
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
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String errorMessage) {
    return Scaffold(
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
                style: AppTextStyleSU.regular14(Colors.black),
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
                AppLocalizations.of(context).videoCallGoBack,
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
            ? (state.groupName ?? AppLocalizations.of(context).videoCallGroupCall)
            : state.participant.name;

    return Column(
      children: [
        const Spacer(flex: 2),
        Text(
          state.isGroupCall
              ? AppLocalizations.of(context).videoCallIncomingGroupCall
              : AppLocalizations.of(context).videoCallIncomingVoiceCall,
          style: AppTextStyleSU.medium16(AppColors.blackColor),
        ),
        SizedBox(height: 24.h),
        _CallAvatar(
          name: displayName,
          avatarUrl: state.isGroupCall ? null : state.participant.avatarUrl,
          size: 160,
        ),
        SizedBox(height: 24.h),
        Text(displayName, style: AppTextStyleSU.bold24(AppColors.blackColor)),
        if (state.isGroupCall) ...[
          SizedBox(height: 8.h),
          Text(
            'from ${state.participant.name}',
            style: AppTextStyleSU.regular14(AppColors.blackColor),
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
                  AppLocalizations.of(context).videoCallDeclineWithMessage,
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
            ? (state.groupName ?? AppLocalizations.of(context).videoCallGroupCall)
            : state.participant.name;

    return Column(
      children: [
        const Spacer(flex: 2),
        Text(
          isConnecting
              ? AppLocalizations.of(context).videoCallConnecting
              : AppLocalizations.of(context).videoCallCalling,
          style: AppTextStyleSU.medium16(Colors.black),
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
        Text(displayName, style: AppTextStyleSU.bold24(Colors.black)),
        if (state.isGroupCall) ...[
          SizedBox(height: 8.h),
          Text(
            '${state.groupParticipants.length} participants',
            style: AppTextStyleSU.regular14(Colors.black),
          ),
        ],
        const Spacer(flex: 3),
        Center(
          child: _CallActionButton(
            onTap: cubit.cancelCall,
            icon: Icons.call_end,
            backgroundColor: AppColors.errorColor,
            iconColor: Colors.white,
            size: 72,
          ),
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

class _ActiveVideoCallUI extends StatefulWidget {
  const _ActiveVideoCallUI();

  @override
  State<_ActiveVideoCallUI> createState() => _ActiveVideoCallUIState();
}

class _ActiveVideoCallUIState extends State<_ActiveVideoCallUI> {
  /// Users who left the group call (available for re-invite)
  final List<_LeftUser> _leftUsers = [];

  /// User IDs currently being re-invited (to show loading state)
  final Set<String> _reinvitingUsers = {};

  /// Track previous participant IDs to detect who left
  Set<String> _previousParticipantIds = {};

  StreamSubscription<CallState>? _participantTrackingSub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AudioCallCubit>().state;
    if (state.isGroupCall &&
        state.call != null &&
        _participantTrackingSub == null) {
      _startTrackingParticipants(state.call!);
    }
  }

  void _startTrackingParticipants(Call call) {
    _participantTrackingSub?.cancel();
    _participantTrackingSub = call.state.valueStream.listen((callState) {
      final currentIds =
          callState.callParticipants
              .where((p) => !p.isLocal)
              .map((p) => p.userId)
              .toSet();

      // Detect who left
      for (final id in _previousParticipantIds) {
        if (!currentIds.contains(id)) {
          // Find their info from call members
          String name = id;
          String? image;
          for (final m in callState.callMembers) {
            if (m.userId == id) {
              name = m.name.isNotEmpty ? m.name : m.userId;
              image = m.image;
              break;
            }
          }

          if (!_leftUsers.any((u) => u.id == id)) {
            setState(() {
              _leftUsers.add(_LeftUser(id: id, name: name, image: image));
            });
          }
        }
      }

      // Remove from leftUsers if they rejoined
      if (_leftUsers.isNotEmpty) {
        setState(() {
          _leftUsers.removeWhere((u) => currentIds.contains(u.id));
        });
      }

      _previousParticipantIds = currentIds;
    });
  }

  Future<void> _reinviteUser(String userId) async {
    final cubit = context.read<AudioCallCubit>();
    setState(() => _reinvitingUsers.add(userId));

    await cubit.sendRejoinRequest(toUserId: userId);

    // Remove from left users after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _leftUsers.removeWhere((u) => u.id == userId);
          _reinvitingUsers.remove(userId);
        });
      }
    });
  }

  @override
  void dispose() {
    _participantTrackingSub?.cancel();
    super.dispose();
  }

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

        // ── Left users banner (group calls only) ──
        if (state.isGroupCall && _leftUsers.isNotEmpty)
          _LeftUsersBanner(
            leftUsers: _leftUsers,
            reinvitingUsers: _reinvitingUsers,
            onReinvite: _reinviteUser,
            onDismiss: () => setState(() => _leftUsers.clear()),
          ),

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
            isScreenSharing: state.isScreenSharing,
            onMuteToggle: cubit.toggleMute,
            onSpeakerToggle: cubit.toggleSpeaker,
            onVideoToggle: cubit.toggleVideo,
            onFlipCamera: cubit.flipCamera,
            onScreenShareToggle: cubit.toggleScreenShare,
            onEndCall: cubit.endCall,
          ),
        ),
      ],
    );
  }
}

/// Simple model for a user who left the group call
class _LeftUser {
  final String id;
  final String name;
  final String? image;
  const _LeftUser({required this.id, required this.name, this.image});
}

/// Banner showing users who left the group call with re-invite buttons
class _LeftUsersBanner extends StatelessWidget {
  final List<_LeftUser> leftUsers;
  final Set<String> reinvitingUsers;
  final ValueChanged<String> onReinvite;
  final VoidCallback onDismiss;

  const _LeftUsersBanner({
    required this.leftUsers,
    required this.reinvitingUsers,
    required this.onReinvite,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_add,
                color: const Color(0xFFE65100),
                size: 16.sp,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  '${leftUsers.length} ${leftUsers.length == 1 ? 'participant' : 'participants'} left',
                  style: TextStyle(
                    color: const Color(0xFFE65100),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onDismiss,
                child: Icon(
                  Icons.close,
                  color: const Color(0xFFE65100),
                  size: 16.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 4.h,
            children:
                leftUsers.map((user) {
                  final isInviting = reinvitingUsers.contains(user.id);
                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFFFFCC80)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 10.r,
                          backgroundColor: AppColors.secondaryText,
                          backgroundImage:
                              (user.image ?? '').isNotEmpty
                                  ? CachedNetworkImageProvider(user.image!)
                                  : null,
                          child:
                              (user.image ?? '').isEmpty
                                  ? Text(
                                    getInitials(user.name),
                                    style: TextStyle(
                                      fontSize: 8.sp,
                                      color: Colors.white,
                                    ),
                                  )
                                  : null,
                        ),
                        SizedBox(width: 4.w),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 60.w),
                          child: Text(
                            user.name,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        GestureDetector(
                          onTap: isInviting ? null : () => onReinvite(user.id),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child:
                                isInviting
                                    ? SizedBox(
                                      width: 12.r,
                                      height: 12.r,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        color: Color(0xFFE65100),
                                      ),
                                    )
                                    : Text(
                                      AppLocalizations.of(
                                        context,
                                      ).videoCallReinvite,
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFE65100),
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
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
        if (callState == null) return _buildWaitingScreen(context);

        final allParticipants = callState.callParticipants;
        final remoteParticipants =
            allParticipants.where((p) => !p.isLocal).toList();
        final localParticipant = allParticipants
            .cast<CallParticipantState?>()
            .firstWhere((p) => p != null && p.isLocal, orElse: () => null);

        if (remoteParticipants.isEmpty) return _buildWaitingScreen(context);

        // Always use grid layout — for both 1-on-1 and group calls
        return _GroupVideoGrid(
          call: call,
          remoteParticipants: remoteParticipants,
          localParticipant: localParticipant,
          isMuted: isMuted,
        );
      },
    );
  }

  Widget _buildWaitingScreen(BuildContext context) {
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
                groupName ?? AppLocalizations.of(context).videoCallGroupCall,
                style: AppTextStyleSU.bold20(Colors.white),
              ),
              SizedBox(height: 8.h),
              Text(
                AppLocalizations.of(context).videoCallWaitingForParticipants,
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
                AppLocalizations.of(context).videoCallConnecting,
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
// Spotlight layout – one large + thumbnails at the bottom (Discord-style)
// ---------------------------------------------------------------------------

class _GroupVideoGrid extends StatefulWidget {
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
  State<_GroupVideoGrid> createState() => _GroupVideoGridState();
}

class _GroupVideoGridState extends State<_GroupVideoGrid> {
  /// Index into _allParticipants that is currently spotlighted.
  /// null = auto (first remote participant).
  int? _pinnedIndex;

  List<CallParticipantState> get _allParticipants => [
    ...widget.remoteParticipants,
    if (widget.localParticipant != null) widget.localParticipant!,
  ];

  @override
  Widget build(BuildContext context) {
    final all = _allParticipants;
    if (all.isEmpty) return const SizedBox.shrink();

    // Check if any participant is screen sharing
    final screenShareIdx = all.indexWhere((p) => p.isScreenShareEnabled);

    // If only one participant and no screen share, just show them full-screen
    if (all.length == 1 && screenShareIdx == -1) {
      final p = all.first;
      return Padding(
        padding: EdgeInsets.all(4.r),
        child: _ParticipantTile(
          call: widget.call,
          participant: p,
          name:
              p.isLocal
                  ? AppLocalizations.of(context).videoCallYou
                  : (p.name.isNotEmpty ? p.name : p.userId),
          isLocal: p.isLocal,
          isAudioMuted: !p.isAudioEnabled,
          isSelfMuted: p.isLocal && widget.isMuted,
        ),
      );
    }

    // Auto-pin the screen-sharing participant; otherwise use manual pin or default
    final int pinnedIdx;
    final bool showScreenShareTrack;
    if (screenShareIdx != -1) {
      pinnedIdx = screenShareIdx;
      showScreenShareTrack = true;
    } else {
      pinnedIdx =
          (_pinnedIndex != null && _pinnedIndex! < all.length)
              ? _pinnedIndex!
              : 0;
      showScreenShareTrack = false;
    }
    final spotlighted = all[pinnedIdx];
    // When screen sharing, show ALL participants (including the sharer's camera)
    // in the thumbnail strip. Otherwise, exclude the spotlighted participant.
    final others = <CallParticipantState>[
      if (showScreenShareTrack)
        ...all
      else
        for (var i = 0; i < all.length; i++)
          if (i != pinnedIdx) all[i],
    ];

    const double gap = 6;
    const double thumbHeight = 100;

    return Padding(
      padding: EdgeInsets.all(gap),
      child: Column(
        children: [
          // ── Spotlight area (takes remaining space) ──
          Expanded(
            child: GestureDetector(
              onTap: () {}, // absorb taps on the spotlight
              child:
                  showScreenShareTrack
                      ? _ScreenShareTile(
                        call: widget.call,
                        participant: spotlighted,
                        name:
                            spotlighted.isLocal
                                ? AppLocalizations.of(context).videoCallYouScreen
                                : '${spotlighted.name.isNotEmpty ? spotlighted.name : spotlighted.userId}\'s Screen',
                      )
                      : _ParticipantTile(
                        call: widget.call,
                        participant: spotlighted,
                        name:
                            spotlighted.isLocal
                                ? AppLocalizations.of(context).videoCallYou
                                : (spotlighted.name.isNotEmpty
                                    ? spotlighted.name
                                    : spotlighted.userId),
                        isLocal: spotlighted.isLocal,
                        isAudioMuted: !spotlighted.isAudioEnabled,
                        isSelfMuted: spotlighted.isLocal && widget.isMuted,
                      ),
            ),
          ),

          SizedBox(height: gap),

          // ── Thumbnail strip at the bottom ──
          SizedBox(
            height: thumbHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: others.length,
              separatorBuilder: (_, __) => SizedBox(width: gap),
              itemBuilder: (context, index) {
                final p = others[index];
                // Find the original index so we can pin it
                final originalIndex = all.indexOf(p);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _pinnedIndex = originalIndex;
                    });
                  },
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _ParticipantTile(
                      call: widget.call,
                      participant: p,
                      name:
                          p.isLocal
                              ? AppLocalizations.of(context).videoCallYou
                              : (p.name.isNotEmpty ? p.name : p.userId),
                      isLocal: p.isLocal,
                      isAudioMuted: !p.isAudioEnabled,
                      isSelfMuted: p.isLocal && widget.isMuted,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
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
                videoFit: VideoFit.contain,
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
// Screen share tile – renders the screen share track
// ---------------------------------------------------------------------------

class _ScreenShareTile extends StatelessWidget {
  final Call call;
  final CallParticipantState participant;
  final String name;

  const _ScreenShareTile({
    required this.call,
    required this.participant,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        color: const Color(0xFF0D0D1A),
        child: Stack(
          fit: StackFit.expand,
          children: [
            StreamVideoRenderer(
              call: call,
              participant: participant,
              videoTrackType: SfuTrackType.screenShare,
              videoFit: VideoFit.contain,
              placeholderBuilder:
                  (context) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.screen_share,
                          color: Colors.white38,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context).videoCallLoadingScreenShare,
                          style: const TextStyle(color: Colors.white38),
                        ),
                      ],
                    ),
                  ),
            ),
            // Name badge
            Positioned(
              bottom: 6.r,
              left: 6.r,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.screen_share, color: Colors.white, size: 12.sp),
                    SizedBox(width: 4.w),
                    Text(
                      name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
  final bool isScreenSharing;
  final VoidCallback onMuteToggle;
  final VoidCallback onSpeakerToggle;
  final VoidCallback onVideoToggle;
  final VoidCallback onFlipCamera;
  final VoidCallback onScreenShareToggle;
  final VoidCallback onEndCall;

  const _VideoCallControls({
    required this.isMuted,
    required this.isSpeakerOn,
    required this.isVideoOn,
    required this.isScreenSharing,
    required this.onMuteToggle,
    required this.onSpeakerToggle,
    required this.onVideoToggle,
    required this.onFlipCamera,
    required this.onScreenShareToggle,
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
            icon:
                isScreenSharing ? Icons.stop_screen_share : Icons.screen_share,
            isActive: isScreenSharing,
            onTap: onScreenShareToggle,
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

// ---------------------------------------------------------------------------
// Decline with message dialogs
// ---------------------------------------------------------------------------

/// Shows a bottom-sheet dialog for selecting a decline message.
/// Returns the selected/typed message, or null if the user dismissed it.
Future<String?> showDeclineMessageDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final presetMessages = [
    l10n.videoCallDeclineMsgCallRightBack,
    l10n.videoCallDeclineMsgCantTalkNow,
    l10n.videoCallDeclineMsgInMeeting,
    l10n.videoCallDeclineMsgBusyRightNow,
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
                l10n.videoCallSelectAMessage,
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
                      l10n.videoCallWriteCustomMessage,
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
  final l10n = AppLocalizations.of(context);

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
              l10n.videoCallWriteAMessage,
              style: AppTextStyleSU.bold18(AppColors.primaryColor),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                hintText: l10n.videoCallTypeYourMessage,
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
                  l10n.videoCallSend,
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
