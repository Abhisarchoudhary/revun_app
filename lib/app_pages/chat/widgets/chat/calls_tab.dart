import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/cubit/call_history/call_history_cubit.dart';
import 'package:revun/app_pages/chat/cubit/call_history/call_history_state.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_state.dart';
import 'package:revun/app_pages/chat/widgets/chat/call_history_item.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, chatState) {
        // Check if video client is ready
        if (chatState.status != ChatStatus.connected ||
            chatState.videoClient == null ||
            chatState.userId == null) {
          return _buildLoadingState(context);
        }

        // Provide CallHistoryCubit
        return BlocProvider(
          create:
              (context) => CallHistoryCubit(
                videoClient: chatState.videoClient!,
                currentUserId: chatState.userId!,
              ),
          child: const _CallsTabContent(),
        );
      },
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primaryColor),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).loading,
            style: TextStyle(fontSize: 14.sp, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _CallsTabContent extends StatelessWidget {
  const _CallsTabContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CallHistoryCubit, CallHistoryState>(
      builder: (context, state) {
        return Column(
          children: [
            // Filter chips
            _buildFilterChips(context, state),

            // Call list
            Expanded(child: _buildCallList(context, state)),
          ],
        );
      },
    );
  }

  Widget _buildFilterChips(BuildContext context, CallHistoryState state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          _buildFilterChip(
            context,
            AppLocalizations.of(context).chatCallFilterAll,
            CallFilterType.all,
            state.filter == CallFilterType.all,
          ),
          SizedBox(width: 8.w),
          _buildFilterChip(
            context,
            AppLocalizations.of(context).chatCallFilterMissed,
            CallFilterType.missed,
            state.filter == CallFilterType.missed,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    CallFilterType filterType,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        context.read<CallHistoryCubit>().setFilter(filterType);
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

  Widget _buildCallList(BuildContext context, CallHistoryState state) {
    if (state.isLoading) {
      return _buildLoadingState(context);
    }

    if (state.hasError) {
      return _buildErrorState(context, state.errorMessage);
    }

    if (state.callHistory.isEmpty) {
      return _buildEmptyState(context);
    }

    final filteredCalls = state.filteredCalls;
    if (filteredCalls.isEmpty) {
      return _buildNoFilteredCallsState(context, state.filter);
    }

    // Group calls by date
    final groupedCalls = state.groupedCalls;

    // Get bottom padding for navbar
    final bottomPadding = MediaQuery.of(context).padding.bottom + 80.h;

    return RefreshIndicator(
      onRefresh: () => context.read<CallHistoryCubit>().refreshCallHistory(),
      child: ListView.builder(
        padding: EdgeInsets.only(bottom: bottomPadding),
        itemCount: _calculateTotalItems(groupedCalls),
        itemBuilder: (context, index) {
          return _buildListItem(context, groupedCalls, index, state);
        },
      ),
    );
  }

  int _calculateTotalItems(Map<String, List<dynamic>> groupedCalls) {
    int total = 0;
    for (final entry in groupedCalls.entries) {
      total += 1; // Header
      total += entry.value.length; // Items
    }
    return total;
  }

  Widget _buildListItem(
    BuildContext context,
    Map<String, List<dynamic>> groupedCalls,
    int index,
    CallHistoryState state,
  ) {
    int currentIndex = 0;

    for (final entry in groupedCalls.entries) {
      // Check if this index is the header
      if (currentIndex == index) {
        return _buildDateHeader(entry.key);
      }
      currentIndex++;

      // Check if this index is one of the items
      for (int i = 0; i < entry.value.length; i++) {
        if (currentIndex == index) {
          final call = entry.value[i];
          final isLastItem =
              currentIndex == _calculateTotalItems(groupedCalls) - 1;

          // Show load more button at the end if there are more calls
          if (isLastItem &&
              state.hasMore &&
              state.filter == CallFilterType.all) {
            return Column(
              children: [
                CallHistoryItem(
                  call: call,
                  onTap: () => _onCallTap(context, call),
                ),
                _buildLoadMoreButton(context, state),
              ],
            );
          }

          return CallHistoryItem(
            call: call,
            onTap: () => _onCallTap(context, call),
          );
        }
        currentIndex++;
      }
    }

    return const SizedBox.shrink();
  }

  Widget _buildDateHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.h, bottom: 8.h),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold14(AppColors.secondaryText),
      ),
    );
  }

  Widget _buildLoadMoreButton(BuildContext context, CallHistoryState state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: GestureDetector(
        onTap:
            state.isLoadingMore
                ? null
                : () => context.read<CallHistoryCubit>().loadMoreCalls(),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.lightGrayBorderColor),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.isLoadingMore) ...[
                SizedBox(
                  width: 16.w,
                  height: 16.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context).loading,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.primaryText,
                  ),
                ),
              ] else ...[
                Icon(Icons.phone, size: 16.sp, color: AppColors.primaryColor),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context).chatCallLoadMore,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onCallTap(BuildContext context, dynamic call) {
    // TODO: Implement call detail or initiate new call
    // Could navigate to call detail screen or start a new call
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primaryColor),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).chatCallLoadingHistory,
            style: TextStyle(fontSize: 14.sp, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String? errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.phone_outlined, size: 64.sp, color: AppColors.lightText),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).chatCallLoadHistoryFailed,
            style: TextStyle(fontSize: 16.sp, color: AppColors.secondaryText),
          ),
          if (errorMessage != null) ...[
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                errorMessage,
                style: TextStyle(fontSize: 12.sp, color: AppColors.errorColor),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: () => context.read<CallHistoryCubit>().refreshCallHistory(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryColor),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.refresh,
                    size: 16.sp,
                    color: AppColors.primaryColor,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    AppLocalizations.of(context).retry,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.phone_outlined, size: 64.sp, color: AppColors.lightText),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context).chatCallEmptyTitle,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context).chatCallEmptySubtitle,
            style: TextStyle(fontSize: 14.sp, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildNoFilteredCallsState(
    BuildContext context,
    CallFilterType filter,
  ) {
    final l10n = AppLocalizations.of(context);
    final isMissed = filter != CallFilterType.all;
    final title =
        isMissed ? l10n.chatCallNoMissedCallsTitle : l10n.chatCallNoCallsTitle;
    final subtitle =
        isMissed
            ? l10n.chatCallNoMissedCallsSubtitle
            : l10n.chatCallNoCallsSubtitle;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.phone_outlined, size: 64.sp, color: AppColors.lightText),
          SizedBox(height: 16.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14.sp, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}
