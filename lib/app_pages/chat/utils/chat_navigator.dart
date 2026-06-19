import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/model/contact_model.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:revun/app_pages/chat/widgets/chat/custom_attachments/custom_attachment_types.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

/// Opens (or creates) a one-to-one chat with [contact] and pushes the channel.
///
/// Lives here — not in the contact list — so the screen that *chose* the
/// contact owns opening the chat. The contact list just returns the chosen
/// contact via `Navigator.pop(contact)`.
class ChatNavigator {
  const ChatNavigator._();

  static Future<void> openOneToOneChat(
    BuildContext context,
    ContactModel contact,
  ) async {
    final chatState = context.read<ChatCubit>().state;
    if (!chatState.isConnected || chatState.client == null) {
      Fluttertoast.showToast(
        msg: AppLocalizations.of(context).chatNotConnected,
      );
      return;
    }

    try {
      // Create or get one-to-one channel via backend API.
      final response = await ChatService.getOrCreateOneToOneChannel(
        otherUserId: contact.id,
        otherUserType: 'user',
      );

      if (response == null || response.data == null) {
        if (context.mounted) {
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatFailedToCreateChannel,
          );
        }
        return;
      }

      final channelData = response.data!;
      final client = chatState.client!;
      final channel = client.channel(
        channelData.streamChannelType,
        id: channelData.channelId,
      );
      await channel.watch();

      if (!context.mounted) return;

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
    } catch (e) {
      debugPrint('Failed to open chat: $e');
      if (context.mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToOpenChat,
        );
      }
    }
  }

  /// Send [reel] as a tour attachment to each of [contacts]' one-to-one chats,
  /// then open the first chat. Used by the reel "share" flow.
  static Future<void> shareReelToContacts(
    BuildContext context,
    List<ContactModel> contacts,
    Reel reel,
  ) async {
    final chatState = context.read<ChatCubit>().state;
    if (!chatState.isConnected || chatState.client == null) {
      Fluttertoast.showToast(
        msg: AppLocalizations.of(context).chatNotConnected,
      );
      return;
    }
    final client = chatState.client!;

    final attachment = CustomAttachmentBuilder.createTourAttachment(
      reelId: reel.id ?? '',
      url: reel.url,
      thumbnailUrl: reel.thumbnailUrl,
      price: reel.property?.price,
      currency: reel.property?.currency,
      bedrooms: reel.property?.bedrooms,
      bathrooms: reel.property?.bathrooms,
      propertyId: reel.property?.id,
      address: reel.property?.address,
    );

    Channel? firstChannel;
    try {
      for (final contact in contacts) {
        final response = await ChatService.getOrCreateOneToOneChannel(
          otherUserId: contact.id,
          otherUserType: 'user',
        );
        if (response == null || response.data == null) continue;
        final channelData = response.data!;
        final channel = client.channel(
          channelData.streamChannelType,
          id: channelData.channelId,
        );
        await channel.watch();
        await channel.sendMessage(Message(attachments: [attachment]));
        firstChannel ??= channel;
      }
    } catch (e) {
      debugPrint('Failed to share reel: $e');
    }

    if (!context.mounted) return;
    if (firstChannel == null) {
      Fluttertoast.showToast(
        msg: AppLocalizations.of(context).chatFailedToCreateChannel,
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => StreamChat(
              client: client,
              child: StreamChannel(
                channel: firstChannel!,
                child: const ChannelPage(),
              ),
            ),
      ),
    );
  }
}
