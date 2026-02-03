import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

class VideoPreviewWidget extends StatefulWidget {
  final File videoFile;
  final double height;
  final double width;

  const VideoPreviewWidget({
    super.key,
    required this.videoFile,
    this.height = 200,
    this.width = 360,
  });

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.videoFile)
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
      } else {
        _controller.play();
        _isPlaying = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: EdgeInsets.symmetric(horizontal: 20.w),
      height: widget.height,
      width: widget.width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Video preview with rounded corners
            _controller.value.isInitialized
                ? SizedBox(
                  height: widget.height,
                  width: widget.width,
                  child: VideoPlayer(_controller),
                )
                : Container(
                  color: Colors.black12,
                  child: const Center(child: CircularProgressIndicator()),
                ),

            // Play button overlay (follows border radius)
            if (!_isPlaying)
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  height: widget.height,
                  width: widget.width,
                  color: Colors.black26, // transparent overlay
                  child: const Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
