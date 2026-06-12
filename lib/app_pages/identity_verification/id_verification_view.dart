// import 'dart:io';
//
// import 'package:camera/camera.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:revun/utils/image_path.dart';
//
// class IDVerificationView extends StatefulWidget {
//   const IDVerificationView({super.key});
//
//   @override
//   State<IDVerificationView> createState() => _IDVerificationViewState();
// }
//
// class _IDVerificationViewState extends State<IDVerificationView> with WidgetsBindingObserver {
//   CameraController? _controller;
//   late final ObjectDetector _idDetector;
//   List<CameraDescription>? cameras;
//
//   Rect? detectedBoundingBox;
//   Size? previewSize;
//   bool isDetecting = false;
//   bool isCardDetected = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _initCamera();
//     _idDetector = ObjectDetector(
//       options: ObjectDetectorOptions(
//         mode: DetectionMode.stream,
//         classifyObjects: false,
//         multipleObjects: false,
//         // detectorMode: DetectorMode.stream,
//       ),
//     );
//   }
//
//   Future<void> _initCamera() async {
//     cameras = await availableCameras();
//     final backCam = cameras!.firstWhere((cam) => cam.lensDirection == CameraLensDirection.back);
//
//     _controller = CameraController(
//       backCam,
//       ResolutionPreset.medium,
//       enableAudio: false,
//       imageFormatGroup: ImageFormatGroup.yuv420,
//     );
//
//     await _controller!.initialize();
//     previewSize = _controller!.value.previewSize;
//     setState(() {});
//
//     _controller!.startImageStream(_processCameraImage);
//   }
//
//   void _processCameraImage(CameraImage image) async {
//     if (isDetecting) return;
//     isDetecting = true;
//
//     try {
//       final inputImage = _inputImageFromCameraImage(image);
//       if (inputImage == null) return;
//
//       final objects = await _idDetector.processImage(inputImage);
//       if (!mounted) return;
//
//       final detected = objects.isNotEmpty &&
//           objects.first.boundingBox.width > 100 &&
//           objects.first.boundingBox.height > 60;
//
//       setState(() {
//         isCardDetected = detected;
//         detectedBoundingBox = detected ? objects.first.boundingBox : null;
//       });
//     } catch (e) {
//       debugPrint("ID Detection Error: $e");
//     } finally {
//       isDetecting = false;
//     }
//   }
//
//   InputImage? _inputImageFromCameraImage(CameraImage image) {
//     final camera = cameras!.first;
//     final sensorOrientation = camera.sensorOrientation;
//
//     final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
//     if (rotation == null) return null;
//
//     final format = InputImageFormatValue.fromRawValue(image.format.raw);
//     if (format == null) return null;
//
//     final allBytes = WriteBuffer();
//     for (Plane plane in image.planes) {
//       allBytes.putUint8List(plane.bytes);
//     }
//     final bytes = allBytes.done().buffer.asUint8List();
//
//     return InputImage.fromBytes(
//       bytes: bytes,
//       metadata: InputImageMetadata(
//         size: Size(image.width.toDouble(), image.height.toDouble()),
//         rotation: rotation,
//         format: format,
//         bytesPerRow: image.planes.first.bytesPerRow,
//       ),
//     );
//   }
//
//   Future<void> _capture() async {
//     // if (_controller == null || !isCardDetected) return;
//     final file = await _controller!.takePicture();
//     debugPrint('✅ Captured: ${file.path}');
//     Navigator.pop(context,File(file.path));
//     // Navigate to review or next screen
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _controller?.dispose();
//     _idDetector.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: _controller != null && _controller!.value.isInitialized
//           ? Stack(
//         fit: StackFit.expand,
//         children: [
//           CameraPreview(_controller!),
//           if (previewSize != null)
//             IDCardOverlay(
//               boundingBox: detectedBoundingBox,
//               previewSize: previewSize!,
//             ),
//           Positioned(
//             top: 60,
//             left: 16,
//             right: 16,
//             child: Row(
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.pop(context),
//                   child: const Icon(Icons.arrow_back_ios, color: Colors.white),
//                 ),
//                 const Spacer(),
//                 const Text(
//                   'Front side',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                   ),
//                 ),
//                 const Spacer(),
//                 const SizedBox(width: 24),
//               ],
//             ),
//           ),
//           Positioned(
//             bottom: 160,
//             left: 20,
//             right: 20,
//             child: Column(
//               children: [
//                 if (!isCardDetected)
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       "Your ID Isn't Fully Visible",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(color: Colors.black),
//                     ),
//                   ),
//                 const SizedBox(height: 8),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.credit_card, color: Colors.black),
//                       SizedBox(width: 8),
//                       Flexible(
//                         child: Text(
//                           "Place your ID in the center of the frame, ensure good lighting, and tap the button to capture.",
//                           style: TextStyle(color: Colors.black, fontSize: 13),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Positioned(
//             bottom: 45.h,
//             left: 24.w,
//             child: InkWell(
//               onTap: () async {
//                 final ImagePicker picker = ImagePicker();
//                 // Pick an image.
//                 final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//                 if(image != null) {
//                   Navigator.pop(context,File(image.path));
//                 }
//               },
//               child: SvgPicture.asset(ImagePath.galleryIcon,width: 32.w,height: 32.h,),
//             ),
//           ),
//           Align(
//             alignment: Alignment.bottomCenter,
//             // bottom: 40,
//             child: GestureDetector(
//               onTap: _capture,
//               child: Container(
//                 width: 72,
//                 height: 72,
//                 margin: EdgeInsets.only(bottom: 40.h),
//                 decoration: BoxDecoration(
//                   color: isCardDetected ? Colors.white : Colors.grey,
//                   shape: BoxShape.circle,
//                   border: Border.all(color: Colors.white, width: 6),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       )
//           : const Center(child: CircularProgressIndicator()),
//     );
//   }
// }
//
// class IDCardOverlay extends StatelessWidget {
//   final Rect? boundingBox;
//   final Size previewSize;
//
//   const IDCardOverlay({
//     super.key,
//     required this.boundingBox,
//     required this.previewSize,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (boundingBox == null) return const SizedBox.shrink();
//
//     return CustomPaint(
//       painter: _BoxPainter(boundingBox!, previewSize),
//     );
//   }
// }
//
// class _BoxPainter extends CustomPainter {
//   final Rect rect;
//   final Size previewSize;
//
//   _BoxPainter(this.rect, this.previewSize);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = Colors.redAccent
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//
//     final scaleX = size.width / previewSize.height;
//     final scaleY = size.height / previewSize.width;
//
//     final transformedRect = Rect.fromLTRB(
//       rect.left * scaleX,
//       rect.top * scaleY,
//       rect.right * scaleX,
//       rect.bottom * scaleY,
//     );
//
//     canvas.drawRect(transformedRect, paint);
//   }
//
//   @override
//   bool shouldRepaint(CustomPainter oldDelegate) => true;
// }

