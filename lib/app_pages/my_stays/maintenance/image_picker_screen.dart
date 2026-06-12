import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

///Created by Lovepreet Singh on 30/04/26

class ImagePickerScreen extends StatefulWidget {
  final bool isFrontSide;
  final Function(List<File>) onImagePicked;

  const ImagePickerScreen({
    super.key,
    required this.isFrontSide,
    required this.onImagePicked,
  });

  @override
  State<ImagePickerScreen> createState() => _ImagePickerScreenState();
}

class _ImagePickerScreenState extends State<ImagePickerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  late final ObjectDetector _idDetector;
  List<CameraDescription>? cameras;

  Rect? detectedBoundingBox;
  Size? previewSize;
  bool isDetecting = false;
  bool isCardDetected = false;
  Rect? targetFrameRect;
  bool showTips = false;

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

  Future<void> _capture() async {
    if (_controller == null) return;
    final file = await _controller!.takePicture();
    debugPrint('✅ Captured: ${file.path}');
    widget.onImagePicked([File(file.path)]);
    Navigator.of(context).pop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenSize = MediaQuery.of(context).size;

    final frameWidth = screenSize.width * 0.9;
    final frameHeight = screenSize.height * 0.63;

    final left = (screenSize.width - frameWidth) / 2;
    final top = (screenSize.height - frameHeight) / 2;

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
                          border: Border.all(color: Colors.white, width: 4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                  // Title
                  Positioned(
                    top: 50.h,
                    left: 16,
                    right: 26,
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
                          AppLocalizations.of(context).imagePickerAddPhoto,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            //toggle flash
                          },
                          child: SvgPicture.string(
                            '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.6667 10.667L5.45794 16.9175C4.99286 17.4756 4.76032 17.7546 4.75677 17.9903C4.75368 18.1951 4.84497 18.3901 5.00434 18.5189C5.18766 18.667 5.5509 18.667 6.27738 18.667H16L14.6667 29.3337L21.3333 21.3337M20.8667 13.3337H25.7226C26.4491 13.3337 26.8123 13.3337 26.9957 13.4818C27.155 13.6106 27.2463 13.8055 27.2432 14.0104C27.2397 14.246 27.0071 14.5251 26.5421 15.0832L24.7337 17.2533M14.097 6.55052L17.3333 2.66699L16.5337 9.06394M28 28.0003L4 4.00033" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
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
                          // context.read<IdentityCubit>().uploadImage(
                          //   File(image.path ?? ''),
                          //   widget.isFrontSide,
                          // );
                          widget.onImagePicked([File(image.path)]);
                          Navigator.of(context).pop();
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
                              allowMultiple: true,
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
                          // context.read<IdentityCubit>().uploadImage(
                          //   File(result?.files.first.path ?? ''),
                          //   widget.isFrontSide,
                          // );
                          // Navigator.pop(context, file);
                          // if (croppedFile == null) return;
                          widget.onImagePicked(
                            result?.files
                                    .map((e) => File(e.path ?? ""))
                                    .toList() ??
                                [],
                          );
                          Navigator.of(context).pop();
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
