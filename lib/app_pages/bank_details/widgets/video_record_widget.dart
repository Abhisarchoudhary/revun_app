import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class VideoRecordWidget extends StatefulWidget {
  const VideoRecordWidget({super.key});

  @override
  State<VideoRecordWidget> createState() => _VideoRecordWidgetState();
}

class _VideoRecordWidgetState extends State<VideoRecordWidget> {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  bool _isRecording = false;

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
    } catch (e) {
      print('Error starting video recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (_controller == null || !_controller!.value.isRecordingVideo) return;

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

  Future<void> _pickPdfFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'mp4', 'mov', 'avi', 'mkv'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final fileExtension = result.files.single.extension?.toLowerCase();

        // Check if it's a PDF or video file
        const allowedExtensions = ['pdf', 'mp4', 'mov', 'avi', 'mkv'];
        if (allowedExtensions.contains(fileExtension)) {
          // Return the file to previous screen
          Navigator.pop(context, File(filePath));
        } else {
          ShowAppMessage.showToast(
            "Please select a PDF or video file",
            type: ToastType.error,
          );
        }
      }
    } catch (e) {
      print('Error picking file: $e');
      ShowAppMessage.showToast(
        "Error picking file: ${e.toString()}",
        type: ToastType.error,
      );
    }
  }

  Future<void> _pickVideoOrPdf() async {
    try {
      // Show a dialog to let user choose between video and PDF
      final result = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: Colors.transparent,
        builder:
            (context) => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.video_library),
                    title: const Text('Pick Video from Gallery'),
                    onTap: () => Navigator.pop(context, 'video'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.picture_as_pdf),
                    title: const Text('Pick PDF or Video File'),
                    onTap: () => Navigator.pop(context, 'file'),
                  ),
                ],
              ),
            ),
      );

      if (result == 'video') {
        // Use ImagePicker for video from gallery
        final ImagePicker picker = ImagePicker();
        final XFile? video = await picker.pickVideo(
          source: ImageSource.gallery,
        );
        if (video != null) {
          final String extension = video.path.split('.').last.toLowerCase();
          const allowedExtensions = ['mp4', 'mov', 'avi', 'mkv'];
          if (!allowedExtensions.contains(extension)) {
            ShowAppMessage.showToast(
              "Unsupported video format: .$extension",
              type: ToastType.error,
            );
            return;
          }
          Navigator.pop(context, File(video.path));
        }
      } else if (result == 'file') {
        // Use FilePicker for PDF or video files
        await _pickPdfFile();
      }
    } catch (e) {
      print('Error picking file: $e');
      ShowAppMessage.showToast(
        "Error picking file: ${e.toString()}",
        type: ToastType.error,
      );
    }
  }

  @override
  void dispose() {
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
                  Positioned(
                    bottom: 54.h,
                    right: 24.w,
                    child: InkWell(
                      onTap: _pickVideoOrPdf,
                      child: SvgPicture.asset(
                        ImagePath.newPdf,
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
