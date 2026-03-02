import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

/// Custom voice recording player widget for chat message bubbles.
///
/// Uses [just_audio] directly to avoid the layout conflict that
/// [StreamVoiceRecordingAttachmentPlaylist] causes inside [IntrinsicWidth].
class VoiceRecordingMessagePlayer extends StatefulWidget {
  final Attachment attachment;
  final Message message;

  const VoiceRecordingMessagePlayer({
    super.key,
    required this.attachment,
    required this.message,
  });

  @override
  State<VoiceRecordingMessagePlayer> createState() =>
      _VoiceRecordingMessagePlayerState();
}

class _VoiceRecordingMessagePlayerState
    extends State<VoiceRecordingMessagePlayer> {
  late final AudioPlayer _player;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isLoaded = false;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _positionSub = _player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durationSub = _player.durationStream.listen((dur) {
      if (dur != null && mounted) setState(() => _duration = dur);
    });

    _stateSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state.playing);
      if (state.processingState == ProcessingState.completed) {
        _player.seek(Duration.zero);
        _player.pause();
      }
    });

    try {
      final att = widget.attachment;
      final url = att.assetUrl;
      final file = att.file;

      if (url != null && url.isNotEmpty) {
        await _player.setUrl(url);
      } else if (file != null && file.path != null) {
        await _player.setFilePath(file.path!);
      }

      // Use attachment duration as fallback
      final extraDuration = att.extraData['duration'] as num?;
      if (_duration == Duration.zero && extraDuration != null) {
        _duration = Duration(milliseconds: (extraDuration * 1000).round());
      }

      if (mounted) setState(() => _isLoaded = true);
    } catch (_) {
      // Audio loading failed silently
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _onPlayPause() {
    if (_isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void _onSeek(double progress) {
    if (_duration.inMilliseconds > 0) {
      _player.seek(Duration(
        milliseconds: (progress * _duration.inMilliseconds).round(),
      ));
    }
  }

  List<double> get _waveform {
    final data = widget.attachment.extraData['waveform_data'] as List<dynamic>?;
    if (data == null || data.isEmpty) return [];
    return data.map((e) => (double.tryParse(e.toString()) ?? 0.0).clamp(0.0, 1.0)).toList();
  }

  double get _progress {
    if (_duration.inMilliseconds == 0) return 0.0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0);
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final waveform = _waveform;
    final displayDuration = _isPlaying || _position > Duration.zero
        ? _position
        : _duration;

    return SizedBox(
      width: 220.w,
      child: Row(
        children: [
          // Play/Pause button
          GestureDetector(
            onTap: _isLoaded ? _onPlayPause : null,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                size: 20.r,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          // Waveform + duration
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Waveform bars
                _SeekableWaveform(
                  waveform: waveform,
                  progress: _progress,
                  onSeek: _onSeek,
                ),
                SizedBox(height: 4.h),
                // Duration text
                Text(
                  _formatDuration(displayDuration),
                  style: AppTextStyleSU.regular12(AppColors.secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wraps waveform bars with tap-to-seek using its own render box
class _SeekableWaveform extends StatelessWidget {
  final List<double> waveform;
  final double progress;
  final ValueChanged<double> onSeek;

  const _SeekableWaveform({
    required this.waveform,
    required this.progress,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null || box.size.width == 0) return;
        final seekProgress =
            (details.localPosition.dx / box.size.width).clamp(0.0, 1.0);
        onSeek(seekProgress);
      },
      onHorizontalDragUpdate: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null || box.size.width == 0) return;
        final seekProgress =
            (details.localPosition.dx / box.size.width).clamp(0.0, 1.0);
        onSeek(seekProgress);
      },
      child: _WaveformBars(waveform: waveform, progress: progress),
    );
  }
}

/// Waveform visualization with progress indicator
class _WaveformBars extends StatelessWidget {
  final List<double> waveform;
  final double progress;

  const _WaveformBars({
    required this.waveform,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    // If no waveform data, show a simple progress bar
    if (waveform.isEmpty) {
      return SizedBox(
        height: 24.h,
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3.h,
              backgroundColor: AppColors.secondaryText.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(AppColors.primaryColor),
            ),
          ),
        ),
      );
    }

    // Resample waveform to fixed bar count
    const maxBars = 35;
    final bars = _resample(waveform, maxBars);
    final progressIndex = (progress * bars.length).floor();

    return SizedBox(
      height: 24.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(bars.length, (i) {
          final amplitude = bars[i].clamp(0.05, 1.0);
          final barHeight = (amplitude * 20.h).clamp(3.0, 20.h);
          final isPast = i <= progressIndex;

          return Expanded(
            child: Center(
              child: Container(
                width: 2.5.w,
                height: barHeight,
                decoration: BoxDecoration(
                  color: isPast
                      ? AppColors.primaryColor
                      : AppColors.secondaryText.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(1.5.r),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  /// Resample waveform data to target bar count
  static List<double> _resample(List<double> data, int target) {
    if (data.length == target) return data;
    if (data.length > target) {
      // Downsample: pick peak from each bucket
      final result = <double>[];
      final bucketSize = data.length / target;
      for (var i = 0; i < target; i++) {
        final start = (i * bucketSize).floor();
        final end = ((i + 1) * bucketSize).ceil().clamp(0, data.length);
        var max = 0.0;
        for (var j = start; j < end; j++) {
          if (data[j] > max) max = data[j];
        }
        result.add(max);
      }
      return result;
    }
    // Upsample: repeat values
    final result = <double>[];
    for (var i = 0; i < target; i++) {
      final srcIndex = (i * data.length / target).floor().clamp(0, data.length - 1);
      result.add(data[srcIndex]);
    }
    return result;
  }
}
