import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/custom_confirmation_dialog.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

bool showDownloadOption = false;

class IdUploadView extends StatefulWidget {
  final bool isMultipleUpload;
  final String idName;

  const IdUploadView({
    super.key,
    required this.isMultipleUpload,
    required this.idName,
  });

  @override
  State<IdUploadView> createState() => _IdUploadViewState();
}

class _IdUploadViewState extends State<IdUploadView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).identityVerificationTitle,
        fontSize: 16.sp,
      ),
      body: BlocBuilder<IdentityCubit, IdentityState>(
        builder: (context, state) {
          final identityCubit = context.read<IdentityCubit>();
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                40.verticalSpace,

                Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border:
                            state.frontSideImage != null
                                ? null
                                : Border.all(color: AppColors.fieldBorderColor),
                      ),
                      child:
                          state.frontSideImage != null
                              ? ClipRRect(
                                borderRadius: BorderRadius.circular(16.r),
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16.r),
                                      child: Image.file(
                                        state.frontSideImage!,
                                        fit: BoxFit.fill,
                                        height: 204.h,
                                        width: double.infinity,
                                      ),
                                    ),
                                    Positioned(
                                      top: 8.h,
                                      right: 8.w,
                                      child: InkWell(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder:
                                                (_) => Dialog(
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  insetPadding: EdgeInsets.all(
                                                    16.w,
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16.r,
                                                        ),
                                                    child: Image.file(
                                                      state.frontSideImage!,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                ),
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(8.w),
                                          child: SvgIcon(
                                            assetPath: ImagePath.expanded1,
                                            height: 20.h,
                                            width: 20.w,
                                          ),
                                        ),
                                      ),
                                    ),
                                    ClipRRect(
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 10,
                                          sigmaY: 10,
                                        ),
                                        child: Container(
                                          height: 46.h,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 15.h,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.vertical(
                                              bottom: Radius.circular(16.r),
                                            ),
                                            color: AppColors.primaryColor
                                                .withValues(alpha: .3),
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                AppLocalizations.of(context).identityVerificationGovernmentIdFrontSide,
                                                style:
                                                    AppTextStyleSU.semiBold16(
                                                      AppColors.textWhiteColor,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              : InkWell(
                                onTap: () => identityCubit.idVerification(),
                                child: Padding(
                                  padding: EdgeInsets.all(20.h),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context).identityVerificationFrontSide,
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                      36.verticalSpace,
                                      Align(
                                        alignment: Alignment.center,
                                        child: Container(
                                          height: 40.h,
                                          width: 40.w,
                                          padding: EdgeInsets.all(8.h),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.primaryColor,
                                          ),
                                          child: SvgPicture.asset(
                                            ImagePath.cloudUploadIcon,
                                          ),
                                        ),
                                      ),
                                      17.verticalSpace,
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Leading Icon
                                          SvgPicture.asset(
                                            ImagePath.uploadFrontIcon,
                                            height: 32.h,
                                            width: 43.w,
                                          ),

                                          8.horizontalSpace,
                                          // Title and Subtitle
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                AppLocalizations.of(context).identityVerificationUploadGovernmentId,
                                                style:
                                                    AppTextStyleSU.semiBold14(
                                                      AppColors.primaryColor,
                                                    ),
                                              ),
                                              6.verticalSpace,
                                              // Optional spacing between title and subtitle
                                              Text(
                                                AppLocalizations.of(context).identityVerificationPdfJpegOrPngOnly,
                                                style: AppTextStyleSU.regular14(
                                                  AppColors.primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      24.verticalSpace,
                                    ],
                                  ),
                                ),
                              ),
                    ),
                    16.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap:
                                () => showDialog(
                                  context: context,
                                  builder:
                                      (context) => CustomConfirmDialog(
                                        title: AppLocalizations.of(context).identityVerificationReplaceThisItem,
                                        description:
                                            AppLocalizations.of(context).identityVerificationReplaceThisItemConfirm,
                                        confirmText: AppLocalizations.of(context).identityVerificationReplace,
                                        confirmTextColor:
                                            AppColors.primaryColor,
                                        onConfirm: () {
                                          identityCubit.removeFrontSideImage();
                                          NavigationService.goBack;
                                          identityCubit.idVerification();
                                        },
                                        cancelText: AppLocalizations.of(context).identityVerificationCancel,
                                        onCancel:
                                            () => NavigationService.goBack,
                                      ),
                                ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  ImagePath.docReplaceIcon,
                                  height: 20.h,
                                  width: 20.h,
                                ),
                                4.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).identityVerificationReplace,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        15.horizontalSpace,
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                ImagePath.downloadIcon,
                                height: 24.h,
                                width: 24.h,
                                colorFilter: ColorFilter.mode(
                                  showDownloadOption
                                      ? AppColors.primaryColor
                                      : AppColors.disableButtonColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                              4.horizontalSpace,
                              Text(
                                AppLocalizations.of(context).identityVerificationDownload,
                                style: AppTextStyleSU.semiBold18(
                                  showDownloadOption
                                      ? AppColors.primaryText
                                      : AppColors.disableButtonColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    32.verticalSpace,
                    Visibility(
                      visible:
                          (state.frontSideImage != null &&
                              widget.isMultipleUpload) ||
                          (widget.isMultipleUpload &&
                              state.backSideImage != null),
                      child: Container(
                        height: 204.h,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.dividerColor,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: AppColors.fieldBorderColor),
                        ),
                        child:
                            state.backSideImage == null
                                ? InkWell(
                                  onTap: () => identityCubit.idVerification(),
                                  child: Padding(
                                    padding: EdgeInsets.all(16.h),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppLocalizations.of(context).identityVerificationBackSide,
                                          style: AppTextStyleSU.semiBold16(
                                            AppColors.primaryColor,
                                          ),
                                        ),
                                        11.verticalSpace,
                                        Align(
                                          alignment: Alignment.center,
                                          child: SvgPicture.asset(
                                            ImagePath.uploadBackIcon,
                                            height: 80.h,
                                            width: 101.w,
                                          ),
                                        ),
                                        17.verticalSpace,
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                AppLocalizations.of(context).identityVerificationUploadOrScanGovernmentId,
                                                style:
                                                    AppTextStyleSU.semiBold16(
                                                      AppColors.primaryColor,
                                                    ),
                                              ),
                                            ),
                                            8.verticalSpace,
                                            Text(
                                              AppLocalizations.of(context).identityVerificationPdfJpegOrPngOnly,
                                              style: AppTextStyleSU.regular16(
                                                AppColors.primaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                : ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: Stack(
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        child: Image.file(
                                          state.backSideImage!,
                                          fit: BoxFit.fill,
                                          height: 204.h,
                                          width: double.infinity,
                                        ),
                                      ),
                                      Positioned(
                                        top: 8.h,
                                        right: 8.w,
                                        child: InkWell(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder:
                                                  (_) => Dialog(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    insetPadding:
                                                        EdgeInsets.all(16.w),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16.r,
                                                          ),
                                                      child: Image.file(
                                                        state.backSideImage!,
                                                        fit: BoxFit.contain,
                                                      ),
                                                    ),
                                                  ),
                                            );
                                          },
                                          child: Container(
                                            padding: EdgeInsets.all(8.w),
                                            child: SvgIcon(
                                              assetPath: ImagePath.expanded1,
                                              height: 20.h,
                                              width: 20.w,
                                            ),
                                          ),
                                        ),
                                      ),
                                      ClipRRect(
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 10,
                                            sigmaY: 10,
                                          ),
                                          child: Container(
                                            height: 46.h,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 15.h,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                    bottom: Radius.circular(
                                                      16.r,
                                                    ),
                                                  ),
                                              color: AppColors.primaryColor
                                                  .withValues(alpha: .3),
                                            ),
                                            child: Row(
                                              children: [
                                                Text(
                                                  AppLocalizations.of(context).identityVerificationGovernmentIdBackSide,
                                                  style:
                                                      AppTextStyleSU.semiBold16(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                      ),
                    ),
                    16.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (state.backSideImage == null) {
                                return;
                              }
                              showDialog(
                                context: context,
                                builder:
                                    (context) => CustomConfirmDialog(
                                      title: AppLocalizations.of(context).identityVerificationReplaceThisItem,
                                      description:
                                          AppLocalizations.of(context).identityVerificationReplaceThisItemConfirm,
                                      confirmText: AppLocalizations.of(context).identityVerificationReplace,
                                      onConfirm: () {
                                        identityCubit.removeBackSideImage();
                                        NavigationService.goBack;
                                        identityCubit.idVerification();
                                      },
                                      cancelText: AppLocalizations.of(context).identityVerificationCancel,
                                      onCancel: () => NavigationService.goBack,
                                    ),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.docReplaceIcon,
                                  height: 24.h,
                                  width: 24.h,
                                  color:
                                      state.backSideImage == null
                                          ? AppColors.disableButtonColor
                                          : AppColors.primaryColor,
                                ),
                                4.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).identityVerificationReplace,
                                  style: AppTextStyleSU.regular18(
                                    state.backSideImage != null
                                        ? AppColors.primaryColor
                                        : AppColors.disableButtonColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        15.horizontalSpace,
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (state.backSideImage == null) {
                                identityCubit.idVerification();
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgIcon(
                                  assetPath:
                                      state.backSideImage == null
                                          ? ImagePath.uploadIcon
                                          : ImagePath.downloadIcon,
                                  height: 24.h,
                                  width: 24.h,
                                  color: _getColor(state),
                                ),
                                4.horizontalSpace,
                                Text(
                                  state.backSideImage == null
                                      ? AppLocalizations.of(context).identityVerificationUpload
                                      : AppLocalizations.of(context).identityVerificationDownload,
                                  style: AppTextStyleSU.semiBold18(
                                    _getColor(state),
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
                Spacer(),
                24.verticalSpace,
                AppCommonButton(
                  isDisabled:
                      state.frontSideImage == null ||
                      state.backSideImage == null,
                  text: AppLocalizations.of(context).identityVerificationContinue,
                  backgroundColor: AppColors.newPrimaryColor,
                  borderColor: Colors.transparent,
                  onPressed: () async {
                    if ((!widget.isMultipleUpload &&
                            state.frontSideImage != null) ||
                        (state.frontSideImage != null &&
                            state.backSideImage != null)) {
                      NavigationService.navigateTo(AppRoutes.selfieOnboardView);
                    } else {
                      identityCubit.idVerification();
                    }
                    // print("id capture ==> ${idCapture}");
                  },
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                24.verticalSpace,
                // AppCommonButton(text: "Continue", onPressed: () => NavigationService.navigateTo(AppRoutes.documentScannerView),width: double.infinity,borderRadius: BorderRadius.circular(16.r),)
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getColor(IdentityState state) {
    if (showDownloadOption == false && state.backSideImage != null) {
      return AppColors.disableButtonColor;
    }
    return state.backSideImage == null
        ? AppColors.newPrimaryColor
        : AppColors.primaryText;
  }

  @override
  void dispose() {
    showDownloadOption = false;
    super.dispose();
  }
}
