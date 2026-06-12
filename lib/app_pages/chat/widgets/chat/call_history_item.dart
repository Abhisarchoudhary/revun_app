import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/chat/model/call_log_entry.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';

class CallHistoryItem extends StatelessWidget {
  final CallLogEntry call;
  final VoidCallback? onTap;

  const CallHistoryItem({super.key, required this.call, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final otherUser = call.otherParticipant;
    final isMissed = call.isMissed;
    final isRejected = call.isRejected;
    final isOngoing = call.isOngoing;
    final isCompleted = call.isCompleted;
    final isOutgoing = call.isOutgoing;
    final isVideo = call.isVideo;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            // Avatar with call type indicator
            _buildAvatar(l10n, otherUser, isVideo),
            SizedBox(width: 12.w),

            // Call info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    otherUser?.name ?? l10n.chatCallUnknown,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color:
                          (isMissed || isRejected)
                              ? AppColors.errorColor
                              : AppColors.primaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),

                  // Status row
                  Row(
                    children: [
                      _buildCallIcon(
                        isMissed,
                        isRejected,
                        isOngoing,
                        isCompleted,
                        isOutgoing,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        _getStatusText(
                          l10n,
                          isMissed,
                          isRejected,
                          isOngoing,
                          isCompleted,
                          isOutgoing,
                        ),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: _getStatusColor(
                            isMissed,
                            isRejected,
                            isOngoing,
                            isCompleted,
                            isOutgoing,
                          ),
                        ),
                      ),
                      // Duration for completed calls
                      if (call.isCompleted &&
                          call.duration != null &&
                          call.duration! > 0) ...[
                        SizedBox(width: 4.w),
                        Text(
                          '(${call.formattedDuration})',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                      // Ongoing indicator
                      if (isOngoing) ...[
                        SizedBox(width: 6.w),
                        Container(
                          width: 6.w,
                          height: 6.h,
                          decoration: BoxDecoration(
                            color: AppColors.verifyColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Time
            Text(
              _formatCallTime(l10n, call.createdAt),
              style: TextStyle(fontSize: 12.sp, color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(
    AppLocalizations l10n,
    CallLogParticipant? participant,
    bool isVideo,
  ) {
    final name = participant?.name ?? l10n.chatCallUnknown;
    final imageUrl = participant?.image;
    final initials = getInitials(name);

    return Stack(
      children: [
        CircleAvatar(
          radius: 24.r,
          backgroundColor: AppColors.searchFieldBGColor,
          backgroundImage:
              imageUrl != null ? CachedNetworkImageProvider(imageUrl) : null,
          child:
              imageUrl == null
                  ? Text(
                    initials,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryText,
                    ),
                  )
                  : null,
        ),
        // Call type indicator (video/audio icon)
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.all(2.r),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Icon(
              isVideo ? Icons.videocam : Icons.phone,
              size: 12.sp,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCallIcon(
    bool isMissed,
    bool isRejected,
    bool isOngoing,
    bool isCompleted,
    bool isOutgoing,
  ) {
    if (isMissed || isRejected) {
      return Icon(Icons.call_missed, size: 16.sp, color: AppColors.errorColor);
    }

    if (isOngoing) {
      return Icon(Icons.call, size: 16.sp, color: AppColors.verifyColor);
    }

    if (isCompleted) {
      return Icon(Icons.call_end, size: 16.sp, color: AppColors.primaryColor);
    }

    if (isOutgoing) {
      return Icon(Icons.call_made, size: 16.sp, color: AppColors.verifyColor);
    }

    return Icon(
      Icons.call_received,
      size: 16.sp,
      color: AppColors.primaryColor,
    );
  }

  String _getStatusText(
    AppLocalizations l10n,
    bool isMissed,
    bool isRejected,
    bool isOngoing,
    bool isCompleted,
    bool isOutgoing,
  ) {
    // debugPrint(
    //   'isMissed: $isMissed, isRejected: $isRejected, isOngoing: $isOngoing, isCompleted: $isCompleted, isOutgoing: $isOutgoing',
    // );
    if (isOngoing) return l10n.chatCallOngoing;
    if (isMissed) return l10n.chatCallMissed;
    if (isRejected) return l10n.chatCallDeclined;

    if (call.isCompleted) {
      if (call.isVideo) {
        return call.isOutgoing ? l10n.chatCallVideo : l10n.chatCallVideo;
      }
      return call.isOutgoing ? l10n.chatCallVoice : l10n.chatCallVoice;
    }

    return call.isOutgoing ? l10n.chatCallOutgoing : l10n.chatCallIncoming;
  }

  Color _getStatusColor(
    bool isMissed,
    bool isRejected,
    bool isOngoing,
    bool isCompleted,
    bool isOutgoing,
  ) {
    if (isMissed || isRejected) return AppColors.errorColor;
    if (isOngoing) return AppColors.verifyColor;
    if (isCompleted) return AppColors.primaryColor;
    if (isOutgoing) return AppColors.primaryColor;
    return AppColors.secondaryText;
  }

  String _formatCallTime(AppLocalizations l10n, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final callDate = DateTime(date.year, date.month, date.day);

    final diffDays = today.difference(callDate).inDays;

    if (diffDays == 0) {
      // Today - show time
      return DateFormat('h:mm a').format(date);
    } else if (diffDays == 1) {
      return l10n.chatCallYesterday;
    } else if (diffDays < 7) {
      // This week - show day name
      return DateFormat('EEEE').format(date);
    } else {
      // Older - show date
      return DateFormat('MMM d').format(date);
    }
  }
}