import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:revun/common_widget/common_cropper_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class IDVerificationView extends StatefulWidget {
  final bool isFrontSide;

  const IDVerificationView({super.key, required this.isFrontSide});

  @override
  State<IDVerificationView> createState() => _IDVerificationViewState();
}

class _IDVerificationViewState extends State<IDVerificationView>
    with WidgetsBindingObserver {
  CameraController? _controller;
  late final ObjectDetector _idDetector;
  List<CameraDescription>? cameras;

  Rect? detectedBoundingBox;
  Size? previewSize;
  bool isDetecting = false;
  bool isCardDetected = false;
  Rect? targetFrameRect;
  bool showTips = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.delayed(Duration(seconds: 3), () {
      setState(() {
        showTips = false;
      });
    });
    _initCamera();
    _idDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.stream,
        classifyObjects: false,
        multipleObjects: false,
        // detectorMode: DetectorMode.stream,
      ),
    );
  }

  Future<void> _initCamera() async {
    cameras = await availableCameras();
    final backCam = cameras!.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.back,
    );

    _controller = CameraController(
      backCam,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    previewSize = _controller!.value.previewSize;
    setState(() {});

    _controller!.startImageStream(_processCameraImage);
  }

  final double minBoundingBoxCoverageRatio = 0.5; // 50% of red box

  void _processCameraImage(CameraImage image) async {
    if (isDetecting || previewSize == null) return;
    isDetecting = true;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;

      final objects = await _idDetector.processImage(inputImage);
      if (!mounted || objects.isEmpty) {
        setState(() {
          isCardDetected = false;
          detectedBoundingBox = null;
        });
        return;
      }

      final detectedBox = objects.first.boundingBox;
      final imageSize = Size(image.width.toDouble(), image.height.toDouble());

      final transformedBox = _transformRectToScreen(
        detectedBox,
        previewSize!,
        imageSize,
      );

      final frame = targetFrameRect!;
      final tolerance = 10.0;

      // Center-based check (less strict and more reliable)
      final detectedCenter = transformedBox.center;
      final insideFrame = frame.inflate(-tolerance).contains(detectedCenter);

      // Area ratio check
      final boxArea = transformedBox.width * transformedBox.height;
      final frameArea = frame.width * frame.height;
      final coverageRatio = boxArea / frameArea;

      final isSizeValid = coverageRatio >= minBoundingBoxCoverageRatio;

      final isInside = insideFrame && isSizeValid;

      setState(() {
        isCardDetected = isInside;
        detectedBoundingBox = isInside ? detectedBox : null;
      });
    } catch (e) {
      debugPrint("ID Detection Error: $e");
    } finally {
      isDetecting = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = cameras!.first;
    final sensorOrientation = camera.sensorOrientation;

    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (rotation == null) return null;

    final format =
        Platform.isIOS
            ? InputImageFormatValue.fromRawValue(image.format.raw)
            : InputImageFormat.nv21;
    if (format == null) return null;

    final allBytes = WriteBuffer();
    for (Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  // Rect _transformRectToScreen(Rect rect, Size previewSize, Size imageSize) {
  //   final screenSize = MediaQuery.of(context).size;
  //   final screenW = screenSize.width;
  //   final screenH = screenSize.height;
  //
  //   // Account for rotation (portrait mode => camera is rotated 90°)
  //   final scaleX = screenW / imageSize.height;
  //   final scaleY = screenH / imageSize.width;
  //
  //   final left = screenW - rect.bottom * scaleX;
  //   final top = rect.left * scaleY;
  //   final right = screenW - rect.top * scaleX;
  //   final bottom = rect.right * scaleY;
  //
  //   return Rect.fromLTRB(left, top, right, bottom);
  // }

  Rect _transformRectToScreen(Rect rect, Size previewSize, Size imageSize) {
    final scaleX = MediaQuery.of(context).size.width / previewSize.height;
    final scaleY = MediaQuery.of(context).size.height / previewSize.width;

    return Rect.fromLTRB(
      rect.left * scaleX,
      rect.top * scaleY,
      rect.right * scaleX,
      rect.bottom * scaleY,
    );
  }

  // Future<void> _capture() async {
  //   if (_controller == null || !isCardDetected) return;
  //   final file = await _controller!.takePicture();
  //   debugPrint('✅ Captured: ${file.path}');
  //   Navigator.pop(context,File(file.path));
  // }

  Future<void> _capture() async {
    if (_controller == null || !isCardDetected) return;
    final file = await _controller!.takePicture();
    debugPrint('✅ Captured: ${file.path}');
    // Load image into memory
    File? croppedImage = await _cropImage(File(file.path));
    if (croppedImage == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => CommonCropperPage(
              originalFile: File(croppedImage.path),
              isFront: true,
              onUploadPress: (file) {
                context.read<IdentityCubit>().uploadImage(
                  file,
                  widget.isFrontSide,
                );
                Navigator.pop(context, file);
                NavigationService.navigateTo(
                  AppRoutes.idUploadView,
                  arguments: {'isMultiple': true, 'idName': ""},
                );
              },
            ),
      ),
    );
    // Navigator.pop(NavigationService.context, croppedFile);
  }

  static Future<File?> _cropImage(File imageFile) async {
    // Read the image file
    List<int> imageBytes = await imageFile.readAsBytes();
    img.Image originalImage = img.decodeImage(Uint8List.fromList(imageBytes))!;

    double width = originalImage.width * 0.84;
    double height = originalImage.height * 0.37;

    int x = 24; // Offset to remove 24 pixels from the left
    int y = (originalImage.height - height) ~/ 2;

    // Crop the image
    img.Image croppedImage = img.copyCrop(
      originalImage,
      x: x,
      y: y,
      width: width.toInt(),
      height: height.toInt(),
    );

    // Convert the cropped image to bytes
    Uint8List croppedBytes = Uint8List.fromList(img.encodePng(croppedImage));

    // Generate a unique filename using the current timestamp
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    Directory tempDir = await getTemporaryDirectory();

    String tempPath = '${tempDir.path}/cropped_image_$timestamp.png';

    // Save the cropped image to the new temporary file
    await File(tempPath).writeAsBytes(croppedBytes);
    imageFile.delete();
    // Return the cropped image path as a [XFile]
    return File(tempPath);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenSize = MediaQuery.of(context).size;

    final frameWidth = screenSize.width * 0.9;
    final frameHeight = screenSize.height * 0.25;

    final left = (screenSize.width - frameWidth) / 2;
    final top = (screenSize.height - frameHeight) / 2.5;

    targetFrameRect = Rect.fromLTWH(left, top, frameWidth, frameHeight);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _idDetector.close();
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
                  CameraPreview(_controller!),
                  // Fixed frame
                  if (targetFrameRect != null)
                    Positioned.fromRect(
                      rect: targetFrameRect!,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isCardDetected ? Colors.green : Colors.red,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                  // Title
                  Positioned(
                    top: 50.h,
                    left: 16,
                    right: 16,
                    child: Row(
                      children: [
                        IconButton(
                          icon: SvgIcon(
                            assetPath: ImagePath.backThemeIcon,
                            height: 40.h,
                            width: 40.w,
                            color: AppColors.textWhiteColor,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const Spacer(),
                        Text(
                          widget.isFrontSide
                              ? AppLocalizations.of(
                                context,
                              ).identityVerificationFrontOfId
                              : AppLocalizations.of(
                                context,
                              ).identityVerificationBackOfId,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(width: 24),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: showTips,
                    child: Positioned(
                      bottom: 255.h,
                      left: 20,
                      right: 20,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 22.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            20.verticalSpace,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                20.horizontalSpace,
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).identityVerificationTipsForClearPhoto,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      showTips = false;
                                    });
                                  },
                                  child: SizedBox(
                                    width: 40.w,
                                    height: 40.h,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: SvgIcon(
                                        assetPath: ImagePath.closeIcon,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            8.verticalSpace,
                            ...[
                              AppLocalizations.of(
                                context,
                              ).identityVerificationTipWellLit,
                              AppLocalizations.of(
                                context,
                              ).identityVerificationTipSolidBackground,
                            ].map(
                              (tip) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("\u2022  "),
                                    Expanded(
                                      child: Text(
                                        tip,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryText,
                                          textHeight: 20 / 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Instruction box
                  Positioned(
                    bottom: 145.h,
                    left: 20.w,
                    right: 20.w,
                    child: Column(
                      children: [
                        if (!isCardDetected)
                          Visibility(
                            visible: !showTips,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).identityVerificationIdNotFullyVisible,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyleSU.semiBold16(
                                      AppColors.textBlackColor,
                                    ),
                                  ),
                                  8.verticalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).identityVerificationCenterIdInFrame,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.textBlackColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        8.verticalSpace,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    widget.isFrontSide
                                        ? ImagePath.identityCardIcon
                                        : ImagePath.uploadBackIcon,
                                    height: 18.h,
                                    width: 22.w,
                                    fit: BoxFit.fitWidth,
                                  ),
                                  // Icon(Icons.credit_card, color: Colors.black),
                                  SizedBox(width: 8),
                                  Text(
                                    widget.isFrontSide
                                        ? AppLocalizations.of(
                                          context,
                                        ).identityVerificationFrontSide
                                        : AppLocalizations.of(
                                          context,
                                        ).identityVerificationBackSide,
                                    style: AppTextStyleSU.semiBold16(
                                      AppColors.textBlackColor,
                                    ),
                                  ),
                                ],
                              ),
                              8.verticalSpace,
                              // Text(
                              //   "Place your ID in the center of the frame, ensure good lighting, and tap the button to capture.",
                              //   style: AppTextStyleSU.regular16(
                              //     AppColors.primaryText,
                              //     textHeight: 1.5,
                              //   ),
                              // ),
                              RichText(
                                text: TextSpan(
                                  text: AppLocalizations.of(
                                    context,
                                  ).identityVerificationPlaceIdAndTap,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                    textHeight: 1.5,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: AppLocalizations.of(
                                        context,
                                      ).identityVerificationCapture,
                                      style: AppTextStyleSU.semiBold16(
                                        AppColors.primaryColor,
                                        textHeight: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 56.h,
                    left: 24.w,
                    child: InkWell(
                      onTap: () async {
                        final ImagePicker picker = ImagePicker();
                        // Pick an image.
                        final XFile? image = await picker.pickImage(
                          source: ImageSource.gallery,
                        );
                        if (image != null) {
                          context.read<IdentityCubit>().uploadImage(
                            File(image.path ?? ''),
                            widget.isFrontSide,
                          );
                          NavigationService.navigateTo(
                            AppRoutes.idUploadView,
                            arguments: {'isMultiple': true, 'idName': ""},
                          );
                          // Navigator.pop(context, File(image.path));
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
                    bottom: 56.h,
                    right: 24.w,
                    child: InkWell(
                      onTap: () async {
                        FilePickerResult? result = await FilePicker.platform
                            .pickFiles(
                              allowMultiple: false,
                              type: FileType.custom,
                              allowedExtensions: [
                                'jpg',
                                'jpeg',
                                'png',
                                'heic',
                                'heif',
                                'bmp',
                                'gif',
                                'tiff',
                                'tif',
                              ],
                            );
                        if (result?.files.isNotEmpty == true) {
                          // await Navigator.push(context,
                          //     MaterialPageRoute(builder: (context) =>
                          //         CommonCropperPage(
                          //           originalFile: File(result?.files.first.path??''),
                          //           isFront: true,
                          //           onUploadPress: (file) {
                          //             context.read<IdentityCubit>().uploadImage(file, widget.isFrontSide);
                          //             Navigator.pop(context, file);
                          //             NavigationService.navigateTo(
                          //               AppRoutes.idUploadView,
                          //               arguments: {
                          //                 'isMultiple': true,
                          //                 'idName': "",
                          //               },
                          //             );
                          //           },
                          //         ),
                          //     )
                          // );
                          context.read<IdentityCubit>().uploadImage(
                            File(result?.files.first.path ?? ''),
                            widget.isFrontSide,
                          );
                          // Navigator.pop(context, file);
                          NavigationService.navigateTo(
                            AppRoutes.idUploadView,
                            arguments: {'isMultiple': true, 'idName': ""},
                          );
                          // if (croppedFile == null) return;
                          // Navigator.pop(context, File(croppedFile));
                        }
                      },
                      child: SvgPicture.asset(
                        ImagePath.folderIcon,
                        width: 32.w,
                        height: 32.h,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    // bottom: 40,
                    child: GestureDetector(
                      onTap: _capture,
                      child: Container(
                        width: 72,
                        height: 72,
                        padding: EdgeInsets.all(8),
                        margin: EdgeInsets.only(bottom: 40.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.5),
                          shape: BoxShape.circle,
                          // border: Border.all(color: Colors.white.withOpacity(.5), width: 6),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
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
