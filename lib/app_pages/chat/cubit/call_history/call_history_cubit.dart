import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/chat/model/call_log_entry.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'call_history_state.dart';

class CallHistoryCubit extends Cubit<CallHistoryState> {
  final StreamVideo videoClient;
  final String currentUserId;
  final List<StreamSubscription> _subscriptions = [];

  CallHistoryCubit({required this.videoClient, required this.currentUserId})
    : super(const CallHistoryState()) {
    _setupCallEventListeners();
    fetchCallHistory();
  }

  void _setupCallEventListeners() {
    // Listen for call events to refresh history
    _subscriptions.add(
      videoClient.events.listen((event) {
        if (event is CoordinatorCallEndedEvent ||
            event is CoordinatorCallRejectedEvent ||
            event is CoordinatorCallAcceptedEvent ||
            event is CoordinatorCallMissedEvent) {
          _delayedRefresh();
        }
      }),
    );
  }

  void _delayedRefresh() {
    // Small delay to ensure backend has updated
    Future.delayed(const Duration(seconds: 1), () {
      if (!isClosed) {
        fetchCallHistory();
      }
    });
  }

  /// Fetch call history from Stream Video
  Future<void> fetchCallHistory() async {
    emit(state.copyWith(status: CallHistoryStatus.loading, errorMessage: null));

    try {
      // Query calls where current user is creator OR member
      final result = await videoClient.queryCalls(
        filterConditions: {
          '\$or': [
            {'created_by_user_id': currentUserId},
            {
              'members': {
                '\$in': [currentUserId],
              },
            },
          ],
        },
        sorts: [SortParamRequest(field: 'created_at', direction: -1)],
        limit: 50,
      );

      // Handle Result type
      if (result.isFailure) {
        final errorMsg = result.fold(
          success: (_) => 'Unknown error',
          failure: (e) => e.toString(),
        );
        log('Error fetching call history: $errorMsg');
        emit(
          state.copyWith(
            status: CallHistoryStatus.error,
            errorMessage: errorMsg,
          ),
        );
        return;
      }

      final response = result.getDataOrNull();
      if (response == null) {
        emit(
          state.copyWith(
            status: CallHistoryStatus.loaded,
            callHistory: [],
            hasMore: false,
          ),
        );
        return;
      }

      final logs =
          response.calls
              .map((callData) => _processCallData(callData))
              .where((log) => log != null)
              .cast<CallLogEntry>()
              .toList();

      emit(
        state.copyWith(
          status: CallHistoryStatus.loaded,
          callHistory: logs,
          hasMore: response.next != null,
          nextCursor: response.next,
        ),
      );
    } catch (e) {
      log('Error fetching call history: $e');
      emit(
        state.copyWith(
          status: CallHistoryStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Load more calls (pagination)
  Future<void> loadMoreCalls() async {
    if (state.isLoadingMore || !state.hasMore || state.nextCursor == null) {
      return;
    }

    emit(state.copyWith(status: CallHistoryStatus.loadingMore));

    try {
      final result = await videoClient.queryCalls(
        filterConditions: {
          '\$or': [
            {'created_by_user_id': currentUserId},
            {
              'members': {
                '\$in': [currentUserId],
              },
            },
          ],
        },
        sorts: [SortParamRequest(field: 'created_at', direction: -1)],
        limit: 50,
        next: state.nextCursor,
      );

      if (result.isFailure) {
        emit(
          state.copyWith(
            status: CallHistoryStatus.loaded,
            errorMessage: result.fold(
              success: (_) => 'Unknown error',
              failure: (e) => e.toString(),
            ),
          ),
        );
        return;
      }

      final response = result.getDataOrNull();
      if (response == null) {
        emit(state.copyWith(status: CallHistoryStatus.loaded));
        return;
      }

      final newLogs =
          response.calls
              .map((callData) => _processCallData(callData))
              .where((log) => log != null)
              .cast<CallLogEntry>()
              .toList();

      emit(
        state.copyWith(
          status: CallHistoryStatus.loaded,
          callHistory: [...state.callHistory, ...newLogs],
          hasMore: response.next != null,
          nextCursor: response.next,
        ),
      );
    } catch (e) {
      log('Error loading more calls: $e');
      emit(
        state.copyWith(
          status: CallHistoryStatus.loaded,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Refresh call history
  Future<void> refreshCallHistory() async {
    await fetchCallHistory();
  }

  /// Set the filter type
  void setFilter(CallFilterType filter) {
    emit(state.copyWith(filter: filter));
  }

  /// Process raw call data into CallLogEntry
  CallLogEntry? _processCallData(QueriedCall callData) {
    try {
      final callMeta = callData.call;
      final callCid = callMeta.cid;
      final callId = callCid.id;
      final callTypeRaw = callCid.type.value;

      // Get timestamps from details
      final details = callMeta.details;
      final createdAt = details.createdAt ?? DateTime.now();
      final endedAt = details.endedAt;

      // Calculate duration
      int? duration;
      if (endedAt != null) {
        duration = endedAt.difference(createdAt).inSeconds;
      }

      // Get custom data to determine call type (audio/video)
      final customData = details.custom;
      final settings = callMeta.settings;

      String callType = 'video';
      if (customData['callType'] == 'audio' ||
          customData['callType'] == 'voice') {
        callType = 'audio';
      } else if (customData['callType'] == 'video') {
        callType = 'video';
      } else if (settings.video.cameraDefaultOn == false) {
        callType = 'audio';
      } else if (callTypeRaw == 'audio_room' || callTypeRaw == 'audio') {
        callType = 'audio';
      }

      // Get created by info
      final createdBy = details.createdBy;
      final createdByUserId = createdBy.id;
      final isOutgoing = createdByUserId == currentUserId;

      // Get members from users map
      final users = callMeta.users;
      final participants =
          users.values
              .map(
                (user) => CallLogParticipant(
                  id: user.id,
                  name: user.name.isNotEmpty ? user.name : user.id,
                  image: user.image.isNotEmpty ? user.image : null,
                ),
              )
              .toList();

      // Ensure the caller is included in participants
      if (!participants.any((p) => p.id == createdByUserId)) {
        participants.add(
          CallLogParticipant(
            id: createdByUserId,
            name: createdBy.name.isNotEmpty ? createdBy.name : createdByUserId,
            image: createdBy.image.isNotEmpty ? createdBy.image : null,
          ),
        );
      }

      // Get other participant (for 1-on-1 calls)
      CallLogParticipant? otherParticipant =
          participants.where((p) => p.id != currentUserId).firstOrNull;

      // If no other participant found for incoming call, use createdBy
      if (otherParticipant == null && !isOutgoing) {
        otherParticipant = CallLogParticipant(
          id: createdByUserId,
          name: createdBy.name.isNotEmpty ? createdBy.name : 'Unknown Caller',
          image: createdBy.image.isNotEmpty ? createdBy.image : null,
        );
      }

      // Determine call status
      CallLogStatus status = CallLogStatus.completed;

      final session = callMeta.session;

      if (endedAt == null) {
        status = CallLogStatus.ongoing;
      } else {
        // Check rejection and acceptance status
        final rejectedBy = session.rejectedBy;
        final acceptedBy = session.acceptedBy;

        final userRejected = rejectedBy.containsKey(currentUserId);
        final userAccepted = acceptedBy.containsKey(currentUserId);

        // Check if call had participants
        final sessionParticipants = session.participants;
        final userJoinedSession = sessionParticipants.values.any(
          (p) => p.userId == currentUserId,
        );

        if (duration != null && duration >= 5) {
          status = CallLogStatus.completed;
        } else if (userRejected) {
          status = CallLogStatus.rejected;
        } else if (duration != null && duration > 0 && duration < 5) {
          status = CallLogStatus.completed;
        } else if (!isOutgoing &&
            !userAccepted &&
            !userJoinedSession &&
            (duration == null || duration == 0)) {
          status = CallLogStatus.missed;
        } else if (isOutgoing &&
            sessionParticipants.isEmpty &&
            (duration == null || duration == 0)) {
          status = CallLogStatus.missed;
        } else {
          status =
              (duration != null && duration > 0)
                  ? CallLogStatus.completed
                  : CallLogStatus.missed;
        }
      }

      // Check if current user is involved
      final isParticipant = participants.any((p) => p.id == currentUserId);
      final isCreator = isOutgoing;
      if (!isParticipant && !isCreator) {
        return null; // Filter out calls not involving current user
      }

      return CallLogEntry(
        id: callId,
        cid: callCid.value,
        type: callTypeRaw,
        createdAt: createdAt,
        endedAt: endedAt,
        duration: duration,
        callType: callType,
        status: status,
        isOutgoing: isOutgoing,
        participants: participants,
        otherParticipant: otherParticipant,
      );
    } catch (e) {
      log('Error processing call data: $e');
      return null;
    }
  }

  @override
  Future<void> close() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    return super.close();
  }
}
