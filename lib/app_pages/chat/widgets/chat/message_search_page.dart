import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class MessageSearchPage extends StatefulWidget {
  const MessageSearchPage({super.key});

  @override
  State<MessageSearchPage> createState() => _MessageSearchPageState();
}

class _MessageSearchPageState extends State<MessageSearchPage> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();

  late final StreamMessageSearchListController _searchController;
  Timer? _debounce;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasSearched) {
      final client = StreamChatCore.of(context).client;
      final currentUserId = client.state.currentUser?.id ?? '';
      _searchController = StreamMessageSearchListController(
        client: client,
        filter: Filter.in_('members', [currentUserId]),
        searchQuery: '',
      );
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        setState(() => _hasSearched = false);
        return;
      }

      setState(() => _hasSearched = true);

      // Update query on the existing controller and reload.
      _searchController
        ..searchQuery = trimmed
        ..doInitialLoad();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        titleSpacing: 0,
        title: TextField(
          controller: _textController,
          focusNode: _focusNode,
          onChanged: _onSearchChanged,
          style: AppTextStyleSU.regular14(AppColors.primaryText),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).messageSearchSearchTerm,
            hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
            prefixIcon: Icon(
              Icons.search,
              color: AppColors.secondaryText,
              size: 20.sp,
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
        actions: [SizedBox(width: 8.r)],
      ),
      body: _hasSearched ? _buildSearchResults() : _buildEmptyState(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        AppLocalizations.of(context).messageSearchSearchForMessages,
        style: AppTextStyleSU.regular14(AppColors.secondaryText),
      ),
    );
  }

  Widget _buildSearchResults() {
    return StreamMessageSearchListView(
      controller: _searchController,
      onMessageTap: (response) {
        Navigator.pop(context, response.message.id);
      },
      itemBuilder: (context, responses, index, defaultWidget) {
        return _buildSearchResultTile(responses[index]);
      },
      separatorBuilder: (context, responses, index) {
        return Divider(
          height: 1,
          color: AppColors.lightGrayBorderColor,
          indent: 72.w,
        );
      },
      emptyBuilder:
          (_) => Center(
            child: Text(
              AppLocalizations.of(context).messageSearchNoResultsFound,
              style: AppTextStyleSU.regular14(AppColors.secondaryText),
            ),
          ),
      loadingBuilder: (_) => const Center(child: CircularProgressIndicator()),
      errorBuilder:
          (_, __) => Center(
            child: Text(
              AppLocalizations.of(context).somethingWentWrong,
              style: AppTextStyleSU.regular14(AppColors.secondaryText),
            ),
          ),
    );
  }

  Widget _buildSearchResultTile(GetMessageResponse response) {
    final message = response.message;
    final user = message.user;
    final name = user?.name ?? '';
    final imageUrl = user?.image;
    final initials = getInitials(name);
    final text = message.text ?? '';

    final time = message.createdAt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);
    final diff = today.difference(messageDate).inDays;

    String timeLabel;
    if (diff == 0) {
      final hour = time.hour;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      timeLabel = '$displayHour:$minute $period';
    } else if (diff == 1) {
      timeLabel = AppLocalizations.of(context).messageSearchYesterday;
    } else {
      timeLabel = '${time.day}/${time.month}/${time.year}';
    }

    final query = _textController.text.trim();

    return InkWell(
      onTap: () => Navigator.pop(context, message.id),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: AppColors.searchFieldBGColor,
              backgroundImage:
                  imageUrl != null
                      ? CachedNetworkImageProvider(imageUrl)
                      : null,
              child:
                  imageUrl == null
                      ? Text(
                        initials,
                        style: AppTextStyleSU.semiBold12(
                          AppColors.primaryColor,
                        ),
                      )
                      : null,
            ),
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
                          style: AppTextStyleSU.semiBold14(
                            AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        timeLabel,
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
}
