import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat_search/chat_search_cubit.dart';
import 'package:rypm_app/app_pages/chat/widgets/contacts/contact_list_screen.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'package:rypm_app/theme/app_colors.dart';
import 'calls_tab.dart';
import 'channel_page.dart';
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
  StreamChannelListController? _channelListController;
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
    if (_channelListController == null) {
      _initChannelListController();
    }
  }

  void _initChannelListController() {
    final client = StreamChat.of(context).client;
    final userId = StreamChat.of(context).currentUser!.id;

    _channelListController = StreamChannelListController(
      client: client,
      filter: Filter.in_('members', [userId]),
      channelStateSort: const [SortOption('last_message_at')],
      eventHandler: _BlockAwareChannelListEventHandler(client),
    );

    _channelListController!.addListener(_onChannelListLoaded);
  }

  bool _blockedChannelsFetched = false;

  void _onChannelListLoaded() {
    if (_blockedChannelsFetched) return;
    final controller = _channelListController;
    if (controller == null) return;

    // Wait until channels have loaded successfully
    try {
      controller.currentItems;
    } catch (_) {
      return;
    }

    _blockedChannelsFetched = true;
    _fetchBlockedUserChannels();
  }

  Future<void> _fetchBlockedUserChannels() async {
    final client = StreamChat.of(context).client;
    final controller = _channelListController;
    if (controller == null) return;

    try {
      final userId = client.state.currentUser?.id;
      if (userId == null) return;

      // Query hidden channels (blocked user channels are marked hidden)
      final hiddenChannels =
          await client
              .queryChannels(
                filter: Filter.and([
                  Filter.in_('members', [userId]),
                  Filter.equal('hidden', true),
                ]),
                channelStateSort: const [SortOption('last_message_at')],
              )
              .last;

      if (hiddenChannels.isEmpty || !mounted) return;

      final currentChannels = controller.currentItems;
      final existingCids = currentChannels.map((c) => c.cid).toSet();

      final channelsToAdd =
          hiddenChannels.where((c) => !existingCids.contains(c.cid)).toList();

      if (channelsToAdd.isNotEmpty) {
        controller.channels = [...currentChannels, ...channelsToAdd];
      }
    } catch (_) {
      // Best-effort — blocked user channels are optional
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _channelListController?.removeListener(_onChannelListLoaded);
    _channelListController?.dispose();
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
          _buildTabButton('Chats', ImagePath.chatIcon, 0),
          SizedBox(width: 24.w),
          _buildTabButton('Calls', ImagePath.callIcon, 1),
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
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ContactListScreen()),
            );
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
            SvgIcon(
              assetPath: svgPath,
              height: 20.sp,
              width: 20.sp,
              // color: itemColor,
            )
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

    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: StreamChannelListView(
            controller: _channelListController!,
            separatorBuilder: (_, __, ___) => SizedBox(height: 6.h),
            itemBuilder: (context, channels, index, defaultWidget) {
              // On first item, check if any channel has unread messages
              if (_selectedFilter == 1 && index == 0) {
                final hasUnread = channels.any(
                  (channel) => (channel.state?.unreadCount ?? 0) > 0,
                );
                if (!hasUnread) {
                  // Return empty state for index 0, and SizedBox.shrink for rest
                  return _buildNoUnreadState(context);
                }
              }

              final channel = channels[index];

              // Filter for unread if selected
              if (_selectedFilter == 1) {
                final unreadCount = channel.state?.unreadCount ?? 0;
                if (unreadCount == 0) {
                  return const SizedBox.shrink();
                }
              }

              return ChatListTile(
                channel: channel,
                isSelected: _selectedChannelIds.contains(channel.id),
                onTap:
                    _isSelectionMode
                        ? () => _toggleChannelSelection(channel)
                        : () => _navigateToChannel(context, client, channel),
                onLongPress:
                    _isSelectionMode
                        ? null
                        : () => _enterSelectionMode(channel),
              );
            },
            emptyBuilder: (context) => _buildEmptyState(context),
            loadingBuilder:
                (context) => const Center(child: CircularProgressIndicator()),
            errorBuilder:
                (context, error) =>
                    Center(child: Text('Error loading chats: $error')),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    if (_selectedFilter == 1) {
      return _buildNoUnreadState(context);
    }
    return _buildNoConversations();
  }

  Widget _buildNoUnreadState(BuildContext context) {
    var deviceHeight = MediaQuery.of(context).size.height;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: deviceHeight * 0.2),
          SvgIcon(
            assetPath: ImagePath.chatIcon,
            color: AppColors.lightText,
            height: 60,
            width: 60,
          ),
          SizedBox(height: 16.h),
          Text(
            'No conversations',
            style: AppTextStyleSU.semiBold16(AppColors.blackColor),
          ),
          SizedBox(height: 8.h),
          Text(
            "Start a new conversation to get started",
            // style: TextStyle(fontSize: 14.sp, color: AppColors.lightText),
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
            'No conversations yet',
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
          _buildFilterChip('All', 0),
          SizedBox(width: 8.w),
          _buildFilterChip('Unread', 1),
        ],
      ),
    );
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
            onSelected: (value) {
              // TODO: Implement selection actions
              _exitSelectionMode();
            },
            itemBuilder:
                (context) =>
                    isSingle
                        ? [
                          _buildPopupItem(
                            icon: Icons.person_outline_rounded,
                            svgPath: ImagePath.personOutlinedSvg,
                            label: 'Profile',
                            value: 'profile',
                          ),
                          _buildPopupItem(
                            icon: Icons.notifications_off_outlined,
                            svgPath: ImagePath.muteIcon,
                            label: 'Mute',
                            value: 'mute',
                          ),
                          _buildPopupItem(
                            icon: Icons.mark_email_unread_outlined,
                            svgPath: ImagePath.messageCheck,
                            label: 'Mark as unread',
                            value: 'mark_unread',
                          ),
                          _buildPopupItem(
                            icon: Icons.push_pin_outlined,
                            svgPath: ImagePath.pin,
                            label: 'Pin to top',
                            value: 'pin',
                          ),
                          _buildPopupItem(
                            icon: Icons.delete_outline,
                            svgPath: ImagePath.delete,
                            label: 'Delete chat',
                            value: 'delete',
                          ),
                          _buildPopupItem(
                            label: 'Block',
                            value: 'block',
                            color: AppColors.errorColor,
                          ),
                          _buildPopupItem(
                            label: 'Report',
                            value: 'report',
                            color: AppColors.errorColor,
                          ),
                        ]
                        : [
                          _buildPopupItem(
                            icon: Icons.group_add_outlined,
                            svgPath: ImagePath.personAdd,
                            label: 'Create group chat',
                            value: 'create_group',
                          ),
                          _buildPopupItem(
                            icon: Icons.notifications_off_outlined,
                            svgPath: ImagePath.muteIcon,
                            label: 'Mute',
                            value: 'mute',
                          ),
                          _buildPopupItem(
                            icon: Icons.mark_email_unread_outlined,
                            svgPath: ImagePath.messageCheck,
                            label: 'Mark as unread',
                            value: 'mark_unread',
                          ),
                          _buildPopupItem(
                            icon: Icons.delete_outline,
                            svgPath: ImagePath.delete,
                            label: 'Delete chats',
                            value: 'delete',
                          ),
                        ],
          ),
        ],
      ),
    );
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

