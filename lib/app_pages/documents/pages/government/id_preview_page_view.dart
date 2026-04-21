import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/documents/pages/government/government_camera_view.dart';
import 'package:rypm_app/app_pages/documents/pages/government/government_id_view.dart';
import 'package:rypm_app/app_pages/documents/pages/government/government_image_editor_view.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/delete_dialog.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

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
          title: "Are you sure you want\nto delete this item?",
          subtitle:
              "If deleted, it will be permanently removed from the system. You can choose to replace it instead.",
          btn2Text: "Replace",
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
          btn1Text: "Delete",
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
            title: "Government ID",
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
                  title: "Government ID (FRONT SIDE)",
                  onDownload: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Under development')),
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
                  "Back Side",
                  style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                ),
                16.verticalSpace,
                IdWidget(
                  documentSide: DocumentSide.back,
                  imagePath:
                      widget.documentType == GovernmentDocumentType.canadianId
                          ? state.governmentIds?.canadianIdBack
                          : state.governmentIds?.secondaryIdBack,
                  title: "Government ID (Back side)",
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
                    text: 'Your info is handled according to our ',
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryText,
                      textHeight: 22 / 14,
                    ),

                    children: [
                      TextSpan(
                        text: 'Privacy Policy.\n',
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
                      TextSpan(text: 'learn more about '),
                      TextSpan(
                        text: 'Identity Verification.',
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
                      text: "Continue",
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
                documentSide == DocumentSide.front ? "Front side" : "Back side",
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
                        "Upload or scan Government ID",
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Text(
                        "PDF, JPEG or PNG only",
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
                                  "Replace",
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
                                "Download",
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
