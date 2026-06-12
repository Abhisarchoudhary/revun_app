import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'attachment_picker_bottom_sheet.dart';
import 'custom_attachments/custom_attachment_types.dart';
import 'location_picker_screen.dart';
import 'voice_recorder_widget.dart';

class CustomMessageInput extends StatefulWidget {
  /// Callback when an attachment type is selected
  final void Function(ChatAttachmentType type)? onAttachmentSelected;

  /// Custom attachment options (optional)
  final List<AttachmentOption>? customAttachmentOptions;

  /// Callback to handle events attachment - should return attachment data or null to cancel
  final Future<Map<String, dynamic>?> Function()? onEventsPickerRequested;

  /// Callback to handle meeting attachment
  final Future<Map<String, dynamic>?> Function()? onMeetingPickerRequested;

  /// Callback to handle payment attachment
  final Future<Map<String, dynamic>?> Function()? onPaymentPickerRequested;

  /// Callback to handle location attachment
  final Future<Map<String, dynamic>?> Function()? onLocationPickerRequested;

  /// The message being replied to, if any.
  final Message? quotedMessage;

  /// Called when the user dismisses the reply preview.
  final VoidCallback? onClearQuotedMessage;

  /// The message being edited, if any.
  final Message? editingMessage;

  /// Called when the user dismisses the edit preview.
  final VoidCallback? onClearEditingMessage;

  /// Optional external focus node for the text field.
  final FocusNode? focusNode;

  const CustomMessageInput({
    super.key,
    this.onAttachmentSelected,
    this.customAttachmentOptions,
    this.onEventsPickerRequested,
    this.onMeetingPickerRequested,
    this.onPaymentPickerRequested,
    this.onLocationPickerRequested,
    this.quotedMessage,
    this.onClearQuotedMessage,
    this.editingMessage,
    this.onClearEditingMessage,
    this.focusNode,
  });

  @override
  State<CustomMessageInput> createState() => _CustomMessageInputState();
}

