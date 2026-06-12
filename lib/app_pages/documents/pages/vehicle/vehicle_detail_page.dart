import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/common_widget/custom_confirmation_dialog.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/storage.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:share_plus/share_plus.dart';

import '../flexible_image_widget.dart';

class VehicleDetailPage extends StatelessWidget {
  final int vehicleIndex;

  const VehicleDetailPage({super.key, required this.vehicleIndex});

  void _handleReplaceTap(BuildContext context, VehicleDocs vehicle) {
    showDialog(
      context: context,
      builder:
          (context) => CustomConfirmDialog(
            title: AppLocalizations.of(context).vehicleReplaceItemTitle,
            description: AppLocalizations.of(context).vehicleReplaceItemMessage,
            confirmText: AppLocalizations.of(context).vehicleReplace,
            onConfirm: () {
              Navigator.pop(context);
              context.read<DocumentsCubit>().onClickVehicleDocUploadIcon(
                context,
                vehicle,
              );
            },
            cancelText: AppLocalizations.of(context).cancel,
            onCancel: () => Navigator.pop(context),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: SvgPicture.asset(
              ImagePath.backThemeIcon,
              height: 40.h,
              width: 40.w,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context).vehicleOwnershipTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final vehicle = state.vehicleDocsList?[vehicleIndex];
          if (vehicle == null) {
            return Center(
              child: Text(
                AppLocalizations.of(context).vehicleNoDocumentFound,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            );
          }

          final String? documentUrl = vehicle.vehicleDoc;
          final bool hasDocument =
              documentUrl != null && documentUrl.isNotEmpty;
          final String title =
              "${vehicle.make ?? 'Vehicle'} - ${vehicle.numberPlate ?? ''}";

          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              20.verticalSpace,
              // Padding(
              //   padding: EdgeInsets.only(bottom: 16.h),
              //   child: Text(
              //     title,
              //     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              //   ),
              // ),
              10.verticalSpace,
              _VehicleSection(
                title: title,
                hasDocument: hasDocument,
                documentUrl: documentUrl,
                vehicle: vehicle,
                onUpload: () {
                  context.read<DocumentsCubit>().onClickVehicleDocUploadIcon(
                    context,
                    vehicle,
                  );
                },
                onReplace: () => _handleReplaceTap(context, vehicle),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VehicleSection extends StatelessWidget {
  final String title;
  final bool hasDocument;
  final String? documentUrl;
  final VehicleDocs vehicle;
  final VoidCallback onUpload;
  final VoidCallback onReplace;

  const _VehicleSection({
    required this.title,
    required this.hasDocument,
    required this.documentUrl,
    required this.vehicle,
    required this.onUpload,
    required this.onReplace,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        hasDocument
            ? _buildDocumentPreview(context, title)
            : _buildUploadPlaceholder(context, title),

        if (hasDocument) ...[
          20.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: onReplace,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.replaceIcon2,
                          height: 20.h,
                          width: 20.w,
                          color: AppColors.primaryColor,
                        ),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).vehicleReplace,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _DownloadVehicleDocButton(documentPath: documentUrl),
              ],
            ),
          ),
          5.verticalSpace,
        ],
      ],
    );
  }

