import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/maintenance_service.dart';
import 'package:revun/app_pages/my_stays/current_stay_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

import 'image_picker_screen.dart';
import 'maintenance_request_detail_screen.dart';

class MaintenanceUploadPhotosScreen extends StatefulWidget {
  final String description;

  /// Request id created on the Issue Details step. When present the create
  /// call is skipped here and this id is reused for the uploads.
  final String? maintenanceRequestId;
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? buildingId;

  const MaintenanceUploadPhotosScreen({
    super.key,
    required this.description,
    this.maintenanceRequestId,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.buildingId,
  });

  @override
  State<MaintenanceUploadPhotosScreen> createState() =>
      _MaintenanceUploadPhotosScreenState();
}

class _MaintenanceUploadPhotosScreenState
    extends State<MaintenanceUploadPhotosScreen> {
  final ValueNotifier<List<File>> _selectedImages = ValueNotifier<List<File>>([]);
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);

  void _showPickerScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ImagePickerScreen(
              isFrontSide: false,
              onImagePicked: (List<File> files) {
                _selectedImages.value += files;
              },
            ),
      ),
    );
  }

  void _removeImage(int index) {
    final updated = List<File>.from(_selectedImages.value);
    updated.removeAt(index);
    _selectedImages.value = updated;
  }

  @override
  void dispose() {
    _selectedImages.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (_isLoading.value) return;

    // Reuse the id created on the Issue Details step when available.
    String? maintenanceRequestId = widget.maintenanceRequestId;

    final hasIds = widget.tenantId != null ||
        widget.propertyId != null ||
        widget.ownerId != null ||
        widget.buildingId != null;

    if (hasIds) {
      _isLoading.value = true;
      try {
        // Only create here if the request wasn't created earlier.
        if (maintenanceRequestId == null) {
          final createResponse = await MaintenanceService.createRequest(
            description: widget.description,
            tenantId: widget.tenantId,
            propertyId: widget.propertyId,
            ownerId: widget.ownerId,
            buildingId: widget.buildingId,
          );
          maintenanceRequestId =
              createResponse?['data']?['id']?.toString() ??
              createResponse?['data']?['_id']?.toString();
        }

        if (maintenanceRequestId != null && _selectedImages.value.isNotEmpty) {
          await MaintenanceService.uploadFiles(
            referenceId: maintenanceRequestId,
            files: _selectedImages.value,
            tenantId: widget.tenantId,
            propertyId: widget.propertyId,
            ownerId: widget.ownerId,
            buildingId: widget.buildingId,
          );
        }
      } finally {
        _isLoading.value = false;
      }
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenanceRequestDetailScreen(
          description: widget.description,
          images: _selectedImages.value,
          maintenanceRequestId: maintenanceRequestId,
          tenantId: widget.tenantId,
          propertyId: widget.propertyId,
          ownerId: widget.ownerId,
          buildingId: widget.buildingId,
        ),
      ),
      (route) => route.settings.name == CurrentStayView.name,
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
            title: AppLocalizations.of(context).maintenanceUploadPhotosAppBarTitle,
            actions:
                images.isNotEmpty
                    ? [
                      IconButton(
                        onPressed: _showPickerScreen,
                        icon: Icon(
                          Icons.add,
                          color: AppColors.primaryText,
                          size: 24.w,
                        ),
                      ),
                    ]
                    : null,
          ),
          bottomNavigationBar: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, loading, _) => Padding(
              padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 42.h),
              child: AppCommonButton(
                text: loading ? AppLocalizations.of(context).maintenanceUploadPhotosSubmitting : AppLocalizations.of(context).maintenanceUploadPhotosSubmit,
                isDisabled: images.isEmpty || loading,
                onPressed: _onSubmit,
              ),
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
        text: AppLocalizations.of(context).maintenanceUploadPhotosTitlePrefix,
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        children: [
          TextSpan(
            text:
                AppLocalizations.of(context).maintenanceUploadPhotosTitleHighlight,
            style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      AppLocalizations.of(context).maintenanceUploadPhotosSubtitle,
      style: AppTextStyleSU.regular14(const Color(0xFF99A1AF)),
    );
  }

  Widget _buildUploadArea() {
    return GestureDetector(
      onTap: _showPickerScreen,
      child: Container(
        height: 444,
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 48.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor),
          image: DecorationImage(
            image: AssetImage(ImagePath.maintenance),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              AppColors.activeBorderColor.withValues(alpha: 0.65),
              BlendMode.srcATop,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.string(
              '''<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32 0.75C49.2589 0.75 63.25 14.7411 63.25 32C63.25 49.2589 49.2589 63.25 32 63.25C14.7411 63.25 0.75 49.2589 0.75 32C0.75 14.7411 14.7411 0.75 32 0.75Z" fill="#3D6195" fill-opacity="0.5"/>
<path d="M32 0.75C49.2589 0.75 63.25 14.7411 63.25 32C63.25 49.2589 49.2589 63.25 32 63.25C14.7411 63.25 0.75 49.2589 0.75 32C0.75 14.7411 14.7411 0.75 32 0.75Z" stroke="white" stroke-width="1.5"/>
<path d="M21.3334 37.6563C19.7254 36.58 18.6667 34.7469 18.6667 32.6667C18.6667 29.5419 21.0554 26.9751 24.1064 26.6925C24.7305 22.8962 28.0271 20 32.0001 20C35.9731 20 39.2697 22.8962 39.8938 26.6925C42.9447 26.9751 45.3334 29.5419 45.3334 32.6667C45.3334 34.7469 44.2747 36.58 42.6667 37.6563M26.6667 37.3333L32.0001 32M32.0001 32L37.3334 37.3333M32.0001 32V44" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).maintenanceUploadPhotosUploadHint,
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
                  child: Icon(
                    Icons.broken_image,
                    color: AppColors.subTextColor,
                  ),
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
                child: Icon(Icons.play_arrow, color: Colors.white, size: 32.w),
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
                    child: SvgPicture.string(
                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-4" y="-4" width="40" height="40"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(2px);clip-path:url(#bgblur_0_30760_215662_clip_path);height:100%;width:100%"></div></foreignObject><g data-figma-bg-blur-radius="4">
<rect width="32" height="32" rx="16" fill="#001D3D" fill-opacity="0.3"/>
<path d="M13.5 8.5H18.5M8.5 11H23.5M21.8333 11L21.2489 19.7661C21.1612 21.0813 21.1174 21.7389 20.8333 22.2375C20.5833 22.6765 20.206 23.0294 19.7514 23.2497C19.235 23.5 18.5759 23.5 17.2578 23.5H14.7422C13.4241 23.5 12.765 23.5 12.2486 23.2497C11.794 23.0294 11.4167 22.6765 11.1667 22.2375C10.8826 21.7389 10.8388 21.0813 10.7511 19.7661L10.1667 11M14.3333 14.75V18.9167M17.6667 14.75V18.9167" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="bgblur_0_30760_215662_clip_path" transform="translate(4 4)"><rect width="32" height="32" rx="16"/>
</clipPath></defs>
</svg>
''',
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
