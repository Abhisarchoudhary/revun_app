import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

import 'maintenance_request_detail_screen.dart';

class MaintenanceUploadPhotosScreen extends StatefulWidget {
  final String description;

  const MaintenanceUploadPhotosScreen({
    super.key,
    required this.description,
  });

  @override
  State<MaintenanceUploadPhotosScreen> createState() =>
      _MaintenanceUploadPhotosScreenState();
}

class _MaintenanceUploadPhotosScreenState
    extends State<MaintenanceUploadPhotosScreen> {
  final ImagePicker _picker = ImagePicker();
  final ValueNotifier<List<File>> _selectedImages = ValueNotifier<List<File>>([]);

  @override
  void dispose() {
    _selectedImages.dispose();
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null && mounted) {
      _selectedImages.value = [..._selectedImages.value, File(photo.path)];
    }
  }

  Future<void> _pickFromGallery() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty && mounted) {
      _selectedImages.value = [
        ..._selectedImages.value,
        ...images.map((x) => File(x.path)),
      ];
    }
  }

  void _showPickerBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(
                  'Take Photo',
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(
                  'Choose from Gallery',
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeImage(int index) {
    final updated = List<File>.from(_selectedImages.value);
    updated.removeAt(index);
    _selectedImages.value = updated;
  }

  void _onSubmit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenanceRequestDetailScreen(
          description: widget.description,
          images: _selectedImages.value,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<File>>(
      valueListenable: _selectedImages,
      builder: (context, images, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CommonAppbar(
            title: "Add Photos",
            actions: images.isNotEmpty
                ? [
                    IconButton(
                      onPressed: _showPickerBottomSheet,
                      icon: Icon(
                        Icons.add,
                        color: AppColors.primaryText,
                        size: 24.w,
                      ),
                    ),
                  ]
                : null,
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 42.h),
            child: AppCommonButton(
              text: "Submit",
              isDisabled: images.isEmpty,
              onPressed: _onSubmit,
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                _buildTitle(),
                8.verticalSpace,
                _buildSubtitle(),
                24.verticalSpace,
                if (images.isEmpty)
                  _buildUploadArea()
                else
                  _buildPhotosGrid(images),
                24.verticalSpace,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        text: "Upload ",
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        children: [
          TextSpan(
            text: "Photos & Videos",
            style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      "Helps us assess the issue and provide an instant quote.",
      style: AppTextStyleSU.regular14(const Color(0xFF99A1AF)),
    );
  }

  Widget _buildUploadArea() {
    return GestureDetector(
      onTap: _showPickerBottomSheet,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 48.h),
        decoration: BoxDecoration(
          color: AppColors.backButtonBGColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3D6195).withValues(alpha: 0.5),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: SvgPicture.asset(
                  ImagePath.cloudUploadIcon,
                  width: 32.w,
                  height: 32.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            16.verticalSpace,
            Text(
              "Upload your photos & videos\nin .jpg or .png",
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosGrid(List<File> images) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15.w,
        mainAxisSpacing: 16.h,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return _buildPhotoItem(images[index], index);
      },
    );
  }

  Widget _buildPhotoItem(File file, int index) {
    final String extension = file.path.split('.').last.toLowerCase();
    final bool isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(extension);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            file,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppColors.backButtonBGColor,
                child: const Center(
                  child: Icon(Icons.broken_image, color: AppColors.subTextColor),
                ),
              );
            },
          ),
          if (isVideo)
            Center(
              child: Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                ),
                child: Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 32.w,
                ),
              ),
            ),
          Positioned(
            top: 6.w,
            right: 6.w,
            child: GestureDetector(
              onTap: () => _removeImage(index),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                  child: Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: 20.w,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
