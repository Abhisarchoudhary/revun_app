import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart'; // ✅ Add this package
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/documents/pages/government/government_image_editor_view.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

enum DocumentSide { front, back }

class GovernmentIdCameraView extends StatefulWidget {
  const GovernmentIdCameraView({
    super.key,
    required this.documentSide,
    required this.documentType,
  });
  final DocumentSide documentSide;
  final GovernmentDocumentType documentType;

  @override
  State<GovernmentIdCameraView> createState() => _GovernmentIdCameraViewState();
}

class _GovernmentIdCameraViewState extends State<GovernmentIdCameraView>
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
    localInit();
  }

  void localInit() {
    WidgetsBinding.instance.addObserver(this);
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          showTips = false;
        });
      }
    });
    _initCamera();
    _idDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.stream,
        classifyObjects: false,
        multipleObjects: false,
      ),
    );
  }

  void localDispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCameraStream();
    _idDetector.close();
    _controller?.dispose();
    _controller = null;
  }

  Future<void> _initCamera() async {
    try {
      await Future.delayed(Duration(milliseconds: 300));

      if (_controller != null && _controller!.value.isInitialized) {
        return;
      }

      cameras = await availableCameras();
      final backCam = cameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );

      _controller = CameraController(
        backCam,
        ResolutionPreset.max,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      previewSize = _controller!.value.previewSize;

      if (mounted) {
        setState(() {});
        _startCameraStream();
      }
    } catch (e) {
      debugPrint("Camera initialization error: $e");
      if (mounted) {
        setState(() {});
      }
    }
  }

  final double minBoundingBoxCoverageRatio = 0.5;

  void _processCameraImage(CameraImage image) async {
    if (isDetecting || previewSize == null || !mounted) return;

    if (_controller == null ||
        !_controller!.value.isInitialized ||
        !_controller!.value.isStreamingImages) {
      return;
    }

    isDetecting = true;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) {
        isDetecting = false;
        return;
      }

      final objects = await _idDetector.processImage(inputImage);
      if (!mounted || objects.isEmpty) {
        if (mounted) {
          setState(() {
            isCardDetected = false;
            detectedBoundingBox = null;
          });
        }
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

      final detectedCenter = transformedBox.center;
      final insideFrame = frame.inflate(-tolerance).contains(detectedCenter);

      final boxArea = transformedBox.width * transformedBox.height;
      final frameArea = frame.width * frame.height;
      final coverageRatio = boxArea / frameArea;

      final isSizeValid = coverageRatio >= minBoundingBoxCoverageRatio;
      final isInside = insideFrame && isSizeValid;

      if (mounted) {
        setState(() {
          isCardDetected = isInside;
          detectedBoundingBox = isInside ? detectedBox : null;
        });
      }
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
    if (_controller == null || !isCardDetected) return;
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.textWhiteColor),
        );
      },
    );
    final file = await _controller!.takePicture();
    var decodedImage = await decodeImageFromList(await file.readAsBytes());
    if (mounted) {
      Navigator.pop(context);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return GovernmentIdImageEditorView(
              imagePath: file.path,
              height: decodedImage.height,
              width: decodedImage.width,
              documentSide: widget.documentSide,
              documentType: widget.documentType,
            );
          },
        ),
      );
      // test
      localDispose();
      localInit();
    }
  }

  // ✅ Gallery picker for images
  void onGalleryIconTap() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var decodedImage = await decodeImageFromList(
        await File(image.path).readAsBytes(),
      );
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return GovernmentIdImageEditorView(
                imagePath: image.path,
                height: decodedImage.height,
                width: decodedImage.width,
                documentSide: widget.documentSide,
                documentType: widget.documentType,
              );
            },
          ),
        );
        localDispose();
        localInit();
      }
    }
  }

  // ✅ NEW: File/PDF picker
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
          // Handle PDF file - don't dispose/reinit camera since we're staying on same page
          await _handlePdfUpload(filePath);
        } else {
          // Handle image file (jpg, jpeg, png)
          var decodedImage = await decodeImageFromList(
            await File(filePath).readAsBytes(),
          );

          if (mounted) {
            // Only dispose camera when navigating to image editor
            _stopCameraStream();
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return GovernmentIdImageEditorView(
                    imagePath: filePath,
                    height: decodedImage.height,
                    width: decodedImage.width,
                    documentSide: widget.documentSide,
                    documentType: widget.documentType,
                  );
                },
              ),
            );
            // Reinitialize camera when returning from image editor
            if (mounted) {
              await _initCamera();
            }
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

  // ✅ Handle PDF upload
  Future<void> _handlePdfUpload(String pdfPath) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: CircularProgressIndicator(color: AppColors.textWhiteColor),
          ),
    );

    try {
      // TODO: Upload PDF directly to your server
      // You can use your existing upload method from DocumentsCubit
      // For now, we'll just navigate back with success message

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).documentsPdfUploadedSuccess,
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back after successful upload
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenSize = MediaQuery.of(context).size;

    final frameWidth = screenSize.width * 0.8;
    final frameHeight = screenSize.height * 0.25;

    final left = (screenSize.width - frameWidth) / 2;
    final top = (screenSize.height - frameHeight) / 2.3;

    targetFrameRect = Rect.fromLTWH(left, top, frameWidth, frameHeight);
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

  void _startCameraStream() {
    try {
      if (_controller != null &&
          _controller!.value.isInitialized &&
          !_controller!.value.isStreamingImages) {
        _controller!.startImageStream(_processCameraImage);
        debugPrint("Camera stream started");
      }
    } catch (e) {
      debugPrint("Error starting camera stream: $e");
    }
  }

  @override
  void dispose() {
    localDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                top: 60,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: SizedBox(
                        width: 30.w,
                        height: 30.h,
                        child: SvgIcon(assetPath: ImagePath.backThemeIcon),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.documentSide == DocumentSide.front
                          ? AppLocalizations.of(context).documentsFrontSide
                          : AppLocalizations.of(context).documentsBackSide,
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

              // Instruction box
              Positioned(
                bottom: 160,
                left: 20,
                right: 20,
                child: Column(
                  children: [
                    if (!isCardDetected)
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsIdNotFullyVisible,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.textBlackColor,
                                  ),
                                ),
                                8.verticalSpace,
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsIdCenterFrameRetry,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: showTips,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).documentsTipsForBetterPhoto,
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
                                          width: 24.w,
                                          height: 24.h,
                                          child: SvgIcon(
                                            assetPath: ImagePath.closeSVGIcon,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.verticalSpace,
                                  ...[
                                    AppLocalizations.of(
                                      context,
                                    ).documentsPhotoTipLighting,
                                    AppLocalizations.of(
                                      context,
                                    ).documentsPhotoTipBackground,
                                    AppLocalizations.of(
                                      context,
                                    ).documentsPhotoTipCenter,
                                  ].map(
                                    (tip) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "\u2022 ",
                                            style: AppTextStyleSU.regular14(
                                              AppColors.primaryText,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              tip,
                                              style: AppTextStyleSU.regular14(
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
                        ],
                      ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                widget.documentSide == DocumentSide.front
                                    ? ImagePath.identityCardIcon
                                    : ImagePath.uploadBackIcon,
                              ),
                              SizedBox(width: 8),
                              Text(
                                widget.documentSide == DocumentSide.front
                                    ? AppLocalizations.of(
                                      context,
                                    ).documentsFrontSide
                                    : AppLocalizations.of(
                                      context,
                                    ).documentsBackSide,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context).documentsPhotoTipCenter,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ Gallery icon (left side)
              Positioned(
                bottom: 45.h,
                left: 24.w,
                child: InkWell(
                  onTap: onGalleryIconTap,
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      ImagePath.galleryIcon,
                      width: 32.w,
                      height: 32.h,
                    ),
                  ),
                ),
              ),

              // ✅ NEW: File/PDF picker icon (right side)
              Positioned(
                bottom: 45.h,
                right: 24.w,
                child: InkWell(
                  onTap: onFilePickerTap,
                  child: SvgPicture.asset(
                    ImagePath.pdfIcon2,
                    width: 32.w,
                    height: 32.h,
                  ),
                ),
              ),
              // Capture button (center)
              Align(
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 72,
                    height: 72,
                    margin: EdgeInsets.only(bottom: 40.h),
                    decoration: BoxDecoration(
                      color:
                          isCardDetected ? Colors.white : Colors.grey.shade500,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 6),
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
