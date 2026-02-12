import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/chat/widgets/contacts/contact_list_screen.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'package:rypm_app/theme/app_colors.dart';
import 'calls_tab.dart';
import 'channel_page.dart';
import 'chat_list_tile.dart';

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
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _channelListController?.dispose();
    super.dispose();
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
          onPressed: () {
            // TODO: Implement search
          },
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
        child: Icon(icon, color: AppColors.primaryColor, size: 20.sp),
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
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color:
                      isSelected
                          ? AppColors.primaryColor
                          : AppColors.secondaryText,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Container(
            height: 2.h,
            width: 70.w,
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
                onTap: () => _navigateToChannel(context, client, channel),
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
          // Add extra margin from top, because Expanded will not work inside scroll view.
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
            style: AppTextStyleSU.semiBold14(AppColors.blackColor),
          ),
          SizedBox(height: 8.h),
          Text(
            "Start a new conversation to get started",
            // style: TextStyle(fontSize: 14.sp, color: AppColors.lightText),
            style: AppTextStyleSU.regular12(AppColors.primaryColor),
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
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.primaryText,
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
