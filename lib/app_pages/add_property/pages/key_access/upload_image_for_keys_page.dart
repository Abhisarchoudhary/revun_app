import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/key_access/keys_camera_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class UploadImageForKeysPage extends StatefulWidget {
  final bool isEditMode;

  const UploadImageForKeysPage({super.key, this.isEditMode = false});

  @override
  State<UploadImageForKeysPage> createState() => _UploadImageForKeysPageState();
}

class _UploadImageForKeysPageState extends State<UploadImageForKeysPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyKeysProvided,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).addPropertyUploadKeyImages,
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                    textHeight: 32 / 24,
                  ),
                ),
                12.verticalSpace,
                Expanded(
                  child: ListView.separated(
                    itemBuilder: (context, index) {
                      final item = state.keyAccessState?.keysProvided?[index];
                      if ((item?.locations?.length ?? 0) <= 0) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        height: 72.h,
                        width: double.infinity,
                        padding: EdgeInsets.all(16.h),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: AppColors.backButtonBorderColor,
                            width: 1.5.w,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 40.h,
                              width: 40.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.backButtonBGColor,
                              ),
                              child: Center(
                                child: SvgIcon(
                                  assetPath: item?.image ?? "",
                                  height: 30.h,
                                ),
                              ),
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: Text(
                                "${item?.title}",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                if (item?.photoURL != null) {
                                  showDialog(
                                    context: NavigationService.context,
                                    builder: (context) {
                                      return KeyProvidedImageDialog(
                                        index: index,
                                      );
                                    },
                                  );
                                  return;
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            KeysCameraPage(index: index),
                                  ),
                                );
                              },
                              child: SvgIcon(
                                assetPath:
                                    item?.photoURL == null
                                        ? ImagePath.uploadDocIcon
                                        : ImagePath.eyeIcon,
                                height: 40.h,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      final item = state.keyAccessState?.keysProvided?[index];
                      if ((item?.locations?.length ?? 0) <= 0) {
                        return const SizedBox.shrink();
                      }
                      return 16.verticalSpace;
                    },
                    itemCount: state.keyAccessState?.keysProvided?.length ?? 0,
                  ),
                ),
                16.verticalSpace,
                AppCommonButtonContainer(
                  text: AppLocalizations.of(context).save,
                  isDisabled:
                      state.keyAccessState?.keysProvided
                          ?.where((element) => element?.photoURL != null)
                          .toList()
                          .length !=
                      state.keyAccessState?.keysProvided
                          ?.where(
                            (element) => element?.locations?.isNotEmpty == true,
                          )
                          .toList()
                          .length,
                  onPressed: () {
                    context
                        .read<AddPropertyCubit>()
                        .uploadImageForKeysSaveClicked(
                          isEditMode: widget.isEditMode,
                        );
                  },
                  borderRadius: BorderRadius.circular(16.r),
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
          );
        },
      ),
    );
  }
}

class KeyProvidedImageDialog extends StatelessWidget {
  final int index;
  const KeyProvidedImageDialog({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Center(
          child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
            builder: (context, state) {
              final item = state.keyAccessState?.keysProvided?[index];
              return Material(
                color: Colors.transparent,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  padding: EdgeInsets.all(20.w),
                  height: 402.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.textWhiteColor,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          24.horizontalSpace,
                          Text(
                            "${item?.title} Keys",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                              textHeight: 24 / 16,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: SvgIcon(
                              assetPath: ImagePath.closeGreyIcon,
                              height: 24.h,
                              width: 24.w,
                            ),
                          ),
                        ],
                      ),
                      40.verticalSpace,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.file(
                          File(item?.photoURL ?? ""),
                          height: 232.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      16.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: AppCommonButtonContainer(
                              text: AppLocalizations.of(
                                context,
                              ).addPropertyDelete,
                              onPressed: () {
                                context.read<AddPropertyCubit>().updateKeyImage(
                                  index,
                                  "",
                                );
                                Navigator.of(context).pop();
                              },
                              backgroundColor: AppColors.textWhiteColor,
                              textColor: AppColors.primaryColor,
                              borderColor: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          16.horizontalSpace,
                          Expanded(
                            child: AppCommonButtonContainer(
                              text: AppLocalizations.of(
                                context,
                              ).addPropertyReplace,
                              onPressed: () async {
                                Navigator.of(context).pop();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            KeysCameraPage(index: index),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
