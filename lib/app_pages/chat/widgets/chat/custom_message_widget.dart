import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_fund_payload.dart';
import 'package:revun/app_pages/wallet/request_funds/view/repay_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/view/request_fund_transaction_details_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/view/send_funds_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/cancel_fund_request_dialog.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/decline_fund_request_dialog.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/decline_note_dialog.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/lacking_funds_dialog.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/request_fund_message_card.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'custom_attachments/custom_attachment_types.dart';
import 'custom_attachments/custom_attachment_widgets.dart';
import 'custom_attachments/tour_attachment_widget.dart';
import 'voice_recording_message_player.dart';

class CustomMessageWidget extends StatelessWidget {
  const CustomMessageWidget({
    super.key,
    required this.message,
    required this.isMyMessage,
    required this.isLastUser,
    required this.isNextUser,
    this.isLastSentMessage = false,
    this.searchQuery = '',
    this.isSelectionMode = false,
    this.isSelected = false,
    this.isBeingEdited = false,
    this.isEditingMode = false,
    this.onTap,
    this.onLongPress,
    this.onEventsTap,
    this.onMeetingTap,
    this.onPaymentTap,
    this.onLocationTap,
    this.onDocumentTap,
  });

  final Message message;
  final bool isMyMessage;

  /// True if the next message in the list is from the same user.
  final bool isLastUser;

  /// True if the previous message in the list is from the same user.
  final bool isNextUser;

  /// True only for the most recent message sent by the current user.
  final bool isLastSentMessage;

  /// Current search query to highlight in the message text.
  final String searchQuery;

  final bool isSelectionMode;
  final bool isSelected;

  /// True when this specific message is the one being edited.
  final bool isBeingEdited;

  /// True when edit mode is active (some message is being edited).
  final bool isEditingMode;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final void Function(Attachment attachment)? onEventsTap;
  final void Function(Attachment attachment)? onMeetingTap;
  final void Function(Attachment attachment)? onPaymentTap;
  final void Function(Attachment attachment)? onLocationTap;
  final void Function(Attachment attachment)? onDocumentTap;

  /// Show avatar only on the last message in a consecutive group.
  bool get _showAvatar => !isMyMessage && !isLastUser;

  /// Show sender name on the first message in a group from other user.
  bool get _showSenderName => !isMyMessage && !isNextUser;

  /// Show status text only below the last sent message.
  bool get _showStatus => isMyMessage && isLastSentMessage;

  bool get _isDeleted => message.isDeleted;

  bool get _isEdited =>
      message.messageTextUpdatedAt != null &&
      message.messageTextUpdatedAt != message.createdAt;

  static final _customTypes = {
    CustomAttachmentTypes.events,
    CustomAttachmentTypes.meeting,
    CustomAttachmentTypes.payment,
    CustomAttachmentTypes.location,
    CustomAttachmentTypes.documents,
    CustomAttachmentTypes.fundRequest,
    CustomAttachmentTypes.tour,
  };

  /// Whether this message is a call history message (data stored in extraData)
  bool get _isCallMessage => isCallType();

