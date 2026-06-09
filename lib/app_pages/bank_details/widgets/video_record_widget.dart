import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class VideoRecordWidget extends StatefulWidget {
  const VideoRecordWidget({super.key});

  @override
  State<VideoRecordWidget> createState() => _VideoRecordWidgetState();
}

class _VideoRecordWidgetState extends State<VideoRecordWidget> {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  bool _isRecording = false;

  // Cap the recording so the file stays small (the UI asks for < 1 minute).
  // Large/long videos were the likely cause of the decode/out-of-memory crash
  // during compression & upload.
  static const Duration _maxRecordingDuration = Duration(seconds: 60);
  Timer? _recordTimer;

  @override
  void initState() {
    _initCamera();
    super.initState();
  }

  Future<void> _initCamera() async {
    cameras = await availableCameras();
    final frontCam = cameras!.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.front,
    );

    _controller = CameraController(
      frontCam,
      ResolutionPreset.medium,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    setState(() {});
  }

  Future<void> _startRecording() async {
    if (_controller == null || _controller!.value.isRecordingVideo) return;

    try {
      await _controller!.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
      // Auto-stop at the max duration to bound the file size.
      _recordTimer?.cancel();
      _recordTimer = Timer(_maxRecordingDuration, () {
        if (mounted && _isRecording) {
          _stopRecording();
        }
      });
    } catch (e) {
      print('Error starting video recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (_controller == null || !_controller!.value.isRecordingVideo) return;

    _recordTimer?.cancel();
    _recordTimer = null;

    try {
      final XFile videoFile = await _controller!.stopVideoRecording();
      setState(() {
        _isRecording = false;
      });

      // Return the recorded video file to previous screen
      Navigator.pop(context, File(videoFile.path));
    } catch (e) {
      print('Error stopping video recording: $e');
    }
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body:
          _controller != null && _controller!.value.isInitialized
              ? Stack(
                fit: StackFit.expand,
                children: [
                  SizedBox(
                    width: _controller!.value.previewSize!.height,
                    height: _controller!.value.previewSize!.width,
                    child: Center(child: CameraPreview(_controller!)),
                  ),
                  Positioned(
                    top: 60,
                    left: 16,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: SvgIcon(
                        assetPath: ImagePath.backThemeIcon,
                        height: 40.h,
                        width: 40.w,
                        color: AppColors.textWhiteColor,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 54.h,
                    left: 24.w,
                    child: InkWell(
                      onTap: () async {
                        final ImagePicker picker = ImagePicker();
                        // Pick an image.
                        final XFile? video = await picker.pickVideo(
                          source: ImageSource.gallery,
                          maxDuration: _maxRecordingDuration,
                        );
                        if (video != null) {
                          // Validate file extension
                          final String extension =
                              video.path.split('.').last.toLowerCase();
                          const allowedExtensions = [
                            'mp4',
                            'mov',
                            'avi',
                            'mkv',
                          ];
                          if (!allowedExtensions.contains(extension)) {
                            ShowAppMessage.showToast(
                              "Unsupported video format: .$extension",
                              type: ToastType.error,
                            );
                            return;
                          }
                          Navigator.pop(context, File(video.path));
                        }
                      },
                      child: SvgPicture.asset(
                        ImagePath.galleryIcon,
                        width: 32.w,
                        height: 32.h,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () async {
                        if (_isRecording) {
                          await _stopRecording();
                        } else {
                          await _startRecording();
                        }
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(102),
                          shape: BoxShape.circle,
                        ),
                        margin: EdgeInsets.only(bottom: 40.h),
                        padding: EdgeInsets.all(7),
                        child: Container(
                          height: 58,
                          width: 58,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              height: 32,
                              width: 32,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(
                                  _isRecording ? 0 : 100,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
              : const Center(child: CircularProgressIndicator()),
    );
  }
}
