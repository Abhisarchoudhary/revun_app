import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/government/government_camera_view.dart';
import 'package:revun/app_pages/documents/pages/government/government_id_view.dart';
import 'package:revun/app_pages/documents/pages/government/government_image_editor_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../flexible_image_widget.dart';

class IdPreviewPageView extends StatefulWidget {
  const IdPreviewPageView({super.key, required this.documentType});
  final GovernmentDocumentType documentType;

  @override
  State<IdPreviewPageView> createState() => _IdPreviewPageViewState();
}

class _IdPreviewPageViewState extends State<IdPreviewPageView> {
  void onDelete(DocumentSide documentSide) {
    showDialog(
      context: context,
      builder: (context) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(context).documentsDeleteItemTitle,
          subtitle: AppLocalizations.of(context).documentsDeleteItemSubtitle,
          btn2Text: AppLocalizations.of(context).documentsReplace,
          btn2Click: () {
            Navigator.pop(context);
            Navigator.pop(context);
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return GovernmentIdCameraView(
                    documentSide: documentSide,
                    documentType: widget.documentType,
                  );
                },
              ),
            );
          },
          btn1Text: AppLocalizations.of(context).documentsDelete,
          btn1Click: () {
            Navigator.pop(context);
            context.read<DocumentsCubit>().deleteGovernmentId(
              context,
              documentSide,
              documentType: widget.documentType,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DocumentsCubit, DocumentsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).documentsGovernmentId,
            leading: InkWell(
              onTap: () {
                if (state.governmentIds?.canadianIdFront != null ||
                    state.governmentIds?.canadianIdBack != null) {
                  Navigator.pop(context);

                  Navigator.pop(context);
                  Navigator.pop(context);
                } else {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return GovernmentIdCameraView(
                          documentSide: DocumentSide.front,
                          documentType: GovernmentDocumentType.canadianId,
                        );
                      },
                    ),
                  );
                }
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
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                Row(
                  children: [
                    Text(
                      widget.documentType.name,
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                    8.horizontalSpace,
                    InkWell(
                      onTap: () {
                        context.read<DocumentsCubit>().openIDInfo(
                          context,
                          documentType: widget.documentType,
                        );
                      },
                      child: SvgIcon(
                        assetPath: ImagePath.infoIcon,
                        height: 16.h,
                        width: 16.w,
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                IdWidget(
                  documentSide: DocumentSide.front,
                  imagePath:
                      widget.documentType == GovernmentDocumentType.canadianId
                          ? state.governmentIds?.canadianIdFront
                          : state.governmentIds?.secondaryIdFront,
                  title: AppLocalizations.of(context).documentsGovernmentIdFront,
                  onDownload: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context).documentsUnderDevelopment,
                        ),
                      ),
                    );
                    // Implement download functionality
                  },
                  onReplace: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return GovernmentIdCameraView(
                            documentSide: DocumentSide.front,
                            documentType: widget.documentType,
                          );
                        },
                      ),
                    );
                  },
                  onUpload: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return GovernmentIdCameraView(
                            documentSide: DocumentSide.front,
                            documentType: widget.documentType,
                          );
                        },
                      ),
                    );
                  },
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).documentsBackSide,
                  style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                ),
                16.verticalSpace,
                IdWidget(
                  documentSide: DocumentSide.back,
                  imagePath:
                      widget.documentType == GovernmentDocumentType.canadianId
                          ? state.governmentIds?.canadianIdBack
                          : state.governmentIds?.secondaryIdBack,
                  title: AppLocalizations.of(context).documentsGovernmentIdBack,
                  onDownload: () {
                    // Implement download functionality
                  },
                  onReplace: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return GovernmentIdCameraView(
                            documentSide: DocumentSide.back,
                            documentType: widget.documentType,
                          );
                        },
                      ),
                    );
                  },
                  onUpload: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return GovernmentIdCameraView(
                            documentSide: DocumentSide.back,
                            documentType: widget.documentType,
                          );
                        },
                      ),
                    );
                  },
                ),

                const Spacer(),
                RichText(
                  text: TextSpan(
                    text:
                        AppLocalizations.of(context).documentsInfoHandledPrefix,
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryText,
                      textHeight: 22 / 14,
                    ),

                    children: [
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).documentsPrivacyPolicyLink,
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
                        text:
                            AppLocalizations.of(context).documentsLearnMoreAbout,
                      ),
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).documentsIdentityVerificationLink,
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
                16.verticalSpace,
                BlocBuilder<DocumentsCubit, DocumentsState>(
                  builder: (context, state) {
                    bool isDisabled() {
                      if (widget.documentType ==
                          GovernmentDocumentType.canadianId) {
                        return state.governmentIds?.canadianIdFront == null ||
                            state.governmentIds?.canadianIdBack == null;
                      } else if (widget.documentType ==
                          GovernmentDocumentType.secondaryId) {
                        return state.governmentIds?.secondaryIdFront == null ||
                            state.governmentIds?.secondaryIdBack == null;
                      }
                      return state.governmentIds?.canadianIdFront == null ||
                          state.governmentIds?.canadianIdBack == null;
                    }

                    return AppCommonButtonContainer(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return GovernmentIdView();
                            },
                          ),
                        );
                      },
                      isDisabled: isDisabled(),
                      text: AppLocalizations.of(context).continueButton,
                      borderRadius: BorderRadius.circular(16.r),
                    );
                  },
                ),
                24.verticalSpace,
              ],
            ),
          ),
        );
      },
    );
  }
}

