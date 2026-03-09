import 'package:rypm_app/app_pages/chat/model/channel_response_model.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

enum ChannelListStatus { initial, loading, loaded, error }

class ChannelListState {
  final ChannelListStatus status;
  final List<ChannelItemData> channelItems;
  final List<Channel> streamChannels;
  final int totalCount;
  final int currentPage;
  final String? errorMessage;

  const ChannelListState({
    this.status = ChannelListStatus.initial,
    this.channelItems = const [],
    this.streamChannels = const [],
    this.totalCount = 0,
    this.currentPage = 1,
    this.errorMessage,
  });

  bool get isLoading => status == ChannelListStatus.loading;
  bool get hasMore => streamChannels.length < totalCount;

  ChannelListState copyWith({
    ChannelListStatus? status,
    List<ChannelItemData>? channelItems,
    List<Channel>? streamChannels,
    int? totalCount,
    int? currentPage,
    String? errorMessage,
  }) {
    return ChannelListState(
      status: status ?? this.status,
      channelItems: channelItems ?? this.channelItems,
      streamChannels: streamChannels ?? this.streamChannels,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: errorMessage,
    );
  }
}
