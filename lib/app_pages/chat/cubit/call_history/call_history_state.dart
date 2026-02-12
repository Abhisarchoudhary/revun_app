import 'package:equatable/equatable.dart';
import 'package:rypm_app/app_pages/chat/model/call_log_entry.dart';

/// Enum representing the status of the call history loading
enum CallHistoryStatus { initial, loading, loaded, loadingMore, error }

/// Filter options for call history
enum CallFilterType { all, missed }

/// State class for call history
class CallHistoryState extends Equatable {
  final CallHistoryStatus status;
  final List<CallLogEntry> callHistory;
  final CallFilterType filter;
  final String? errorMessage;
  final bool hasMore;
  final String? nextCursor;

  const CallHistoryState({
    this.status = CallHistoryStatus.initial,
    this.callHistory = const [],
    this.filter = CallFilterType.all,
    this.errorMessage,
    this.hasMore = false,
    this.nextCursor,
  });

  /// Whether the state is in initial loading
  bool get isLoading => status == CallHistoryStatus.loading;

  /// Whether loading more calls
  bool get isLoadingMore => status == CallHistoryStatus.loadingMore;

  /// Whether there's an error
  bool get hasError => status == CallHistoryStatus.error;

  /// Get filtered calls based on current filter
  List<CallLogEntry> get filteredCalls {
    switch (filter) {
      case CallFilterType.all:
        return callHistory;
      case CallFilterType.missed:
        return callHistory
            .where(
              (call) =>
                  call.status == CallLogStatus.missed ||
                  call.status == CallLogStatus.rejected,
            )
            .toList();
    }
  }

  /// Group calls by date for display
  Map<String, List<CallLogEntry>> get groupedCalls {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<CallLogEntry>> grouped = {};

    for (final call in filteredCalls) {
      final callDate = DateTime(
        call.createdAt.year,
        call.createdAt.month,
        call.createdAt.day,
      );

      String key;
      if (callDate == today) {
        key = 'Today';
      } else if (callDate == yesterday) {
        key = 'Yesterday';
      } else {
        // Format as "Thursday, 15 May"
        key = _formatDateHeader(call.createdAt);
      }

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(call);
    }

    return grouped;
  }

  String _formatDateHeader(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final weekday = weekdays[date.weekday - 1];
    final day = date.day;
    final month = months[date.month - 1];

    return '$weekday, $day $month';
  }

  CallHistoryState copyWith({
    CallHistoryStatus? status,
    List<CallLogEntry>? callHistory,
    CallFilterType? filter,
    String? errorMessage,
    bool? hasMore,
    String? nextCursor,
  }) {
    return CallHistoryState(
      status: status ?? this.status,
      callHistory: callHistory ?? this.callHistory,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor,
    );
  }

  @override
  List<Object?> get props => [
    status,
    callHistory,
    filter,
    errorMessage,
    hasMore,
    nextCursor,
  ];
}