/// Custom event handler that keeps blocked user channels visible in the list.
///
/// When a user is blocked, Stream Chat hides the 1-on-1 channel and fires a
/// `channel.hidden` event. The default handler removes it from the list.
/// This handler skips removal if the channel was hidden due to blocking.
class _BlockAwareChannelListEventHandler with StreamChannelListEventHandler {
  _BlockAwareChannelListEventHandler(this._client);

  final StreamChatClient _client;

  @override
  void onChannelHidden(Event event, StreamChannelListController controller) {
    final channelCid = event.cid ?? event.channel?.cid;
    if (channelCid == null) {
      super.onChannelHidden(event, controller);
      return;
    }

    // Check if this channel's other member is blocked
    final currentUser = _client.state.currentUser;
    final blockedUserIds = currentUser?.blockedUserIds ?? [];
    if (blockedUserIds.isEmpty) {
      super.onChannelHidden(event, controller);
      return;
    }

    final channels = controller.currentItems;
    final channel = channels.where((c) => c.cid == channelCid).firstOrNull;

    if (channel != null) {
      final otherMembers =
          channel.state?.members
              .where((m) => m.userId != currentUser?.id)
              .toList() ??
          [];
      final isBlockedUserChannel =
          otherMembers.isNotEmpty &&
          blockedUserIds.contains(otherMembers.first.userId);

      if (isBlockedUserChannel) {
        // Keep blocked user channels in the list — don't remove
        return;
      }
    }

    super.onChannelHidden(event, controller);
  }
}
