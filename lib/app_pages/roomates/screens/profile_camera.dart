import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ProfilePictureCameraView extends StatefulWidget {
  const ProfilePictureCameraView({super.key});

  @override
  State<ProfilePictureCameraView> createState() => _ProfilePictureCameraViewState();
}

class _ProfilePictureCameraViewState extends State<ProfilePictureCameraView>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  Size? previewSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCamera();
    });
  }

  Future<void> _initCamera() async {
    try {
      if (_controller != null) {
        await _controller!.dispose();
        _controller = null;
      }

      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        debugPrint("No cameras available");
        return;
      }

      final frontCam = cameras!.firstWhere(
            (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras!.first,
      );

      _controller = CameraController(
        frontCam,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();

      if (!mounted) {
        _controller?.dispose();
        return;
      }

      previewSize = _controller!.value.previewSize;
      setState(() {});

    } catch (e) {
      debugPrint("Camera initialization error: $e");
      if (mounted) {
        await Future.delayed(Duration(seconds: 1));
        if (mounted) {
          _initCamera();
        }
      }
    }
  }

  Future<void> _capture() async {
    if (_controller == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.textWhiteColor),
        );
      },
    );

    try {
      final file = await _controller!.takePicture();
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        // Return the captured image path to previous screen
        Navigator.of(context).pop(file.path);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }
      debugPrint("Capture error: $e");
    }
  }

  void onGalleryIconTap() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        // Return the selected image path to previous screen
        Navigator.of(context).pop(image.path);
      }
    } catch (e) {
      debugPrint("Gallery picker error: $e");
    }
  }

  void onFilePickerTap() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final fileExtension = result.files.single.extension?.toLowerCase();

        if (fileExtension == 'pdf') {
          await _handlePdfUpload(filePath);
        } else {
          var decodedImage = await decodeImageFromList(
            await File(filePath).readAsBytes(),
          );

          if (mounted) {
            _stopCameraStream();
            // Return the image path to previous screen for cropping
            Navigator.of(context).pop(filePath);
            // if (mounted && _controller != null && _controller!.value.isInitialized) {
            //   _startCameraStream();
            // }
          }
        }
      }
    } catch (e) {
      debugPrint("File picker error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handlePdfUpload(String pdfPath) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(color: AppColors.textWhiteColor),
      ),
    );

    try {
      // TODO: Implement backend upload logic here for PDF
      // Simulate upload delay
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).roommatePdfUploadedSuccessfully,
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Close camera page and go back
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  void _stopCameraStream() {
    try {
      if (_controller != null &&
          _controller!.value.isInitialized &&
          _controller!.value.isStreamingImages) {
        _controller!.stopImageStream();
        debugPrint("Camera stream stopped");
      }
    } catch (e) {
      debugPrint("Error stopping camera stream: $e");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCameraStream();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive) {
      _stopCameraStream();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final frameWidth = screenSize.width - 80.w;
    final frameHeight = frameWidth; // Square for profile picture
    final left = (screenSize.width - frameWidth) / 2;
    final top = (screenSize.height - frameHeight) / 3;

    final targetFrameRect = Rect.fromLTWH(left, top, frameWidth, frameHeight);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Builder(
        builder: (context) {
          if (_controller == null || !_controller!.value.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.previewSize!.height,
                    height: _controller!.value.previewSize!.width,
                    child: CameraPreview(_controller!),
                  ),
                ),
              ),


              // Header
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
                        child: SvgIcon(
                          assetPath: ImagePath.backThemeIcon,
                          color: AppColors.textWhiteColor,
                        ),
                      ),
                    ),

                    const Spacer(),
                    SizedBox(width: 30.w),
                  ],
                ),
              ),

              // Gallery icon (bottom left)
              Positioned(
                bottom: 45.h,
                left: 24.w,
                child: InkWell(
                  onTap: onGalleryIconTap,
                  child: SvgPicture.asset(
                    ImagePath.galleryIcon,
                    width: 32.w,
                    height: 32.h,
                  ),
                ),
              ),

              // File picker icon (bottom right)
              Positioned(
                bottom: 45.h,
                right: 24.w,
                child: InkWell(
                  onTap: onFilePickerTap,
                  child: SvgPicture.asset(
                    ImagePath.newPdf,
                    width: 30.w,
                    height: 30.h,
                  ),
                ),
              ),

              // Capture button (center bottom)
              Align(
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 72.w,
                    height: 72.h,
                    margin: EdgeInsets.only(bottom: 40.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 6.w),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}