  Widget _buildUploadPlaceholder(BuildContext context, String title) {
    return Column(
      children: [
        GestureDetector(
          onTap: onUpload,
          child: Container(
            width: 321.w,
            height: 204.h,
            decoration: BoxDecoration(
              color: AppColors.fieldBorderColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            ),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  title,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),

                24.verticalSpace,

                // Document icon with pen/pencil (blue)
                Center(
                  child: SvgIcon(
                    assetPath: ImagePath.uploadIcon3,
                    height: 42.h,
                    width: 36.w,
                    color: AppColors.primaryColor,
                  ),
                ),

                16.verticalSpace,

                // Upload or scan text
                Center(
                  child: Text(
                    AppLocalizations.of(context).vehicleUploadOrScanLetter,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                ),

                12.verticalSpace,

                // PDF, JPEG or PNG only text
                Center(
                  child: Text(
                    AppLocalizations.of(context).vehicleFileTypesAllowed,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                ),

                24.verticalSpace,
              ],
            ),
          ),
        ),
        30.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Replace text with icon (disabled)
              InkWell(
                onTap: null,
                borderRadius: BorderRadius.circular(8.r),
                child: Opacity(
                  opacity: 0.5,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.replaceIcon2,
                          height: 20.h,
                          width: 20.w,
                          color: AppColors.lightText,
                        ),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).vehicleReplace,
                          style: AppTextStyleSU.regular18(AppColors.lightText),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Upload text with icon
              InkWell(
                onTap: onUpload,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        ImagePath.downloadIcon,
                        height: 24.h,
                        width: 24.w,
                        colorFilter: ColorFilter.mode(
                          AppColors.newPrimaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      12.horizontalSpace,
                      Text(
                        AppLocalizations.of(context).vehicleUpload,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        24.verticalSpace,
      ],
    );
  }

  bool get _isPdf {
    final url = documentUrl;
    if (url == null || url.isEmpty) return false;
    return url.toLowerCase().split('?').first.endsWith('.pdf');
  }

  /// PDF file name from the document URL.
  String get _pdfFileName {
    final raw = (documentUrl ?? '').split('/').last.split('?').first;
    try {
      return Uri.decodeComponent(raw);
    } catch (_) {
      return raw;
    }
  }

  /// Renders the uploaded document: an image via [FlexibleImageWidget], or the
  /// actual PDF page via [SfPdfViewer] when the document is a PDF.
  Widget _buildPreviewContent() {
    if (!_isPdf) {
      return FlexibleImageWidget(imagePath: documentUrl, fit: BoxFit.cover);
    }

    final url = documentUrl!;
    final isNetwork = url.startsWith('http');

    // SfPdfViewer is interactive; AbsorbPointer lets the outer "replace"
    // GestureDetector still receive taps on the preview.
    // Transform.scale overscans the viewer so the page-card's light frame
    // falls outside the rounded box instead of showing as white at corners.
    return AbsorbPointer(
      child: Transform.scale(
        scale: 1.06,
        child:
            isNetwork
                ? SfPdfViewer.network(
                  url,
                  pageSpacing: 0,
                  canShowScrollHead: false,
                  canShowScrollStatus: false,
                  canShowPaginationDialog: false,
                )
                : SfPdfViewer.file(
                  File(url),
                  pageSpacing: 0,
                  canShowScrollHead: false,
                  canShowScrollStatus: false,
                  canShowPaginationDialog: false,
                ),
      ),
    );
  }

  /// Opens the uploaded document full-screen — a PDF viewer for PDFs,
  /// a zoomable PhotoView for images.
  void _openFullscreenPreview(BuildContext context) {
    final url = documentUrl;
    if (url == null || url.isEmpty) return;
    final isNetwork = url.startsWith('http');

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              Positioned.fill(
                child:
                    _isPdf
                        ? SfPdfViewerTheme(
                          data: const SfPdfViewerThemeData(
                            backgroundColor: Colors.black,
                          ),
                          child:
                              isNetwork
                                  ? SfPdfViewer.network(url)
                                  : SfPdfViewer.file(File(url)),
                        )
                        : PhotoView(
                          imageProvider:
                              isNetwork
                                  ? NetworkImage(url) as ImageProvider
                                  : FileImage(File(url)),
                          backgroundDecoration: const BoxDecoration(
                            color: Colors.black,
                          ),
                          minScale: PhotoViewComputedScale.contained,
                          maxScale: PhotoViewComputedScale.covered * 3,
                        ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8.h,
                right: 8.w,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 24.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDocumentPreview(BuildContext context, String title) {
    return Container(
      height: 204.h,
      width: 321.w,
      decoration: BoxDecoration(
        color: AppColors.textWhiteColor,
        borderRadius: BorderRadius.circular(15.r),
      ),
      // Border drawn in front so the overscanned PDF cannot paint over it.
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: AppColors.activeBorderColor, width: 1.w),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: Stack(
          children: [
            // Image or PDF page
            Positioned.fill(child: _buildPreviewContent()),
            // Bottom blur + text
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 46.h,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    alignment: Alignment.center,
                    color: Colors.black.withOpacity(0.3),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Text(
                          // Show the PDF file name for PDFs, the
                          // vehicle title otherwise.
                          _isPdf ? _pdfFileName : title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Expand icon to open the document full-screen.
            Positioned(
              top: 8.h,
              right: 8.w,
              child: InkWell(
                onTap: () => _openFullscreenPreview(context),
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
          ],
        ),
      ),
    );
  }

  // Widget _buildUploadPlaceholder(BuildContext context, String title) {
  //   return Column(
  //     children: [
  //       GestureDetector(
  //         onTap: onUpload,
  //         child: Container(
  //           width: 321.w,
  //           height: 204.h,
  //           decoration: BoxDecoration(
  //             color: AppColors.fieldBorderColor,
  //             borderRadius: BorderRadius.circular(16.r),
  //             border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
  //           ),
  //           padding: EdgeInsets.all(16.w),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               // Title
  //               Text(
  //                 title,
  //                 style: AppTextStyleSU.semiBold16(AppColors.primaryText),
  //               ),

  //               24.verticalSpace,

  //               // Document icon with pen/pencil (blue)
  //               Center(
  //                 child: SvgIcon(
  //                   assetPath: ImagePath.uploadIcon3,
  //                   height: 42.h,
  //                   width: 36.w,
  //                   color: AppColors.primaryColor,
  //                 ),
  //               ),

  //               16.verticalSpace,

  //               // Upload or scan text
  //               Center(
  //                 child: Text(
  //                   "Upload or scan verification letter",
  //                   style: AppTextStyleSU.semiBold16(AppColors.primaryText),
  //                   textAlign: TextAlign.center,
  //                 ),
  //               ),

  //               12.verticalSpace,

  //               // PDF, JPEG or PNG only text
  //               Center(
  //                 child: Text(
  //                   "PDF, JPEG or PNG only",
  //                   style: AppTextStyleSU.regular16(AppColors.primaryText),
  //                   textAlign: TextAlign.center,
  //                 ),
  //               ),

  //               24.verticalSpace,
  //             ],
  //           ),
  //         ),
  //       ),
  //       30.verticalSpace,
  //       Padding(
  //         padding: EdgeInsets.symmetric(horizontal: 24.w),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             // Replace text with icon (disabled)
  //             InkWell(
  //               onTap: null,
  //               borderRadius: BorderRadius.circular(8.r),
  //               child: Opacity(
  //                 opacity: 0.5,
  //                 child: Padding(
  //                   padding: EdgeInsets.symmetric(
  //                     horizontal: 12.w,
  //                     vertical: 8.h,
  //                   ),
  //                   child: Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: [
  //                       SvgIcon(
  //                         assetPath: ImagePath.replaceIcon2,
  //                         height: 20.h,
  //                         width: 20.w,
  //                         color: AppColors.lightText,
  //                       ),
  //                       8.horizontalSpace,
  //                       Text(
  //                         "Replace",
  //                         style: AppTextStyleSU.regular18(AppColors.lightText),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),

  //             // Upload text with icon
  //             InkWell(
  //               onTap: onUpload,
  //               borderRadius: BorderRadius.circular(8.r),
  //               child: Padding(
  //                 padding: EdgeInsets.symmetric(
  //                   horizontal: 12.w,
  //                   vertical: 8.h,
  //                 ),
  //                 child: Row(
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     SvgPicture.asset(
  //                       ImagePath.downloadIcon,
  //                       height: 24.h,
  //                       width: 24.w,
  //                       colorFilter: ColorFilter.mode(
  //                         AppColors.newPrimaryColor,
  //                         BlendMode.srcIn,
  //                       ),
  //                     ),
  //                     12.horizontalSpace,
  //                     Text(
  //                       "Upload",
  //                       style: AppTextStyleSU.semiBold18(
  //                         AppColors.newPrimaryColor,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       24.verticalSpace,
  //     ],
  //   );
  // }

  // // Widget _buildUploadPlaceholder(BuildContext context) {
  // //   return Column(
  // //     children: [
  // //       GestureDetector(
  // //         onTap: onUpload,
  // //         child: Container(
  // //           width: double.infinity,
  // //           decoration: BoxDecoration(
  // //             color: Colors.white,
  // //             borderRadius: BorderRadius.circular(16.r),
  // //             border: Border.all(color: AppColors.disableButtonColor, width: 1.5),
  // //           ),
  // //           padding: EdgeInsets.all(16.w),
  // //           child: Column(
  // //             crossAxisAlignment: CrossAxisAlignment.start,
  // //             children: [
  // //               Text(
  // //                 title,
  // //                 style: AppTextStyleSU.semiBold16(AppColors.primaryText),
  // //                 maxLines: 1,
  // //                 overflow: TextOverflow.ellipsis,
  // //               ),
  // //               40.verticalSpace,
  // //               Align(
  // //                 alignment: Alignment.center,
  // //                 child: Container(
  // //                   height: 40.h,
  // //                   width: 40.w,
  // //                   padding: EdgeInsets.all(8.h),
  // //                   decoration: BoxDecoration(
  // //                     shape: BoxShape.circle,
  // //                     color: AppColors.primaryColor,
  // //                   ),
  // //                   child: SvgIcon(assetPath: ImagePath.cloudUploadIcon),
  // //                 ),
  // //               ),
  // //               16.verticalSpace,
  // //               Row(
  // //                 mainAxisAlignment: MainAxisAlignment.center,
  // //                 children: [
  // //                   SvgIcon(
  // //                     assetPath: ImagePath.uploadFrontIcon,
  // //                     height: 32.h,
  // //                     width: 43.w,
  // //                   ),
  // //                   10.horizontalSpace,
  // //                   Column(
  // //                     crossAxisAlignment: CrossAxisAlignment.start,
  // //                     children: [
  // //                       Text(
  // //                         "Upload Vehicle Ownership",
  // //                         style: AppTextStyleSU.semiBold14(AppColors.primaryText),
  // //                       ),
  // //                       8.verticalSpace,
  // //                       Text(
  // //                         "PDF, JPEG or PNG only",
  // //                         style: AppTextStyleSU.regular14(AppColors.primaryText),
  // //                       ),
  // //                     ],
  // //                   ),
  // //                 ],
  // //               ),
  // //               24.verticalSpace,
  // //             ],
  // //           ),
  // //         ),
  // //       ),
  // //       30.verticalSpace,
  // //       Padding(
  // //         padding: EdgeInsets.symmetric(horizontal: 24.w),
  // //         child: Row(
  // //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  // //           children: [
  // //             InkWell(
  // //               onTap: onReplace,
  // //               borderRadius: BorderRadius.circular(8.r),
  // //               child: Padding(
  // //                 padding: EdgeInsets.symmetric(
  // //                   horizontal: 12.w,
  // //                   vertical: 8.h,
  // //                 ),
  // //                 child: Row(
  // //                   mainAxisSize: MainAxisSize.min,
  // //                   children: [
  // //                     SvgIcon(
  // //                       assetPath: ImagePath.replaceIcon2,
  // //                       height: 20.h,
  // //                       width: 20.w,
  // //                       color: AppColors.lightText,
  // //                     ),
  // //                     8.horizontalSpace,
  // //                     Text(
  // //                       "Replace",
  // //                       style: AppTextStyleSU.regular18(AppColors.lightText),
  // //                     ),
  // //                   ],
  // //                 ),
  // //               ),
  // //             ),
  // //             InkWell(
  // //               onTap: onUpload,
  // //               borderRadius: BorderRadius.circular(8.r),
  // //               child: Padding(
  // //                 padding: EdgeInsets.symmetric(
  // //                   horizontal: 12.w,
  // //                   vertical: 8.h,
  // //                 ),
  // //                 child: Row(
  // //                   mainAxisSize: MainAxisSize.min,
  // //                   children: [
  // //                     SvgPicture.asset(
  // //                       ImagePath.uploadIcon2,
  // //                       height: 20.h,
  // //                       width: 20.w,
  // //                       colorFilter: ColorFilter.mode(
  // //                         AppColors.newPrimaryColor,
  // //                         BlendMode.srcIn,
  // //                       ),
  // //                     ),
  // //                     8.horizontalSpace,
  // //                     Text(
  // //                       "Upload",
  // //                       style: AppTextStyleSU.semiBold18(
  // //                         AppColors.newPrimaryColor,
  // //                       ),
  // //                     ),
  // //                   ],
  // //                 ),
  // //               ),
  // //             ),
  // //           ],
  // //         ),
  // //       ),
  // //       24.verticalSpace,
  // //     ],
  // //   );
  // // }

  // Widget _buildDocumentPreview(BuildContext context) {
  //   return ClipRRect(
  //     borderRadius: BorderRadius.circular(16.r),
  //     child: SizedBox(
  //       child: Stack(
  //         alignment: Alignment.bottomCenter,
  //         children: [
  //           FlexibleImageWidget(
  //             imagePath: documentUrl!,
  //             fit: BoxFit.cover,
  //             height: 480.h,
  //             width: MediaQuery.of(context).size.width - 32.w,
  //           ),
  //           Positioned(
  //             top: 8.h,
  //             right: 8.w,
  //             child: InkWell(
  //               onTap: () {
  //                 showDialog(
  //                   context: context,
  //                   barrierColor: Colors.black87,
  //                   builder:
  //                       (ctx) => Dialog(
  //                         backgroundColor: Colors.transparent,
  //                         insetPadding: EdgeInsets.zero,
  //                         child: Stack(
  //                           children: [
  //                             Center(
  //                               child: FlexibleImageWidget(
  //                                 imagePath: documentUrl!,
  //                                 fit: BoxFit.contain,
  //                                 width: MediaQuery.of(ctx).size.width,
  //                               ),
  //                             ),
  //                             Positioned(
  //                               top: MediaQuery.of(ctx).padding.top + 8.h,
  //                               right: 8.w,
  //                               child: IconButton(
  //                                 icon: Icon(
  //                                   Icons.close,
  //                                   color: Colors.white,
  //                                   size: 28.sp,
  //                                 ),
  //                                 onPressed: () => Navigator.of(ctx).pop(),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                 );
  //               },
  //               child: Container(
  //                 padding: EdgeInsets.all(8.w),
  //                 child: SvgIcon(
  //                   assetPath: ImagePath.expanded1,
  //                   height: 20.h,
  //                   width: 20.w,
  //                 ),
  //               ),
  //             ),
  //           ),
  //           ClipRRect(
  //             borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
  //             child: BackdropFilter(
  //               filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
  //               child: Container(
  //                 height: 46.h,
  //                 width: double.infinity,
  //                 decoration: BoxDecoration(
  //                   color: AppColors.primaryText.withAlpha(76),
  //                   borderRadius: BorderRadius.vertical(
  //                     bottom: Radius.circular(8.r),
  //                   ),
  //                 ),
  //                 child: Padding(
  //                   padding: EdgeInsets.symmetric(
  //                     horizontal: 16.h,
  //                     vertical: 6.h,
  //                   ),
  //                   child: Row(
  //                     children: [
  //                       Expanded(
  //                         child: Text(
  //                           title,
  //                           style: AppTextStyleSU.semiBold14(
  //                             AppColors.textWhiteColor,
  //                           ),
  //                           maxLines: 1,
  //                           overflow: TextOverflow.ellipsis,
  //                         ),
  //                       ),
  //                       InkWell(
  //                         onTap: () => _onDelete(context),
  //                         child: SvgIcon(
  //                           assetPath: ImagePath.deleteIconCircle,
  //                           height: 24.h,
  //                           width: 24.w,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  void _onDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(context).vehicleDeleteConfirmTitle,
          subtitle: AppLocalizations.of(context).vehicleDeleteConfirmSubtitle,
          btn2Text: AppLocalizations.of(context).vehicleReplace,
          btn2Click: () {
            Navigator.pop(dialogContext);
            onReplace();
          },
          btn1Text: AppLocalizations.of(context).vehicleDelete,
          btn1Click: () {
            Navigator.pop(dialogContext);
            context.read<DocumentsCubit>().deleteVehicleDocs(context, vehicle);
          },
        );
      },
    );
  }
}

class _DownloadVehicleDocButton extends StatefulWidget {
  final String? documentPath;

  const _DownloadVehicleDocButton({this.documentPath});

  bool get hasSource => documentPath != null && documentPath!.isNotEmpty;

  @override
  State<_DownloadVehicleDocButton> createState() =>
      _DownloadVehicleDocButtonState();
}

class _DownloadVehicleDocButtonState extends State<_DownloadVehicleDocButton> {
  static final Dio _dio = Dio();
  bool _isDownloading = false;

  Future<void> _handleDownload() async {
    if (_isDownloading || !widget.hasSource) return;
    setState(() => _isDownloading = true);

    String? filePath;
    bool deleteTempFile = false;
    final isRemoteUrl =
        widget.documentPath != null && widget.documentPath!.startsWith('http');

    try {
      if (isRemoteUrl) {
        filePath = await _downloadRemote(widget.documentPath!);
        deleteTempFile = true;
      } else {
        filePath = widget.documentPath;
        if (!await File(filePath!).exists()) {
          throw Exception('Document file not found');
        }
      }

      if (filePath == null || filePath.isEmpty) {
        throw Exception('Document not available');
      }

      final ext = filePath.toLowerCase().split('.').last;
      if (ext == 'pdf') {
        await Share.shareXFiles([
          XFile(filePath),
        ], text: AppLocalizations.of(context).vehicleShareDocumentText);
        ShowAppMessage.showToast(
          AppLocalizations.of(context).vehiclePdfSharedSuccess,
          type: ToastType.success,
        );
      } else {
        final saved = await DeviceStorage.saveDocumentToGallery(filePath);
        ShowAppMessage.showToast(
          saved
              ? AppLocalizations.of(context).vehicleImageSavedToPhotos
              : AppLocalizations.of(context).vehicleImageSaveFailed,
          type: saved ? ToastType.success : ToastType.error,
        );
      }
    } catch (e) {
      log('❌ Error: $e');
      ShowAppMessage.showToast(
        "Failed to download: ${e.toString()}",
        type: ToastType.error,
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
      if (deleteTempFile && filePath != null) {
        try {
          final f = File(filePath);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }
  }

  Future<String> _downloadRemote(String url) async {
    final tempDir = await getTemporaryDirectory();
    final urlLower = url.toLowerCase();
    String ext = 'pdf';
    if (urlLower.contains('.jpg') || urlLower.contains('.jpeg')) ext = 'jpg';
    if (urlLower.contains('.png')) ext = 'png';
    final targetPath =
        '${tempDir.path}/vehicle_doc_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _dio.download(url, targetPath);
    return targetPath;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.hasSource) return SizedBox.shrink();
    return InkWell(
      onTap: _isDownloading ? null : _handleDownload,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              ImagePath.downloadIcon,
              height: 24.h,
              width: 24.w,
              colorFilter: ColorFilter.mode(
                AppColors.primaryText,
                BlendMode.srcIn,
              ),
            ),
            12.horizontalSpace,
            Text(
              AppLocalizations.of(context).vehicleDownload,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }
}
