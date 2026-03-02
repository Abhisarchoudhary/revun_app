import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

/// Custom voice recording player widget for chat message bubbles.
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

      final extraDuration = att.extraData['duration'] as num?;
      if (_duration == Duration.zero && extraDuration != null) {
        _duration = Duration(milliseconds: (extraDuration * 1000).round());
      }

      if (mounted) setState(() => _isLoaded = true);
    } catch (_) {}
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
    final data =
        widget.attachment.extraData['waveform_data'] as List<dynamic>?;
    if (data == null || data.isEmpty) return [];
    return data
        .map((e) => (double.tryParse(e.toString()) ?? 0.0).clamp(0.0, 1.0))
        .toList();
  }

  double get _progress {
    if (_duration.inMilliseconds == 0) return 0.0;
    return (_position.inMilliseconds / _duration.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final displayDuration = _isPlaying || _position > Duration.zero
        ? _position
        : _duration;

    return SizedBox(
      width: 230.w,
      child: Row(
        children: [
          // Play / Pause button
          GestureDetector(
            onTap: _isLoaded ? _onPlayPause : null,
            child: Icon(
              _isPlaying ? Icons.pause : Icons.play_arrow,
              size: 28.r,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(width: 8.w),
          // Waveform with thumb
          Expanded(
            child: _SeekableWaveform(
              waveform: _waveform,
              progress: _progress,
              onSeek: _onSeek,
            ),
          ),
          SizedBox(width: 8.w),
          // Duration
          Text(
            _formatDuration(displayDuration),
            style: AppTextStyleSU.medium12(AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}

/// Waveform with drag-to-seek and a white circle thumb
class _SeekableWaveform extends StatelessWidget {
  final List<double> waveform;
  final double progress;
  final ValueChanged<double> onSeek;

  const _SeekableWaveform({
    required this.waveform,
    required this.progress,
    required this.onSeek,
  });

  void _handleSeek(BuildContext context, Offset localPosition) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || box.size.width == 0) return;
    onSeek((localPosition.dx / box.size.width).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (d) => _handleSeek(context, d.localPosition),
      onHorizontalDragUpdate: (d) => _handleSeek(context, d.localPosition),
      child: SizedBox(
        height: 32.h,
        child: CustomPaint(
          painter: _WaveformPainter(
            waveform: waveform,
            progress: progress,
            playedColor: AppColors.primaryColor.withValues(alpha: 0.7),
            unplayedColor: AppColors.secondaryText.withValues(alpha: 0.3),
            thumbColor: Colors.white,
            thumbRadius: 6.r,
            barWidth: 2.5.w,
            barSpacing: 1.5.w,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// CustomPainter that draws waveform bars with a circular thumb at progress
class _WaveformPainter extends CustomPainter {
  final List<double> waveform;
  final double progress;
  final Color playedColor;
  final Color unplayedColor;
  final Color thumbColor;
  final double thumbRadius;
  final double barWidth;
  final double barSpacing;

  _WaveformPainter({
    required this.waveform,
    required this.progress,
    required this.playedColor,
    required this.unplayedColor,
    required this.thumbColor,
    required this.thumbRadius,
    required this.barWidth,
    required this.barSpacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (waveform.isEmpty) {
      _paintFallbackLine(canvas, size);
      return;
    }

    final totalBarWidth = barWidth + barSpacing;
    final barCount = (size.width / totalBarWidth).floor().clamp(1, 60);
    final bars = _resample(waveform, barCount);

    final maxBarHeight = size.height - thumbRadius * 2;
    final centerY = size.height / 2;
    final thumbX = progress * size.width;

    final playedPaint = Paint()..color = playedColor;
    final unplayedPaint = Paint()..color = unplayedColor;

    for (var i = 0; i < bars.length; i++) {
      final amplitude = bars[i].clamp(0.05, 1.0);
      final barHeight = (amplitude * maxBarHeight).clamp(3.0, maxBarHeight);
      final x = i * totalBarWidth + barSpacing / 2;
      final barCenterX = x + barWidth / 2;
      final isPast = barCenterX <= thumbX;

      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(barCenterX, centerY),
          width: barWidth,
          height: barHeight,
        ),
        Radius.circular(barWidth / 2),
      );

      canvas.drawRRect(rect, isPast ? playedPaint : unplayedPaint);
    }

    // Draw thumb circle
    final thumbPaint = Paint()..color = thumbColor;
    final thumbShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.0);

    canvas.drawCircle(
      Offset(thumbX.clamp(thumbRadius, size.width - thumbRadius), centerY),
      thumbRadius + 1,
      thumbShadowPaint,
    );
    canvas.drawCircle(
      Offset(thumbX.clamp(thumbRadius, size.width - thumbRadius), centerY),
      thumbRadius,
      thumbPaint,
    );
  }

  void _paintFallbackLine(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final lineHeight = 3.0;
    final thumbX = progress * size.width;

    // Played portion
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, centerY - lineHeight / 2, thumbX, lineHeight),
        Radius.circular(lineHeight / 2),
      ),
      Paint()..color = playedColor,
    );

    // Unplayed portion
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
            thumbX, centerY - lineHeight / 2, size.width - thumbX, lineHeight),
        Radius.circular(lineHeight / 2),
      ),
      Paint()..color = unplayedColor,
    );

    // Thumb
    final thumbPaint = Paint()..color = thumbColor;
    final thumbShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.0);

    canvas.drawCircle(
      Offset(thumbX.clamp(thumbRadius, size.width - thumbRadius), centerY),
      thumbRadius + 1,
      thumbShadowPaint,
    );
    canvas.drawCircle(
      Offset(thumbX.clamp(thumbRadius, size.width - thumbRadius), centerY),
      thumbRadius,
      thumbPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter old) =>
      progress != old.progress ||
      waveform != old.waveform ||
      playedColor != old.playedColor;

  static List<double> _resample(List<double> data, int target) {
    if (data.length == target) return data;
    if (data.length > target) {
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
    final result = <double>[];
    for (var i = 0; i < target; i++) {
      final srcIndex =
          (i * data.length / target).floor().clamp(0, data.length - 1);
      result.add(data[srcIndex]);
    }
    return result;
  }
}