class IdWidget extends StatelessWidget {
  final String? imagePath;
  final String? title;
  final VoidCallback? onDelete;
  final VoidCallback? onReplace;
  final VoidCallback? onDownload;
  final VoidCallback? onUpload;
  final DocumentSide documentSide;

  const IdWidget({
    super.key,
    this.imagePath,
    this.title,
    this.onDelete,
    this.onReplace,
    this.onDownload,
    this.onUpload,
    required this.documentSide,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return InkWell(
        onTap: onUpload,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          height: 230.h,
          width: context.width - 32.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.disableButtonColor, width: 1.5),
          ),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                documentSide == DocumentSide.front
                    ? AppLocalizations.of(context).documentsFrontSide
                    : AppLocalizations.of(context).documentsBackSide,
                style: AppTextStyleSU.semiBold14(AppColors.primaryText),
              ),
              40.verticalSpace,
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
                    assetPath:
                        documentSide == DocumentSide.front
                            ? ImagePath.uploadFrontIcon
                            : ImagePath.uploadBackIcon,
                    height: 32.h,
                    width: 43.w,
                  ),
                  10.horizontalSpace,
                  Column(
                    children: [
                      Text(
                        AppLocalizations.of(context).documentsUploadOrScanId,
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(context).documentsFileFormatsHint,
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: SizedBox(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Image.file(
            //   File(imagePath!),
            //   fit: BoxFit.cover,
            //   height: 230.h,
            //   width: context.width - 32.w,
            // ),
            FlexibleImageWidget(
              imagePath: imagePath,
              fit: BoxFit.cover,
              height: 230.h,
              width: context.width - 32.w,
            ),
            ClipRRect(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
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
                          title ?? '',
                          style: AppTextStyleSU.semiBold14(
                            AppColors.textWhiteColor,
                          ),
                        ),
                        const Spacer(),
                        if (onReplace != null)
                          InkWell(
                            onTap: onReplace,
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.replaceIcon,
                                  height: 16.h,
                                  width: 16.w,
                                ),
                                4.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).documentsReplace,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (onReplace != null) 16.horizontalSpace,
                        InkWell(
                          onTap: onDownload,
                          child: Row(
                            children: [
                              SvgIcon(
                                assetPath: ImagePath.downloadIconCircle,
                                height: 16.h,
                                width: 16.w,
                              ),
                              4.horizontalSpace,
                              Text(
                                AppLocalizations.of(context).documentsDownload,
                                style: AppTextStyleSU.regular14(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                            ],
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
    );
  }
}

extension on BuildContext {
  get width => MediaQuery.of(this).size.width;
}
