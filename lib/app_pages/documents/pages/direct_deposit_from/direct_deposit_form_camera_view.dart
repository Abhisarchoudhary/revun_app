import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/direct_deposit_from/direct_deposit_form_image_editor_view.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class DirectDepositFormCameraView extends StatefulWidget {
  const DirectDepositFormCameraView({
    super.key,
    required this.directDepositForm,
    this.appBarTitle = 'Direct Deposit Form',
    this.onComplete,
  });
  final DirectDepositForm directDepositForm;
  final String appBarTitle;
  final void Function(String path)? onComplete;

  @override
  State<DirectDepositFormCameraView> createState() =>
      _DirectDepositFormCameraViewState();
}

class _DirectDepositFormCameraViewState
    extends State<DirectDepositFormCameraView>
    with WidgetsBindingObserver {
  CameraController? _controller;
  ObjectDetector? _idDetector;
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
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      localInit();
    });
  }

  void localInit() async {
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          showTips = false;
        });
      }
    });

    _idDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.stream,
        classifyObjects: false,
        multipleObjects: false,
      ),
    );

    await _initCamera();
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

      final backCam = cameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras!.first,
      );

      _controller = CameraController(
        backCam,
        ResolutionPreset.max,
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

      await Future.delayed(Duration(milliseconds: 100));
      if (mounted) {
        _startCameraStream();
      }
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

      final objects = await _idDetector!.processImage(inputImage);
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
      barrierDismissible: false,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.textWhiteColor),
        );
      },
    );

    try {
      final file = await _controller!.takePicture();
      var decodedImage = await decodeImageFromList(await file.readAsBytes());
      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        _stopCameraStream();

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => DirectDepositFormImageEditorView(
                  imagePath: file.path,
                  height: decodedImage.height,
                  width: decodedImage.width,
                  directDepositForm: widget.directDepositForm,
                  appBarTitle: widget.appBarTitle,
                  onComplete: widget.onComplete,
                ),
          ),
        );

        if (mounted &&
            _controller != null &&
            _controller!.value.isInitialized) {
          _startCameraStream();
        }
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
      if (image != null) {
        var decodedImage = await decodeImageFromList(
          await File(image.path).readAsBytes(),
        );
        if (mounted) {
          _stopCameraStream();

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DirectDepositFormImageEditorView(
                    imagePath: image.path,
                    height: decodedImage.height,
                    width: decodedImage.width,
                    directDepositForm: widget.directDepositForm,
                    appBarTitle: widget.appBarTitle,
                    onComplete: widget.onComplete,
                  ),
            ),
          );

          if (mounted &&
              _controller != null &&
              _controller!.value.isInitialized) {
            _startCameraStream();
          }
        }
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
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => DirectDepositFormImageEditorView(
                      imagePath: filePath,
                      height: decodedImage.height,
                      width: decodedImage.width,
                      directDepositForm: widget.directDepositForm,
                      appBarTitle: widget.appBarTitle,
                      onComplete: widget.onComplete,
                    ),
              ),
            );
            if (mounted &&
                _controller != null &&
                _controller!.value.isInitialized) {
              _startCameraStream();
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

  Future<void> _handlePdfUpload(String pdfPath) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: CircularProgressIndicator(color: AppColors.textWhiteColor),
          ),
    );

    try {
      if (widget.onComplete != null) {
        widget.onComplete!(pdfPath);
      } else {
        context.read<DocumentsCubit>().setDirectDepositForm(
          pdfPath,
          widget.directDepositForm.id,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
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

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      setState(() {
        _isFlashOn = !_isFlashOn;
      });

      await _controller!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      debugPrint("Error toggling flash: $e");
      // Revert state if toggle failed
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
    }
  }

  @override
  void dispose() {
    localDispose();
    super.dispose();
  }

  void localDispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCameraStream();
    _controller?.dispose();
    _controller = null;
    _idDetector?.close();
    _idDetector = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive) {
      _stopCameraStream();
    } else if (state == AppLifecycleState.resumed) {
      if (_controller != null && !_controller!.value.isStreamingImages) {
        _startCameraStream();
      }
    }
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
                      widget.appBarTitle,
                      style: TextStyle(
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
                          color: AppColors.textWhiteColor,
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
                              horizontal: 18,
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
                                  "Your document isn't fully visible",
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                                8.verticalSpace,
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text:
                                            "Place your document in the center of the\nframe, ensure good lighting, then ",
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryText,
                                          textHeight: 20 / 16,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "Capture",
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
                                        "Tips For Clear Photo",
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
                                          child: Icon(
                                            Icons.close,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  20.verticalSpace,
                                  ...[
                                    "Start with good lighting. Avoid glare by using a well-lit space and no flash..",
                                    "Set your document on a flat surface- a solid color that contrasts with your document",
                                  ].map(
                                    (tip) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 20,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text("\u2022 "),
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
