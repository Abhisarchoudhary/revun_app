import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/chat/model/call_log_entry.dart';
import 'package:rypm_app/app_pages/chat/model/contact_model.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' as video;

import 'chat_search_state.dart';

class ChatSearchCubit extends Cubit<ChatSearchState> {
  final StreamChatClient chatClient;
  final video.StreamVideo? videoClient;
  final String currentUserId;

  static const int _pageSize = 5;

  Timer? _debounce;

  ChatSearchCubit({
    required this.chatClient,
    this.videoClient,
    required this.currentUserId,
  }) : super(const ChatSearchState());

  /// Set the active filter
  void setFilter(ChatSearchFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  /// Perform search with debouncing
  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(query);
    });
  }

  /// Clear search
  void clearSearch() {
    _debounce?.cancel();
    emit(const ChatSearchState());
  }

  /// Perform search across all categories
  Future<void> _performSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(const ChatSearchState());
      return;
    }

    emit(state.copyWith(
      status: ChatSearchStatus.loading,
      query: trimmed,
      callResults: [],
      chatResults: [],
      contactResults: [],
      transcriptResults: [],
      totalCallCount: 0,
      totalChatCount: 0,
      totalContactCount: 0,
      totalTranscriptCount: 0,
    ));

    try {
      // Run all searches in parallel and collect results
      final results = await Future.wait([
        _searchCalls(trimmed),
        _searchChats(trimmed),
        _searchContacts(trimmed),
        _searchTranscripts(trimmed),
      ]);

      if (isClosed) return;

      final callResults = results[0] as List<CallLogEntry>;
      final chatResults = results[1] as List<Channel>;
      final contactResults = results[2] as List<ContactModel>;
      final transcriptResults = results[3] as List<GetMessageResponse>;

      emit(state.copyWith(
        status: ChatSearchStatus.loaded,
        callResults: callResults,
        chatResults: chatResults,
        contactResults: contactResults,
        transcriptResults: transcriptResults,
        totalCallCount: callResults.length,
        totalChatCount: chatResults.length,
        totalContactCount: contactResults.length,
        totalTranscriptCount: transcriptResults.length,
      ));
    } catch (e) {
      log('ChatSearchCubit: Error during search: $e');
      if (!isClosed) {
        emit(state.copyWith(
          status: ChatSearchStatus.error,
          errorMessage: e.toString(),
        ));
      }
    }
  }

  /// Search calls by participant name
  Future<List<CallLogEntry>> _searchCalls(String query) async {
    if (videoClient == null) return [];

    try {
      final result = await videoClient!.queryCalls(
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
        sorts: [video.SortParamRequest(field: 'created_at', direction: -1)],
        limit: 50,
      );

      if (result.isFailure) return [];

      final response = result.getDataOrNull();
      if (response == null) return [];

      final lowerQuery = query.toLowerCase();
      return response.calls
          .map((callData) => _processCallData(callData))
          .where((entry) => entry != null)
          .cast<CallLogEntry>()
          .where((entry) {
        final participantMatch = entry.participants.any(
          (p) => p.name.toLowerCase().contains(lowerQuery),
        );
        final otherMatch = entry.otherParticipant?.name
                .toLowerCase()
                .contains(lowerQuery) ??
            false;
        return participantMatch || otherMatch;
      }).toList();
    } catch (e) {
      log('ChatSearchCubit: Error searching calls: $e');
      return [];
    }
  }

  /// Search chat channels by name or member name
  Future<List<Channel>> _searchChats(String query) async {
    try {
      return await chatClient.queryChannels(
        filter: Filter.and([
          Filter.in_('members', [currentUserId]),
          Filter.autoComplete('member.user.name', query),
        ]),
        channelStateSort: [SortOption.desc('last_message_at')],
        paginationParams: const PaginationParams(limit: 20),
      ).first;
    } catch (e) {
      log('ChatSearchCubit: Error searching chats: $e');
      return [];
    }
  }

  /// Search contacts by name
  Future<List<ContactModel>> _searchContacts(String query) async {
    try {
      final response = await chatClient.queryUsers(
        filter: Filter.and([
          Filter.autoComplete('name', query),
          Filter.notEqual('id', currentUserId),
        ]),
        sort: [SortOption.asc('name')],
        pagination: const PaginationParams(limit: 20),
      );

      return response.users
          .map((user) => ContactModel(
                id: user.id,
                name: user.name.isNotEmpty ? user.name : user.id,
                avatarUrl: user.image,
              ))
          .toList();
    } catch (e) {
      log('ChatSearchCubit: Error searching contacts: $e');
      return [];
    }
  }

  /// Search message transcripts using Stream SDK
  Future<List<GetMessageResponse>> _searchTranscripts(String query) async {
    try {
      final response = await chatClient.search(
        Filter.in_('members', [currentUserId]),
        query: query,
        paginationParams: const PaginationParams(limit: 20),
      );

      return response.results;
    } catch (e) {
      log('ChatSearchCubit: Error searching transcripts: $e');
      return [];
    }
  }

  /// Load more calls
  Future<void> loadMoreCalls() async {
    if (state.isLoadingMoreCalls || !state.hasMoreCalls) return;
    emit(state.copyWith(isLoadingMoreCalls: true));

    try {
      if (videoClient == null) return;

      final result = await videoClient!.queryCalls(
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
        sorts: [video.SortParamRequest(field: 'created_at', direction: -1)],
        limit: 100,
      );

      if (isClosed) return;

      if (result.isSuccess) {
        final response = result.getDataOrNull();
        if (response != null) {
          final lowerQuery = state.query.toLowerCase();
          final allLogs = response.calls
              .map((callData) => _processCallData(callData))
              .where((entry) => entry != null)
              .cast<CallLogEntry>()
              .where((entry) {
            final participantMatch = entry.participants.any(
              (p) => p.name.toLowerCase().contains(lowerQuery),
            );
            final otherMatch = entry.otherParticipant?.name
                    .toLowerCase()
                    .contains(lowerQuery) ??
                false;
            return participantMatch || otherMatch;
          }).toList();

          _emitIfOpen(state.copyWith(
            callResults: allLogs,
            hasMoreCalls: false,
            isLoadingMoreCalls: false,
          ));
          return;
        }
      }

      _emitIfOpen(state.copyWith(isLoadingMoreCalls: false));
    } catch (e) {
      log('ChatSearchCubit: Error loading more calls: $e');
      _emitIfOpen(state.copyWith(isLoadingMoreCalls: false));
    }
  }

  /// Load more chats
  Future<void> loadMoreChats() async {
    if (state.isLoadingMoreChats || !state.hasMoreChats) return;
    emit(state.copyWith(isLoadingMoreChats: true));

    try {
      final channels = await chatClient.queryChannels(
        filter: Filter.and([
          Filter.in_('members', [currentUserId]),
          Filter.autoComplete('member.user.name', state.query),
        ]),
        channelStateSort: [SortOption.desc('last_message_at')],
        paginationParams: PaginationParams(
          limit: _pageSize + 1,
          offset: state.chatResults.length,
        ),
      ).first;

      if (isClosed) return;

      final hasMore = channels.length > _pageSize;
      final limited = channels.take(_pageSize).toList();

      _emitIfOpen(state.copyWith(
        chatResults: [...state.chatResults, ...limited],
        hasMoreChats: hasMore,
        isLoadingMoreChats: false,
      ));
    } catch (e) {
      log('ChatSearchCubit: Error loading more chats: $e');
      _emitIfOpen(state.copyWith(isLoadingMoreChats: false));
    }
  }

  /// Load more contacts
  Future<void> loadMoreContacts() async {
    if (state.isLoadingMoreContacts || !state.hasMoreContacts) return;
    emit(state.copyWith(isLoadingMoreContacts: true));

    try {
      final response = await chatClient.queryUsers(
        filter: Filter.and([
          Filter.autoComplete('name', state.query),
          Filter.notEqual('id', currentUserId),
        ]),
        sort: [SortOption.asc('name')],
        pagination: PaginationParams(
          limit: _pageSize + 1,
          offset: state.contactResults.length,
        ),
      );

      if (isClosed) return;

      final users = response.users;
      final hasMore = users.length > _pageSize;
      final limited = users.take(_pageSize).toList();

      final contacts = limited
          .map((user) => ContactModel(
                id: user.id,
                name: user.name.isNotEmpty ? user.name : user.id,
                avatarUrl: user.image,
              ))
          .toList();

      _emitIfOpen(state.copyWith(
        contactResults: [...state.contactResults, ...contacts],
        hasMoreContacts: hasMore,
        isLoadingMoreContacts: false,
      ));
    } catch (e) {
      log('ChatSearchCubit: Error loading more contacts: $e');
      _emitIfOpen(state.copyWith(isLoadingMoreContacts: false));
    }
  }

  /// Load more transcripts
  Future<void> loadMoreTranscripts() async {
    if (state.isLoadingMoreTranscripts || !state.hasMoreTranscripts) return;
    emit(state.copyWith(isLoadingMoreTranscripts: true));

    try {
      final response = await chatClient.search(
        Filter.in_('members', [currentUserId]),
        query: state.query,
        paginationParams: PaginationParams(
          limit: _pageSize + 1,
          offset: state.transcriptResults.length,
        ),
      );

      if (isClosed) return;

      final results = response.results;
      final hasMore = results.length > _pageSize;
      final limited = results.take(_pageSize).toList();

      _emitIfOpen(state.copyWith(
        transcriptResults: [...state.transcriptResults, ...limited],
        hasMoreTranscripts: hasMore,
        isLoadingMoreTranscripts: false,
      ));
    } catch (e) {
      log('ChatSearchCubit: Error loading more transcripts: $e');
      _emitIfOpen(state.copyWith(isLoadingMoreTranscripts: false));
    }
  }

  /// Process call data into CallLogEntry (reused from CallHistoryCubit pattern)
  CallLogEntry? _processCallData(video.QueriedCall callData) {
    try {
      final callMeta = callData.call;
      final callCid = callMeta.cid;
      final callId = callCid.id;
      final callTypeRaw = callCid.type.value;

      final details = callMeta.details;
      final createdAt = details.createdAt ?? DateTime.now();
      final endedAt = details.endedAt;

      int? duration;
      if (endedAt != null) {
        duration = endedAt.difference(createdAt).inSeconds;
      }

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

      final createdBy = details.createdBy;
      final createdByUserId = createdBy.id;
      final isOutgoing = createdByUserId == currentUserId;

      final users = callMeta.users;
      final participants = users.values
          .map((user) => CallLogParticipant(
                id: user.id,
                name: user.name.isNotEmpty ? user.name : user.id,
                image: user.image.isNotEmpty ? user.image : null,
              ))
          .toList();

      if (!participants.any((p) => p.id == createdByUserId)) {
        participants.add(CallLogParticipant(
          id: createdByUserId,
          name: createdBy.name.isNotEmpty ? createdBy.name : createdByUserId,
          image: createdBy.image.isNotEmpty ? createdBy.image : null,
        ));
      }

      CallLogParticipant? otherParticipant =
          participants.where((p) => p.id != currentUserId).firstOrNull;

      if (otherParticipant == null && !isOutgoing) {
        otherParticipant = CallLogParticipant(
          id: createdByUserId,
          name: createdBy.name.isNotEmpty ? createdBy.name : 'Unknown Caller',
          image: createdBy.image.isNotEmpty ? createdBy.image : null,
        );
      }

      CallLogStatus status = CallLogStatus.completed;
      final session = callMeta.session;

      if (endedAt == null) {
        status = CallLogStatus.ongoing;
      } else {
        final rejectedBy = session.rejectedBy;
        final acceptedBy = session.acceptedBy;
        final userRejected = rejectedBy.containsKey(currentUserId);
        final userAccepted = acceptedBy.containsKey(currentUserId);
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
          status = (duration != null && duration > 0)
              ? CallLogStatus.completed
              : CallLogStatus.missed;
        }
      }

      final isParticipant = participants.any((p) => p.id == currentUserId);
      final isCreator = isOutgoing;
      if (!isParticipant && !isCreator) return null;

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
      log('ChatSearchCubit: Error processing call data: $e');
      return null;
    }
  }

  void _emitIfOpen(ChatSearchState newState) {
    if (!isClosed) {
      emit(newState);
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
