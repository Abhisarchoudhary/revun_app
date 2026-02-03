import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:rypm_app/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:rypm_app/app_pages/identity_verification/cubit/identity_state.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class FaceVerificationView extends StatefulWidget {
  const FaceVerificationView({super.key});

  @override
  State<FaceVerificationView> createState() => _FaceVerificationViewState();
}

class _FaceVerificationViewState extends State<FaceVerificationView>
    with WidgetsBindingObserver {
  static const double _circleRadius = 180;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableContours: true,
      enableClassification: true,
    ),
  );

  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  // bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    cameras = await availableCameras();
    final frontCam = cameras!.firstWhere(
            (cam) => cam.lensDirection == CameraLensDirection.front);
    _cameraController = CameraController(
      frontCam,
      ResolutionPreset.low,
      imageFormatGroup: ImageFormatGroup.yuv420,
      enableAudio: false,
    );

    await _cameraController?.initialize();
    setState(() {});
    _cameraController!.startImageStream(_processCameraImage).then((value) {
      print("The process is started here to scan....");
    });
  }

  void _processCameraImage(CameraImage image) {
    final cubit = context.read<IdentityCubit>();

    if (cubit.state.isDetecting) return;
    cubit.setDetecting(true);

    Future.microtask(() async {
      try {
        final inputImage = _inputImageFromCameraImage(image);
        if (inputImage == null) return;

        final faces = await _faceDetector.processImage(inputImage);
        final previewSize = _cameraController!.value.previewSize!;
        final Face? detectedFace = faces.isNotEmpty ? faces.first : null;

        if (detectedFace != null) {
          cubit.updateFace(detectedFace, previewSize);
        } else {
          cubit.updateFace(null, previewSize);
        }
      } catch (e) {
        print("Face detection error: $e");
      } finally {
        cubit.setDetecting(false);
      }
    });
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = cameras!.first;
    final sensorOrientation = camera.sensorOrientation;

    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (rotation == null) return null;

    final format = Platform.isIOS ? InputImageFormatValue.fromRawValue(image.format.raw) : InputImageFormat.nv21;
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

  bool _isProcessing = false;

  Future<void> faceDetectionCompleted() async {
    if (!mounted || _isProcessing) return;

    _isProcessing = true;

    try {
      await Future.delayed(Duration(milliseconds: 500));
      final file = await _cameraController!.takePicture();
      print('✅ Captured: ${file.path}');
      context.read<IdentityCubit>().updateUserFaceVerificationImage(File(file.path));
      // Properly call the navigation methods
      NavigationService.goBack; // ✅ Add parentheses to call the function
      NavigationService.navigateTo(AppRoutes.youAreVerifiedView); // ✅
    } catch (e) {
      print('❌ Error in faceDetectionCompleted: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocListener<IdentityCubit, IdentityState>(
        listenWhen: (previous, current) => current.detectionProgress == 1.0,
        listener: (context, state) {
          print("state.detectionProgress ==> ${state.detectionProgress}");
          if (state.detectionProgress == 1.0) {
            faceDetectionCompleted();
          }
        },
        child: BlocBuilder<IdentityCubit, IdentityState>(
          builder: (context, state) {
            return Stack(
              alignment: Alignment.center,
              children: [
                _cameraController != null
                    ? SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _cameraController!.value.previewSize!.height,
                      height: _cameraController!.value.previewSize!.width,
                      child: CameraPreview(_cameraController!),
                    ),
                  ),
                )
                    : Center(child: CircularProgressIndicator()),
                if (_cameraController != null)
                  CustomPaint(
                    painter: _FixedCirclePainter(
                      _circleRadius,
                      progress: state.detectionProgress,
                    ),
                  ),
                if(state.detectionProgress == 1.0)
                  SvgPicture.asset(
                    ImagePath.greenCheckIcon,
                    height: 48.h,
                    width: 48.w,
                  ),
                Positioned(
                  bottom: 35.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 15.h,
                      horizontal: 15.w,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Text(
                      state.detectedFace == null || state.detectionProgress.toInt() == 0
                          ? "Center your face"
                          : state.detectionProgress.toInt() == 1
                          ? "Got it!"
                          : "Perfect stay right there",
                      style: AppTextStyleSU.regular16(AppColors.textBlackColor),
                    ),
                  ),
                ),
                // Back button and title
                Positioned(
                  top: MediaQuery.of(context).padding.top,
                  left: 16.w,
                  right: 16.w,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          height: 40.h,
                          width: 40.w,
                          decoration: BoxDecoration(
                            // color: AppColors.backButtonBGColor,
                            borderRadius: BorderRadius.circular(60),
                            // border: Border.all(
                            //   color: AppColors.backButtonBorderColor,
                            //   width: 1.5,
                            // ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_outlined,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Selfie',
                        style: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 30),
                    ],
                  ),
                ),
                // Positioned(
                //   bottom: 30.h,
                //   child: GestureDetector(
                //     onTap: () async {
                //       if(state.detectionProgress == 1) {
                //       final file = await _cameraController!.takePicture();
                //       print('✅ Captured: ${file.path}');
                //       NavigationService.goBack;
                //       NavigationService.navigateTo(AppRoutes.youAreVerifiedView);
                //       } else {
                //         print("Face is not detected");
                //         ShowAppMessage.showToast("You're face is not detected yet",type: ToastType.error);
                //       }
                //       // Optionally: Navigator.push to preview screen
                //     },
                //     child: Container(
                //       width: 72.w,
                //       height: 70.h,
                //       decoration: BoxDecoration(
                //         color: Colors.white,
                //         shape: BoxShape.circle,
                //         border: Border.all(
                //           width: 7,
                //           color: Colors.grey.shade400,
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// 🖌️ Hole overlay painter
class _FixedCirclePainter extends CustomPainter {
  final double radius;
  final double progress;
  final double circleStrokeWidth;

  _FixedCirclePainter(this.radius, {this.progress = 0.0, this.circleStrokeWidth = 10});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2.5);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final circlePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final rectPath = Path()..addRect(rect);

    final overlayPath = Path.combine(
      PathOperation.difference,
      rectPath,
      circlePath,
    );

    canvas.drawPath(
      overlayPath,
      Paint()
        ..color = Colors.black.withOpacity(0.65)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
      // ..color = Colors.white
        ..color = progress > 0 ? Colors.white : Color(0xFFFF3D00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = circleStrokeWidth,
    );

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = Color(0xFF5EA500)
        ..style = PaintingStyle.stroke
        ..strokeWidth = circleStrokeWidth;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FixedCirclePainter oldDelegate) =>
      oldDelegate.progress != progress;
}


