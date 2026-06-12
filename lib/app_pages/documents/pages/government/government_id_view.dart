import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/government/id_preview_page_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../flexible_image_widget.dart';

class GovernmentIdView extends StatefulWidget {
  final bool? frommainPage; // optional bool parameter

  const GovernmentIdView({
    super.key,
    this.frommainPage, // nullable, so it can be omitted
  });

  @override
  State<GovernmentIdView> createState() => _GovernmentIdViewState();
}

class _GovernmentIdViewState extends State<GovernmentIdView> {
  @override
  Widget build(BuildContext context) {
    if (context.read<DocumentsCubit>().state.governmentIds?.secondaryIdFront ==
            null &&
        context.read<DocumentsCubit>().state.governmentIds?.secondaryIdBack ==
            null &&
        context.read<DocumentsCubit>().state.governmentIds?.canadianIdFront ==
            null &&
        context.read<DocumentsCubit>().state.governmentIds?.canadianIdBack ==
            null) {
      return Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).documentsGovernmentIdsTitle,
          leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(50),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.backThemeIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context).documentsRequiredTwoGovernmentIds,
                style: AppTextStyleSU.regular14(
                  AppColors.errorColor,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
              16.verticalSpace,

              Builder(
                builder: (context) {
                  return InkWell(
                    onTap: () {
                      context.read<DocumentsCubit>().openGovernmentIDsDialog(
                        context,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.blackColor,
                          width: 1.w,
                        ),
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.addCircleIcon,
                            height: 16.h,
                            width: 16.w,
                          ),
                          10.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).documentsAddGovernmentId,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Spacer(),
              Builder(
                builder: (context) {
                  return AppCommonButtonContainer(
                    height: 50.h,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    text: AppLocalizations.of(context).done,
                    fontStyle: AppTextStyleSU.semiBold18(
                      AppColors.textWhiteColor,
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                  );
                },
              ),
              24.verticalSpace,
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).documentsGovernmentIdTitle,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
            // Navigator.pop(context);
            // Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 30.h,
            width: 30.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 30.h,
                width: 30.w,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).documentsCanadianId,
                  style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                ),
                8.horizontalSpace,
                InkWell(
                  onTap: () {
                    context.read<DocumentsCubit>().openIDInfo(
                      context,
                      documentType: GovernmentDocumentType.canadianId,
                    );
                  },
                  child: SvgIcon(
                    assetPath: ImagePath.infoIcon,
                    height: 16.h,
                    width: 16.w,
                  ),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => IdPreviewPageView(
                              documentType: GovernmentDocumentType.canadianId,
                            ),
                      ),
                    );
                  },
                  child: SvgIcon(
                    assetPath: ImagePath.editCircleIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,
          Visibility(
            visible:
                context
                        .read<DocumentsCubit>()
                        .state
                        .governmentIds
                        ?.canadianIdFront !=
                    null &&
                context
                        .read<DocumentsCubit>()
                        .state
                        .governmentIds
                        ?.canadianIdBack !=
                    null,
            replacement: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: InkWell(
                onTap: () {
                  if(widget.frommainPage!=true){
                    print("${widget.frommainPage!=true}");
                    Navigator.pop(context);
                    Navigator.pop(context);
                  }
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  height: 230.h,
                  width: context.width - 32.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.disableButtonColor,
                      width: 1.5,
                    ),
                  ),
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                          child: SvgIcon(assetPath: ImagePath.cloudUploadIcon),
                        ),
                      ),
                      16.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.uploadFrontIcon,
                            height: 32.h,
                            width: 43.w,
                          ),
                          10.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).documentsUploadId,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).documentsPdfJpegPngOnly,
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: SizedBox(
              height: 230.h,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                scrollDirection: Axis.horizontal,
                children: [
                  _CardView(
                    title:
                        AppLocalizations.of(
                          context,
                        ).documentsGovernmentIdFrontOne,
                    fileImagePath:
                        context
                            .read<DocumentsCubit>()
                            .state
                            .governmentIds
                            ?.canadianIdFront,
                  ),
                  6.horizontalSpace,
                  _CardView(
                    title:
                        AppLocalizations.of(
                          context,
                        ).documentsGovernmentIdBackTwo,
                    fileImagePath:
                        context
                            .read<DocumentsCubit>()
                            .state
                            .governmentIds
                            ?.canadianIdBack,
                  ),
                ],
              ),
            ),
          ),
          32.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).documentsSecondaryId,
                  style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                ),
                8.horizontalSpace,
                InkWell(
                  onTap: () {
                    context.read<DocumentsCubit>().openIDInfo(
                      context,
                      documentType: GovernmentDocumentType.secondaryId,
                    );
                  },
                  child: SvgIcon(
                    assetPath: ImagePath.infoIcon,
                    height: 16.h,
                    width: 16.w,
                  ),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => IdPreviewPageView(
                              documentType: GovernmentDocumentType.canadianId,
                            ),
                      ),
                    );
                  },
                  child: SvgIcon(
                    assetPath: ImagePath.editCircleIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,

          Visibility(
            visible:
                context
                        .read<DocumentsCubit>()
                        .state
                        .governmentIds
                        ?.secondaryIdFront !=
                    null &&
                context
                        .read<DocumentsCubit>()
                        .state
                        .governmentIds
                        ?.secondaryIdBack !=
                    null,
            replacement: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: InkWell(
                onTap: () {
                  if(widget.frommainPage!=true){
                    print("${widget.frommainPage!=true}");
                    Navigator.pop(context);
                    Navigator.pop(context);
                  }
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  height: 230.h,
                  width: context.width - 32.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.disableButtonColor,
                      width: 1.5,
                    ),
                  ),
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                          child: SvgIcon(assetPath: ImagePath.cloudUploadIcon),
                        ),
                      ),
                      16.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.uploadFrontIcon,
                            height: 32.h,
                            width: 43.w,
                          ),
                          10.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).documentsUploadId,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).documentsPdfJpegPngOnly,
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: SizedBox(
              height: 230.h,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                scrollDirection: Axis.horizontal,
                children: [
                  _CardView(
                    title:
                        AppLocalizations.of(
                          context,
                        ).documentsGovernmentIdFrontOne,
                    fileImagePath:
                        context
                            .read<DocumentsCubit>()
                            .state
                            .governmentIds
                            ?.secondaryIdFront,
                  ),
                  6.horizontalSpace,
                  _CardView(
                    title:
                        AppLocalizations.of(
                          context,
                        ).documentsGovernmentIdBackOne,
                    fileImagePath:
                        context
                            .read<DocumentsCubit>()
                            .state
                            .governmentIds
                            ?.secondaryIdBack,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).documentsInfoHandledPrefix,
                style: AppTextStyleSU.regular14(
                  AppColors.primaryText,
                  textHeight: 22 / 14,
                ),
                children: [
                  TextSpan(
                    text:
                        '${AppLocalizations.of(context).documentsPrivacyPolicy}\n',
                    style: AppTextStyleSU.semiBold14(
                      AppColors.primaryColor,
                      isUnderline: true,
                    ),

                    recognizer:
                        TapGestureRecognizer()
                          ..onTap = () {
                            // Implement navigation to Privacy Policy
                          },
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).documentsLearnMoreAbout,
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(context).documentsIdentityVerification,
                    style: AppTextStyleSU.semiBold14(
                      AppColors.primaryColor,
                      isUnderline: true,
                    ),
                    recognizer:
                        TapGestureRecognizer()
                          ..onTap = () {
                            // Implement navigation to Identity Verification
                          },
                  ),
                ],
              ),
            ),
          ),
          16.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: AppCommonButtonContainer(
              onPressed: () {
                print("${widget.frommainPage}");
                if(widget.frommainPage!=true){
                  print("${widget.frommainPage!=true}");
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                }

                Navigator.pop(context);
              },
              text: AppLocalizations.of(context).done,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          24.verticalSpace,
        ],
      ),
    );
  }
}

class _CardView extends StatelessWidget {
  final String? fileImagePath;
  final String? title;

  const _CardView({this.title, this.fileImagePath});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.width - 32.w,
      height: 230.h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: SizedBox(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [

              FlexibleImageWidget(
                imagePath: fileImagePath,
                fit: BoxFit.cover,
                height: 230.h,
                width: context.width - 32.w,
              ),
              ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(8.r),
                ),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    height: 46.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.primaryText.withAlpha(76),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(8.r),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.h,
                        vertical: 6.h,
                      ),
                      child: Row(
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.pdfIcon,
                            height: 16.h,
                            width: 16.w,
                          ),
                          8.horizontalSpace,
                          Text(
                            title ??
                                AppLocalizations.of(
                                  context,
                                ).documentsGovernmentIdFrontSide,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.textWhiteColor,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () {},
                            child: SvgIcon(
                              assetPath: ImagePath.downloadIconCircle,
                              height: 24.h,
                              width: 24.w,
                            ),
                          ),
                        ],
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
  }
}

extension on BuildContext {
  get width => MediaQuery.of(this).size.width;
}
