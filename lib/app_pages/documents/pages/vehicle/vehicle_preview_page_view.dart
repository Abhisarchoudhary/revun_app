import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:rypm_app/utils/storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/custom_confirmation_dialog.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../flexible_image_widget.dart';

class VehiclePreviewPageView extends StatefulWidget {
  const VehiclePreviewPageView({super.key});

  @override
  State<VehiclePreviewPageView> createState() => _VehiclePreviewPageViewState();
}

class _VehiclePreviewPageViewState extends State<VehiclePreviewPageView> {
  bool _isExpanded = false;

  void onDelete(VehicleDocs vehicleDocs) {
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
            context.read<DocumentsCubit>().onClickVehicleDocUploadIcon(
              context,
              vehicleDocs,
            );
          },
          btn1Text: "Delete",
          btn1Click: () {
            context.read<DocumentsCubit>().deleteVehicleDocs(
              context,
              vehicleDocs,
            );
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void _showFullscreenImage() {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              PhotoView(
                imageProvider: AssetImage(ImagePath.immigrationDummyImg8),
                backgroundDecoration: BoxDecoration(color: Colors.black),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                initialScale: PhotoViewComputedScale.contained,
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8.h,
                right: 8.w,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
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

  Widget _buildVehiclePreview() {
    return GestureDetector(
      onTap: () {
        _showFullscreenImage();
        // showDialog(
        //   context: context,
        //   builder: (context) => VehicleInfoDialog(),
        // );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.fieldBorderColor,
          border: Border.all(color: AppColors.activeBorderColor, width: 1.w),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            children: [
              // Sample vehicle ownership preview
              Container(
                height: 227.h,
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F7E8),
                  image: DecorationImage(
                    image: AssetImage(ImagePath.immigrationDummyImg8),
                  ),
                ),
              ),
              // Expand icon in top right
              Positioned(
                top: 8.h,
                right: 8.w,
                child: InkWell(
                  onTap: () {
                    _showFullscreenImage();
                    // Show fullscreen preview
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
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Ownership of Vehicle"),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          List<VehicleDocs>? vehicleDocs = state.vehicleDocsList;
          if (vehicleDocs == null || vehicleDocs.isEmpty) {
            return Center(
              child: Text(
                "No vehicles found",
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  // Vehicle Ownership Preview Section
                  _buildVehiclePreview(),
                  24.verticalSpace,
                  // Instructions
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    "A government-issued document that proves the ",
                              ),
                              TextSpan(
                                text: "legal ownership of a vehicle",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                  textHeight: 24 / 16,
                                ),
                              ),
                              TextSpan(text: ", such as a "),
                              TextSpan(
                                text: "regi",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                  textHeight: 24 / 16,
                                ),
                              ),
                              if (!_isExpanded) TextSpan(text: "..."),
                            ],
                          ),
                        ),
                        if (_isExpanded) ...[
                          4.verticalSpace,
                          RichText(
                            text: TextSpan(
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 24 / 16,
                              ),
                              children: [
                                TextSpan(
                                  text: "stration ",
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                    textHeight: 24 / 16,
                                  ),
                                ),
                                TextSpan(
                                  text: "certificate or title certificate.",
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                    textHeight: 24 / 16,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          8.verticalSpace,
                        ],
                        16.verticalSpace,
                        Center(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Text(
                              _isExpanded ? "Read less" : "Read more",
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryColor,
                              ).copyWith(decoration: TextDecoration.underline),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  32.verticalSpace,
                  // Vehicle Upload Sections
                  ...vehicleDocs.map((vehicleDoc) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _VehicleUploadCard(
                        vehicleDoc: vehicleDoc,
                        onUpload: () {
                          context
                              .read<DocumentsCubit>()
                              .onClickVehicleDocUploadIcon(context, vehicleDoc);
                        },
                        onReplace: () {
                          context
                              .read<DocumentsCubit>()
                              .onClickVehicleDocUploadIcon(context, vehicleDoc);
                        },
                        onDownload: () {
                          // Handle download action
                        },
                      ),
                    );
                  }),
                  24.verticalSpace,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VehicleUploadCard extends StatelessWidget {
  final VehicleDocs vehicleDoc;
  final VoidCallback onUpload;
  final VoidCallback onReplace;
  final VoidCallback onDownload;

  const _VehicleUploadCard({
    required this.vehicleDoc,
    required this.onUpload,
    required this.onReplace,
    required this.onDownload,
  });

  bool get hasDocument => vehicleDoc.vehicleDoc != null;

  @override
  Widget build(BuildContext context) {
    final isEnabled = hasDocument;
    final textColor = isEnabled ? AppColors.primaryColor : AppColors.lightText;
    final iconColor = textColor;

    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasDocument)
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder:
                      (context) => CustomConfirmDialog(
                        title: "Replace This Item?",
                        description:
                            "Are you sure you want to Replace This Item?",
                        confirmText: "Replace",
                        onConfirm: () {
                          Navigator.pop(context);
                          onReplace();
                        },
                        cancelText: "Cancel",
                        onCancel: () => Navigator.pop(context),
                      ),
                );
                // showDialog(
                //   context: context,
                //   builder: (context) {
                //     return DeleteDialog(
                //       showCloseButton: true,
                //       title: "Replace Document",
                //       subtitle:
                //           "Are you sure you want to replace this document? The current document will be replaced with a new one.",
                //       btn2Text: "Replace",
                //       btn2Click: () {
                //         Navigator.pop(context);
                //         onReplace();
                //       },
                //       btn1Text: "Cancel",
                //       btn1Click: () {
                //         Navigator.pop(context);
                //       },
                //     );
                //   },
                // );
              },
              child: Container(
                height: 204.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.textWhiteColor,
                  border: Border.all(
                    color: AppColors.activeBorderColor,
                    width: 1.w,
                  ),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Stack(
                    children: [
                      // Image
                      Center(
                        child: FlexibleImageWidget(
                          imagePath: vehicleDoc.vehicleDoc,
                          fit: BoxFit.cover,
                        ),
                      ),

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
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                  ),
                                  child: Text(
                                    "${vehicleDoc.make} - ${vehicleDoc.numberPlate}",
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
                    ],
                  ),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: () {
                onUpload();
              },
              child: Container(
                height: 204.h,
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.dividerColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.fieldBorderColor,
                    width: 1.w,
                  ),
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "${vehicleDoc.make} - ${vehicleDoc.numberPlate}",
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                    ),
                    20.verticalSpace,
                    SvgIcon(
                      assetPath: ImagePath.uploadIcon3,
                      height: 42.h,
                      width: 37.w,
                      color: AppColors.primaryColor,
                    ),
                    30.verticalSpace,
                    Text(
                      "Upload or scan license doc",
                      style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    ),
                    4.verticalSpace,
                    Text(
                      "PDF, JPEG or PNG only",
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ],
                ),
              ),
            ),
          30.verticalSpace,

          // Action buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Replace button
                InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: () {
                    if (isEnabled) {
                      showDialog(
                        context: context,
                        builder:
                            (context) => CustomConfirmDialog(
                              title: "Replace This Item?",
                              description:
                                  "Are you sure you want to Replace This Item?",
                              confirmText: "Replace",
                              onConfirm: () {
                                Navigator.pop(context);
                                onReplace();
                              },
                              cancelText: "Cancel",
                              onCancel: () => Navigator.pop(context),
                            ),
                      );
                    }
                  },

                  child: Opacity(
                    opacity: isEnabled ? 1 : 0.5,
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          ImagePath.replaceIcon2,
                          color: iconColor,
                          height: 20.h,
                          width: 20.w,
                        ),
                        8.horizontalSpace,
                        Text(
                          "Replace",
                          style: AppTextStyleSU.regular18(textColor),
                        ),
                      ],
                    ),
                  ),
                ),
                // Upload or Download button
                if (!hasDocument)
                  InkWell(
                    onTap: onUpload,
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          ImagePath.uploadIcon2,
                          height: 20.h,
                          width: 20.w,
                          colorFilter: ColorFilter.mode(
                            AppColors.newPrimaryColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        8.horizontalSpace,
                        Text(
                          "Upload",
                          style: AppTextStyleSU.semiBold18(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  DownloadVehicleButton(documentPath: vehicleDoc.vehicleDoc),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DownloadVehicleButton extends StatefulWidget {
  final String? documentPath;

  const DownloadVehicleButton({super.key, this.documentPath});

  bool get hasSource => documentPath != null && documentPath!.isNotEmpty;

  @override
  State<DownloadVehicleButton> createState() => _DownloadVehicleButtonState();
}

class _DownloadVehicleButtonState extends State<DownloadVehicleButton> {
  static final Dio _dio = Dio();
  bool _isDownloading = false;

  Future<void> _handleDownload() async {
    log('📥 Download vehicle document button tapped');
    log('  - isDownloading: $_isDownloading');
    log('  - hasSource: ${widget.hasSource}');
    log('  - documentPath: ${widget.documentPath}');

    if (_isDownloading || !widget.hasSource) {
      log(
        '❌ Download cancelled: isDownloading=$_isDownloading, hasSource=${widget.hasSource}',
      );
      return;
    }

    setState(() => _isDownloading = true);
    log('✅ Download started');

    String? filePath;
    bool deleteTempFile = false;
    bool isRemoteUrl =
        widget.documentPath != null && widget.documentPath!.startsWith('http');

    try {
      if (isRemoteUrl) {
        log('🌐 Downloading remote document');
        log('  - URL: ${widget.documentPath}');
        filePath = await _downloadRemoteDocument(widget.documentPath!);
        deleteTempFile = true;
        log('  - Downloaded to: $filePath');
      } else {
        log('📁 Using local file');
        filePath = widget.documentPath;
        log('  - File path: $filePath');

        final fileExists = await File(filePath!).exists();
        log('  - File exists: $fileExists');
        if (!fileExists) {
          throw Exception('Document file not found');
        }
      }

      if (filePath.isEmpty) {
        throw Exception('Document not available');
      }

      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Document file not found');
      }

      // Check if file is PDF or image
      final fileExtension = filePath.toLowerCase().split('.').last;
      final isPdf = fileExtension == 'pdf';

      if (isPdf) {
        log('📄 Sharing PDF document...');
        await Share.shareXFiles([XFile(filePath)], text: 'Vehicle Document');
        log('✅ PDF shared successfully');
        ShowAppMessage.showToast(
          "PDF shared successfully",
          type: ToastType.success,
        );
      } else {
        log('💾 Saving image to gallery...');
        final saved = await DeviceStorage.saveDocumentToGallery(filePath);

        if (saved) {
          log('✅ Image saved successfully');
          ShowAppMessage.showToast(
            "Image saved to Photos",
            type: ToastType.success,
          );
        } else {
          log('❌ Failed to save image (returned false)');
          ShowAppMessage.showToast(
            "Failed to save image",
            type: ToastType.error,
          );
        }
      }
    } catch (e, stackTrace) {
      log('❌ Error downloading/saving document: $e');
      log('  - Stack trace: $stackTrace');
      ShowAppMessage.showToast(
        "Failed to download document: ${e.toString()}",
        type: ToastType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
      if (deleteTempFile && filePath != null) {
        try {
          final file = File(filePath);
          if (await file.exists()) {
            await file.delete();
            log('🧹 Temporary file deleted: $filePath');
          }
        } catch (e) {
          log('⚠️ Failed to delete temporary file: $e');
        }
      }
    }
  }

  Future<String> _downloadRemoteDocument(String url) async {
    log('📡 Starting remote document download');
    final tempDir = await getTemporaryDirectory();
    // Determine file extension from URL or default to pdf
    final urlLower = url.toLowerCase();
    String extension = 'pdf';
    if (urlLower.contains('.jpg') || urlLower.contains('.jpeg')) {
      extension = 'jpg';
    } else if (urlLower.contains('.png')) {
      extension = 'png';
    }
    final fileName =
        'vehicle_doc_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final targetPath = '${tempDir.path}/$fileName';

    log('  - Temp directory: ${tempDir.path}');
    log('  - Starting download...');
    log('  - URL: $url');
    log('  - Target path: $targetPath');

    await _dio.download(
      url,
      targetPath,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          final progress = (received / total * 100).toStringAsFixed(1);
          log('  - Download progress: $progress% ($received/$total bytes)');
        }
      },
    );

    log('  - Download completed');
    final fileExists = await File(targetPath).exists();
    log('  - File exists after download: $fileExists');
    if (fileExists) {
      final fileSize = await File(targetPath).length();
      log('  - Downloaded file size: $fileSize bytes');
    }

    return targetPath;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.hasSource) {
      return SizedBox.shrink();
    }

    return InkWell(
      onTap: _isDownloading ? null : _handleDownload,
      child: Row(
        children: [
          SvgPicture.asset(
            ImagePath.downloadIcon,
            height: 20.h,
            width: 20.w,
            colorFilter: ColorFilter.mode(
              AppColors.primaryColor,
              BlendMode.srcIn,
            ),
          ),
          8.horizontalSpace,
          Text(
            "Download",
            style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }
}

class DeleteDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final String btn2Text;
  final String btn1Text;
  final VoidCallback? btn2Click;
  final VoidCallback? btn1Click;
  final bool? showCloseButton;

  const DeleteDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.btn2Text,
    required this.btn1Text,
    this.btn2Click,
    this.btn1Click,
    this.showCloseButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(),
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showCloseButton == true) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Material(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            borderRadius: BorderRadius.circular(50),
                            child: SvgIcon(
                              assetPath: ImagePath.closeSVGIcon,
                              height: 24.h,
                              width: 24.w,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold20(
                      AppColors.primaryText,
                      textHeight: 24 / 20,
                    ),
                  ),
                  20.verticalSpace,
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 20 / 16,
                    ),
                  ),
                  24.verticalSpace,
                  Material(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            if (btn1Click != null) {
                              btn1Click!();
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                          child: Container(
                            height: 50,
                            width: 153,
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            decoration: BoxDecoration(
                              color: AppColors.textWhiteColor,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: AppColors.primaryText,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                btn1Text,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                        16.horizontalSpace,
                        InkWell(
                          onTap: () {
                            if (btn2Click != null) {
                              btn2Click!();
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                          child: Container(
                            height: 50,
                            width: 153,
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            decoration: BoxDecoration(
                              color: AppColors.primaryText,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: AppColors.primaryText,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: FittedBox(
                                child: Text(
                                  btn2Text,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ),
                            ),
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
    );
  }
}
