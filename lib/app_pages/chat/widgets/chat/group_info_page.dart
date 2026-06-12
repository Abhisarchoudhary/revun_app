import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'dialogs/delete_chat_dialog.dart';

class GroupInfoPage extends StatefulWidget {
  final Channel channel;

  const GroupInfoPage({super.key, required this.channel});

  @override
  State<GroupInfoPage> createState() => _GroupInfoPageState();
}

class _GroupInfoPageState extends State<GroupInfoPage> {
  Channel get channel => widget.channel;

  @override
  Widget build(BuildContext context) {
    final currentUser = StreamChat.of(context).currentUser;
    final members = channel.state?.members.toList() ?? [];
    final otherMembers =
        members.where((m) => m.userId != currentUser?.id).toList();
    final displayName = _getDisplayName(channel, otherMembers);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.primaryColor,
            size: 20.sp,
          ),
        ),
      ),
      body: StreamBuilder<ChannelState>(
        stream: channel.state?.channelStateStream,
        initialData: channel.state?.channelState,
        builder: (context, snapshot) {
          final allMembers = channel.state?.members.toList() ?? [];
          final currentMembers =
              allMembers.where((m) => m.userId != currentUser?.id).toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildGroupHeader(currentMembers, displayName),
                SizedBox(height: 24.h),
                _buildActionButtons(),
                SizedBox(height: 24.h),
                _buildMenuItems(),
                SizedBox(height: 16.h),
                _buildMembersSection(allMembers, currentUser),
                SizedBox(height: 16.h),
                _buildBottomActions(),
                SizedBox(height: 16.h),
                _buildFooterActions(),
                SizedBox(height: 32.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupHeader(List<Member> otherMembers, String displayName) {
    final avatarUrl = _getAvatarUrl(channel, otherMembers);

    return Column(
      children: [
        _buildGroupAvatar(otherMembers, avatarUrl),
        SizedBox(height: 16.h),
        Text(
          displayName,
          style: AppTextStyleSU.semiBold20(AppColors.blackColor),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildGroupAvatar(List<Member> otherMembers, String? avatarUrl) {
    if (avatarUrl != null) {
      return CircleAvatar(
        radius: 48.r,
        backgroundImage: CachedNetworkImageProvider(avatarUrl),
      );
    }

    // Show member avatars in a cluster
    final displayMembers = otherMembers.take(3).toList();
    final extraCount = otherMembers.length - 3;

    if (displayMembers.isEmpty) {
      return CircleAvatar(
        radius: 48.r,
        backgroundColor: AppColors.searchFieldBGColor,
        child: Icon(Icons.group, size: 40.sp, color: AppColors.secondaryText),
      );
    }

    return SizedBox(
      width: 120.r,
      height: 100.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // First two avatars on top row
          if (displayMembers.isNotEmpty)
            Positioned(
              top: 0,
              left: displayMembers.length > 1 ? 12.r : 30.r,
              child: _buildMemberCircle(displayMembers[0], 32.r),
            ),
          if (displayMembers.length > 1)
            Positioned(
              top: 0,
              right: 12.r,
              child: _buildMemberCircle(displayMembers[1], 32.r),
            ),
          // Bottom row
          if (displayMembers.length > 2)
            Positioned(
              bottom: 0,
              left: 12.r,
              child: _buildMemberCircle(displayMembers[2], 32.r),
            ),
          if (extraCount > 0)
            Positioned(
              bottom: 0,
              right: 12.r,
              child: CircleAvatar(
                radius: 32.r,
                backgroundColor: AppColors.searchFieldBGColor,
                child: Text(
                  '+$extraCount',
                  style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMemberCircle(Member member, double radius) {
    final image = member.user?.image;
    final name = member.user?.name ?? member.userId ?? '';
    final initials = getInitials(name);

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.searchFieldBGColor,
      backgroundImage: image != null ? CachedNetworkImageProvider(image) : null,
      child:
          image == null
              ? Text(
                initials,
                style: TextStyle(
                  fontSize: radius * 0.6,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryText,
                ),
              )
              : null,
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 48.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildActionButton(
            icon: ImagePath.callIcon,
            label: AppLocalizations.of(context).groupInfoCall,
            onTap: () {
              // TODO: Start group call
            },
          ),
          SizedBox(width: 24.w),
          _buildActionButton(
            icon: ImagePath.calendar15,
            label: AppLocalizations.of(context).groupInfoSchedule,
            onTap: () {
              // TODO: Schedule
            },
          ),
          SizedBox(width: 24.w),
          _buildActionButton(
            icon: ImagePath.searchIcon,
            label: AppLocalizations.of(context).search,
            onTap: () {
              // TODO: Search in group
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrayBorderColor),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            SvgIcon(assetPath: icon, color: AppColors.primaryColor),
            SizedBox(height: 4.h),
            Text(label, style: AppTextStyleSU.regular12(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItems() {
    return Column(
      children: [
        _buildMenuItem(
          icon: ImagePath.document,
          label: AppLocalizations.of(context).groupInfoDocumentsMedia,
          onTap: () {
            // TODO: Navigate to documents & media
          },
        ),
        _buildMenuItem(
          icon: ImagePath.starOutLineIcon,
          label: AppLocalizations.of(context).groupInfoStarredMessages,
          onTap: () {
            // TODO: Navigate to starred messages
          },
        ),
        SizedBox(height: 8.h),
        _buildMenuItem(
          icon: ImagePath.bellRinging,
          label: AppLocalizations.of(context).groupInfoSoundsNotifications,
          onTap: () {
            // TODO: Navigate to notification settings
          },
        ),
        _buildToggleMenuItem(
          icon: Icons.translate,
          label: AppLocalizations.of(context).groupInfoTranslateChat,
          value: channel.extraData['translate'] == true,
          onChanged: (value) {
            // TODO: Toggle translate
          },
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            SvgIcon(assetPath: icon, color: AppColors.primaryText),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                label,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 22.sp,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleMenuItem({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 22.sp, color: AppColors.primaryText),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildMembersSection(List<Member> allMembers, User? currentUser) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text(
                AppLocalizations.of(context).groupInfoMembers,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
              const Spacer(),
              Text(
                '${allMembers.length}',
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              ),
            ],
          ),
        ),
        ...allMembers.map((member) {
          final isCurrentUser = member.userId == currentUser?.id;
          final isOwner = channel.createdBy?.id == currentUser?.id;
          final name = member.user?.name ??
              member.userId ??
              AppLocalizations.of(context).groupInfoUnknown;
          final image = member.user?.image;
          final initials = getInitials(name);

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: AppColors.searchFieldBGColor,
                  backgroundImage:
                      image != null ? CachedNetworkImageProvider(image) : null,
                  child:
                      image == null
                          ? Text(
                            initials,
                            style: AppTextStyleSU.semiBold12(
                              AppColors.secondaryText,
                            ),
                          )
                          : null,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        isCurrentUser
                            ? AppLocalizations.of(context).groupInfoYou
                            : name,
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                      if (isOwner) ...[
                        SizedBox(width: 8.w),
                        Text(
                          AppLocalizations.of(context).groupInfoAdmin,
                          style: AppTextStyleSU.regular14(
                            AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        // Add members button
        InkWell(
          onTap: () {
            // TODO: Navigate to add members
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.searchFieldBGColor,
                  ),
                  child: Icon(
                    Icons.add,
                    size: 20.sp,
                    color: AppColors.primaryColor,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  AppLocalizations.of(context).groupInfoAddMembers,
                  style: AppTextStyleSU.regular16(AppColors.primaryColor),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Column(
      children: [
        _buildIconAction(
          icon: Icons.logout,
          label: AppLocalizations.of(context).groupInfoExportChat,
          onTap: () {
            // TODO: Export chat
          },
        ),
        _buildIconAction(
          svgPath: ImagePath.delete,
          label: AppLocalizations.of(context).groupInfoDeleteChat,
          onTap: () => _handleDeleteChat(),
        ),
      ],
    );
  }

  Widget _buildIconAction({
    IconData? icon,
    String? svgPath,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final itemColor = color ?? AppColors.primaryText;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            if (svgPath != null)
              SvgIcon(
                assetPath: svgPath,
                height: 22.sp,
                width: 22.sp,
                color: itemColor,
              )
            else if (icon != null)
              Icon(icon, size: 22.sp, color: itemColor),
            SizedBox(width: 16.w),
            Text(label, style: AppTextStyleSU.regular16(itemColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                // TODO: Report group
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Text(
                  AppLocalizations.of(context).groupInfoReportGroup,
                  style: AppTextStyleSU.medium16(AppColors.errorColor),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _handleExitGroup(),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Text(
                  AppLocalizations.of(context).groupInfoExitGroup,
                  style: AppTextStyleSU.medium16(AppColors.primaryColor),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleDeleteChat() async {
    final result = await showDialog<DeleteChatResult>(
      context: context,
      builder: (context) => const DeleteChatDialog(),
    );

    if (result == null) return;

    try {
      await channel.hide(clearHistory: true);
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).groupInfoChatDeleted,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).groupInfoFailedDeleteChat,
        );
      }
    }
  }

  void _handleExitGroup() async {
    final currentUser = StreamChat.of(context).currentUser;
    if (currentUser == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(AppLocalizations.of(ctx).groupInfoExitGroupTitle),
            content: Text(AppLocalizations.of(ctx).groupInfoExitGroupConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(AppLocalizations.of(ctx).cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  AppLocalizations.of(ctx).groupInfoExit,
                  style: TextStyle(color: AppColors.errorColor),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    try {
      await channel.removeMembers([currentUser.id]);
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).groupInfoLeftGroup,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).groupInfoFailedExitGroup,
        );
      }
    }
  }

  String _getDisplayName(Channel channel, List<Member> otherMembers) {
    final channelName = channel.extraData['name'] as String?;
    if (channelName != null && channelName.isNotEmpty) {
      return channelName;
    }

    if (otherMembers.isNotEmpty) {
      final names =
          otherMembers
              .take(2)
              .map((m) =>
                  m.user?.name ??
                  m.user?.id ??
                  AppLocalizations.of(context).groupInfoUnknown)
              .toList();

      if (otherMembers.length > 2) {
        return '${names.join(', ')}, & +${otherMembers.length - 2}';
      }
      return names.join(', ');
    }

    return AppLocalizations.of(context).groupInfoGroup;
  }

  String? _getAvatarUrl(Channel channel, List<Member> otherMembers) {
    final channelImage = channel.extraData['image'] as String?;
    if (channelImage != null && channelImage.isNotEmpty) {
      return channelImage;
    }
    return null;
  }
}
