import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class VoiceRecorderWidget extends StatefulWidget {
  final void Function(Attachment attachment) onSend;
  final VoidCallback onCancel;

  const VoiceRecorderWidget({
    super.key,
    required this.onSend,
    required this.onCancel,
  });

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget> {
  late final StreamAudioRecorderController _controller;

  @override
  void initState() {
    super.initState();
    _controller = StreamAudioRecorderController();
    _controller.addListener(_onStateChanged);
    _startRecording();
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _startRecording() async {
    await _controller.startRecord();
    _controller.lockRecord();

    // If still idle after start, permission was denied
    if (_controller.value is RecordStateIdle) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatMicrophonePermissionRequired,
        );
        widget.onCancel();
      }
    }
  }

  Future<void> _onDelete() async {
    await _controller.cancelRecord();
    widget.onCancel();
  }

  Future<void> _onPauseStop() async {
    final state = _controller.value;
    if (state is RecordStateRecording) {
      await _controller.stopRecord();
    }
  }

  Future<void> _onSend() async {
    final attachment = await _controller.finishRecord();
    if (attachment != null) {
      widget.onSend(attachment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.value;

    Duration duration = Duration.zero;
    List<double> waveform = [];
    final isRecording = state is RecordStateRecording;

    if (state is RecordStateRecording) {
      duration = state.duration;
      waveform = state.waveform;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Waveform + timer area
        Container(
          height: 48.h,
          decoration: BoxDecoration(
            color: AppColors.searchFieldBGColor,
            borderRadius: BorderRadius.circular(24.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              // Recording indicator dot
              if (isRecording)
                _RecordingDot()
              else
                Icon(Icons.mic, size: 18.r, color: AppColors.secondaryText),
              SizedBox(width: 10.w),
              // Waveform bars
              Expanded(child: _WaveformBars(waveform: waveform)),
              SizedBox(width: 10.w),
              // Duration timer
              Text(
                _formatDuration(duration),
                style: AppTextStyleSU.medium14(AppColors.primaryText),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        // Controls row: delete | pause | send
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Delete button
            GestureDetector(
              onTap: _onDelete,
              child: Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  color: AppColors.searchFieldBGColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline,
                  size: 24.r,
                  color: AppColors.errorColor,
                ),
              ),
            ),
            // Pause / Stop button
            GestureDetector(
              onTap: isRecording ? _onPauseStop : null,
              child: Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  color: AppColors.searchFieldBGColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isRecording ? Icons.pause : Icons.stop,
                  size: 24.r,
                  color:
                      isRecording
                          ? AppColors.primaryColor
                          : AppColors.secondaryText,
                ),
              ),
            ),
            // Send button
            GestureDetector(
              onTap: _onSend,
              child: Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.send, size: 20.r, color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

/// Animated red recording dot
class _RecordingDot extends StatefulWidget {
  @override
  State<_RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<_RecordingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animController.drive(Tween(begin: 0.3, end: 1.0)),
      child: Container(
        width: 10.r,
        height: 10.r,
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Simple waveform bar visualization from amplitude data
class _WaveformBars extends StatelessWidget {
  final List<double> waveform;

  const _WaveformBars({required this.waveform});

  @override
  Widget build(BuildContext context) {
    if (waveform.isEmpty) {
      return const SizedBox.shrink();
    }

    // Show last N bars that fit
    const maxBars = 40;
    final bars =
        waveform.length > maxBars
            ? waveform.sublist(waveform.length - maxBars)
            : waveform;

    return SizedBox(
      height: 28.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children:
            bars.map((amplitude) {
              // Normalize amplitude (0.0 to 1.0) to bar height
              final normalized = amplitude.clamp(0.0, 1.0);
              final barHeight = (normalized * 24.h).clamp(3.0, 24.h);
              return Container(
                width: 2.5.w,
                height: barHeight,
                margin: EdgeInsets.symmetric(horizontal: 0.8.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(1.5.r),
                ),
              );
            }).toList(),
      ),
    );
  }
}
