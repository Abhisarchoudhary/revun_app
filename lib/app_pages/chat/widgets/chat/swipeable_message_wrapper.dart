import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class SwipeableMessageWrapper extends StatefulWidget {
  const SwipeableMessageWrapper({
    super.key,
    required this.child,
    required this.message,
    required this.isMyMessage,
    required this.onReplyTriggered,
  });

  final Widget child;
  final Message message;
  final bool isMyMessage;
  final ValueChanged<Message> onReplyTriggered;

  @override
  State<SwipeableMessageWrapper> createState() =>
      _SwipeableMessageWrapperState();
}

class _SwipeableMessageWrapperState extends State<SwipeableMessageWrapper>
    with SingleTickerProviderStateMixin {
  double _dragExtent = 0;
  bool _replyTriggered = false;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  static const double _replyThreshold = 72;
  static const double _maxTimestampReveal = 120;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    _replyTriggered = false;
    _resetController.stop();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragExtent += details.delta.dx;

      // Right swipe (reply): clamp to max threshold * 1.2
      if (_dragExtent > 0) {
        _dragExtent = _dragExtent.clamp(0, _replyThreshold * 1.05);

        // Trigger reply when threshold is reached
        if (_dragExtent >= _replyThreshold && !_replyTriggered) {
          _replyTriggered = true;
          debugPrint("Haptic");
          HapticFeedback.vibrate();
        }
      }
      // Left swipe (timestamp reveal): clamp to max reveal
      else {
        _dragExtent = _dragExtent.clamp(-_maxTimestampReveal, 0);
      }
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_replyTriggered && !widget.message.isDeleted) {
      widget.onReplyTriggered(widget.message);
    }
    _animateBack();
  }

  void _animateBack() {
    final startExtent = _dragExtent;
    _resetAnimation = Tween<double>(
      begin: startExtent,
      end: 0,
    ).animate(CurvedAnimation(parent: _resetController, curve: Curves.easeOut));
    _resetAnimation.addListener(() {
      setState(() {
        _dragExtent = _resetAnimation.value;
      });
    });
    _resetController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: _onHorizontalDragStart,
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background: reply icon (right swipe) or timestamp (left swipe)
          if (_dragExtent > 0) _buildReplyBackground(),
          if (_dragExtent < 0) _buildTimestampBackground(),

          // Foreground: the actual message, translated
          Transform.translate(
            offset: Offset(_dragExtent, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }

  Widget _buildReplyBackground() {
    final progress = (_dragExtent / _replyThreshold).clamp(0.0, 1.0);
    final iconScale = 0.5 + (progress * 0.5);
    final iconOpacity = progress.clamp(0.0, 1.0);

    return Positioned.fill(
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: Opacity(
            opacity: iconOpacity,
            child: Transform.scale(
              scale: iconScale,
              child: Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color:
                      _replyTriggered
                          ? AppColors.primaryColor
                          : AppColors.searchFieldBGColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.reply,
                  size: 20.sp,
                  color:
                      _replyTriggered ? Colors.white : AppColors.secondaryText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimestampBackground() {
    final progress = (_dragExtent.abs() / _maxTimestampReveal).clamp(0.0, 1.0);
    final opacity = math.min(progress * 2, 1.0);

    return Positioned.fill(
      child: Align(
        alignment:
            widget.isMyMessage ? Alignment.centerRight : Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: Opacity(opacity: opacity, child: _buildTimestampInfo()),
        ),
      ),
    );
  }

  Widget _buildTimestampInfo() {
    final timeStr = DateFormat(
      'h:mm a',
    ).format(widget.message.createdAt.toLocal());
    return Text(
      timeStr,
      style: AppTextStyleSU.regular12(AppColors.secondaryText),
    );
  }
}
