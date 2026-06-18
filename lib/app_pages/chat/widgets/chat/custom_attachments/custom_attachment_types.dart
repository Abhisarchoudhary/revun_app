import 'package:stream_chat_flutter/stream_chat_flutter.dart';

/// Custom attachment type identifiers for Stream Chat
class CustomAttachmentTypes {
  static const String events = 'custom_events';
  static const String meeting = 'custom_meeting';
  static const String payment = 'custom_payment';
  static const String location =
      'location'; // Standard location type as per Stream docs
  static const String media = 'custom_media';
  static const String documents = 'custom_documents';
  static const String fundRequest = 'custom_fund_request';
  static const String tour = 'custom_tour';
}

/// Helper class to create custom attachments
class CustomAttachmentBuilder {
  /// Create an events attachment
  static Attachment createEventsAttachment({
    required String eventId,
    required String eventTitle,
    required String eventDate,
    String? eventTime,
    String? eventLocation,
    String? eventDescription,
    String? imageUrl,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.events,
      uploadState: const UploadState.success(),
      extraData: {
        'event_id': eventId,
        'event_title': eventTitle,
        'event_date': eventDate,
        if (eventTime != null) 'event_time': eventTime,
        if (eventLocation != null) 'event_location': eventLocation,
        if (eventDescription != null) 'event_description': eventDescription,
        if (imageUrl != null) 'image_url': imageUrl,
      },
    );
  }

  /// Create a meeting attachment
  static Attachment createMeetingAttachment({
    required String meetingId,
    required String meetingTitle,
    required String meetingDate,
    required String meetingTime,
    String? meetingLink,
    String? meetingDescription,
    int? durationMinutes,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.meeting,
      uploadState: const UploadState.success(),
      extraData: {
        'meeting_id': meetingId,
        'meeting_title': meetingTitle,
        'meeting_date': meetingDate,
        'meeting_time': meetingTime,
        if (meetingLink != null) 'meeting_link': meetingLink,
        if (meetingDescription != null)
          'meeting_description': meetingDescription,
        if (durationMinutes != null) 'duration_minutes': durationMinutes,
      },
    );
  }

  /// Create a payment attachment
  static Attachment createPaymentAttachment({
    required String paymentId,
    required double amount,
    required String currency,
    String? description,
    String? status,
    String? paymentLink,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.payment,
      uploadState: const UploadState.success(),
      extraData: {
        'payment_id': paymentId,
        'amount': amount,
        'currency': currency,
        if (description != null) 'description': description,
        if (status != null) 'status': status,
        if (paymentLink != null) 'payment_link': paymentLink,
      },
    );
  }

  /// Create a location attachment (as per Stream Chat docs)
  /// Latitude and longitude are stored as strings in extraData
  static Attachment createLocationAttachment({
    required double latitude,
    required double longitude,
    String? address,
    String? placeName,
    String? staticMapUrl,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.location,
      uploadState: const UploadState.success(),
      extraData: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        if (address != null) 'address': address,
        if (placeName != null) 'place_name': placeName,
        if (staticMapUrl != null) 'static_map_url': staticMapUrl,
      },
    );
  }

  /// Create a document attachment (for custom document types)
  static Attachment createDocumentAttachment({
    required String documentId,
    required String documentName,
    required String documentType,
    String? documentUrl,
    int? fileSizeBytes,
    String? previewUrl,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.documents,
      uploadState: const UploadState.success(),
      extraData: {
        'document_id': documentId,
        'document_name': documentName,
        'document_type': documentType,
        if (documentUrl != null) 'document_url': documentUrl,
        if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
        if (previewUrl != null) 'preview_url': previewUrl,
      },
    );
  }

  /// Create a tour/reel attachment (a shared reel rendered as a property
  /// preview bubble in chat).
  static Attachment createTourAttachment({
    required String reelId,
    String? url,
    String? thumbnailUrl,
    num? price,
    String? currency,
    String? bedrooms,
    num? bathrooms,
    String? propertyId,
    String? address,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.tour,
      uploadState: const UploadState.success(),
      extraData: {
        'reel_id': reelId,
        if (url != null) 'url': url,
        if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
        if (price != null) 'price': price,
        if (currency != null) 'currency': currency,
        if (bedrooms != null) 'bedrooms': bedrooms,
        if (bathrooms != null) 'bathrooms': bathrooms,
        if (propertyId != null) 'property_id': propertyId,
        if (address != null) 'address': address,
      },
    );
  }

  /// Create a fund-request attachment
  static Attachment createFundRequestAttachment({
    required double amount,
    required String status,
    required String recipientName,
    String? reason,
    String? recipientAvatarUrl,
    DateTime? postedAt,
    DateTime? repayBy,
    DateTime? declinedAt,
    double? repaidAmount,
    String? referenceId,
    String? requestedByName,
    String? requestedByAvatarUrl,
    bool autoPay = false,
  }) {
    return Attachment(
      type: CustomAttachmentTypes.fundRequest,
      uploadState: const UploadState.success(),
      extraData: {
        'amount': amount,
        'status': status,
        'recipient_name': recipientName,
        if (reason != null) 'reason': reason,
        if (recipientAvatarUrl != null)
          'recipient_avatar_url': recipientAvatarUrl,
        'posted_at': (postedAt ?? DateTime.now()).toIso8601String(),
        if (repayBy != null) 'repay_by': repayBy.toIso8601String(),
        if (declinedAt != null) 'declined_at': declinedAt.toIso8601String(),
        if (repaidAmount != null) 'repaid_amount': repaidAmount,
        if (referenceId != null) 'reference_id': referenceId,
        if (requestedByName != null) 'requested_by_name': requestedByName,
        if (requestedByAvatarUrl != null)
          'requested_by_avatar_url': requestedByAvatarUrl,
        'auto_pay': autoPay,
      },
    );
  }
}
