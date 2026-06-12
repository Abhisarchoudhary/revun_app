import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/app_pages/my_stays/services/utility_image_editor_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class UtilityCameraView extends StatefulWidget {
  const UtilityCameraView({super.key, required this.title});

  final String title;

  @override
  State<UtilityCameraView> createState() => _UtilityCameraViewState();
}

class _UtilityCameraViewState extends State<UtilityCameraView>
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
  bool _isFlashOn = false;

  @override
  void initState() {
    super.initState();
    localInit();
    WidgetsBinding.instance.addObserver(this);
  }

  void localInit() {
    Future.delayed(const Duration(seconds: 3), () {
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

  Future<void> _initCamera() async {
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
    if (mounted) setState(() {});

    _startCameraStream();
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
      const tolerance = 10.0;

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
      debugPrint('Utility detection error: $e');
    } finally {
      isDetecting = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = cameras!.first;
    final sensorOrientation = camera.sensorOrientation;

    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (rotation == null) return null;

    final format = Platform.isIOS
        ? InputImageFormatValue.fromRawValue(image.format.raw)
        : InputImageFormat.nv21;
    if (format == null) return null;

    final allBytes = WriteBuffer();
    for (final plane in image.planes) {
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
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.textWhiteColor),
      ),
    );
    final file = await _controller!.takePicture();
    final decodedImage = await decodeImageFromList(await file.readAsBytes());
    if (!mounted) return;
    Navigator.pop(context);
    await _openEditor(file.path, decodedImage.width, decodedImage.height);
  }

  Future<void> _openEditor(String path, int width, int height) async {
    _stopCameraStream();
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => UtilityImageEditorView(
          imagePath: path,
          width: width,
          height: height,
          title: widget.title,
        ),
      ),
    );
    if (!mounted) return;
    if (result != null && result.isNotEmpty) {
      Navigator.pop(context, result);
      return;
    }
    await _initCamera();
  }

  void onGalleryIconTap() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final decodedImage = await decodeImageFromList(
      await File(image.path).readAsBytes(),
    );
    if (!mounted) return;
    await _openEditor(image.path, decodedImage.width, decodedImage.height);
  }

  void onFilePickerTap() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result == null || result.files.single.path == null) return;
      final filePath = result.files.single.path!;
      final fileExtension = result.files.single.extension?.toLowerCase();

      if (fileExtension == 'pdf') {
        if (!mounted) return;
        Navigator.pop(context, filePath);
        return;
      }

      final decodedImage = await decodeImageFromList(
        await File(filePath).readAsBytes(),
      );
      if (!mounted) return;
      await _openEditor(filePath, decodedImage.width, decodedImage.height);
    } catch (e) {
      debugPrint('File picker error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenSize = MediaQuery.of(context).size;
    final frameWidth = screenSize.width - 32.w;
    final frameHeight = screenSize.height * 0.65;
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
      }
    } catch (e) {
      debugPrint('Error stopping camera stream: $e');
    }
  }

  void _startCameraStream() {
    try {
      if (_controller != null &&
          _controller!.value.isInitialized &&
          !_controller!.value.isStreamingImages) {
        _controller!.startImageStream(_processCameraImage);
      }
    } catch (e) {
      debugPrint('Error starting camera stream: $e');
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      setState(() => _isFlashOn = !_isFlashOn);
      await _controller!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      debugPrint('Error toggling flash: $e');
      if (mounted) setState(() => _isFlashOn = !_isFlashOn);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    localDispose();
    super.dispose();
  }

  void localDispose() {
    _stopCameraStream();
    _controller?.dispose();
    _idDetector.close();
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
              Positioned(
                top: 60,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: SizedBox(
                        width: 34.w,
                        height: 34.h,
                        child: SvgIcon(
                          assetPath: ImagePath.backThemeIcon,
                          color: AppColors.textWhiteColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _toggleFlash,
                      child: Container(
                        width: 30.w,
                        height: 30.h,
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          _isFlashOn ? ImagePath.flashON : ImagePath.flashOFF,
                          width: 24.w,
                          height: 24.h,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textWhiteColor,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                                  ).utilityCameraDocumentNotVisibleTitle,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                                8.verticalSpace,
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: AppLocalizations.of(
                                          context,
                                        ).utilityCameraDocumentNotVisibleBody,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryText,
                                          textHeight: 20 / 16,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalizations.of(
                                          context,
                                        ).utilityCameraCapture,
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryText,
                                          textHeight: 20 / 16,
                                        ),
                                      ),
                                    ],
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
                                      16.horizontalSpace,
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).utilityCameraTipsTitle,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () =>
                                            setState(() => showTips = false),
                                        child: SizedBox(
                                          width: 24.w,
                                          height: 24.h,
                                          child: const Icon(
                                            Icons.close,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  20.verticalSpace,
                                  ...[
                                    AppLocalizations.of(
                                      context,
                                    ).utilityCameraTipLighting,
                                    AppLocalizations.of(
                                      context,
                                    ).utilityCameraTipFlatSurface,
                                  ].map(
                                    (tip) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 20),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('• '),
                                          Expanded(
                                            child: Text(
                                              tip,
                                              style: AppTextStyleSU.regular16(
                                                AppColors.primaryText,
                                                textHeight: 20 / 16,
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
                  ],
                ),
              ),
              Positioned(
                bottom: 45.h,
                left: 24.w,
                child: InkWell(
                  onTap: onGalleryIconTap,
                  child: SvgPicture.asset(
                    ImagePath.galleryIcon,
                    width: 38.w,
                    height: 38.h,
                  ),
                ),
              ),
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
              Align(
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 72,
                    height: 72,
                    margin: EdgeInsets.only(bottom: 40.h),
                    decoration: BoxDecoration(
                      color: isCardDetected
                          ? Colors.white
                          : Colors.grey.shade500,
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
