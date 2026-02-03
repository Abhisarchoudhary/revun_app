import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'capture_controller.dart';
import 'framing_capture_widget.dart';

/// CaptureView is a Flutter widget for capturing images using the device's camera.
/// It provides a user interface with a live camera preview, framing guides,
/// and a capture button. After capturing an image, it can be cropped and processed
/// before being passed to a callback function.
class CaptureView extends StatefulWidget {
  /// Creates a new instance of [CaptureView].
  ///
  /// The required parameters are:
  /// - [fileCallback]: A callback function that will be called with the captured and cropped image.
  /// - [title]: The title displayed at the top of the capture screen.
  ///
  /// The optional parameter is:
  /// - [info]: Additional information or instructions displayed on the capture screen.
  const CaptureView(
      {super.key,
      required this.fileCallback,
      required this.title,
      this.info,
      this.hideIdWidget});

  /// Callback function that receives the captured and cropped image as an [XFile].
  final Function(File imagePath) fileCallback;

  /// The title displayed at the top of the capture screen.
  final String title;

  /// Additional information or instructions displayed on the capture screen.
  final String? info;

  final bool? hideIdWidget;

  @override
  State<CaptureView> createState() => _CaptureViewState();
}

class _CaptureViewState extends State<CaptureView> {
  CameraController? controller;
  // late List<CameraDescription> cameras;

  @override
  void initState() {
    super.initState();
    initializeCameras().then((value) {
// Initialize the camera controller with a default camera description.
      if (value.isEmpty) {
        controller = CameraController(
            getDefaultCameraDescription(), ResolutionPreset.ultraHigh);
      } else {
        controller =
            CameraController(value.first, ResolutionPreset.ultraHigh);
      }

      // Initialize the camera controller and update the UI after initialization.
      controller?.initialize().then((_) {
        if (!mounted) {
          return;
        }
        setState(() {});
      });
    });
  }

  Future<List<CameraDescription>> initializeCameras() async {
    await Permission.camera.request();
    return await availableCameras();
    setState(() {}); // Refresh the widget tree after obtaining cameras
  }

  /// Retrieves the default camera description with placeholder values.
  CameraDescription getDefaultCameraDescription() {
    return const CameraDescription(
      name: "default",
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 180,
    );
  }

  @override
  void dispose() {
    // Dispose of the camera controller to release resources.
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        fit: StackFit.expand,
        children: [
          // Live camera preview.
          controller != null ? CameraPreview(controller!) : Center(child: CircularProgressIndicator(color: Colors.transparent,),),
          // Framing guides around the capture area.
          FramingCaptureWidget(
            hideIdWidget: widget.hideIdWidget ?? false,
          ),
          // UI at the top of the capture screen.
          Positioned(
            top: 20.h + MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 30.h,
                      width: 30.w,
                      decoration: BoxDecoration(
                        color: AppColors.backButtonBGColor,
                        borderRadius: BorderRadius.circular(60),
                        border: Border.all(
                          color: AppColors.backButtonBorderColor,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_outlined,
                        color: Colors.black,
                        size: 17,
                      ),
                    ),
                  ),
                  Text(
                    'Front of ID',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.transparent,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Align(
          //   alignment: Alignment.topLeft,
          //   child: Container(
          //     margin: const EdgeInsets.only(
          //       top: 10,
          //     ),
          //     child: Column(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       mainAxisAlignment: MainAxisAlignment.start,
          //       children: [
          //         // Back button.
          //         IconButton(
          //           onPressed: () {
          //             Navigator.pop(context);
          //           },
          //           icon: const Icon(
          //             Icons.arrow_back,
          //             color: Colors.white,
          //           ),
          //         ),
          //         // Title at the top of the screen.
          //         Padding(
          //           padding: const EdgeInsets.symmetric(
          //               horizontal: 20, vertical: 10),
          //           child: Text(
          //             widget.title,
          //             style: const TextStyle(
          //               color: Colors.white,
          //               fontSize: 24,
          //               fontWeight: FontWeight.w700,
          //             ),
          //           ),
          //         ),
          //         // Additional information or instructions.
          //         if (widget.info != null)
          //           Padding(
          //             padding: const EdgeInsets.symmetric(
          //               horizontal: 20,
          //             ),
          //             child: Text(
          //               widget.info!,
          //               style: const TextStyle(color: Colors.white),
          //             ),
          //           ),
          //       ],
          //     ),
          //   ),
          // ),
          // Capture button at the bottom center.
          Positioned(
            bottom: 45.h,
            left: 24.w,
            child: InkWell(
              onTap: () async {
                final ImagePicker picker = ImagePicker();
                // Pick an image.
                final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                if(image != null) {
                  Navigator.pop(context,File(image.path));
                }
              },
              child: SvgPicture.asset(ImagePath.galleryIcon,width: 32.w,height: 32.h,),
            ),
          ),
          Positioned(
            bottom: 30.h,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () async {
                  // if (!controller.value.isInitialized) return;
                  // // Capture an image.
                  // XFile file = await controller.takePicture();
                  //
                  // // Crop the captured image.
                  // File? croppedImage = await CaptureController.cropImage(
                  //   File(file.path),
                  // );
                  //
                  // // Callback to handle the cropped image.
                  // widget.fileCallback(croppedImage!);

                  // Close the capture screen and callback to handle the cropped image..
                  // Navigator.pop(context, croppedImage);

                  captureAndValidateID(controller!);

                },
                child: Container(
                  width: 72.w,
                  height: 70.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 7,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 130,
            left: 15.w,
            right: 15.w,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: RichText(
                text: TextSpan(
                children: [
                TextSpan(text: "Front of ID\n",
                    style: AppTextStyleSU.semiBold14(AppColors.textBlackColor)),
                TextSpan(
                    text: "Center your ID in the frame and check for good lighting. Then tap the shutter",
                    style: AppTextStyleSU.regular12(AppColors.textBlackColor)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> captureAndValidateID(CameraController controller) async {
    if (!controller.value.isInitialized) return;

    try {
      // 1. Take picture
      XFile file = await controller.takePicture();

      // 2. Crop the captured image (your existing cropper)
      File? croppedImage = await CaptureController.cropImage(File(file.path));
      if (croppedImage == null) return;

      validateCroppedImage(croppedImage);

    } catch (e) {
      debugPrint("Error capturing/processing ID: $e");
    }
  }
  final double expectedAspectRatio = 1.6; // e.g., width:height for driver's license
  final double tolerance = 0.15; // 15% tolerance for aspect mismatch

  Future<void> validateCroppedImage(File croppedImage) async {
    final decodedImage = await decodeImageFromList(await croppedImage.readAsBytes());

    final imageWidth = decodedImage.width;
    final imageHeight = decodedImage.height;

    final actualAspectRatio = imageWidth / imageHeight;

    final lowerBound = expectedAspectRatio * (1 - tolerance);
    final upperBound = expectedAspectRatio * (1 + tolerance);

    if (actualAspectRatio < lowerBound || actualAspectRatio > upperBound) {
      // Show warning if aspect ratio is significantly off
      showDialog(
        context: NavigationService.context,
        builder: (_) => AlertDialog(
          title: Text("Your ID Isn’t Fully Visible"),
          content: Text("Try again with your ID centered in the frame."),
          actions: [
            TextButton(onPressed: () => NavigationService.goBack, child: Text("OK")),
          ],
        ),
      );
    } else {
      // It's acceptable
      widget.fileCallback(croppedImage);
      Navigator.pop(context, croppedImage);
    }
  }

}