class _CustomMessageInputState extends State<CustomMessageInput> {
  final TextEditingController _controller = TextEditingController();
  late FocusNode _focusNode;
  final ImagePicker _imagePicker = ImagePicker();
  bool _hasText = false;
  bool _isSending = false;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller.addListener(_onTextChanged);
    if (widget.editingMessage != null) {
      _controller.text = widget.editingMessage!.text ?? '';
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      _hasText = _controller.text.trim().isNotEmpty;
    }
  }

  @override
  void didUpdateWidget(covariant CustomMessageInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editingMessage != null &&
        widget.editingMessage?.id != oldWidget.editingMessage?.id) {
      _controller.text = widget.editingMessage!.text ?? '';
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      setState(() => _hasText = _controller.text.trim().isNotEmpty);
    }
    if (widget.editingMessage == null && oldWidget.editingMessage != null) {
      _controller.clear();
      setState(() => _hasText = false);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final channel = StreamChannel.of(context).channel;

    if (widget.editingMessage != null) {
      channel.updateMessage(widget.editingMessage!.copyWith(text: text));
      widget.onClearEditingMessage?.call();
    } else {
      channel.sendMessage(
        Message(
          text: text,
          quotedMessageId: widget.quotedMessage?.id,
          quotedMessage: widget.quotedMessage,
        ),
      );
      widget.onClearQuotedMessage?.call();
    }

    _controller.clear();
    setState(() {
      _hasText = false;
    });
  }

  /// Send a message with custom attachment
  Future<void> _sendCustomAttachment(
    Attachment attachment, {
    String? text,
  }) async {
    if (_isSending) return;

    setState(() => _isSending = true);

    try {
      final channel = StreamChannel.of(context).channel;
      debugPrint("Send location message");
      await channel.sendMessage(Message(text: text, attachments: [attachment]));
    } catch (e) {
      debugPrint('Error sending attachment: $e');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _onAttachmentPressed() async {
    // Dismiss keyboard first
    _focusNode.unfocus();

    final selectedType = await AttachmentPickerBottomSheet.show(
      context,
      customOptions: widget.customAttachmentOptions,
    );

    if (selectedType != null && mounted) {
      _handleAttachmentSelected(selectedType);
    }
  }

  void _handleAttachmentSelected(ChatAttachmentType type) {
    // Call the widget callback if provided
    widget.onAttachmentSelected?.call(type);

    // Handle each attachment type
    switch (type) {
      case ChatAttachmentType.events:
        _handleEventsAttachment();
        break;
      case ChatAttachmentType.meeting:
        _handleMeetingAttachment();
        break;
      case ChatAttachmentType.payment:
        _handlePaymentAttachment();
        break;
      case ChatAttachmentType.location:
        _handleLocationAttachment();
        break;
      case ChatAttachmentType.media:
        _handleMediaAttachment();
        break;
      case ChatAttachmentType.documents:
        _handleDocumentsAttachment();
        break;
    }
  }

  // Events attachment handler
  Future<void> _handleEventsAttachment() async {
    if (widget.onEventsPickerRequested != null) {
      final data = await widget.onEventsPickerRequested!();
      if (data != null) {
        final attachment = CustomAttachmentBuilder.createEventsAttachment(
          eventId:
              data['event_id'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          eventTitle: data['event_title'] ?? 'Event',
          eventDate: data['event_date'] ?? '',
          eventTime: data['event_time'],
          eventLocation: data['event_location'],
          eventDescription: data['event_description'],
          imageUrl: data['image_url'],
        );
        debugPrint("_handleEventsAttachment");
        await _sendCustomAttachment(attachment);
      }
    } else {
      // Default: Show a placeholder message or implement default picker
      debugPrint(
        'Events picker not implemented. Provide onEventsPickerRequested callback.',
      );
    }
  }

  // Meeting attachment handler
  Future<void> _handleMeetingAttachment() async {
    if (widget.onMeetingPickerRequested != null) {
      final data = await widget.onMeetingPickerRequested!();
      if (data != null) {
        final attachment = CustomAttachmentBuilder.createMeetingAttachment(
          meetingId:
              data['meeting_id'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          meetingTitle: data['meeting_title'] ?? 'Meeting',
          meetingDate: data['meeting_date'] ?? '',
          meetingTime: data['meeting_time'] ?? '',
          meetingLink: data['meeting_link'],
          meetingDescription: data['meeting_description'],
          durationMinutes: data['duration_minutes'],
        );
        await _sendCustomAttachment(attachment);
      }
    } else {
      debugPrint(
        'Meeting picker not implemented. Provide onMeetingPickerRequested callback.',
      );
    }
  }

  // Payment attachment handler
  Future<void> _handlePaymentAttachment() async {
    if (widget.onPaymentPickerRequested != null) {
      final data = await widget.onPaymentPickerRequested!();
      if (data != null) {
        final attachment = CustomAttachmentBuilder.createPaymentAttachment(
          paymentId:
              data['payment_id'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
          currency: data['currency'] ?? 'USD',
          description: data['description'],
          status: data['status'] ?? 'pending',
          paymentLink: data['payment_link'],
        );
        await _sendCustomAttachment(attachment);
      }
    } else {
      debugPrint(
        'Payment picker not implemented. Provide onPaymentPickerRequested callback.',
      );
    }
  }

  // Location attachment handler
  Future<void> _handleLocationAttachment() async {
    if (widget.onLocationPickerRequested != null) {
      final data = await widget.onLocationPickerRequested!();
      if (data != null) {
        final attachment = CustomAttachmentBuilder.createLocationAttachment(
          latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
          longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
          address: data['address'],
          placeName: data['place_name'],
          staticMapUrl: data['static_map_url'],
        );
        await _sendCustomAttachment(attachment);
      }
    } else {
      // Open location picker screen
      await _openLocationPicker();
    }
  }

  /// Opens the location picker screen and sends location attachment on selection
  Future<void> _openLocationPicker() async {
    // Get current user info for avatar display
    final currentUser = StreamChat.of(context).currentUser;

    final result = await Navigator.of(context).push<LocationPickerResult>(
      MaterialPageRoute(
        builder:
            (context) => LocationPickerScreen(
              userAvatarUrl: currentUser?.image,
              userName: currentUser?.name,
            ),
      ),
    );

    if (result != null && mounted) {
      // Generate static map URL
      final staticMapUrl = _generateStaticMapUrl(
        result.latitude,
        result.longitude,
      );

      // Create and send the location attachment
      final attachment = CustomAttachmentBuilder.createLocationAttachment(
        latitude: result.latitude,
        longitude: result.longitude,
        address: result.address,
        placeName: result.placeName,
        staticMapUrl: staticMapUrl,
      );

      await _sendCustomAttachment(attachment);
    }
  }

  /// Generates a static map URL for displaying location preview using Google Static Maps API
  String _generateStaticMapUrl(double latitude, double longitude) {
    final url = Uri(
      scheme: 'https',
      host: 'maps.googleapis.com',
      path: '/maps/api/staticmap',
      queryParameters: {
        'center': '$latitude,$longitude',
        'zoom': '15',
        'size': '600x300',
        'maptype': 'roadmap',
        'markers': 'color:red|$latitude,$longitude',
        'key': googleApiKey,
      },
    );
    return url.toString();
  }

  // Media attachment handler - uses image/video picker
  Future<void> _handleMediaAttachment() async {
    // Show media options
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder:
          (context) => SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.camera_alt,
                      color: AppColors.primaryColor,
                    ),
                    title: Text(
                      AppLocalizations.of(context).chatMediaTakePhoto,
                      style: AppTextStyleSU.medium16(AppColors.primaryText),
                    ),
                    onTap: () => Navigator.pop(context, 'camera'),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.photo_library,
                      color: AppColors.primaryColor,
                    ),
                    title: Text(
                      AppLocalizations.of(context).chatMediaChooseFromGallery,
                      style: AppTextStyleSU.medium16(AppColors.primaryText),
                    ),
                    onTap: () => Navigator.pop(context, 'gallery'),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.videocam,
                      color: AppColors.primaryColor,
                    ),
                    title: Text(
                      AppLocalizations.of(context).chatMediaRecordVideo,
                      style: AppTextStyleSU.medium16(AppColors.primaryText),
                    ),
                    onTap: () => Navigator.pop(context, 'video_camera'),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.video_library,
                      color: AppColors.primaryColor,
                    ),
                    title: Text(
                      AppLocalizations.of(context).chatMediaChooseVideo,
                      style: AppTextStyleSU.medium16(AppColors.primaryText),
                    ),
                    onTap: () => Navigator.pop(context, 'video_gallery'),
                  ),
                ],
              ),
            ),
          ),
    );

    if (result == null) return;

    XFile? file;
    switch (result) {
      case 'camera':
        file = await _imagePicker.pickImage(source: ImageSource.camera);
        break;
      case 'gallery':
        file = await _imagePicker.pickImage(source: ImageSource.gallery);
        break;
      case 'video_camera':
        file = await _imagePicker.pickVideo(source: ImageSource.camera);
        break;
      case 'video_gallery':
        file = await _imagePicker.pickVideo(source: ImageSource.gallery);
        break;
    }

    if (file != null) {
      await _sendMediaFile(file, isVideo: result.contains('video'));
    }
  }

  // Send media file using Stream Chat's built-in attachment handling
  Future<void> _sendMediaFile(XFile file, {bool isVideo = false}) async {
    if (_isSending) return;

    setState(() => _isSending = true);

    try {
      final channel = StreamChannel.of(context).channel;
      final bytes = await file.readAsBytes();

      final attachment = Attachment(
        type: isVideo ? 'video' : 'image',
        file: AttachmentFile(path: file.path, size: bytes.length, bytes: bytes),
      );

      await channel.sendMessage(Message(attachments: [attachment]));
    } catch (e) {
      debugPrint('Error sending media: $e');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  // Documents attachment handler - uses file picker
  Future<void> _handleDocumentsAttachment() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        await _sendDocumentFile(file);
      }
    } catch (e) {
      debugPrint('Error picking document: $e');
    }
  }

  // Send document file
  Future<void> _sendDocumentFile(PlatformFile file) async {
    if (_isSending || file.path == null) return;

    setState(() => _isSending = true);

    try {
      final channel = StreamChannel.of(context).channel;
      final bytes = await XFile(file.path!).readAsBytes();

      final attachment = Attachment(
        type: 'file',
        file: AttachmentFile(path: file.path, size: file.size, bytes: bytes),
        extraData: {
          'file_name': file.name,
          'file_extension': file.extension ?? '',
        },
      );

      await channel.sendMessage(Message(attachments: [attachment]));
    } catch (e) {
      debugPrint('Error sending document: $e');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _onVoicePressed() {
    _focusNode.unfocus();
    setState(() => _isRecording = true);
  }

  Future<void> _onVoiceRecordingSend(Attachment attachment) async {
    setState(() => _isRecording = false);
    if (_isSending) return;
    setState(() => _isSending = true);
    try {
      final channel = StreamChannel.of(context).channel;
      await channel.sendMessage(Message(attachments: [attachment]));
    } catch (e) {
      debugPrint('Error sending voice recording: $e');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _onVoiceRecordingCancel() {
    setState(() => _isRecording = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.editingMessage != null)
              _buildEditPreview()
            else if (widget.quotedMessage != null)
              _buildReplyPreview(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child:
                  _isRecording
                      ? VoiceRecorderWidget(
                        onSend: _onVoiceRecordingSend,
                        onCancel: _onVoiceRecordingCancel,
                      )
                      : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (widget.editingMessage == null) ...[
                            _buildAttachmentButton(),
                            SizedBox(width: 12.w),
                          ],
                          Expanded(child: _buildTextField()),
                          if (_hasText) ...[
                            SizedBox(width: 12.w),
                            widget.editingMessage != null
                                ? _buildEditConfirmButton()
                                : _buildSendButton(),
                          ],
                        ],
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    final quoted = widget.quotedMessage!;
    final senderName =
        quoted.user?.name ?? AppLocalizations.of(context).chatReplyUnknownSender;
    final previewText =
        quoted.text?.isNotEmpty == true
            ? quoted.text!
            : quoted.attachments.isNotEmpty
            ? AppLocalizations.of(context).chatReplyAttachment
            : '';

    return Container(
      padding: EdgeInsets.only(left: 16.w, right: 8.w, top: 10.h, bottom: 4.h),
      decoration: BoxDecoration(
        color: AppColors.selectedBGColor,
        border: Border(
          top: BorderSide(color: AppColors.lightGrayBorderColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3.w,
            height: 36.h,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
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
                  previewText,
                  style: AppTextStyleSU.regular12(AppColors.secondaryText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onClearQuotedMessage,
            icon: Icon(
              Icons.close,
              size: 18.sp,
              color: AppColors.secondaryText,
            ),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: 32.r, minHeight: 32.r),
          ),
        ],
      ),
    );
  }

  Widget _buildEditPreview() {
    return Container(
      padding: EdgeInsets.only(left: 16.w, right: 8.w, top: 10.h, bottom: 4.h),
      decoration: BoxDecoration(
        color: AppColors.selectedBGColor,
        border: Border(
          top: BorderSide(color: AppColors.lightGrayBorderColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          SvgIcon(assetPath: ImagePath.edit03, color: AppColors.primaryColor),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context).chatEditMessage,
                  style: AppTextStyleSU.semiBold12(AppColors.primaryColor),
                ),
                SizedBox(height: 2.h),
                Text(
                  widget.editingMessage?.text ?? '',
                  style: AppTextStyleSU.regular12(AppColors.secondaryText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              widget.onClearEditingMessage?.call();
              _controller.clear();
              setState(() => _hasText = false);
            },
            icon: Icon(
              Icons.close,
              size: 18.sp,
              color: AppColors.secondaryText,
            ),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: 32.r, minHeight: 32.r),
          ),
        ],
      ),
    );
  }

  Widget _buildEditConfirmButton() {
    return GestureDetector(
      onTap: _sendMessage,
      child: Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: AppColors.selectedBGColor,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.lightGrayBorderColor, width: 1),
        ),
        child: Icon(Icons.check, size: 24.r, color: AppColors.primaryColor),
      ),
    );
  }

  Widget _buildAttachmentButton() {
    return GestureDetector(
      onTap: _isSending ? null : _onAttachmentPressed,
      child: Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: AppColors.searchFieldBGColor,
          shape: BoxShape.circle,
        ),
        child:
            _isSending
                ? Padding(
                  padding: EdgeInsets.all(12.r),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                )
                : Icon(Icons.add, size: 24.r, color: AppColors.primaryColor),
      ),
    );
  }

  Widget _buildTextField() {
    return Container(
      constraints: BoxConstraints(maxHeight: 120.h),
      decoration: BoxDecoration(
        color: AppColors.searchFieldBGColor,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).chatStartTyping,
                hintStyle: AppTextStyleSU.regular13(AppColors.secondaryText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.selectedBGColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.selectedBGColor),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.selectedBGColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.selectedBGColor),
                ),
                fillColor: AppColors.selectedBGColor,
                filled: true,
                suffixIcon:
                    !_hasText
                        ? GestureDetector(
                          onTap: _onVoicePressed,
                          child: Icon(
                            Icons.mic,
                            size: 24.r,
                            color: AppColors.primaryColor,
                          ),
                        )
                        : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _sendMessage,
      child: Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.send, size: 20.r, color: Colors.white),
      ),
    );
  }
}
