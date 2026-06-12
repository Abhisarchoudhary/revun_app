import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/common_widget/app_image.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'package:revun/theme/app_colors.dart';

class ChatListTile extends StatelessWidget {
  final Channel channel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;

  const ChatListTile({
    super.key,
    required this.channel,
    required this.onTap,
    this.onLongPress,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = StreamChat.of(context).currentUser;

    return StreamBuilder<ChannelState>(
      stream: channel.state?.channelStateStream,
      initialData: channel.state?.channelState,
      builder: (context, snapshot) {
        final channelState = channel.state;

        // Get other members (excluding current user)
        final otherMembers =
            channelState?.members
                .where((m) => m.userId != currentUser?.id)
                .toList() ??
            [];

        final displayName = _getDisplayName(channel, otherMembers);
        final avatarUrl = _getAvatarUrl(channel, otherMembers);
        final lastMessage = channelState?.lastMessage;
        final unreadCount = channelState?.unreadCount ?? 0;
        final isPinned = channel.extraData['pinned'] == true;
        final isMuted = channel.isMuted;
        final memberCount = otherMembers.length;

        return InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            color: isSelected ? AppColors.lightGrayBorderColor : null,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                _buildAvatar(avatarUrl, memberCount, displayName),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    displayName,
                                    style: AppTextStyleSU.regular18(
                                      AppColors.blackColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isPinned) ...[
                                  SizedBox(width: 4.w),
                                  Icon(
                                    Icons.push_pin,
                                    size: 14.sp,
                                    color: AppColors.primaryColor,
                                  ),
                                ],
                                if (isMuted) ...[
                                  SizedBox(width: 6.w),
                                  AppImage(
                                    svgPath: ImagePath.muteIconSolid,
                                    color: AppColors.backgroundGrey,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Text(
                            _formatTimestamp(lastMessage?.createdAt),
                            style:
                                unreadCount > 0
                                    ? AppTextStyleSU.bold12(
                                      AppColors.primaryColor,
                                    )
                                    : AppTextStyleSU.regular12(
                                      AppColors.textSecondary,
                                    ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 18.0),
                              child: Text(
                                _getLastMessageText(lastMessage, currentUser),
                                style: AppTextStyleSU.regular16(
                                  AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),

                          if (unreadCount > 0)
                            _buildUnreadBadge(unreadCount)
                          else if (_isMessageSeen(lastMessage, currentUser))
                            Text(
                              AppLocalizations.of(context).chatSeen,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.secondaryText,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(String? avatarUrl, int memberCount, String displayName) {
    final initials = getInitials(displayName);

    Widget avatar;

    if (memberCount > 1) {
      // Group chat avatar with member count
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 24.r,
            backgroundColor: AppColors.searchFieldBGColor,
            backgroundImage:
                avatarUrl != null
                    ? CachedNetworkImageProvider(avatarUrl)
                    : null,
            child:
                avatarUrl == null
                    ? Icon(
                      Icons.group,
                      size: 24.sp,
                      color: AppColors.secondaryText,
                    )
                    : null,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '+${memberCount - 1}',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      avatar = CircleAvatar(
        radius: 24.r,
        backgroundColor: AppColors.searchFieldBGColor,
        backgroundImage:
            avatarUrl != null ? CachedNetworkImageProvider(avatarUrl) : null,
        child:
            avatarUrl == null
                ? Text(
                  initials,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryText,
                  ),
                )
                : null,
      );
    }

    if (!isSelected) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          bottom: -2,
          right: -2,
          child: Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(Icons.check, size: 12.sp, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildUnreadBadge(int count) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Text(
        count > 99 ? '99+' : count.toString(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  String _getDisplayName(Channel channel, List<Member> otherMembers) {
    // Check if channel has a name
    final channelName = channel.extraData['name'] as String?;
    if (channelName != null && channelName.isNotEmpty) {
      return channelName;
    }

    // For direct messages, show other user's name
    if (otherMembers.length == 1) {
      final user = otherMembers.first.user;
      return user?.name ?? user?.id ?? 'Unknown';
    }

    // For group chats, show member names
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

  String? _getAvatarUrl(Channel channel, List<Member> otherMembers) {
    // Check if channel has an image
    final channelImage = channel.extraData['image'] as String?;
    if (channelImage != null && channelImage.isNotEmpty) {
      return channelImage;
    }

    // For direct messages, show other user's avatar
    if (otherMembers.isNotEmpty) {
      return otherMembers.first.user?.image;
    }

    return null;
  }

  String _getLastMessageText(Message? message, User? currentUser) {
    if (message == null) {
      return 'No messages yet';
    }

    final text = message.text ?? '';

    // Check for attachments
    if (message.attachments.isNotEmpty) {
      final attachment = message.attachments.first;
      if (attachment.type == 'image') {
        return 'Sent an image';
      } else if (attachment.type == 'video') {
        return 'Sent a video';
      } else if (attachment.type == 'file') {
        return 'Sent a file';
      } else {
        return 'Attachment';
      }
    }

    return text.isNotEmpty ? text : 'No messages yet';
  }

  String _formatTimestamp(DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return DateFormat('h:mm a').format(dateTime);
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(dateTime).inDays < 7) {
      return DateFormat('EEEE').format(dateTime);
    } else {
      return DateFormat('dd/MM/yy').format(dateTime);
    }
  }

  bool _isMessageSeen(Message? message, User? currentUser) {
    if (message == null || currentUser == null) return false;

    // Check if the message was sent by current user and has been read
    if (message.user?.id == currentUser.id) {
      final readBy =
          channel.state?.read
              .where((r) => r.user.id != currentUser.id)
              .toList();
      if (readBy != null && readBy.isNotEmpty) {
        return readBy.any(
          (r) =>
              r.lastRead.isAfter(message.createdAt) ||
              r.lastRead.isAtSameMomentAs(message.createdAt),
        );
      }
    }
    return false;
  }
}
