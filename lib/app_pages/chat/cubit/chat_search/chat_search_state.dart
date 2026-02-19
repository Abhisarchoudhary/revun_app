import 'package:rypm_app/app_pages/chat/model/call_log_entry.dart';
import 'package:rypm_app/app_pages/chat/model/contact_model.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

enum ChatSearchStatus { initial, loading, loaded, error }

enum ChatSearchFilter { all, calls, chats, contacts, transcripts }

class ChatSearchState {
  final ChatSearchStatus status;
  final String query;
  final ChatSearchFilter filter;

  // Results per category
  final List<CallLogEntry> callResults;
  final List<Channel> chatResults;
  final List<ContactModel> contactResults;
  final List<GetMessageResponse> transcriptResults;

  // Pagination
  final bool hasMoreCalls;
  final bool hasMoreChats;
  final bool hasMoreContacts;
  final bool hasMoreTranscripts;

  // Total counts (may be larger than results lists when only preview shown)
  final int totalCallCount;
  final int totalChatCount;
  final int totalContactCount;
  final int totalTranscriptCount;

  // Loading states for load more
  final bool isLoadingMoreCalls;
  final bool isLoadingMoreChats;
  final bool isLoadingMoreContacts;
  final bool isLoadingMoreTranscripts;

  final String? errorMessage;

  const ChatSearchState({
    this.status = ChatSearchStatus.initial,
    this.query = '',
    this.filter = ChatSearchFilter.all,
    this.callResults = const [],
    this.chatResults = const [],
    this.contactResults = const [],
    this.transcriptResults = const [],
    this.hasMoreCalls = false,
    this.hasMoreChats = false,
    this.hasMoreContacts = false,
    this.hasMoreTranscripts = false,
    this.totalCallCount = 0,
    this.totalChatCount = 0,
    this.totalContactCount = 0,
    this.totalTranscriptCount = 0,
    this.isLoadingMoreCalls = false,
    this.isLoadingMoreChats = false,
    this.isLoadingMoreContacts = false,
    this.isLoadingMoreTranscripts = false,
    this.errorMessage,
  });

  bool get isLoading => status == ChatSearchStatus.loading;
  bool get hasResults =>
      callResults.isNotEmpty ||
      chatResults.isNotEmpty ||
      contactResults.isNotEmpty ||
      transcriptResults.isNotEmpty;

  int get totalResults =>
      totalCallCount + totalChatCount + totalContactCount + totalTranscriptCount;

  ChatSearchState copyWith({
    ChatSearchStatus? status,
    String? query,
    ChatSearchFilter? filter,
    List<CallLogEntry>? callResults,
    List<Channel>? chatResults,
    List<ContactModel>? contactResults,
    List<GetMessageResponse>? transcriptResults,
    bool? hasMoreCalls,
    bool? hasMoreChats,
    bool? hasMoreContacts,
    bool? hasMoreTranscripts,
    int? totalCallCount,
    int? totalChatCount,
    int? totalContactCount,
    int? totalTranscriptCount,
    bool? isLoadingMoreCalls,
    bool? isLoadingMoreChats,
    bool? isLoadingMoreContacts,
    bool? isLoadingMoreTranscripts,
    String? errorMessage,
  }) {
    return ChatSearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      callResults: callResults ?? this.callResults,
      chatResults: chatResults ?? this.chatResults,
      contactResults: contactResults ?? this.contactResults,
      transcriptResults: transcriptResults ?? this.transcriptResults,
      hasMoreCalls: hasMoreCalls ?? this.hasMoreCalls,
      hasMoreChats: hasMoreChats ?? this.hasMoreChats,
      hasMoreContacts: hasMoreContacts ?? this.hasMoreContacts,
      hasMoreTranscripts: hasMoreTranscripts ?? this.hasMoreTranscripts,
      totalCallCount: totalCallCount ?? this.totalCallCount,
      totalChatCount: totalChatCount ?? this.totalChatCount,
      totalContactCount: totalContactCount ?? this.totalContactCount,
      totalTranscriptCount: totalTranscriptCount ?? this.totalTranscriptCount,
      isLoadingMoreCalls: isLoadingMoreCalls ?? this.isLoadingMoreCalls,
      isLoadingMoreChats: isLoadingMoreChats ?? this.isLoadingMoreChats,
      isLoadingMoreContacts: isLoadingMoreContacts ?? this.isLoadingMoreContacts,
      isLoadingMoreTranscripts: isLoadingMoreTranscripts ?? this.isLoadingMoreTranscripts,
      errorMessage: errorMessage,
    );
  }
}
