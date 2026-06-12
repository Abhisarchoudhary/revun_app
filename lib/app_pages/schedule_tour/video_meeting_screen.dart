import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class VideoMeetingScreen extends StatefulWidget {
  const VideoMeetingScreen({super.key});

  @override
  State<VideoMeetingScreen> createState() => _VideoMeetingScreenState();
}

class _VideoMeetingScreenState extends State<VideoMeetingScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;

  final ValueNotifier<bool> _isMicOn = ValueNotifier(true);
  final ValueNotifier<bool> _isVideoOn = ValueNotifier(true);
  final ValueNotifier<bool> _isBottomSheetOpen = ValueNotifier(false);
  final ValueNotifier<int> _elapsedSeconds = ValueNotifier(0);

  Timer? _timer;
  bool _isFrontCamera = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _startTimer();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    final frontCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: true,
    );

    await _cameraController!.initialize();
    if (!mounted) return;
    setState(() => _isCameraInitialized = true);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds.value++;
    });
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _switchCamera() async {
    final cameras = await availableCameras();
    if (cameras.length < 2) return;

    _isFrontCamera = !_isFrontCamera;
    final newCamera = cameras.firstWhere(
      (c) =>
          c.lensDirection ==
          (_isFrontCamera
              ? CameraLensDirection.front
              : CameraLensDirection.back),
      orElse: () => cameras.first,
    );

    await _cameraController?.dispose();
    _cameraController = CameraController(
      newCamera,
      ResolutionPreset.high,
      enableAudio: true,
    );

    await _cameraController!.initialize();
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    _isMicOn.dispose();
    _isVideoOn.dispose();
    _isBottomSheetOpen.dispose();
    _elapsedSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera feed / full screen video
          _buildCameraFeed(),
          // Top bar with timer and camera switch
          _buildTopBar(),
          // Bottom control bar
          _buildControlBar(),
          // Bottom sheet overlay
          _buildBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildCameraFeed() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isVideoOn,
      builder: (_, videoOn, __) {
        if (!videoOn || !_isCameraInitialized || _cameraController == null) {
          return Container(
            color: AppColors.primaryText,
            child: Center(
              child: Icon(
                Icons.videocam_off_outlined,
                size: 64.sp,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          );
        }
        return SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _cameraController!.value.previewSize?.height ?? 1,
              height: _cameraController!.value.previewSize?.width ?? 1,
              child: CameraPreview(_cameraController!),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Row(
          children: [
            SizedBox(width: 24.w),
            Expanded(
              child: Container(
                height: 34,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10.r,
                      height: 10.r,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    ValueListenableBuilder<int>(
                      valueListenable: _elapsedSeconds,
                      builder: (_, seconds, __) {
                        return Text(
                          _formatDuration(seconds),
                          style: AppTextStyleSU.regular14(Colors.white),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: _switchCamera,
              child: SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M24.698 15.5H23.303C22.588 15.5 22.231 15.5 21.911 15.612C21.7153 15.6805 21.5314 15.779 21.366 15.904C21.095 16.108 20.896 16.405 20.5 17C20.297 17.305 19.998 17.753 19.879 17.879C19.5832 18.1895 19.1955 18.3967 18.773 18.47C18.603 18.5 18.42 18.5 18.053 18.5C17.073 18.5 16.583 18.5 16.183 18.613C15.6899 18.7525 15.2407 19.016 14.8784 19.3784C14.516 19.7407 14.2525 20.1899 14.113 20.683C14 21.083 14 21.573 14 22.553V26.5C14 29.328 14 30.743 14.879 31.621C15.758 32.499 17.172 32.5 20 32.5H28C30.829 32.5 32.243 32.5 33.122 31.621C34 30.743 34 29.328 34 26.5V22.554C34 21.574 34 21.084 33.887 20.683C33.7475 20.1899 33.484 19.7407 33.1216 19.3784C32.7593 19.016 32.3101 18.7525 31.817 18.613C31.417 18.5 30.927 18.5 29.947 18.5C29.581 18.5 29.397 18.5 29.227 18.47C28.8049 18.3965 28.4175 18.1893 28.122 17.879C28.002 17.753 27.703 17.305 27.5 17C27.104 16.405 26.906 16.108 26.635 15.904C26.4696 15.779 26.2857 15.6805 26.09 15.612C25.77 15.5 25.412 15.5 24.698 15.5Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.28 25.5719L26.898 25.7389C27.372 25.8659 27.608 25.9289 27.804 25.7789C28 25.6289 28 25.4189 28 25.0009C28.0002 24.2636 27.7965 23.5406 27.4116 22.9117C27.0266 22.2828 26.4754 21.7726 25.8187 21.4373C25.1619 21.1021 24.4253 20.9549 23.6902 21.012C22.9551 21.0691 22.2501 21.3283 21.653 21.7609M21.714 24.4299L21.102 24.2639C20.629 24.1369 20.392 24.0729 20.197 24.2219L20.195 24.2239C20 24.3739 20 24.5829 20 25.0009C19.9999 25.7312 20.1998 26.4476 20.5779 27.0724C20.9561 27.6972 21.498 28.2066 22.1451 28.5453C22.7921 28.8839 23.5195 29.039 24.2485 28.9936C24.9774 28.9483 25.6799 28.7042 26.28 28.2879" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlBar() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isBottomSheetOpen,
      builder: (_, sheetOpen, __) {
        return Positioned(
          left: 0,
          right: 0,
          bottom: sheetOpen ? 342.h : 42.h,
          child: Center(
            child: Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: const Color(0xFF3D6195).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildControlButton(
                    icon:
                        '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.9 11.4444V14.2222M6.9 11.4444V4.77778C6.9 3.8573 7.66112 3.11111 8.6 3.11111C9.53888 3.11111 10.3 3.8573 10.3 4.77778M6.9 11.4444C6.9 10.524 6.13888 9.77778 5.2 9.77778C4.26112 9.77778 3.5 10.524 3.5 11.4444V13.6667C3.5 18.269 7.30558 22 12 22C16.6944 22 20.5 18.269 20.5 13.6667V8.11111C20.5 7.19064 19.7389 6.44444 18.8 6.44444C17.8611 6.44444 17.1 7.19064 17.1 8.11111M10.3 4.77778V10.8889M10.3 4.77778V3.66667C10.3 2.74619 11.0611 2 12 2C12.9389 2 13.7 2.74619 13.7 3.66667V4.77778M13.7 4.77778V10.8889M13.7 4.77778C13.7 3.8573 14.4611 3.11111 15.4 3.11111C16.3389 3.11111 17.1 3.8573 17.1 4.77778V8.11111M17.1 8.11111V10.8889" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    isActive: false,
                    onTap: () {},
                  ),
                  SizedBox(width: 12.w),
                  ValueListenableBuilder<bool>(
                    valueListenable: _isVideoOn,
                    builder: (_, videoOn, __) {
                      return _buildControlButton(
                        icon:
                            '''<svg width="29" height="21" viewBox="0 0 29 21" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.8095 6.38489C27.8095 5.57714 27.8095 5.17326 27.6498 4.98624C27.5112 4.82397 27.3033 4.73785 27.0905 4.7546C26.8453 4.77389 26.5597 5.05948 25.9886 5.63065L21.1428 10.4764L25.9886 15.3222C26.5597 15.8933 26.8453 16.1789 27.0905 16.1982C27.3033 16.2149 27.5112 16.1288 27.6498 15.9666C27.8095 15.7795 27.8095 15.3757 27.8095 14.5679V6.38489Z" stroke="#001D3D" stroke-width="2.28571" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M1.14282 7.54307C1.14282 5.30286 1.14282 4.18275 1.5788 3.3271C1.96229 2.57446 2.57421 1.96253 3.32686 1.57904C4.18251 1.14307 5.30261 1.14307 7.54282 1.14307H14.7428C16.983 1.14307 18.1031 1.14307 18.9588 1.57904C19.7114 1.96253 20.3234 2.57446 20.7068 3.3271C21.1428 4.18275 21.1428 5.30286 21.1428 7.54307V13.4097C21.1428 15.6499 21.1428 16.77 20.7068 17.6257C20.3234 18.3783 19.7114 18.9903 18.9588 19.3738C18.1031 19.8097 16.983 19.8097 14.7428 19.8097H7.54282C5.30261 19.8097 4.18251 19.8097 3.32686 19.3738C2.57421 18.9903 1.96229 18.3783 1.5788 17.6257C1.14282 16.77 1.14282 15.6499 1.14282 13.4097V7.54307Z" stroke="#001D3D" stroke-width="2.28571" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        isActive: videoOn,
                        onTap: () => _isVideoOn.value = !_isVideoOn.value,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  ValueListenableBuilder<bool>(
                    valueListenable: _isMicOn,
                    builder: (_, micOn, __) {
                      return _buildControlButton(
                        icon:
                            '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.3334 13.3332V15.9998C25.3334 21.1545 21.1547 25.3332 16.0001 25.3332M6.66675 13.3332V15.9998C6.66675 21.1545 10.8454 25.3332 16.0001 25.3332M16.0001 25.3332V29.3332M10.6667 29.3332H21.3334M16.0001 19.9998C13.7909 19.9998 12.0001 18.209 12.0001 15.9998V6.6665C12.0001 4.45736 13.7909 2.6665 16.0001 2.6665C18.2092 2.6665 20.0001 4.45736 20.0001 6.6665V15.9998C20.0001 18.209 18.2092 19.9998 16.0001 19.9998Z" stroke="#001D3D" stroke-width="2.28571" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        isActive: micOn,
                        onTap: () => _isMicOn.value = !_isMicOn.value,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  ValueListenableBuilder<bool>(
                    valueListenable: _isBottomSheetOpen,
                    builder: (_, sheetOpen, __) {
                      return _buildControlButton(
                        icon:
                            sheetOpen
                                ? '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M18 6L6 18M6 6L18 18" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
                                : '''<svg width="28" height="28" viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.9999 15.1667C14.6443 15.1667 15.1666 14.6444 15.1666 14.0001C15.1666 13.3557 14.6443 12.8334 13.9999 12.8334C13.3556 12.8334 12.8333 13.3557 12.8333 14.0001C12.8333 14.6444 13.3556 15.1667 13.9999 15.1667Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.9999 7.00008C14.6443 7.00008 15.1666 6.47775 15.1666 5.83341C15.1666 5.18908 14.6443 4.66675 13.9999 4.66675C13.3556 4.66675 12.8333 5.18908 12.8333 5.83341C12.8333 6.47775 13.3556 7.00008 13.9999 7.00008Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.9999 23.3334C14.6443 23.3334 15.1666 22.8111 15.1666 22.1667C15.1666 21.5224 14.6443 21.0001 13.9999 21.0001C13.3556 21.0001 12.8333 21.5224 12.8333 22.1667C12.8333 22.8111 13.3556 23.3334 13.9999 23.3334Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        isActive: sheetOpen,
                        onTap:
                            () =>
                                _isBottomSheetOpen.value =
                                    !_isBottomSheetOpen.value,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildControlButton({
    required String icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.r,
        height: 48.r,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: SvgPicture.string(icon),
      ),
    );
  }

  Widget _buildBottomSheet() {
    return ValueListenableBuilder<bool>(
      valueListenable: _isBottomSheetOpen,
      builder: (_, isOpen, __) {
        if (!isOpen) return const SizedBox.shrink();
        return Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: 336.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                16.verticalSpace,
                // Self video preview thumbnail
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(children: [_buildParticipantThumbnail()]),
                ),
                12.verticalSpace,
                // Menu options
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildMenuItem(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8.79167 10.625H15.2083M8.79167 13.8333H15.2083M12 20.25C16.5563 20.25 20.25 16.5563 20.25 12C20.25 7.44365 16.5563 3.75 12 3.75C7.44365 3.75 3.75 7.44365 3.75 12C3.75 13.0974 3.96426 14.1447 4.35322 15.1025C4.42767 15.2858 4.46489 15.3774 4.4815 15.4515C4.49774 15.524 4.50368 15.5776 4.50369 15.6519C4.5037 15.7278 4.48992 15.8105 4.46235 15.9759L3.91878 19.2373C3.86186 19.5788 3.8334 19.7496 3.88636 19.8731C3.93272 19.9812 4.01884 20.0673 4.12692 20.1136C4.2504 20.1666 4.42117 20.1381 4.7627 20.0812L8.0241 19.5377C8.1895 19.5101 8.2722 19.4963 8.34812 19.4963C8.42239 19.4963 8.47602 19.5023 8.54849 19.5185C8.62258 19.5351 8.71423 19.5723 8.89753 19.6468C9.85528 20.0357 10.9026 20.25 12 20.25Z" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          label:
                              AppLocalizations.of(context).scheduleTourInCallChats,
                          trailing: '12',
                        ),
                        _buildMenuItem(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.0303 7.46967C14.7374 7.17678 14.2626 7.17678 13.9697 7.46967L11.4697 9.96967C11.1768 10.2626 11.1768 10.7374 11.4697 11.0303C11.7626 11.3232 12.2374 11.3232 12.5303 11.0303L13.75 9.81066V16C13.75 16.4142 14.0858 16.75 14.5 16.75C14.9142 16.75 15.25 16.4142 15.25 16V9.81066L16.4697 11.0303C16.7626 11.3232 17.2374 11.3232 17.5303 11.0303C17.8232 10.7374 17.8232 10.2626 17.5303 9.96967L15.0303 7.46967Z" fill="#001D3D"/>
<path fill-rule="evenodd" clip-rule="evenodd" d="M13.9451 1.25H15.0549C16.4225 1.24998 17.5248 1.24996 18.3918 1.36652C19.2919 1.48754 20.0497 1.74643 20.6517 2.34835C21.2536 2.95027 21.5125 3.70814 21.6335 4.60825C21.75 5.47522 21.75 6.57754 21.75 7.94513V16.0549C21.75 17.4225 21.75 18.5248 21.6335 19.3918C21.5125 20.2919 21.2536 21.0497 20.6517 21.6517C20.0497 22.2536 19.2919 22.5125 18.3918 22.6335C17.5248 22.75 16.4225 22.75 15.0549 22.75H13.9451C12.5775 22.75 11.4752 22.75 10.6083 22.6335C9.70814 22.5125 8.95027 22.2536 8.34835 21.6517C7.94855 21.2518 7.70008 20.7832 7.54283 20.2498C6.59156 20.2486 5.79901 20.2381 5.15689 20.1518C4.39294 20.0491 3.7306 19.8268 3.20191 19.2981C2.67321 18.7694 2.45093 18.1071 2.34822 17.3431C2.24996 16.6123 2.24998 15.6865 2.25 14.5537V9.44631C2.24998 8.31349 2.24996 7.38774 2.34822 6.65689C2.45093 5.89294 2.67321 5.2306 3.20191 4.7019C3.7306 4.17321 4.39294 3.95093 5.15689 3.84822C5.79901 3.76189 6.59156 3.75142 7.54283 3.75017C7.70008 3.21677 7.94855 2.74816 8.34835 2.34835C8.95027 1.74643 9.70814 1.48754 10.6083 1.36652C11.4752 1.24996 12.5775 1.24998 13.9451 1.25ZM7.25 16.0549C7.24999 17.1048 7.24997 17.9983 7.30271 18.7491C6.46829 18.7459 5.84797 18.7312 5.35676 18.6652C4.75914 18.5848 4.46611 18.441 4.26257 18.2374C4.05903 18.0339 3.91519 17.7409 3.83484 17.1432C3.7516 16.5241 3.75 15.6997 3.75 14.5V9.5C3.75 8.30029 3.7516 7.47595 3.83484 6.85676C3.91519 6.25914 4.05903 5.9661 4.26257 5.76256C4.46611 5.55902 4.75914 5.41519 5.35676 5.33484C5.84797 5.2688 6.46829 5.25415 7.30271 5.25091C7.24997 6.00167 7.24999 6.89522 7.25 7.94512V16.0549ZM10.8081 2.85315C10.0743 2.9518 9.68578 3.13225 9.40901 3.40901C9.13225 3.68577 8.9518 4.07435 8.85315 4.80812C8.7516 5.56347 8.75 6.56459 8.75 8V16C8.75 17.4354 8.7516 18.4365 8.85315 19.1919C8.9518 19.9257 9.13225 20.3142 9.40901 20.591C9.68578 20.8678 10.0743 21.0482 10.8081 21.1469C11.5635 21.2484 12.5646 21.25 14 21.25H15C16.4354 21.25 17.4365 21.2484 18.1919 21.1469C18.9257 21.0482 19.3142 20.8678 19.591 20.591C19.8678 20.3142 20.0482 19.9257 20.1469 19.1919C20.2484 18.4365 20.25 17.4354 20.25 16V8C20.25 6.56459 20.2484 5.56347 20.1469 4.80812C20.0482 4.07435 19.8678 3.68577 19.591 3.40901C19.3142 3.13225 18.9257 2.9518 18.1919 2.85315C17.4365 2.75159 16.4354 2.75 15 2.75H14C12.5646 2.75 11.5635 2.75159 10.8081 2.85315Z" fill="#001D3D"/>
</svg>
''',
                          label:
                              AppLocalizations.of(context).scheduleTourShareScreen,
                        ),
                        _buildMenuItem(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 5V19M5 12H19" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          label:
                              AppLocalizations.of(
                                context,
                              ).scheduleTourAddParticipant,
                        ),
                        _buildMenuItem(
                          icon:
                              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.7778 8.11111C12.7778 7.3878 12.7778 7.02614 12.6983 6.72942C12.4825 5.92421 11.8536 5.29526 11.0484 5.07951C10.7516 5 10.39 5 9.66667 5L8.73333 5C7.42654 5 6.77315 5 6.27402 5.25432C5.83498 5.47802 5.47802 5.83498 5.25432 6.27402C5 6.77315 5 7.42654 5 8.73333V15.2667C5 16.5735 5 17.2268 5.25432 17.726C5.47802 18.165 5.83498 18.522 6.27402 18.7457C6.77315 19 7.42654 19 8.73333 19L9.66667 19C10.39 19 10.7516 19 11.0484 18.9205C11.8536 18.7047 12.4825 18.0758 12.6983 17.2706C12.7778 16.9739 12.7778 16.6122 12.7778 15.8889M15.8889 15.1111L19 12M19 12L15.8889 8.88889M19 12L9.66667 12" stroke="#EB1C26" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          label:
                              AppLocalizations.of(context).scheduleTourLeaveMeeting,
                          isDestructive: true,
                          onTap: () {
                            Navigator.of(context)
                              ..pop() // VideoMeetingScreen
                              ..pop(); // MeetingPreparationScreen
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticipantThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: SizedBox(
        width: 80.r,
        height: 80.r,
        child:
            _isCameraInitialized && _cameraController != null
                ? CameraPreview(_cameraController!)
                : Container(
                  color: AppColors.dividerColor,
                  child: Icon(
                    Icons.person,
                    size: 32.sp,
                    color: AppColors.secondaryText,
                  ),
                ),
      ),
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String label,
    String? trailing,
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            SvgPicture.string(icon),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                label,
                style: AppTextStyleSU.regular16(
                  isDestructive
                      ? const Color(0xFFEB1C26)
                      : AppColors.primaryText,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: AppTextStyleSU.bold16(AppColors.secondaryText),
              ),
          ],
        ),
      ),
    );
  }
}
