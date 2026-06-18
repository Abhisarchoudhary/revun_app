import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/cubit/chat_search/chat_search_cubit.dart';
import 'package:revun/app_pages/chat/cubit/chat_search/chat_search_state.dart';
import 'package:revun/app_pages/chat/model/call_log_entry.dart';
import 'package:revun/app_pages/chat/model/contact_model.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/app_pages/chat/utils/chat_navigator.dart';
import 'package:revun/app_pages/chat/widgets/contacts/contact_list_screen.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'channel_page.dart';

class ChatSearchScreen extends StatefulWidget {
  const ChatSearchScreen({super.key});

  @override
  State<ChatSearchScreen> createState() => _ChatSearchScreenState();
}

class _ChatSearchScreenState extends State<ChatSearchScreen> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();

  static const int _previewCount = 2;

  // Tracks which sections are expanded in the "All" tab
  final Set<ChatSearchFilter> _expandedSections = {};

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _expandedSections.clear();
    context.read<ChatSearchCubit>().search(query);
  }

  void _clearSearch() {
    _textController.clear();
    _expandedSections.clear();
    context.read<ChatSearchCubit>().clearSearch();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: BlocBuilder<ChatSearchCubit, ChatSearchState>(
        builder: (context, state) {
          return Column(
            children: [
              _buildFilterChips(state),
              Expanded(child: _buildBody(state)),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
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
      titleSpacing: 0,
      title: TextField(
        controller: _textController,
        focusNode: _focusNode,
        onChanged: _onSearchChanged,
        style: AppTextStyleSU.regular14(AppColors.primaryText),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).search,
          hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.secondaryText,
            size: 20.sp,
          ),
          suffixIcon: BlocBuilder<ChatSearchCubit, ChatSearchState>(
            builder: (context, state) {
              if (state.query.isEmpty) return const SizedBox.shrink();
              return IconButton(
                onPressed: _clearSearch,
                icon: Icon(
                  Icons.close,
                  color: AppColors.secondaryText,
                  size: 18.sp,
                ),
              );
            },
          ),
          fillColor: AppColors.selectedBGColor,
          filled: true,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.selectedBGColor),
            borderRadius: BorderRadius.circular(32),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32),
            borderSide: const BorderSide(
              color: AppColors.selectedBGColor,
              width: 2,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(32),
            borderSide: const BorderSide(
              color: AppColors.selectedBGColor,
              width: 2,
            ),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
      actions: [
        SizedBox(width: 8.w),
        _buildCircularIconButton(
          icon: Icons.add,
          onPressed: () async {
            final contact = await Navigator.push<ContactModel?>(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<ChatCubit>(),
                  child: const ContactListScreen(),
                ),
              ),
            );
            if (contact != null && context.mounted) {
              await ChatNavigator.openOneToOneChat(context, contact);
            }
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

  Widget _buildFilterChips(ChatSearchState state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(
              AppLocalizations.of(context).chatSearchFilterAll,
              ChatSearchFilter.all,
              state.filter,
            ),
            SizedBox(width: 8.w),
            _buildFilterChip(
              AppLocalizations.of(context).chatSearchFilterCalls,
              ChatSearchFilter.calls,
              state.filter,
            ),
            SizedBox(width: 8.w),
            _buildFilterChip(
              AppLocalizations.of(context).chatSearchFilterChats,
              ChatSearchFilter.chats,
              state.filter,
            ),
            SizedBox(width: 8.w),
            _buildFilterChip(
              AppLocalizations.of(context).chatSearchFilterContacts,
              ChatSearchFilter.contacts,
              state.filter,
            ),
            SizedBox(width: 8.w),
            _buildFilterChip(
              AppLocalizations.of(context).chatSearchFilterTranscripts,
              ChatSearchFilter.transcripts,
              state.filter,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    ChatSearchFilter filter,
    ChatSearchFilter selected,
  ) {
    final isSelected = filter == selected;

    return GestureDetector(
      onTap: () {
        context.read<ChatSearchCubit>().setFilter(filter);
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

  Widget _buildBody(ChatSearchState state) {
    if (state.query.isEmpty) {
      return _buildEmptyState();
    }

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == ChatSearchStatus.error) {
      return Center(
        child: Text(
          AppLocalizations.of(context).somethingWentWrong,
          style: AppTextStyleSU.regular14(AppColors.secondaryText),
        ),
      );
    }

    if (!state.hasResults) {
      return Center(
        child: Text(
          AppLocalizations.of(context).chatSearchNoResults,
          style: AppTextStyleSU.regular14(AppColors.secondaryText),
        ),
      );
    }

    final isAllTab = state.filter == ChatSearchFilter.all;

    return ListView(
      padding: EdgeInsets.only(bottom: 80.h),
      children: [
        // "Search results for" header (All tab only)
        if (isAllTab) _buildSearchResultsHeader(state),

        // Calls section
        if (_shouldShowSection(state.filter, ChatSearchFilter.calls) &&
            state.callResults.isNotEmpty)
          _buildCallsSection(state),

        // Chats section
        if (_shouldShowSection(state.filter, ChatSearchFilter.chats) &&
            state.chatResults.isNotEmpty)
          _buildChatsSection(state),

        // Contacts section
        if (_shouldShowSection(state.filter, ChatSearchFilter.contacts) &&
            state.contactResults.isNotEmpty)
          _buildContactsSection(state),

        // Transcripts section
        if (_shouldShowSection(state.filter, ChatSearchFilter.transcripts) &&
            state.transcriptResults.isNotEmpty)
          _buildTranscriptsSection(state),
      ],
    );
  }

  bool _shouldShowSection(
    ChatSearchFilter activeFilter,
    ChatSearchFilter section,
  ) {
    return activeFilter == ChatSearchFilter.all || activeFilter == section;
  }

  Widget _buildSearchResultsHeader(ChatSearchState state) {
    final totalCount = state.totalResults;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.regular14(AppColors.secondaryText),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).chatSearchResultsFor,
            ),
            TextSpan(
              text: '"${state.query}"',
              style: AppTextStyleSU.semiBold14(AppColors.primaryText),
            ),
            TextSpan(text: '  $totalCount results'),
          ],
        ),
      ),
    );
  }

  /// Number of items to show for a section based on tab and expanded state
  int _visibleCount(
    ChatSearchFilter section,
    int total,
    ChatSearchFilter activeFilter,
  ) {
    if (activeFilter != ChatSearchFilter.all) return total;
    if (_expandedSections.contains(section)) return total;
    return total > _previewCount ? _previewCount : total;
  }

  bool _canLoadMore(
    ChatSearchFilter section,
    int total,
    ChatSearchFilter activeFilter,
  ) {
    if (activeFilter != ChatSearchFilter.all) return false;
    if (_expandedSections.contains(section)) return false;
    return total > _previewCount;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64.sp, color: AppColors.lightText),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).chatSearchEmptyHint,
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  // ─── Section builders ─────────────────────────────────────────────────

  Widget _buildSectionHeader({required String title, required int count}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Text(
            title,
            style: AppTextStyleSU.semiBold14(AppColors.secondaryText),
          ),
          SizedBox(width: 8.w),
          Text(
            '$count results',
            style: AppTextStyleSU.regular12(AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context).chatSearchLoadMore,
              style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Calls section ────────────────────────────────────────────────────

  Widget _buildCallsSection(ChatSearchState state) {
    final total = state.callResults.length;
    final visible = _visibleCount(ChatSearchFilter.calls, total, state.filter);
    final showLoadMore = _canLoadMore(
      ChatSearchFilter.calls,
      total,
      state.filter,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: AppLocalizations.of(context).chatSearchFilterCalls,
          count: total,
        ),
        ...state.callResults.take(visible).map((call) => _buildCallTile(call)),
        if (showLoadMore)
          _buildLoadMoreButton(
            onTap: () {
              setState(() => _expandedSections.add(ChatSearchFilter.calls));
            },
          ),
      ],
    );
  }

  Widget _buildCallTile(CallLogEntry call) {
    final otherUser = call.otherParticipant;
    final name =
        otherUser?.name ?? AppLocalizations.of(context).chatSearchUnknown;
    final imageUrl = otherUser?.image;
    final initials = getInitials(name);
    final isMissed = call.isMissed || call.isRejected;

    return InkWell(
      onTap: () {
        // TODO: Initiate call or show call detail
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            _buildAvatar(imageUrl, initials),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyleSU.medium14(
                      isMissed ? AppColors.errorColor : AppColors.primaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        call.isVideo ? Icons.videocam : Icons.phone,
                        size: 14.sp,
                        color: AppColors.secondaryText,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        _callStatusText(call),
                        style: AppTextStyleSU.regular12(
                          AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              _formatTimestamp(call.createdAt),
              style: AppTextStyleSU.regular12(AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }

  String _callStatusText(CallLogEntry call) {
    final l10n = AppLocalizations.of(context);
    if (call.isMissed) return l10n.chatSearchMissedCall;
    if (call.isRejected) return l10n.chatSearchDeclined;
    if (call.isOngoing) return l10n.chatSearchOngoing;
    if (call.isVideo) return l10n.chatSearchVideoCall;
    return l10n.chatSearchVoiceCall;
  }

  // ─── Chats section ────────────────────────────────────────────────────

  Widget _buildChatsSection(ChatSearchState state) {
    final total = state.chatResults.length;
    final visible = _visibleCount(ChatSearchFilter.chats, total, state.filter);
    final showLoadMore = _canLoadMore(
      ChatSearchFilter.chats,
      total,
      state.filter,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: AppLocalizations.of(context).chatSearchFilterChats,
          count: total,
        ),
        ...state.chatResults
            .take(visible)
            .map((channel) => _buildChatTile(channel)),
        if (showLoadMore)
          _buildLoadMoreButton(
            onTap: () {
              setState(() => _expandedSections.add(ChatSearchFilter.chats));
            },
          ),
      ],
    );
  }

  Widget _buildChatTile(Channel channel) {
    final currentUser = StreamChat.of(context).currentUser;
    final channelState = channel.state;
    final otherMembers =
        channelState?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    final displayName = _getChannelDisplayName(channel, otherMembers);
    final avatarUrl = _getChannelAvatarUrl(channel, otherMembers);
    final initials = getInitials(displayName);
    final lastMessage = channelState?.lastMessage;
    final lastMessageText =
        lastMessage?.text ?? AppLocalizations.of(context).chatSearchNoMessages;

    return InkWell(
      onTap: () => _navigateToChannel(channel),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            _buildAvatar(avatarUrl, initials),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: AppTextStyleSU.medium14(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    lastMessageText,
                    style: AppTextStyleSU.regular12(AppColors.secondaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (lastMessage?.createdAt != null)
              Text(
                _formatTimestamp(lastMessage!.createdAt),
                style: AppTextStyleSU.regular12(AppColors.secondaryText),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Contacts section ─────────────────────────────────────────────────

  Widget _buildContactsSection(ChatSearchState state) {
    final total = state.contactResults.length;
    final visible = _visibleCount(
      ChatSearchFilter.contacts,
      total,
      state.filter,
    );
    final showLoadMore = _canLoadMore(
      ChatSearchFilter.contacts,
      total,
      state.filter,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: AppLocalizations.of(context).chatSearchFilterContacts,
          count: total,
        ),
        ...state.contactResults
            .take(visible)
            .map((contact) => _buildContactTile(contact)),
        if (showLoadMore)
          _buildLoadMoreButton(
            onTap: () {
              setState(() => _expandedSections.add(ChatSearchFilter.contacts));
            },
          ),
      ],
    );
  }

  Widget _buildContactTile(ContactModel contact) {
    final initials = contact.initials;

    return InkWell(
      onTap: () {
        // TODO: Navigate to contact profile or start chat
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            _buildAvatar(contact.avatarUrl, initials),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                contact.name,
                style: AppTextStyleSU.medium14(AppColors.primaryText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Transcripts section ──────────────────────────────────────────────

  Widget _buildTranscriptsSection(ChatSearchState state) {
    final total = state.transcriptResults.length;
    final visible = _visibleCount(
      ChatSearchFilter.transcripts,
      total,
      state.filter,
    );
    final showLoadMore = _canLoadMore(
      ChatSearchFilter.transcripts,
      total,
      state.filter,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: AppLocalizations.of(context).chatSearchFilterTranscripts,
          count: total,
        ),
        ...state.transcriptResults
            .take(visible)
            .map((response) => _buildTranscriptTile(response)),
        if (showLoadMore)
          _buildLoadMoreButton(
            onTap: () {
              setState(
                () => _expandedSections.add(ChatSearchFilter.transcripts),
              );
            },
          ),
      ],
    );
  }

  Widget _buildTranscriptTile(GetMessageResponse response) {
    final message = response.message;
    final user = message.user;
    final name = user?.name ?? '';
    final imageUrl = user?.image;
    final initials = getInitials(name);
    final text = message.text ?? '';
    final query = _textController.text.trim();

    return InkWell(
      onTap: () {
        // TODO: Navigate to message in channel
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAvatar(imageUrl, initials),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: AppTextStyleSU.medium14(AppColors.primaryText),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatTimestamp(message.createdAt),
                        style: AppTextStyleSU.regular12(
                          AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  _buildHighlightedText(text, query),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Shared helpers ───────────────────────────────────────────────────

  Widget _buildAvatar(String? imageUrl, String initials) {
    return CircleAvatar(
      radius: 22.r,
      backgroundColor: AppColors.searchFieldBGColor,
      backgroundImage:
          imageUrl != null ? CachedNetworkImageProvider(imageUrl) : null,
      child:
          imageUrl == null
              ? Text(
                initials,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryText,
                ),
              )
              : null,
    );
  }

  Widget _buildHighlightedText(String text, String query) {
    if (query.isEmpty) {
      return Text(
        text,
        style: AppTextStyleSU.regular13(AppColors.secondaryText),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);

    if (index < 0) {
      return Text(
        text,
        style: AppTextStyleSU.regular13(AppColors.secondaryText),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }

    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: AppTextStyleSU.regular13(AppColors.secondaryText),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: AppTextStyleSU.semiBold13(AppColors.primaryColor),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final diff = today.difference(messageDate).inDays;

    if (diff == 0) {
      return DateFormat('h:mm a').format(dateTime);
    } else if (diff == 1) {
      return AppLocalizations.of(context).chatSearchYesterday;
    } else if (diff < 7) {
      return DateFormat('EEEE').format(dateTime);
    } else {
      return DateFormat('dd/MM/yy').format(dateTime);
    }
  }

  String _getChannelDisplayName(Channel channel, List<Member> otherMembers) {
    final l10n = AppLocalizations.of(context);
    final channelName = channel.extraData['name'] as String?;
    if (channelName != null && channelName.isNotEmpty) return channelName;

    if (otherMembers.length == 1) {
      final user = otherMembers.first.user;
      return user?.name ?? user?.id ?? l10n.chatSearchUnknown;
    }

    if (otherMembers.isNotEmpty) {
      final names =
          otherMembers
              .take(2)
              .map((m) => m.user?.name ?? m.user?.id ?? l10n.chatSearchUnknown)
              .toList();
      if (otherMembers.length > 2) {
        return '${names.join(', ')}, & +${otherMembers.length - 2}';
      }
      return names.join(', ');
    }

    return l10n.chatSearchUnknownChat;
  }

  String? _getChannelAvatarUrl(Channel channel, List<Member> otherMembers) {
    final channelImage = channel.extraData['image'] as String?;
    if (channelImage != null && channelImage.isNotEmpty) return channelImage;

    if (otherMembers.isNotEmpty) return otherMembers.first.user?.image;

    return null;
  }

  void _navigateToChannel(Channel channel) {
    final client = StreamChat.of(context).client;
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
