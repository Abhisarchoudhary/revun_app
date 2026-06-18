import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/cubit/channel_list/channel_list_cubit.dart';
import 'package:revun/app_pages/chat/cubit/channel_list/channel_list_state.dart';
import 'package:revun/app_pages/chat/cubit/chat_search/chat_search_cubit.dart';
import 'package:revun/app_pages/chat/model/contact_model.dart';
import 'package:revun/app_pages/chat/utils/chat_navigator.dart';
import 'package:revun/app_pages/chat/widgets/contacts/contact_list_screen.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'package:revun/theme/app_colors.dart';
import 'calls_tab.dart';
import 'channel_page.dart';
import 'dialogs/delete_chat_dialog.dart';
import 'dialogs/mute_notification_dialog.dart';
import 'group_info_page.dart';
import 'chat_list_tile.dart';
import 'chat_search_screen.dart';

class ChannelListPage extends StatefulWidget {
  const ChannelListPage({super.key});

  @override
  State<ChannelListPage> createState() => _ChannelListPageState();
}

class _ChannelListPageState extends State<ChannelListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ChannelListCubit? _channelListCubit;
  int _selectedFilter = 0; // 0 = All, 1 = Unread

  // Selection mode state
  bool _isSelectionMode = false;
  final Set<String> _selectedChannelIds = {};
  final List<Channel> _selectedChannels = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_channelListCubit == null) {
      _initChannelList();
    }
  }

  void _initChannelList() {
    final client = StreamChat.of(context).client;
    _channelListCubit = ChannelListCubit(client: client);
    _channelListCubit!.loadChannels();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _channelListCubit?.close();
    super.dispose();
  }

  void _enterSelectionMode(Channel channel) {
    setState(() {
      _isSelectionMode = true;
      _selectedChannelIds.add(channel.id!);
      _selectedChannels.add(channel);
    });
  }

  void _toggleChannelSelection(Channel channel) {
    setState(() {
      final channelId = channel.id!;
      if (_selectedChannelIds.contains(channelId)) {
        _selectedChannelIds.remove(channelId);
        _selectedChannels.removeWhere((c) => c.id == channelId);
        if (_selectedChannelIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedChannelIds.add(channelId);
        _selectedChannels.add(channel);
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedChannelIds.clear();
      _selectedChannels.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: TabBarView(
        controller: _tabController,
        children: [_buildChatsTab(), const CallsTab()],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          _buildTabButton(
            AppLocalizations.of(context).chatTabChats,
            ImagePath.chatIcon,
            0,
          ),
          SizedBox(width: 24.w),
          _buildTabButton(
            AppLocalizations.of(context).chatTabCalls,
            ImagePath.callIcon,
            1,
          ),
        ],
      ),
      actions: [
        _buildCircularIconButton(
          icon: Icons.search,
          onPressed: () => _navigateToSearch(context),
        ),
        SizedBox(width: 8.w),
        _buildCircularIconButton(
          icon: Icons.add,
          onPressed: () async {
            final contact = await Navigator.push<ContactModel?>(
              context,
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: context.read<ChatCubit>(),
                      child: const ContactListScreen(),
                    ),
              ),
            );
            // Chosen contact → open the chat here (the contact list just returns it).
            if (contact != null && context.mounted) {
              await ChatNavigator.openOneToOneChat(context, contact);
            }
            // Refresh channel list when returning from contact screen
            _channelListCubit?.refresh();
          },
        ),
        SizedBox(width: 16.w),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupItem({
    IconData? icon,
    String? svgPath,
    required String label,
    required String value,
    Color? color,
  }) {
    final itemColor = color ?? AppColors.primaryText;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          if (svgPath != null)
            SvgIcon(assetPath: svgPath, height: 20.sp, width: 20.sp)
          else if (icon != null)
            Icon(icon, size: 20.sp, color: itemColor)
          else
            SizedBox(width: 0.sp),
          if (icon != null || svgPath != null) SizedBox(width: 12.w),
          Text(label, style: AppTextStyleSU.medium14(itemColor)),
        ],
      ),
    );
  }

  Widget _buildCircularIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 40.w,
        height: 40.h,
        decoration: BoxDecoration(
          color: AppColors.searchFieldBGColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primaryColor, size: 24.sp),
      ),
    );
  }

  Widget _buildTabButton(String label, String icon, int index) {
    final isSelected = _tabController.index == index;

    return GestureDetector(
      onTap: () {
        setState(() {});
        _tabController.animateTo(index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SvgIcon(
                assetPath: icon,
                color:
                    isSelected
                        ? AppColors.primaryColor
                        : AppColors.secondaryText,
              ),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color:
                      isSelected
                          ? AppColors.primaryColor
                          : AppColors.secondaryText,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 2.h,
            width: 94.w,
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildChatsTab() {
    final client = StreamChat.of(context).client;

    return BlocBuilder<ChannelListCubit, ChannelListState>(
      bloc: _channelListCubit,
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == ChannelListStatus.error) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.of(context).chatErrorLoadingChats,
                  style: AppTextStyleSU.medium14(AppColors.secondaryText),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => _channelListCubit?.loadChannels(),
                  child: Text(AppLocalizations.of(context).retry),
                ),
              ],
            ),
          );
        }

        final channels = state.streamChannels;

        if (channels.isEmpty) {
          return Column(
            children: [
              _buildFilterChips(),
              Expanded(child: _buildEmptyState(context)),
            ],
          );
        }

        // Apply unread filter
        final displayChannels =
            _selectedFilter == 1
                ? channels
                    .where((ch) => (ch.state?.unreadCount ?? 0) > 0)
                    .toList()
                : channels;

        // Sort: pinned first, then by last_message_at
        final sorted = List<Channel>.from(displayChannels);
        sorted.sort((a, b) {
          final aPinned = a.extraData['pinned'] == true;
          final bPinned = b.extraData['pinned'] == true;
          if (aPinned && !bPinned) return -1;
          if (!aPinned && bPinned) return 1;
          final aTime = a.lastMessageAt ?? a.createdAt;
          final bTime = b.lastMessageAt ?? b.createdAt;
          if (aTime == null && bTime == null) return 0;
          if (aTime == null) return 1;
          if (bTime == null) return -1;
          return bTime.compareTo(aTime);
        });

        return Column(
          children: [
            _buildFilterChips(),
            Expanded(
              child:
                  _selectedFilter == 1 && sorted.isEmpty
                      ? _buildNoUnreadState(context)
                      : RefreshIndicator(
                        onRefresh: () => _channelListCubit!.refresh(),
                        child: ListView.separated(
                          itemCount: sorted.length,
                          separatorBuilder: (_, __) => SizedBox(height: 6.h),
                          itemBuilder: (context, index) {
                            final channel = sorted[index];
                            return ChatListTile(
                              channel: channel,
                              isSelected: _selectedChannelIds.contains(
                                channel.id,
                              ),
                              onTap:
                                  _isSelectionMode
                                      ? () => _toggleChannelSelection(channel)
                                      : () => _navigateToChannel(
                                        context,
                                        client,
                                        channel,
                                      ),
                              onLongPress:
                                  _isSelectionMode
                                      ? null
                                      : () => _enterSelectionMode(channel),
                            );
                          },
                        ),
                      ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    if (_selectedFilter == 1) {
      return _buildNoUnreadState(context);
    }
    return _buildNoConversations();
  }

  Widget _buildNoUnreadState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgIcon(
            assetPath: ImagePath.chatIcon,
            color: AppColors.lightText,
            height: 60,
            width: 60,
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).chatNoConversations,
            style: AppTextStyleSU.semiBold16(AppColors.blackColor),
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context).chatStartNewConversation,
            style: AppTextStyleSU.regular16(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildNoConversations() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64.sp,
            color: AppColors.lightText,
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).chatNoConversationsYet,
            style: TextStyle(fontSize: 16.sp, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    if (_isSelectionMode) {
      return _buildSelectionBar();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          _buildFilterChip(AppLocalizations.of(context).chatFilterAll, 0),
          SizedBox(width: 8.w),
          _buildFilterChip(AppLocalizations.of(context).chatFilterUnread, 1),
        ],
      ),
    );
  }

  bool _isSelectedChannelGroup() {
    if (_selectedChannels.length != 1) return false;
    final channel = _selectedChannels.first;
    final currentUser = StreamChat.of(context).currentUser;
    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];
    return otherMembers.length > 1;
  }

  Widget _buildSelectionBar() {
    final count = _selectedChannelIds.length;
    final isSingle = count == 1;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      child: Row(
        children: [
          IconButton(
            onPressed: _exitSelectionMode,
            icon: Icon(
              Icons.chevron_left,
              color: AppColors.primaryColor,
              size: 24.sp,
            ),
          ),
          Text(
            '$count selected',
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: AppColors.primaryColor,
              size: 24.sp,
            ),
            color: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            offset: Offset(0, 48.h),
            onSelected: (value) => _handleSelectionAction(value),
            itemBuilder:
                (context) =>
                    isSingle
                        ? _isSelectedChannelGroup()
                            ? _buildGroupChatMenuItems()
                            : _buildDirectChatMenuItems()
                        : _buildMultiSelectMenuItems(),
          ),
        ],
      ),
    );
  }

  List<PopupMenuItem<String>> _buildGroupChatMenuItems() {
    return [
      _buildPopupItem(
        svgPath: ImagePath.personOutlinedSvg,
        label: AppLocalizations.of(context).chatGroupInfo,
        value: 'group_info',
      ),
      _buildPopupItem(
        svgPath: ImagePath.muteIcon,
        label: AppLocalizations.of(context).chatMute,
        value: 'mute',
      ),
      _buildPopupItem(
        svgPath: ImagePath.messageCheck,
        label: AppLocalizations.of(context).chatMarkAsUnread,
        value: 'mark_unread',
      ),
      _buildPopupItem(
        svgPath: ImagePath.pin,
        label: AppLocalizations.of(context).chatPinToTop,
        value: 'pin',
      ),
      _buildPopupItem(
        svgPath: ImagePath.delete,
        label: AppLocalizations.of(context).chatDeleteChat,
        value: 'delete',
      ),
      _buildPopupItem(
        label: AppLocalizations.of(context).chatReportGroup,
        value: 'report_group',
        color: AppColors.errorColor,
      ),
    ];
  }

  List<PopupMenuItem<String>> _buildDirectChatMenuItems() {
    return [
      _buildPopupItem(
        svgPath: ImagePath.personOutlinedSvg,
        label: AppLocalizations.of(context).chatProfile,
        value: 'profile',
      ),
      _buildPopupItem(
        svgPath: ImagePath.muteIcon,
        label: AppLocalizations.of(context).chatMute,
        value: 'mute',
      ),
      _buildPopupItem(
        svgPath: ImagePath.messageCheck,
        label: AppLocalizations.of(context).chatMarkAsUnread,
        value: 'mark_unread',
      ),
      _buildPopupItem(
        svgPath: ImagePath.pin,
        label: AppLocalizations.of(context).chatPinToTop,
        value: 'pin',
      ),
      _buildPopupItem(
        svgPath: ImagePath.delete,
        label: AppLocalizations.of(context).chatDeleteChat,
        value: 'delete',
      ),
      _buildPopupItem(
        label: AppLocalizations.of(context).chatBlock,
        value: 'block',
        color: AppColors.errorColor,
      ),
      _buildPopupItem(
        label: AppLocalizations.of(context).chatReport,
        value: 'report',
        color: AppColors.errorColor,
      ),
    ];
  }

  List<PopupMenuItem<String>> _buildMultiSelectMenuItems() {
    return [
      _buildPopupItem(
        svgPath: ImagePath.personAdd,
        label: AppLocalizations.of(context).chatCreateGroupChat,
        value: 'create_group',
      ),
      _buildPopupItem(
        svgPath: ImagePath.muteIcon,
        label: AppLocalizations.of(context).chatMute,
        value: 'mute',
      ),
      _buildPopupItem(
        svgPath: ImagePath.messageCheck,
        label: AppLocalizations.of(context).chatMarkAsUnread,
        value: 'mark_unread',
      ),
      _buildPopupItem(
        svgPath: ImagePath.delete,
        label: AppLocalizations.of(context).chatDeleteChats,
        value: 'delete',
      ),
    ];
  }

  void _handleSelectionAction(String value) {
    if (_selectedChannels.isEmpty) {
      _exitSelectionMode();
      return;
    }

    final channel = _selectedChannels.first;

    switch (value) {
      case 'group_info':
        _exitSelectionMode();
        _navigateToGroupInfo(context, channel);
        break;
      case 'profile':
        // TODO: Navigate to user profile
        _exitSelectionMode();
        break;
      case 'mute':
        _handleMute(channel);
        _exitSelectionMode();
        break;
      case 'mark_unread':
        _handleMarkUnread(channel);
        _exitSelectionMode();
        break;
      case 'pin':
        _handlePinToggle(channel);
        _exitSelectionMode();
        break;
      case 'delete':
        _handleDeleteChat(channel);
        _exitSelectionMode();
        break;
      case 'block':
        // TODO: Handle block user
        _exitSelectionMode();
        break;
      case 'report':
      case 'report_group':
        // TODO: Handle report
        _exitSelectionMode();
        break;
      case 'create_group':
        // TODO: Handle create group chat
        _exitSelectionMode();
        break;
    }
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedFilter == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.primaryColor
                    : AppColors.lightGrayBorderColor,
          ),
        ),
        child: Text(
          label,
          style:
              isSelected
                  ? AppTextStyleSU.bold16(AppColors.textWhiteColor)
                  : AppTextStyleSU.regular16(AppColors.primaryColor),
        ),
      ),
    );
  }

  void _handleMute(Channel channel) async {
    if (channel.isMuted) {
      try {
        await channel.unmute();
        if (mounted) {
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatChatUnmuted,
          );
        }
      } catch (e) {
        if (mounted) {
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatFailedToUnmuteChat,
          );
        }
      }
      return;
    }

    final result = await showDialog<MuteDuration>(
      context: context,
      builder: (context) => const MuteNotificationDialog(),
    );

    if (result == null) return;

    try {
      await channel.mute(expiration: result.duration);
      if (mounted) {
        Fluttertoast.showToast(
          msg:
              result == MuteDuration.forever
                  ? AppLocalizations.of(context).chatChatMuted
                  : 'Chat muted for ${result.label}',
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToMuteChat,
        );
      }
    }
  }

  void _handleMarkUnread(Channel channel) async {
    try {
      final lastMessage = channel.state?.lastMessage;
      if (lastMessage != null) {
        await channel.markUnread(lastMessage.id);
      }
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatMarkedAsUnread,
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToMarkAsUnread,
        );
      }
    }
  }

  void _handlePinToggle(Channel channel) async {
    final isPinned = channel.extraData['pinned'] == true;
    try {
      await channel.updatePartial(set: {'pinned': !isPinned});
      if (mounted) {
        Fluttertoast.showToast(
          msg:
              isPinned
                  ? AppLocalizations.of(context).chatUnpinned
                  : AppLocalizations.of(context).chatPinnedToTop,
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToUpdatePin,
        );
      }
    }
  }

  void _handleDeleteChat(Channel channel) async {
    final result = await showDialog<DeleteChatResult>(
      context: context,
      builder: (context) => const DeleteChatDialog(),
    );

    if (result == null) return;

    try {
      await channel.hide(clearHistory: true);
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatChatDeleted,
        );
        _channelListCubit?.refresh();
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToDeleteChat,
        );
      }
    }
  }

  void _navigateToGroupInfo(BuildContext context, Channel channel) {
    final client = StreamChat.of(context).client;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => StreamChat(
              client: client,
              child: GroupInfoPage(channel: channel),
            ),
      ),
    );
  }

  void _navigateToSearch(BuildContext context) {
    final client = StreamChat.of(context).client;
    final userId = StreamChat.of(context).currentUser!.id;
    final chatState = context.read<ChatCubit>().state;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => StreamChat(
              client: client,
              child: BlocProvider(
                create:
                    (_) => ChatSearchCubit(
                      chatClient: client,
                      videoClient: chatState.videoClient,
                      currentUserId: userId,
                    ),
                child: const ChatSearchScreen(),
              ),
            ),
      ),
    );
  }

  void _navigateToChannel(
    BuildContext context,
    StreamChatClient client,
    Channel channel,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => StreamChat(
              client: client,
              child: StreamChannel(
                channel: channel,
                child: const ChannelPage(),
              ),
            ),
      ),
    );
  }
}
