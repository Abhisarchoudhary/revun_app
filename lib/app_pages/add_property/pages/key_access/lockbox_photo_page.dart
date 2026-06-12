import 'dart:io';

import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/key_access/lockbox_camera_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class LockboxPhotoPage extends StatefulWidget {
  final bool isEditMode;

  const LockboxPhotoPage({super.key, this.isEditMode = false});

  @override
  State<LockboxPhotoPage> createState() => _LockboxPhotoPageState();
}

class _LockboxPhotoPageState extends State<LockboxPhotoPage> {
  @override
  void initState() {
    super.initState();
    context.read<AddPropertyCubit>().lockboxPhotoPageInit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyKeysProvided,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(
              AppLocalizations.of(context).addPropertyUploadLockboxPhoto,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            16.verticalSpace,
            BlocBuilder<AddPropertyCubit, AddPropertyState>(
              builder: (context, state) {
                return InkWell(
                  onTap: () async {
                    if (state.keyAccessState?.lockboxPhotoURL != null) {
                      return;
                    }
                    String? filePath = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LockboxCameraPage(),
                      ),
                    );
                    context.read<AddPropertyCubit>().updateLockboxPhotoURL(
                      filePath,
                    );
                  },
                  child: Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      border:
                          state.keyAccessState?.lockboxPhotoURL == null
                              ? null
                              : Border.all(
                                color: AppColors.backButtonBorderColor,
                                width: 2.w,
                              ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image(
                            image:
                                state.keyAccessState?.lockboxPhotoURL == null
                                    ? AssetImage(ImagePath.tempLockboxImage)
                                    : FileImage(
                                          File(
                                            state
                                                .keyAccessState!
                                                .lockboxPhotoURL!,
                                          ),
                                        )
                                        as ImageProvider,
                            height: 232.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        if (state.keyAccessState?.lockboxPhotoURL != null)
                          Positioned(
                            top: 12.h,
                            right: 12.w,
                            child: SizedBox(height: 32.h, width: 32.w).blurred(
                              blur: 8,
                              blurColor: AppColors.primaryColor,
                              colorOpacity: 0.24,
                              borderRadius: BorderRadius.circular(20.r),
                              overlay: InkWell(
                                onTap: () {
                                  context
                                      .read<AddPropertyCubit>()
                                      .updateLockboxPhotoURL(null);
                                },
                                child: Container(
                                  margin: EdgeInsets.all(1.r),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.textWhiteColor,
                                      width: 2.w,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: SvgIcon(
                                      assetPath: ImagePath.deleteImage,
                                      color: AppColors.textWhiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            32.verticalSpace,
            Text(
              AppLocalizations.of(context).addPropertyUploadZoomedLockboxPhoto,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            12.verticalSpace,
            Text(
              AppLocalizations.of(context).addPropertyLockboxLocationHint,
              style: AppTextStyleSU.regular14(
                AppColors.primaryColor,
                textHeight: 1.2,
              ),
            ),
            12.verticalSpace,
            BlocBuilder<AddPropertyCubit, AddPropertyState>(
              builder: (context, state) {
                return InkWell(
                  onTap: () async {
                    if (state.keyAccessState?.lockboxZoomedPhotoURL != null) {
                      return;
                    }
                    String? filePath = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LockboxCameraPage(),
                      ),
                    );
                    context
                        .read<AddPropertyCubit>()
                        .updateLockboxZoomedPhotoURL(filePath);
                  },
                  child: Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      border:
                          state.keyAccessState?.lockboxZoomedPhotoURL == null
                              ? null
                              : Border.all(
                                color: AppColors.backButtonBorderColor,
                                width: 2.w,
                              ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Stack(
                        children: [
                          Image(
                            image:
                                state.keyAccessState?.lockboxZoomedPhotoURL ==
                                        null
                                    ? AssetImage(
                                      ImagePath.tempLockboxZoomedImage,
                                    )
                                    : FileImage(
                                          File(
                                            state
                                                .keyAccessState!
                                                .lockboxZoomedPhotoURL!,
                                          ),
                                        )
                                        as ImageProvider,
                            height: 232.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          if (state.keyAccessState?.lockboxZoomedPhotoURL !=
                              null)
                            Positioned(
                              top: 12.h,
                              right: 12.w,
                              child: SizedBox(
                                height: 32.h,
                                width: 32.w,
                              ).blurred(
                                blur: 8,
                                blurColor: AppColors.primaryColor,
                                colorOpacity: 0.24,
                                borderRadius: BorderRadius.circular(20.r),
                                overlay: InkWell(
                                  onTap: () {
                                    context
                                        .read<AddPropertyCubit>()
                                        .updateLockboxZoomedPhotoURL(null);
                                  },
                                  child: Container(
                                    margin: EdgeInsets.all(1.r),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.textWhiteColor,
                                        width: 2.w,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: SvgIcon(
                                        assetPath: ImagePath.deleteImage,
                                        color: AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Spacer(),
            12.verticalSpace,
            BlocBuilder<AddPropertyCubit, AddPropertyState>(
              builder: (context, state) {
                return AppCommonButtonContainer(
                  text: AppLocalizations.of(context).save,
                  isDisabled:
                      state.keyAccessState?.lockboxZoomedPhotoURL == null ||
                      state.keyAccessState?.lockboxPhotoURL == null,
                  onPressed: () {
                    context
                        .read<AddPropertyCubit>()
                        .lockboxPhotoPageSaveClicked(
                          isEditMode: widget.isEditMode,
                        );
                  },
                  borderRadius: BorderRadius.circular(16.r),
                );
              },
            ),
            16.verticalSpace,
            PercentageStepIndicator(
              totalSteps: 6,
              currentStep: 5,
              percentageCompleted: 50,
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
