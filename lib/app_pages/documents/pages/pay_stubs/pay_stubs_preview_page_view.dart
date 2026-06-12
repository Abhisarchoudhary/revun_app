import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/government/government_image_editor_view.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_camera_view.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_capture_config.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../flexible_image_widget.dart';

class PayStubsPreviewPageView extends StatefulWidget {
  const PayStubsPreviewPageView({super.key});

  @override
  State<PayStubsPreviewPageView> createState() =>
      _PayStubsPreviewPageViewState();
}

class _PayStubsPreviewPageViewState extends State<PayStubsPreviewPageView> {
  void onDelete(PayStubsDocs payStubsDocs, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(context).payStubsDeleteConfirmTitle,
          subtitle: AppLocalizations.of(context).payStubsDeleteConfirmSubtitle,
          btn2Text: AppLocalizations.of(context).payStubsReplace,
          btn2Click: () {
            Navigator.pop(context); // Close the dialog first
            context.read<DocumentsCubit>().onOkayClickOfPayStubsPreview(
              context,
            );
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return DocumentCameraView(
                    config: DocumentCaptureConfig.payStub(
                      payStubsDocs,
                      index,
                    ),
                  );
                },
              ),
            );
          },
          btn1Text: AppLocalizations.of(context).payStubsDelete,
          btn1Click: () {
            context.read<DocumentsCubit>().deletePayStubs(
              context,
              payStubsDocs,
              index: index,
            );
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).payStubsTitle,
        leading: InkWell(
          onTap: () {
            context.read<DocumentsCubit>().onOkayClickOfPayStubsPreview(
              context,
            );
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
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          List<PayStubsDocs>? payStubsDocs = state.payStubsDocsList;
          int totalDocs = (payStubsDocs?.length ?? 0) * 3;
          int count = 0;
          // count using loop
          for (var doc in payStubsDocs ?? []) {
            if (doc.payStubs1 != null) count++;
            if (doc.payStubs2 != null) count++;
            if (doc.payStubs3 != null) count++;
          }
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                if (count < totalDocs)
                  Text(
                    "Required ${totalDocs - count} pay stubs",
                    style: AppTextStyleSU.regular14(
                      AppColors.errorColor,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                16.verticalSpace,

                Builder(
                  builder: (context) {
                    if (count == totalDocs) {
                      return SizedBox.shrink();
                    }

                    return InkWell(
                      onTap: () {
                        context.read<DocumentsCubit>().openPayStubsDialog(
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
                              "Add ${(count != 0) ? "additional " : ""}Pay Stubs",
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
                16.verticalSpace,
                Expanded(
                  child: ListView.separated(
                    separatorBuilder: (context, index) => 16.verticalSpace,
                    itemBuilder: (context, index) {
                      PayStubsDocs doc = payStubsDocs![index];
                      List<String?> payStubPaths = [
                        doc.payStubs1,
                        doc.payStubs2,
                        doc.payStubs3,
                      ];
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, subIndex) {
                          if (payStubPaths[subIndex] != null) {
                            return PayStubsDocWidget(
                              imagePath: payStubPaths[subIndex],
                              title: '${subIndex + 1}. ${doc.title}',
                              onDelete: () {
                                onDelete(doc, subIndex);
                              },
                              onDownload: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).payStubsUnderDevelopment,
                                    ),
                                  ),
                                );
                                // Handle download action
                              },
                            );
                          }
                          return SizedBox.shrink();
                        },
                        separatorBuilder:
                            (context, subIndex) => 16.verticalSpace,
                        itemCount: 3,
                      );
                    },
                    itemCount: payStubsDocs?.length ?? 0,
                  ),
                ),
                16.verticalSpace,
                Builder(
                  builder: (context) {
                    return AppCommonButtonContainer(
                      height: 50.h,
                      onPressed: () {
                        context
                            .read<DocumentsCubit>()
                            .onOkayClickOfPayStubsPreview(context);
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
          );
        },
      ),
    );
  }
}

class PayStubsDocWidget extends StatelessWidget {
  final String? imagePath;
  final String? title;
  final VoidCallback? onDelete;
  final VoidCallback? onDownload;

  const PayStubsDocWidget({
    super.key,
    this.imagePath,
    this.title,
    this.onDelete,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      height: context.height * 0.6,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightText, width: 1.5.w),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Image.file(
          //   File(imagePath!),
          //   fit: BoxFit.cover,
          //   width: context.width - 32.w,
          // ),
          FlexibleImageWidget(
            imagePath: imagePath,
            fit: BoxFit.cover,
            width: context.width - 32.w,
            // height: context.height * 0.6,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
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
                        InkWell(
                          onTap: onDownload,
                          child: SvgIcon(
                            assetPath: ImagePath.downloadIconCircle,
                            height: 24.h,
                            width: 24.w,
                          ),
                        ),
                        16.horizontalSpace,
                        InkWell(
                          onTap: onDelete,
                          child: SvgIcon(
                            assetPath: ImagePath.deleteIconCircle,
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
          ),
        ],
      ),
    );
  }
}

extension on BuildContext {
  get width => MediaQuery.of(this).size.width;

  get height => MediaQuery.of(this).size.height;
}