  bool isCallType() {
    var extra = message.extraData['custom'] as Map?;
    return extra?.containsKey("callType") ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: !_isCallMessage ? onTap : null,
      onLongPress: !_isCallMessage ? onLongPress : null,
      child: Container(
        color:
            isSelected
                ? AppColors.primaryColor.withValues(alpha: 0.08)
                : Colors.transparent,
        padding: EdgeInsets.only(
          top: isNextUser ? 2.h : 10.h,
          bottom: !isLastUser ? 2.h : 2.h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isSelectionMode && !_isCallMessage) ...[
              SizedBox(width: 8.w),
              _buildCheckbox(),
              SizedBox(width: 8.w),
            ] else
              SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    isMyMessage
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        isMyMessage
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // NOTE: Avatar widget for other message
                      // if (!isMyMessage) ...[
                      //   _buildAvatarSlot(),
                      //   SizedBox(width: 8.w),
                      // ],
                      Flexible(child: _buildBubble(context)),
                    ],
                  ),
                  if (_showStatus) _buildStatusLabel(context),
                ],
              ),
            ),
            SizedBox(width: 16.w),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox() {
    return Container(
      width: 22.r,
      height: 22.r,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.white,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: isSelected ? AppColors.primaryColor : AppColors.secondaryText,
          width: 1.5,
        ),
      ),
      child:
          isSelected
              ? Icon(Icons.check, size: 16.sp, color: Colors.white)
              : null,
    );
  }

  Widget _buildAvatarSlot() {
    if (!_showAvatar) return SizedBox(width: 32.r);

    final user = message.user;
    final name = user?.name ?? '';
    final imageUrl = user?.image;
    final initials = getInitials(name);

    return CircleAvatar(
      radius: 16.r,
      backgroundColor: AppColors.searchFieldBGColor,
      backgroundImage:
          imageUrl != null ? CachedNetworkImageProvider(imageUrl) : null,
      child:
          imageUrl == null
              ? Text(
                initials,
                style: AppTextStyleSU.semiBold10(AppColors.primaryColor),
              )
              : null,
    );
  }

  Widget _buildBubble(BuildContext context) {
    // Call messages get a special card-style bubble
    if (_isCallMessage) return _buildCallMessageBubble(context);

    final showTail = !isMyMessage && !isLastUser;

    final borderRadius = BorderRadius.only(
      topLeft: Radius.circular(12.r),
      topRight: Radius.circular(12.r),
      bottomLeft: Radius.circular(12.r),
      bottomRight: Radius.circular(12.r),
    );

    final bubbleColor =
        isBeingEdited ? Colors.white : AppColors.selectedBGColor;

    Widget bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: borderRadius,
        border: Border.all(color: bubbleColor, width: 1),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // NOTE: We can show sender name also.
              // if (_showSenderName) _buildSenderName(),
              if (_isDeleted)
                _buildDeletedMessage(context)
              else ...[
                if (message.quotedMessage != null) _buildQuotedMessage(context),
                ..._buildAttachments(context),
                if (message.text?.isNotEmpty == true) _buildText(),
                if (_isEdited)
                  Padding(
                    padding: EdgeInsets.only(
                      left: 14.w,
                      right: 14.w,
                      bottom: 8.h,
                    ),
                    child: Text(
                      AppLocalizations.of(context).chatEdited,
                      textAlign: TextAlign.right,
                      style: AppTextStyleSU.regular12(AppColors.secondaryText),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    // Add tail arrow for first message in a group from other user
    if (showTail) {
      bubble = Stack(
        clipBehavior: Clip.none,
        children: [
          bubble,
          Positioned(
            top: 14.h,
            left: -6.w,
            child: CustomPaint(
              size: Size(6.w, 10.h),
              painter: _BubbleArrowPainter(color: bubbleColor),
            ),
          ),
        ],
      );
    }

    if (!message.pinned) return bubble;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        bubble,
        Positioned(
          bottom: -4.h,
          right: -4.w,
          child: SvgIcon(
            assetPath: ImagePath.starCircleRounded,
            height: 20.sp,
            width: 20.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildCallMessageBubble(BuildContext context) {
    final extraData = message.extraData['custom'] as Map;

    final callType = extraData['callType'] as String? ?? 'audio';
    final status = extraData['callStatus'] as String? ?? 'completed';
    final durationSeconds = extraData['durationSeconds'] as int?;

    final isVideo = callType == 'video';
    final isMissed = status == 'missed';
    final isNoAnswer = status == 'no_answer';

    // Title: "Video call" or "Voice call" or "Missed call"
    final String title;
    if (isMissed) {
      title = AppLocalizations.of(context).chatMissedCall;
    } else if (isVideo) {
      title = AppLocalizations.of(context).chatVideoCall;
    } else {
      title = AppLocalizations.of(context).chatVoiceCall;
    }

    // Duration text
    String? durationText;
    if (isNoAnswer) {
      durationText = AppLocalizations.of(context).chatNoAnswer;
    } else if (durationSeconds != null && durationSeconds > 0) {
      final minutes = durationSeconds ~/ 60;
      final secs = durationSeconds % 60;
      durationText = '$minutes:${secs.toString().padLeft(2, '0')}';
    }

    // Time of the message
    final createdAt = message.createdAt;
    final hour = createdAt.hour;
    final minute = createdAt.minute;
    final period = hour >= 12
        ? AppLocalizations.of(context).chatTimePm
        : AppLocalizations.of(context).chatTimeAm;
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final timeText =
        '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';

    // Icon and colors
    final String svgIcon;
    final Color iconColor;

    if (isMissed) {
      svgIcon = ImagePath.callIcon;
      iconColor = AppColors.errorColor;
    } else if (isVideo) {
      svgIcon = ImagePath.videoIcon;
      iconColor = AppColors.greenText;
    } else {
      svgIcon = ImagePath.callIcon;
      iconColor = AppColors.greenText;
    }

    // Build info text: "Voice call  -  0:16  |  02:58 PM"
    final parts = <String>[title];
    if (durationText != null) {
      parts.add(durationText);
    }
    parts.add(timeText);

    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: iconColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: iconColor.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgIcon(assetPath: svgIcon, color: iconColor),
          SizedBox(width: 10.w),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: title,
                    style: AppTextStyleSU.semiBold14(
                      isMissed ? AppColors.errorColor : AppColors.primaryText,
                    ),
                  ),
                  if (durationText != null) ...[
                    TextSpan(
                      text: '  -  $durationText',
                      style: AppTextStyleSU.regular14(AppColors.secondaryText),
                    ),
                  ],
                  TextSpan(
                    text: '  |  $timeText',
                    style: AppTextStyleSU.regular14(AppColors.secondaryText),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSenderName() {
    return Padding(
      padding: EdgeInsets.only(left: 14.w, right: 14.w, top: 10.h),
      child: Text(
        message.user?.name ?? '',
        style: AppTextStyleSU.medium12(AppColors.primaryColor),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDeletedMessage(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block, size: 14.sp, color: AppColors.secondaryText),
          SizedBox(width: 4.w),
          Text(
            AppLocalizations.of(context).chatMessageDeleted,
            style: TextStyle(
              fontSize: 13.sp,
              fontStyle: FontStyle.italic,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotedMessage(BuildContext context) {
    final quoted = message.quotedMessage!;
    final senderName =
        quoted.user?.name ?? AppLocalizations.of(context).chatUnknownSender;
    final quotedText =
        quoted.text?.isNotEmpty == true
            ? quoted.text!
            : quoted.attachments.isNotEmpty
            ? AppLocalizations.of(context).chatAttachment
            : '';

    return Container(
      margin: EdgeInsets.only(left: 10.w, right: 10.w, top: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8.r),
        border: Border(
          left: BorderSide(color: AppColors.primaryColor, width: 3.w),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            senderName,
            style: AppTextStyleSU.semiBold12(AppColors.primaryColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2.h),
          Text(
            quotedText,
            style: AppTextStyleSU.regular12(AppColors.secondaryText),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Status label shown below the bubble ("Seen", "Delivered", etc.)
  Widget _buildStatusLabel(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h, left: isMyMessage ? 0 : 40.w),
      child: Text(
        _getStatusText(context),
        style: AppTextStyleSU.regular12(AppColors.secondaryText),
      ),
    );
  }

  String _getStatusText(BuildContext context) {
    if (message.state.isOutgoing) {
      return AppLocalizations.of(context).chatSending;
    }
    if (message.state.isFailed) return AppLocalizations.of(context).chatFailed;

    final currentUserId = StreamChat.of(context).currentUser?.id;
    final channelState = StreamChannel.of(context).channel.state;
    final isRead =
        channelState?.read
            .where((r) => r.user.id != currentUserId)
            .any(
              (r) =>
                  r.lastRead.isAfter(message.createdAt) ||
                  r.lastRead.isAtSameMomentAs(message.createdAt),
            ) ??
        false;

    if (isRead) return AppLocalizations.of(context).chatSeen;
    return AppLocalizations.of(context).chatDelivered;
  }

  List<Widget> _buildAttachments(BuildContext context) {
    if (message.attachments.isEmpty) return [];

    final widgets = <Widget>[];

    final grouped = <String, List<Attachment>>{};
    for (final att in message.attachments) {
      final type = att.type ?? 'unknown';
      grouped.putIfAbsent(type, () => []).add(att);
    }

    for (final type in _customTypes) {
      final atts = grouped.remove(type);
      if (atts == null || atts.isEmpty) continue;
      for (final att in atts) {
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: _buildCustomAttachmentWidget(type, att),
          ),
        );
      }
    }

    for (final att in grouped.remove('voiceRecording') ?? <Attachment>[]) {
      widgets.add(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          child: VoiceRecordingMessagePlayer(attachment: att, message: message),
        ),
      );
    }

    for (final att in grouped.remove('image') ?? <Attachment>[]) {
      widgets.add(_buildImageAttachment(att));
    }

    for (final att in grouped.remove('video') ?? <Attachment>[]) {
      widgets.add(_buildVideoAttachment(att));
    }

    for (final att in grouped.remove('file') ?? <Attachment>[]) {
      widgets.add(_buildFileAttachment(context, att));
    }

    for (final att in grouped.remove('giphy') ?? <Attachment>[]) {
      widgets.add(_buildImageAttachment(att));
    }

    return widgets;
  }

  Widget _buildCustomAttachmentWidget(String type, Attachment attachment) {
    final onTap = switch (type) {
      CustomAttachmentTypes.events =>
        onEventsTap != null ? () => onEventsTap!(attachment) : null,
      CustomAttachmentTypes.meeting =>
        onMeetingTap != null ? () => onMeetingTap!(attachment) : null,
      CustomAttachmentTypes.payment =>
        onPaymentTap != null ? () => onPaymentTap!(attachment) : null,
      CustomAttachmentTypes.location =>
        onLocationTap != null ? () => onLocationTap!(attachment) : null,
      CustomAttachmentTypes.documents =>
        onDocumentTap != null ? () => onDocumentTap!(attachment) : null,
      _ => null,
    };

    return switch (type) {
      CustomAttachmentTypes.events => EventsAttachmentWidget(
        attachment: attachment,
        onTap: onTap,
      ),
      CustomAttachmentTypes.meeting => MeetingAttachmentWidget(
        attachment: attachment,
        onTap: onTap,
      ),
      CustomAttachmentTypes.payment => PaymentAttachmentWidget(
        attachment: attachment,
        onTap: onTap,
      ),
      CustomAttachmentTypes.location => LocationAttachmentWidget(
        attachment: attachment,
        onTap: onTap,
      ),
      CustomAttachmentTypes.documents => DocumentAttachmentWidget(
        attachment: attachment,
        onTap: onTap,
      ),
      CustomAttachmentTypes.fundRequest => _buildFundRequestWidget(attachment),
      CustomAttachmentTypes.tour => TourAttachmentWidget(attachment: attachment),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildFundRequestWidget(Attachment attachment) {
    final data = attachment.extraData;
    final amount = (data['amount'] as num?)?.toDouble() ?? 0;
    final reason = data['reason'] as String?;
    final statusKey = (data['status'] as String?) ?? 'pending';
    final status = RequestFundStatus.values.firstWhere(
      (s) => s.name == statusKey,
      orElse: () => RequestFundStatus.pending,
    );
    final postedAt =
        DateTime.tryParse(data['posted_at'] as String? ?? '') ??
        message.createdAt;
    final repayBy = DateTime.tryParse(data['repay_by'] as String? ?? '');
    final declinedAt = DateTime.tryParse(data['declined_at'] as String? ?? '');
    final repaidAmount = (data['repaid_amount'] as num?)?.toDouble();
    final autoPay = data['auto_pay'] == true;
    final payload = RequestFundPayload(
      amount: amount,
      reason: reason,
      status: status,
      postedAt: postedAt,
      recipientName: (data['recipient_name'] as String?) ?? '',
      recipientAvatarUrl: data['recipient_avatar_url'] as String?,
      repayBy: repayBy,
      declinedAt: declinedAt,
      repaidAmount: repaidAmount,
      referenceId: data['reference_id'] as String?,
      requestedByName: data['requested_by_name'] as String?,
      requestedByAvatarUrl: data['requested_by_avatar_url'] as String?,
      autoPay: autoPay,
    );
    return Builder(
      builder: (ctx) {
        return SizedBox(
          width: 296.w,
          child: RequestFundMessageCard(
            payload: payload,
            incoming: !isMyMessage,
            onView:
                () => Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder:
                        (_) => RequestFundTransactionDetailsScreen(
                          payload: payload,
                          note: payload.reason,
                          onRepay:
                              () => _repayFundRequest(ctx, attachment, payload),
                        ),
                  ),
                ),
            onCancel: () => _cancelFundRequest(ctx, attachment),
            onDecline: () => _declineFundRequest(ctx, attachment, payload),
            onSendFunds: () => _sendFundsForRequest(ctx, attachment, payload),
            onRepay: () => _repayFundRequest(ctx, attachment, payload),
            onGetFlexLoan: () => LackingFundsDialog.show(ctx),
            onMakePayment: () => _completeInviteePayment(ctx, attachment, payload),
            onCancelPayment: () => _cancelInviteePayment(ctx, attachment, payload),
          ),
        );
      },
    );
  }

  Future<void> _declineFundRequest(
    BuildContext context,
    Attachment attachment,
    RequestFundPayload payload,
  ) async {
    final confirmed = await DeclineFundRequestDialog.show(context);
    if (confirmed != true) return;
    if (!context.mounted) return;
    final note = await DeclineNoteDialog.show(context);
    if (note == null) return;
    if (!context.mounted) return;
    await _updateFundRequestStatus(
      context,
      attachment,
      RequestFundStatus.declined,
    );
    if (!context.mounted) return;
    await _sendDeclinedMessage(
      context,
      payload: payload,
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _sendDeclinedMessage(
    BuildContext context, {
    required RequestFundPayload payload,
    String? note,
  }) async {
    try {
      final channel = StreamChannel.of(context).channel;
      await channel.sendMessage(
        Message(
          attachments: [
            CustomAttachmentBuilder.createFundRequestAttachment(
              amount: payload.amount,
              status: RequestFundStatus.declined.name,
              recipientName: payload.recipientName,
              reason: note,
              recipientAvatarUrl: payload.recipientAvatarUrl,
              postedAt: DateTime.now(),
              declinedAt: DateTime.now(),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Failed to send declined message: $e');
    }
  }

  Future<void> _sendFundsForRequest(
    BuildContext context,
    Attachment attachment,
    RequestFundPayload payload,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => SendFundsScreen(
              payload: payload,
              onPaid: ({
                required double amount,
                required String paymentMethod,
                DateTime? repayDate,
                String? note,
              }) {
                _updateFundRequestStatus(
                  context,
                  attachment,
                  RequestFundStatus.paid,
                );
                if (repayDate != null) {
                  _sendRepayMessage(
                    context,
                    payload: payload,
                    amount: amount,
                    repayBy: repayDate,
                    note: note,
                  );
                }
              },
            ),
      ),
    );
  }

  Future<void> _repayFundRequest(
    BuildContext context,
    Attachment attachment,
    RequestFundPayload payload,
  ) async {
    double? paidAmount;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => RepayScreen(
              payload: payload,
              onPaid: ({
                required double amount,
                required String paymentMethod,
              }) {
                paidAmount = amount;
                final prevRepaid = payload.repaidAmount ?? 0;
                final newRepaid = prevRepaid + amount;
                final fullyRepaid = newRepaid >= payload.amount;
                final updated = Attachment(
                  type: CustomAttachmentTypes.fundRequest,
                  uploadState: const UploadState.success(),
                  extraData: {
                    ...attachment.extraData,
                    'status':
                        fullyRepaid
                            ? RequestFundStatus.repaid.name
                            : RequestFundStatus.paid.name,
                    'repaid_amount': newRepaid,
                  },
                );
                _replaceAttachment(context, attachment, updated);
              },
            ),
      ),
    );
    if (paidAmount == null || !context.mounted) return;
    final prevRepaid = payload.repaidAmount ?? 0;
    final newRepaid = prevRepaid + paidAmount!;
    final fullyRepaid = newRepaid >= payload.amount;
    final updatedPayload = payload.copyWith(
      repaidAmount: newRepaid,
      status:
          fullyRepaid ? RequestFundStatus.repaid : RequestFundStatus.paid,
    );
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => RequestFundTransactionDetailsScreen(
              payload: updatedPayload,
              note: updatedPayload.reason,
              showLoanPromoOnOpen: !fullyRepaid,
              onRepay:
                  fullyRepaid
                      ? null
                      : () => _repayFundRequest(context, attachment, payload),
            ),
      ),
    );
  }

  Future<void> _replaceAttachment(
    BuildContext context,
    Attachment original,
    Attachment updated,
  ) async {
    final client = StreamChat.of(context).client;
    final newAttachments =
        message.attachments
            .map((a) => identical(a, original) ? updated : a)
            .toList();
    try {
      await client.updateMessage(message.copyWith(attachments: newAttachments));
    } catch (e) {
      debugPrint('Failed to update fund request attachment: $e');
    }
  }

  Future<void> _sendRepayMessage(
    BuildContext context, {
    required RequestFundPayload payload,
    required double amount,
    required DateTime repayBy,
    String? note,
  }) async {
    try {
      final channel = StreamChannel.of(context).channel;
      await channel.sendMessage(
        Message(
          attachments: [
            CustomAttachmentBuilder.createFundRequestAttachment(
              amount: amount,
              status: RequestFundStatus.paid.name,
              recipientName: payload.recipientName,
              reason: note ?? payload.reason,
              recipientAvatarUrl: payload.recipientAvatarUrl,
              postedAt: DateTime.now(),
              repayBy: repayBy,
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Failed to send repay message: $e');
    }
  }

  Future<void> _updateFundRequestStatus(
    BuildContext context,
    Attachment attachment,
    RequestFundStatus status,
  ) async {
    final client = StreamChat.of(context).client;
    final updated = Attachment(
      type: CustomAttachmentTypes.fundRequest,
      uploadState: const UploadState.success(),
      extraData: {...attachment.extraData, 'status': status.name},
    );
    final newAttachments =
        message.attachments
            .map((a) => identical(a, attachment) ? updated : a)
            .toList();
    try {
      await client.updateMessage(message.copyWith(attachments: newAttachments));
    } catch (e) {
      debugPrint('Failed to update fund request status: $e');
    }
  }

  Future<void> _cancelFundRequest(
    BuildContext context,
    Attachment attachment,
  ) async {
    final confirmed = await CancelFundRequestDialog.show(context);
    if (confirmed != true) return;
    if (!context.mounted) return;
    final client = StreamChat.of(context).client;
    final updated = Attachment(
      type: CustomAttachmentTypes.fundRequest,
      uploadState: const UploadState.success(),
      extraData: {
        ...attachment.extraData,
        'status': RequestFundStatus.cancelled.name,
      },
    );
    final newAttachments =
        message.attachments
            .map((a) => identical(a, attachment) ? updated : a)
            .toList();
    try {
      await client.updateMessage(message.copyWith(attachments: newAttachments));
    } catch (e) {
      debugPrint('Failed to cancel fund request: $e');
    }
  }

  Future<void> _completeInviteePayment(
    BuildContext context,
    Attachment attachment,
    RequestFundPayload payload,
  ) async {
    final amountText = _formatAmountForDialog(payload.amount);
    final confirmed = await _showFundActionDialog(
      context,
      title: AppLocalizations.of(context).chatCompletePaymentTitle,
      message:
          'Tapping on "Yes" will make the payment of $amountText to ${payload.recipientName}.',
      cancelLabel: AppLocalizations.of(context).no,
      confirmLabel: AppLocalizations.of(context).yes,
      confirmColor: AppColors.primaryText,
    );
    if (confirmed != true || !context.mounted) return;
    await _updateFundRequestStatus(
      context,
      attachment,
      RequestFundStatus.paid,
    );
  }

  Future<void> _cancelInviteePayment(
    BuildContext context,
    Attachment attachment,
    RequestFundPayload payload,
  ) async {
    final confirmed = await _showFundActionDialog(
      context,
      title: AppLocalizations.of(context).chatCancelPaymentTitle,
      cancelLabel: AppLocalizations.of(context).no,
      confirmLabel: AppLocalizations.of(context).chatYesCancel,
      confirmColor: const Color(0xFFFB2C36),
    );
    if (confirmed != true || !context.mounted) return;
    await _updateFundRequestStatus(
      context,
      attachment,
      RequestFundStatus.cancelled,
    );
  }

  String _formatAmountForDialog(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return '\$$intGrouped.${parts[1]}';
  }

  Future<bool?> _showFundActionDialog(
    BuildContext context, {
    required String title,
    String? message,
    required String cancelLabel,
    required String confirmLabel,
    required Color confirmColor,
  }) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: AppColors.primaryColor.withOpacity(0.5),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.bold20(AppColors.primaryText),
                    ),
                    if (message != null) ...[
                      16.verticalSpace,
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                    ],
                  ],
                ),
              ),
              20.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.of(ctx).pop(false),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          child: Text(
                            cancelLabel,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.of(ctx).pop(true),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          child: Text(
                            confirmLabel,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.semiBold16(confirmColor),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      transitionBuilder: (_, animation, __, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 4 * animation.value,
            sigmaY: 4 * animation.value,
          ),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  Widget _buildImageAttachment(Attachment attachment) {
    final imageUrl =
        attachment.imageUrl ?? attachment.thumbUrl ?? attachment.assetUrl;
    if (imageUrl == null) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder:
            (_, __) => Container(
              height: 150.h,
              color: AppColors.searchFieldBGColor,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
        errorWidget:
            (_, __, ___) => Container(
              height: 150.h,
              color: AppColors.searchFieldBGColor,
              child: Icon(
                Icons.broken_image,
                size: 40.sp,
                color: AppColors.secondaryText,
              ),
            ),
      ),
    );
  }

  Widget _buildVideoAttachment(Attachment attachment) {
    final thumbUrl = attachment.thumbUrl ?? attachment.imageUrl;

    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (thumbUrl != null)
            CachedNetworkImage(
              imageUrl: thumbUrl,
              height: 150.h,
              width: double.infinity,
              fit: BoxFit.cover,
            )
          else
            Container(height: 150.h, color: AppColors.searchFieldBGColor),
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.play_arrow, color: Colors.white, size: 28.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildFileAttachment(BuildContext context, Attachment attachment) {
    final fileName =
        attachment.title ?? AppLocalizations.of(context).chatFile;
    final fileSize = attachment.extraData['file_size'] as int?;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.insert_drive_file,
            size: 20.sp,
            color: AppColors.primaryColor,
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (fileSize != null)
                  Text(
                    _formatFileSize(fileSize),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildText() {
    final text = message.text!;
    final baseStyle = TextStyle(
      fontSize: 16.sp,
      fontFamily: 'Helvetica',
      fontWeight: FontWeight.w400,
      color: AppColors.primaryText,
      height: 1.4,
    );

    if (searchQuery.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Text(text, style: baseStyle),
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = searchQuery.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + searchQuery.length),
          style: baseStyle.copyWith(
            backgroundColor: const Color(0xFFFFEB3B),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      start = index + searchQuery.length;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.regular16(AppColors.primaryColor),
          children: spans,
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _BubbleArrowPainter extends CustomPainter {
  final Color color;

  _BubbleArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;

    final path =
        Path()
          ..moveTo(size.width, 0)
          ..lineTo(0, size.height / 2)
          ..lineTo(size.width, size.height)
          ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BubbleArrowPainter oldDelegate) =>
      color != oldDelegate.color;
}
