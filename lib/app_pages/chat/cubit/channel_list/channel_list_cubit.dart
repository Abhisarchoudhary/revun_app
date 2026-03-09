import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/chat_services.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'channel_list_state.dart';

class ChannelListCubit extends Cubit<ChannelListState> {
  final StreamChatClient client;

  ChannelListCubit({required this.client}) : super(const ChannelListState());

  /// Load channels from backend API, then watch them via Stream SDK
  Future<void> loadChannels({
    String? channelType,
    String? propertyId,
    bool? isActive,
  }) async {
    emit(state.copyWith(status: ChannelListStatus.loading, currentPage: 1));

    try {
      final response = await ChatService.getChannels(
        channelType: channelType,
        propertyId: propertyId,
        isActive: isActive,
        page: 1,
      );

      if (response == null || !response.success) {
        emit(state.copyWith(
          status: ChannelListStatus.error,
          errorMessage: response?.message ?? 'Failed to load channels',
        ));
        return;
      }

      // Convert backend channel data to Stream Channel objects
      final streamChannels = await _resolveStreamChannels(response.data);

      emit(state.copyWith(
        status: ChannelListStatus.loaded,
        channelItems: response.data,
        streamChannels: streamChannels,
        totalCount: response.totalCount,
        currentPage: 1,
      ));
    } catch (e) {
      log('ChannelListCubit error: $e');
      emit(state.copyWith(
        status: ChannelListStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Load more channels (pagination)
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    final nextPage = state.currentPage + 1;

    try {
      final response = await ChatService.getChannels(page: nextPage);

      if (response == null || !response.success) return;

      final newStreamChannels = await _resolveStreamChannels(response.data);

      emit(state.copyWith(
        channelItems: [...state.channelItems, ...response.data],
        streamChannels: [...state.streamChannels, ...newStreamChannels],
        totalCount: response.totalCount,
        currentPage: nextPage,
      ));
    } catch (e) {
      log('ChannelListCubit loadMore error: $e');
    }
  }

  /// Refresh the channel list
  Future<void> refresh() async {
    await loadChannels();
  }

  /// Resolve backend channel data into Stream Channel objects
  Future<List<Channel>> _resolveStreamChannels(
    List<dynamic> channelItems,
  ) async {
    final channels = <Channel>[];

    for (final item in channelItems) {
      try {
        final streamChannelId = item.streamChannelId as String;
        if (streamChannelId.isEmpty) continue;

        // Parse "messaging:channel_id" format
        final parts = streamChannelId.split(':');
        if (parts.length != 2) continue;

        final channelType = parts[0];
        final channelId = parts[1];

        final channel = client.channel(channelType, id: channelId);
        await channel.watch();
        channels.add(channel);
      } catch (e) {
        log('Failed to resolve channel: $e');
      }
    }

    return channels;
  }
}
