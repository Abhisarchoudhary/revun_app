import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:rypm_app/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:rypm_app/app_pages/chat/utils.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' as stream_video;

import 'package:rypm_app/theme/app_colors.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../audio_call/audio_call_screen.dart';
import 'custom_message_input.dart';

class ChannelPage extends StatelessWidget {
  const ChannelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;

    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    final displayName = _getDisplayName(channel, otherMembers);
    final avatarUrl = _getAvatarUrl(channel, otherMembers);
    final firstName = displayName.split(' ').first;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: StreamMessageListView(
              emptyBuilder: (context) {
                return _buildEmptyState(
                  context,
                  channel,
                  displayName,
                  firstName,
                  avatarUrl,
                );
              },
            ),
          ),
          const CustomMessageInput(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    Channel channel,
    String displayName,
    String firstName,
    String? avatarUrl,
  ) {
    final initials = getInitials(displayName);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60.r,
              backgroundColor: AppColors.secondaryText,
              backgroundImage:
                  avatarUrl != null
                      ? CachedNetworkImageProvider(avatarUrl)
                      : null,
              child:
                  avatarUrl == null
                      ? Text(
                        initials,
                        style: TextStyle(
                          fontSize: 32.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      )
                      : null,
            ),
            SizedBox(height: 16.h),
            Text(
              displayName,
              style: AppTextStyleSU.semiBold18(AppColors.blackColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Send a message or tap the greeting below',
              style: AppTextStyleSU.regular14(AppColors.primaryButtonColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            OutlinedButton(
              onPressed: () {
                channel.sendMessage(Message(text: 'Hey there 👋'));
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              ),
              child: Text(
                "Wave 'Hey there 👋'",
                style: TextStyle(fontSize: 14.sp, color: AppColors.blackColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;

    // Get other members
    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    final displayName = _getDisplayName(channel, otherMembers);
    final avatarUrl = _getAvatarUrl(channel, otherMembers);
    final isOnline = _isUserOnline(otherMembers);

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.primaryColor,
          size: 20.sp,
        ),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          _buildAvatar(avatarUrl, isOnline, displayName),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOnline)
                  Text(
                    'Online',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.verifyColor,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {
            // TODO: Implement video call
          },
          icon: Icon(
            Icons.videocam_outlined,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
        ),
        IconButton(
          onPressed: () {
            _startVoiceCall(context, displayName, avatarUrl);
          },
          icon: Icon(
            Icons.phone_outlined,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
        ),
        IconButton(
          onPressed: () {
            // TODO: Implement more options
          },
          icon: Icon(
            Icons.more_vert,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(String? avatarUrl, bool isOnline, String displayName) {
    final initials = getInitials(displayName);

    return Stack(
      children: [
        CircleAvatar(
          radius: 20.r,
          backgroundColor: AppColors.searchFieldBGColor,
          backgroundImage:
              avatarUrl != null ? CachedNetworkImageProvider(avatarUrl) : null,
          child:
              avatarUrl == null
                  ? Text(
                    initials,
                    style: AppTextStyleSU.semiBold12(AppColors.primaryColor),
                  )
                  : null,
        ),
        if (isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 12.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: AppColors.verifyColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  String? _getAvatarUrl(Channel channel, List<Member> otherMembers) {
    final channelImage = channel.extraData['image'] as String?;
    if (channelImage != null && channelImage.isNotEmpty) {
      return channelImage;
    }

    if (otherMembers.isNotEmpty) {
      return otherMembers.first.user?.image;
    }

    return null;
  }

  String _getDisplayName(Channel channel, List<Member> otherMembers) {
    final channelName = channel.extraData['name'] as String?;
    if (channelName != null && channelName.isNotEmpty) {
      return channelName;
    }

    if (otherMembers.length == 1) {
      final user = otherMembers.first.user;
      return user?.name ?? user?.id ?? 'Unknown';
    }

    if (otherMembers.isNotEmpty) {
      final names =
          otherMembers
              .take(2)
              .map((m) => m.user?.name ?? m.user?.id ?? 'Unknown')
              .toList();

      if (otherMembers.length > 2) {
        return '${names.join(', ')}, & +${otherMembers.length - 2}';
      }
      return names.join(', ');
    }

    return 'Unknown Chat';
  }

  bool _isUserOnline(List<Member> otherMembers) {
    if (otherMembers.length == 1) {
      return otherMembers.first.user?.online ?? false;
    }
    return false;
  }

  void _startVoiceCall(
    BuildContext context,
    String displayName,
    String? avatarUrl,
  ) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;

    // Get video client from StreamVideo singleton instance
    final stream_video.StreamVideo videoClient;
    try {
      videoClient = stream_video.StreamVideo.instance;
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Call service not available',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    // Get the other user's ID (for 1-on-1 chats)
    final otherUserId =
        otherMembers.isNotEmpty ? otherMembers.first.userId ?? '' : '';

    // Generate a unique call ID using channel ID
    final callId =
        'call_${channel.id}_${DateTime.now().millisecondsSinceEpoch}';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (ctx) => AudioCallScreen(
              participant: AudioCallParticipant(
                id: otherUserId,
                name: displayName,
                avatarUrl: avatarUrl,
              ),
              isOutgoing: true,
              videoClient: videoClient,
              callId: callId,
              onDeclineWithMessage: () {
                // Send a message when declining
                channel.sendMessage(
                  Message(text: "Sorry, I can't talk right now."),
                );
              },
            ),
      ),
    );
  }
}
