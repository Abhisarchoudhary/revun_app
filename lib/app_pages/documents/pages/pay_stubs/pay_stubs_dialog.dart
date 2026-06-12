import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../documents_view.dart';
import '../flexible_image_widget.dart';

class PayStubSingleDialog extends StatelessWidget {
  final int payStubsIndex;
  final int payStubNumber; // 0, 1, or 2 for payStubs1, payStubs2, payStubs3

  const PayStubSingleDialog({
    super.key,
    required this.payStubsIndex,
    required this.payStubNumber,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: BlocBuilder<DocumentsCubit, DocumentsState>(
                builder: (context, state) {
                  final payStubsDocs = state.payStubsDocsList?[payStubsIndex];
                  if (payStubsDocs == null) {
                    return Center(
                      child: Text(
                        AppLocalizations.of(context).payStubsNoDocumentFound,
                      ),
                    );
                  }

                  // Get the specific pay stub document based on payStubNumber
                  String? documentUrl;
                  switch (payStubNumber) {
                    case 0:
                      documentUrl = payStubsDocs.payStubs1;
                      break;
                    case 1:
                      documentUrl = payStubsDocs.payStubs2;
                      break;
                    case 2:
                      documentUrl = payStubsDocs.payStubs3;
                      break;
                  }

                  final bool hasDocument =
                      documentUrl != null && documentUrl.isNotEmpty;
                  final String title =
                      "${payStubNumber + 1}. ${payStubsDocs.title ?? 'Pay Stub'}";

                  return Material(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Spacer(),
                            SizedBox(
                              width: 24.w,
                              height: 24.h,
                              child: InkWell(
                                child: SvgIcon(
                                  assetPath: ImagePath.closeSVGIcon,
                                ),
                                onTap: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                          ],
                        ),
                        20.verticalSpace,
                        _PayStubDocCard(
                          title: title,
                          hasDocument: hasDocument,
                          documentUrl: documentUrl,
                          payStubsDocs: payStubsDocs,
                          payStubNumber: payStubNumber,
                          onReplace: () {
                            Navigator.pop(context);
                            context
                                .read<DocumentsCubit>()
                                .openPayStubsCameraView(
                                  context,
                                  payStubsDocs,
                                  payStubNumber,
                                );
                          },
                          onDownload: () {
                            if (documentUrl != null && documentUrl.isNotEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).payStubsFeatureUnderDevelopment,
                                  ),
                                  backgroundColor: AppColors.primaryColor,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PayStubDocCard extends StatelessWidget {
  final String title;
  final bool hasDocument;
  final String? documentUrl;
  final PayStubsDocs payStubsDocs;
  final int payStubNumber;
  final VoidCallback onReplace;
  final VoidCallback onDownload;

  const _PayStubDocCard({
    required this.title,
    required this.hasDocument,
    required this.documentUrl,
    required this.payStubsDocs,
    required this.payStubNumber,
    required this.onReplace,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        hasDocument
            ? _buildDocumentPreview(context)
            : _buildUploadPlaceholder(context),
        16.verticalSpace,

        // Replace and Download buttons
        Row(
          children: [
            Expanded(
              child: AbsorbPointer(
                absorbing: !hasDocument,
                child: Opacity(
                  opacity: hasDocument ? 1.0 : 0.5,
                  child: AppCommonButtonContainer(
                    height: 50.h,
                    onPressed: onReplace,
                    text: AppLocalizations.of(context).payStubsReplace,
                    borderRadius: BorderRadius.circular(16.r),
                    backgroundColor: Colors.transparent,
                    textColor:
                        hasDocument
                            ? AppColors.primaryColor
                            : Color(0xFFB0B0B0),
                    borderColor:
                        hasDocument
                            ? AppColors.primaryColor
                            : Color(0xFFE8E9EB),
                    borderWidth: 1.5,
                    fontStyle: AppTextStyleSU.semiBold14(
                      hasDocument ? AppColors.primaryColor : Color(0xFFB0B0B0),
                    ),
                  ),
                ),
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: AbsorbPointer(
                absorbing: !hasDocument,
                child: Opacity(
                  opacity: hasDocument ? 1.0 : 0.5,
                  child: AppCommonButtonContainer(
                    height: 50.h,
                    onPressed: onDownload,
                    text: AppLocalizations.of(context).payStubsDownload,
                    borderRadius: BorderRadius.circular(16.r),
                    backgroundColor:
                        hasDocument
                            ? AppColors.primaryColor
                            : Color(0xFFF3F4F6),
                    textColor:
                        hasDocument
                            ? AppColors.textWhiteColor
                            : Color(0xFFB0B0B0),
                    fontStyle: AppTextStyleSU.semiBold14(
                      hasDocument
                          ? AppColors.textWhiteColor
                          : Color(0xFFB0B0B0),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUploadPlaceholder(BuildContext context) {
    return InkWell(
      onTap: () {
        onReplace();
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 230.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.disableButtonColor, width: 1.5),
        ),
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyleSU.semiBold14(AppColors.primaryText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
                  assetPath: ImagePath.uploadFrontIcon,
                  height: 32.h,
                  width: 43.w,
                ),
                10.horizontalSpace,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).payStubsUploadPayStub,
                      style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(context).payStubsFileTypeHint,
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

  Widget _buildDocumentPreview(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: SizedBox(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            FlexibleImageWidget(
              imagePath: documentUrl!,
              fit: BoxFit.cover,
              height: 480.h,
              width: context.width - 32.w,
            ),
            ClipRRect(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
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
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.textWhiteColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _onDelete(payStubsDocs, payStubNumber, context);
                          },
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
          ],
        ),
      ),
    );
  }

  void _onDelete(
    PayStubsDocs payStubsDocs,
    int payStubNumber,
    BuildContext context,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(context).payStubsDeleteItemTitle,
          subtitle:
              AppLocalizations.of(context).payStubsDeleteItemSubtitle,
          btn2Text: AppLocalizations.of(context).payStubsReplace,
          btn2Click: () {
            Navigator.pop(dialogContext); // Close delete dialog
            Navigator.pop(context); // Close the pay stub dialog
            context.read<DocumentsCubit>().openPayStubsCameraView(
              context,
              payStubsDocs,
              payStubNumber,
            );
          },
          btn1Text: AppLocalizations.of(context).payStubsDelete,
          btn1Click: () {
            Navigator.pop(dialogContext); // Close delete dialog
            context.read<DocumentsCubit>().deletePayStubs(
              context,
              payStubsDocs,
              index: payStubNumber,
            );
          },
        );
      },
    );
  }
}

extension on BuildContext {
  get width => MediaQuery.of(this).size.width;
}
