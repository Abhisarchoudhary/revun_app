import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/key_access/upload_image_for_keys_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class KeysCameraPage extends StatefulWidget {
  const KeysCameraPage({super.key, required this.index});
  final int index;

  @override
  State<KeysCameraPage> createState() => _KeysCameraPageState();
}

class _KeysCameraPageState extends State<KeysCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? cameras;

  @override
  void initState() {
    super.initState();
    localInit();
  }

  void localInit() {
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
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
    setState(() {});
  }

  Future<void> _capture() async {
    if (_controller == null) return;
    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.textWhiteColor),
        );
      },
    );
    final file = await _controller!.takePicture();
    Navigator.of(context).pop(); // Close the loading dialog
    Navigator.pop(context);
    handleImage(file.path);
  }

  void onGalleryIconTap() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      Navigator.of(context).pop(); // Close the loading dialog
      Navigator.pop(context);
      handleImage(image.path);
    }
  }

  void handleImage(String imagePath) {
    if (imagePath.isNotEmpty) {
      context.read<AddPropertyCubit>().updateKeyImage(widget.index, imagePath);
    }
    showDialog(
      context: NavigationService.context,
      builder: (context) {
        return KeyProvidedImageDialog(index: widget.index);
      },
    );
  }

  @override
  void dispose() {
    localDispose();
    super.dispose();
  }

  void localDispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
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
                      AppLocalizations.of(context).addPropertyAddPhoto,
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
              Positioned(
                bottom: 150.h,
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.68,
                  width: MediaQuery.of(context).size.width - 32.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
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
              Positioned(
                bottom: 45.h,
                right: 24.w,
                child: InkWell(
                  child: SvgPicture.asset(
                    ImagePath.import,
                    width: 32.w,
                    height: 32.h,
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
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black12, width: 6),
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
