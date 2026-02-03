import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class CustomMessageInput extends StatefulWidget {
  const CustomMessageInput({super.key});

  @override
  State<CustomMessageInput> createState() => _CustomMessageInputState();
}

class _CustomMessageInputState extends State<CustomMessageInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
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
    channel.sendMessage(Message(text: text));

    _controller.clear();
    setState(() {
      _hasText = false;
    });
  }

  void _onAttachmentPressed() {
    // TODO: Implement attachment picker
  }

  void _onVoicePressed() {
    // TODO: Implement voice recording
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildAttachmentButton(),
            SizedBox(width: 12.w),
            Expanded(child: _buildTextField()),
            if (_hasText) ...[SizedBox(width: 12.w), _buildSendButton()],
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentButton() {
    return GestureDetector(
      onTap: _onAttachmentPressed,
      child: Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: AppColors.searchFieldBGColor,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.add, size: 24.r, color: AppColors.primaryColor),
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
                hintText: 'Start typing...',
                hintStyle: AppTextStyleSU.regular16(AppColors.secondaryText),
                border: OutlineInputBorder(),

                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 14.h,
                ),
              ),
            ),
          ),
          if (!_hasText)
            GestureDetector(
              onTap: _onVoicePressed,
              child: Padding(
                padding: EdgeInsets.only(right: 16.w, bottom: 12.h),
                child: Icon(
                  Icons.mic_none,
                  size: 24.r,
                  color: AppColors.primaryColor,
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
