import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:video_player/video_player.dart';

class VideoPreview extends StatefulWidget {
  const VideoPreview({super.key, required VideoPlayerController? controller})
    : _controller = controller;

  final VideoPlayerController? _controller;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget._controller;
    _controller?.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller?.removeListener(() {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            ),
          ),
          Center(
            child: InkWell(
              onTap: () {
                if (_controller!.value.isPlaying) {
                  _controller!.pause();
                  setState(() {});
                } else {
                  _controller!.play();
                  setState(() {});
                }
              },
              child: Icon(
                _controller!.value.isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
                color:
                    _controller!.value.isPlaying
                        ? Colors.transparent
                        : AppColors.textWhiteColor,
                size: 64.h,
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: 16,
            right: 16,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: SizedBox(
                    width: 40.w,
                    height: 40.h,
                    child: SvgIcon(assetPath: ImagePath.backThemeIcon),
                  ),
                ),
                const Spacer(),
                Text(
                  AppLocalizations.of(context).addPropertyVideoPreview,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                SizedBox(width: 30.w),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    4.horizontalSpace,
                    InkWell(
                      onTap: () {
                        if (_controller!.value.isPlaying) {
                          _controller!.pause();
                          setState(() {});
                        } else {
                          _controller!.play();
                          setState(() {});
                        }
                      },
                      child: Icon(
                        _controller!.value.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: AppColors.textWhiteColor,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        if (_controller!.value.volume > 0) {
                          _controller!.setVolume(0);
                        } else {
                          _controller!.setVolume(1);
                        }
                        setState(() {});
                      },
                      child: Icon(
                        _controller!.value.volume > 0
                            ? Icons.volume_up
                            : Icons.volume_off,
                        color: AppColors.textWhiteColor,
                      ),
                    ),
                    16.horizontalSpace,
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: SvgIcon(
                        assetPath: ImagePath.fullScreenIcon,
                        height: 16.h,
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                LinearProgressIndicator(
                  value:
                      _controller!.value.duration.inMilliseconds > 0
                          ? _controller!.value.position.inMilliseconds /
                              _controller!.value.duration.inMilliseconds
                          : 0.0,
                  backgroundColor: AppColors.textWhiteColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryColor,
                  ),
                  minHeight: 2.0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
