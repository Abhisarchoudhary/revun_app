import 'package:flutter/material.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'custom_attachment_types.dart';
import 'custom_attachment_widgets.dart';

/// Custom attachment builder for Events type
class EventsAttachmentBuilder extends StreamAttachmentWidgetBuilder {
  final void Function(Attachment attachment)? onTap;

  const EventsAttachmentBuilder({this.onTap});

  @override
  bool canHandle(Message message, Map<String, List<Attachment>> attachments) {
    return attachments.containsKey(CustomAttachmentTypes.events);
  }

  @override
  Widget build(
    BuildContext context,
    Message message,
    Map<String, List<Attachment>> attachments,
  ) {
    final eventAttachments = attachments[CustomAttachmentTypes.events] ?? [];
    if (eventAttachments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children:
          eventAttachments
              .map(
                (attachment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: EventsAttachmentWidget(
                    attachment: attachment,
                    onTap: onTap != null ? () => onTap!(attachment) : null,
                  ),
                ),
              )
              .toList(),
    );
  }
}

/// Custom attachment builder for Meeting type
class MeetingAttachmentBuilder extends StreamAttachmentWidgetBuilder {
  final void Function(Attachment attachment)? onTap;

  const MeetingAttachmentBuilder({this.onTap});

  @override
  bool canHandle(Message message, Map<String, List<Attachment>> attachments) {
    return attachments.containsKey(CustomAttachmentTypes.meeting);
  }

  @override
  Widget build(
    BuildContext context,
    Message message,
    Map<String, List<Attachment>> attachments,
  ) {
    final meetingAttachments = attachments[CustomAttachmentTypes.meeting] ?? [];
    if (meetingAttachments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children:
          meetingAttachments
              .map(
                (attachment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: MeetingAttachmentWidget(
                    attachment: attachment,
                    onTap: onTap != null ? () => onTap!(attachment) : null,
                  ),
                ),
              )
              .toList(),
    );
  }
}

/// Custom attachment builder for Payment type
class PaymentAttachmentBuilder extends StreamAttachmentWidgetBuilder {
  final void Function(Attachment attachment)? onTap;

  const PaymentAttachmentBuilder({this.onTap});

  @override
  bool canHandle(Message message, Map<String, List<Attachment>> attachments) {
    return attachments.containsKey(CustomAttachmentTypes.payment);
  }

  @override
  Widget build(
    BuildContext context,
    Message message,
    Map<String, List<Attachment>> attachments,
  ) {
    final paymentAttachments = attachments[CustomAttachmentTypes.payment] ?? [];
    if (paymentAttachments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children:
          paymentAttachments
              .map(
                (attachment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PaymentAttachmentWidget(
                    attachment: attachment,
                    onTap: onTap != null ? () => onTap!(attachment) : null,
                  ),
                ),
              )
              .toList(),
    );
  }
}

/// Custom attachment builder for Location type
class LocationAttachmentBuilder extends StreamAttachmentWidgetBuilder {
  final void Function(Attachment attachment)? onTap;

  const LocationAttachmentBuilder({this.onTap});

  @override
  bool canHandle(Message message, Map<String, List<Attachment>> attachments) {
    return attachments.containsKey(CustomAttachmentTypes.location);
  }

  @override
  Widget build(
    BuildContext context,
    Message message,
    Map<String, List<Attachment>> attachments,
  ) {
    final locationAttachments =
        attachments[CustomAttachmentTypes.location] ?? [];
    if (locationAttachments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children:
          locationAttachments
              .map(
                (attachment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: LocationAttachmentWidget(
                    attachment: attachment,
                    onTap: onTap != null ? () => onTap!(attachment) : null,
                  ),
                ),
              )
              .toList(),
    );
  }
}

/// Custom attachment builder for Documents type
class DocumentsAttachmentBuilder extends StreamAttachmentWidgetBuilder {
  final void Function(Attachment attachment)? onTap;

  const DocumentsAttachmentBuilder({this.onTap});

  @override
  bool canHandle(Message message, Map<String, List<Attachment>> attachments) {
    return attachments.containsKey(CustomAttachmentTypes.documents);
  }

  @override
  Widget build(
    BuildContext context,
    Message message,
    Map<String, List<Attachment>> attachments,
  ) {
    final docAttachments = attachments[CustomAttachmentTypes.documents] ?? [];
    if (docAttachments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children:
          docAttachments
              .map(
                (attachment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DocumentAttachmentWidget(
                    attachment: attachment,
                    onTap: onTap != null ? () => onTap!(attachment) : null,
                  ),
                ),
              )
              .toList(),
    );
  }
}

/// Provides all custom attachment builders as a list
class CustomAttachmentBuilders {
  /// Get all custom attachment builders as a list for StreamMessageListView
  static List<StreamAttachmentWidgetBuilder> getBuilders({
    void Function(Attachment attachment)? onEventsTap,
    void Function(Attachment attachment)? onMeetingTap,
    void Function(Attachment attachment)? onPaymentTap,
    void Function(Attachment attachment)? onLocationTap,
    void Function(Attachment attachment)? onDocumentTap,
  }) {
    return [
      EventsAttachmentBuilder(onTap: onEventsTap),
      MeetingAttachmentBuilder(onTap: onMeetingTap),
      PaymentAttachmentBuilder(onTap: onPaymentTap),
      LocationAttachmentBuilder(onTap: onLocationTap),
      DocumentsAttachmentBuilder(onTap: onDocumentTap),
    ];
  }
}
