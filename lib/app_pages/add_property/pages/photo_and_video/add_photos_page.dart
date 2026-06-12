import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/property_camera_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class AddPhotosPage extends StatefulWidget {
  final bool isEditMode;
  const AddPhotosPage({super.key, this.isEditMode = false});

  @override
  State<AddPhotosPage> createState() => _AddPhotosPageState();
}

class _AddPhotosPageState extends State<AddPhotosPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyAddPhotoTitle,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          final hasPhotos =
              (state.photoAndVideoState?.photoUrls.length ?? 0) >= 5;

          return Column(
            children: [
              // Scrollable content area
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      8.verticalSpace,
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 32 / 24,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).addPropertyUploadedAllPhotos,
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context).addPropertyHere,
                              style: AppTextStyleSU.semiBold24(
                                const Color(0xFF0055FF),
                                textHeight: 32 / 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).addPropertyUploadAtLeastFivePictures,
                        style: AppTextStyleSU.regular14(
                          AppColors.lightText,
                          textHeight: 14 / 14,
                        ),
                      ),
                      8.verticalSpace,
                      _buildPhotoUploadContainer(state, context),
                    ],
                  ),
                ),
              ),
              // Fixed footer
              if (state.photoAndVideoState?.photoUrls.isNotEmpty ?? false)
                Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppCommonButtonContainer(
                        height: 50.h,
                        isDisabled: !hasPhotos,
                        text: AppLocalizations.of(context).next,
                        onPressed: () {
                          context.read<AddPropertyCubit>().addPhotosSaveClicked(
                            isEditMode: widget.isEditMode,
                          );
                        },
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      if (!widget.isEditMode) ...[
                        12.verticalSpace,
                        PercentageStepIndicator(
                          totalSteps: 6,
                          currentStep: 5,
                          percentageCompleted: 7,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPhotoUploadContainer(
    AddPropertyState state,
    BuildContext context,
  ) {
    final photoUrls = state.photoAndVideoState?.photoUrls ?? [];

    // If photos are uploaded, show grid view
    if (photoUrls.isNotEmpty) {
      return _buildUploadedPhotosView(photoUrls, context);
    }

    // Initial empty state with background image
    return Container(
      width: double.infinity,
      height: 444.h,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.backButtonBorderColor, width: 1),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Background image with grayscale filter
            Positioned.fill(
              child: ColorFiltered(
                colorFilter: const ColorFilter.matrix(<double>[
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  0,
                ]),
                child: Image.asset(
                  ImagePath.modernHouse,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
            // Light blue-white overlay to give bluish tint like Figma
            Positioned.fill(
              child: Container(
                color: const Color(0xFFE8EEF5).withValues(alpha: 0.7),
              ),
            ),
            // Centered upload button and text
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Upload button
                  GestureDetector(
                    onTap: () => _openCamera(context),
                    child: Container(
                      width: 64.w,
                      height: 64.h,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(40.r),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: SvgIcon(
                          assetPath: ImagePath.uploadIcon,
                          color: Colors.white,
                          height: 32.h,
                          width: 32.w,
                        ),
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  // Upload text
                  Text(
                    AppLocalizations.of(context).addPropertyUploadPhotosFormat,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryColor,
                      textHeight: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            // Bottom gradient with AI text
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 55.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0),
                      Colors.white.withValues(alpha: 0.5),
                      Colors.white,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(assetPath: ImagePath.aiIcon, height: 22.h),
                          8.horizontalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).addPropertyAiSortImages,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                              textHeight: 22 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedPhotosView(
    List<String> photoUrls,
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.backButtonBorderColor,
          width: 1.5.w,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).addPropertyUploadedPhotos,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
              GestureDetector(
                onTap: () => _openCamera(context),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    color: AppColors.primaryColor,
                  ),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context).addPropertyAddMore,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.textWhiteColor,
                          textHeight: 16 / 14,
                        ),
                      ),
                      4.horizontalSpace,
                      Icon(
                        Icons.add,
                        color: AppColors.textWhiteColor,
                        size: 14.w,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          12.verticalSpace,
          SizedBox(
            height: 250.h, // Fixed height for the grid
            child: GridView.builder(
              shrinkWrap: true,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: photoUrls.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8.h,
                crossAxisSpacing: 8.w,
                childAspectRatio: 166 / 111,
              ),
              itemBuilder: (context, index) {
                final url = photoUrls[index];
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        image: DecorationImage(
                          image: FileImage(File(url)),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: GestureDetector(
                        onTap: () {
                          context.read<AddPropertyCubit>().removePhoto(index);
                        },
                        child: Container(
                          width: 24.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16.w,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgIcon(assetPath: ImagePath.aiIcon, height: 22.h),
              8.horizontalSpace,
              Text(
                AppLocalizations.of(context).addPropertyAiSortImages,
                style: AppTextStyleSU.semiBold14(
                  AppColors.primaryText,
                  textHeight: 22 / 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openCamera(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => PropertyCameraPage(
              mode: CameraMode.photo,
              isEditMode: widget.isEditMode,
            ),
      ),
    );

    if (mounted && result != null && result is List<String>) {
      for (final path in result) {
        if (path.isNotEmpty) {
          context.read<AddPropertyCubit>().addPhoto(path);
        }
      }
    }
  }
}
