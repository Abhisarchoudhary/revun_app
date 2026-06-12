import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:revun/app_pages/schedule_tour/video_meeting_screen.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class MeetingPreparationScreen extends StatefulWidget {
  const MeetingPreparationScreen({super.key});

  @override
  State<MeetingPreparationScreen> createState() =>
      _MeetingPreparationScreenState();
}

class _MeetingPreparationScreenState extends State<MeetingPreparationScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isCameraPermissionGranted = false;
  final ValueNotifier<double> _micLevel = ValueNotifier(0.0);

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (!cameraStatus.isGranted) return;

    _isCameraPermissionGranted = true;

    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    // Prefer front camera
    final frontCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: micStatus.isGranted,
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    setState(() => _isCameraInitialized = true);

    // Simulate mic level for dummy UI
    _simulateMicLevel();
  }

  void _simulateMicLevel() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      // Simple oscillation for dummy mic indicator
      _micLevel.value = (_micLevel.value + 0.15) % 1.0;
      _simulateMicLevel();
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _micLevel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.primaryText,
            size: 20.sp,
          ),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context).scheduleTourJoinMeeting,
          style: AppTextStyleSU.bold16(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.verticalSpace,
                  _buildTitle(),
                  8.verticalSpace,
                  _buildSubtitle(),
                  16.verticalSpace,
                  _buildCameraPreview(),
                  16.verticalSpace,
                  _buildMicTest(),
                  16.verticalSpace,
                  _buildDeviceInfo(),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
          _buildJoinButton(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.bold24(AppColors.primaryText),
        children: [
          TextSpan(text: AppLocalizations.of(context).scheduleTourCheckYourPrefix),
          TextSpan(
            text: AppLocalizations.of(context).scheduleTourSetup,
            style: AppTextStyleSU.bold24(AppColors.newPrimaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        AppLocalizations.of(context).scheduleTourCameraMicWorkingBeforeStart,
        style: AppTextStyleSU.regular16(
          AppColors.secondaryText,
        ).copyWith(height: 1.38),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: SizedBox(
        height: 372.h,
        width: double.infinity,
        child:
            _isCameraInitialized && _cameraController != null
                ? CameraPreview(_cameraController!)
                : Container(
                  color: AppColors.dividerColor,
                  child: Center(
                    child:
                        _isCameraPermissionGranted
                            ? const CircularProgressIndicator()
                            : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.videocam_off_outlined,
                                  size: 48.sp,
                                  color: AppColors.secondaryText,
                                ),
                                8.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).scheduleTourCameraPermissionRequired,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                  ),
                ),
      ),
    );
  }

  Widget _buildMicTest() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).scheduleTourTestYourMic,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
        16.verticalSpace,
        ClipRRect(
          borderRadius: BorderRadius.circular(100.r),
          child: Container(
            height: 8.h,
            width: double.infinity,
            color: AppColors.dividerColor,
            child: ValueListenableBuilder<double>(
              valueListenable: _micLevel,
              builder: (_, level, __) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: level.clamp(0.05, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.newPrimaryColor,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceInfo() {
    return Row(
      children: [
        Expanded(
          child: Text(
            AppLocalizations.of(context).scheduleTourMicDeviceMic,
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
        ),
        Text(
          AppLocalizations.of(context).scheduleTourCameraSystemCamera,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
      ],
    );
  }

  Widget _buildJoinButton() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VideoMeetingScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.newPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              elevation: 0,
            ),
            child: Text(
              AppLocalizations.of(context).scheduleTourJoinMeeting,
              style: AppTextStyleSU.bold18(Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
