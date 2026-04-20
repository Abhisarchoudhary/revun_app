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
import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/custom_confirmation_dialog.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/storage.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../flexible_image_widget.dart';

class DirectDepositFormPage extends StatefulWidget {
  const DirectDepositFormPage({super.key});

  @override
  State<DirectDepositFormPage> createState() => _DirectDepositFormPageState();
}

class _DirectDepositFormPageState extends State<DirectDepositFormPage> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Direct Deposit Form"),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final directDepositForm =
              state.directDepositForm ??
              DirectDepositForm(id: 1, title: "Direct Deposit Form");

          final documentUrl = directDepositForm.directDepositFormDoc;
          final hasDocument = documentUrl != null && documentUrl.isNotEmpty;

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  // Sample Direct Deposit Form Preview Section
                  _buildDirectDepositFormPreview(),
                  24.verticalSpace,
                  // Instructions
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                              TextSpan(text: "Please upload your "),
                              TextSpan(
                                text: "Direct Deposit Form.\n",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                  textHeight: 24 / 16,
                                ),
                              ),
                              TextSpan(text: "This document must include: "),
                              if (!_isExpanded) TextSpan(text: "...."),
                            ],
                          ),
                        ),
                        if (_isExpanded) ...[
                          Text(
                            "Your name, your bank's name, and your account details (institution number, transit number, and account number).We accept a direct deposit authorization form from your bank, a pre-authorized debit form showing your account information.Make sure the details are clear and match the bank account you want to use.",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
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
                  // Direct Deposit Form Upload Section
                  _DirectDepositFormSection(
                    hasDocument: hasDocument,
                    documentUrl: documentUrl,
                    directDepositForm: directDepositForm,
                    onUpload: () {
                      context
                          .read<DocumentsCubit>()
                          .onClickDirectDepositFormUploadIcon(
                            context,
                            directDepositForm,
                          );
                    },
                    onReplace: () {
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
                                context
                                    .read<DocumentsCubit>()
                                    .onClickDirectDepositFormUploadIcon(
                                      context,
                                      directDepositForm,
                                    );
                              },
                              cancelText: "Cancel",
                              onCancel: () => Navigator.pop(context),
                            ),
                      );
                    },
                  ),
                  24.verticalSpace,
                ],
              ),
            ),
          );
        },
      ),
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
                imageProvider: AssetImage(
                  ImagePath.directDepositFormDummyImg11,
                ),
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

  Widget _buildDirectDepositFormPreview() {
    return GestureDetector(
      onTap: () {
        _showFullscreenImage();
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
              // Sample bank statement preview
              Container(
                height: 227.h,
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                // color: AppColors.fieldBorderColor,
                decoration: BoxDecoration(
                  color: AppColors.dividerColor,
                  // border: Border.all(
                  //   color: AppColors.activeBorderColor,
                  //   width: 1.w,
                  // ),
                  image: DecorationImage(
                    image: AssetImage(ImagePath.directDepositFormDummyImg11),
                    // fit: BoxFit.cover,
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
              // Bottom blur with text
              // Positioned(
              //   bottom: 0,
              //   left: 0,
              //   right: 0,
              //   child: ClipRect(
              //     child: BackdropFilter(
              //       filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              //       child: Container(
              //         padding: EdgeInsets.symmetric(
              //           vertical: 8.h,
              //           horizontal: 16.w,
              //         ),
              //         decoration: BoxDecoration(color: Color(0x4D001D3D)),
              //         child: Text(
              //           "Sample introduction video",
              //           style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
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

class _DirectDepositFormSection extends StatelessWidget {
  final bool hasDocument;
  final String? documentUrl;
  final DirectDepositForm directDepositForm;
  final VoidCallback onUpload;
  final VoidCallback onReplace;

  const _DirectDepositFormSection({
    required this.hasDocument,
    this.documentUrl,
    required this.directDepositForm,
    required this.onUpload,
    required this.onReplace,
  });

  Widget _buildUploadPlaceholder(BuildContext context) {
    return GestureDetector(
      onTap: onUpload,
      child: Container(
        height: 204.h,
        width: 321.w,
        // width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.dividerColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.w),
        ),
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Direct Deposit Form",
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                textAlign: TextAlign.center,
              ),
            ),
            30.verticalSpace,
            SvgIcon(
              assetPath: ImagePath.uploadIcon3,
              height: 42.h,
              width: 36.w,
              color: AppColors.primaryColor,
            ),
            24.verticalSpace,
            Text(
              "Upload or scan Document",
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
            12.verticalSpace,
            Text(
              "PDF, JPEG or PNG only",
              style: AppTextStyleSU.regular16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentPreview(BuildContext context) {
    return GestureDetector(
      onTap: onReplace,
      child: Container(
        height: 204.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          border: Border.all(color: AppColors.activeBorderColor, width: 1.w),
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            children: [
              // Image
              Center(
                child: FlexibleImageWidget(
                  imagePath: documentUrl,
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
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            "Direct Deposit Form",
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = hasDocument;
    final textColor = isEnabled ? AppColors.primaryColor : AppColors.lightText;
    final iconColor = textColor;

    return Column(
      children: [
        hasDocument
            ? _buildDocumentPreview(context)
            : _buildUploadPlaceholder(context),
        24.verticalSpace,
        // Action buttons
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 44.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Replace button
              InkWell(
                borderRadius: BorderRadius.circular(8.r),
                onTap:
                    isEnabled
                        ? () {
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
                        : null,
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
                _DownloadDirectDepositFormButton(documentPath: documentUrl),
            ],
          ),
        ),
      ],
    );
  }
}

class _DownloadDirectDepositFormButton extends StatefulWidget {
  final String? documentPath;

  const _DownloadDirectDepositFormButton({this.documentPath});

  bool get hasSource => documentPath != null && documentPath!.isNotEmpty;

  @override
  State<_DownloadDirectDepositFormButton> createState() =>
      _DownloadDirectDepositFormButtonState();
}

class _DownloadDirectDepositFormButtonState
    extends State<_DownloadDirectDepositFormButton> {
  static final Dio _dio = Dio();
  bool _isDownloading = false;

  Future<void> _handleDownload() async {
    log('📥 Download direct deposit form button tapped');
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
    bool isRemoteUrl = widget.documentPath!.startsWith('http');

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

      if (filePath == null || filePath.isEmpty) {
        throw Exception('Document not available');
      }

      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Document file not found');
      }

      log('💾 Saving document to gallery...');
      final saved = await DeviceStorage.saveDocumentToGallery(filePath);

      if (saved) {
        log('✅ Document saved successfully');
        ShowAppMessage.showToast(
          "Document saved to Photos",
          type: ToastType.success,
        );
      } else {
        log('❌ Failed to save document (returned false)');
        ShowAppMessage.showToast(
          "Unable to save the document",
          type: ToastType.error,
        );
      }
    } on DioException catch (e) {
      log('❌ DioException: ${e.type}');
      log('  - Message: ${e.message}');
      ShowAppMessage.showToast(
        "Failed to download document: ${e.message ?? 'Network error'}",
        type: ToastType.error,
      );
    } on PlatformException catch (exception) {
      log('❌ PlatformException: ${exception.code} - ${exception.message}');
      if (exception.code == 'MissingPluginException' ||
          exception.message?.contains('No implementation found') == true) {
        log('⚠️ Plugin not registered - app needs to be rebuilt');
        ShowAppMessage.showToast(
          "Please rebuild the app to enable document saving",
          type: ToastType.error,
        );
      } else {
        ShowAppMessage.showToast(
          exception.message ?? "Document download failed",
          type: ToastType.error,
        );
      }
    } catch (e, stackTrace) {
      log('❌ Unexpected error: $e');
      log('  - Stack trace: $stackTrace');
      final errorString = e.toString();
      if (errorString.contains('MissingPluginException') ||
          errorString.contains('No implementation found')) {
        log('⚠️ Plugin not registered - app needs to be rebuilt');
        ShowAppMessage.showToast(
          "Please rebuild the app to enable document saving",
          type: ToastType.error,
        );
      } else {
        ShowAppMessage.showToast(
          "Document download failed: ${e.toString()}",
          type: ToastType.error,
        );
      }
    } finally {
      if (deleteTempFile && filePath != null) {
        log('🧹 Cleaning up temporary file: $filePath');
        try {
          final file = File(filePath);
          if (await file.exists()) {
            await file.delete();
            log('  - Temporary file deleted');
          }
        } catch (e) {
          log('  - Error deleting temp file: $e');
        }
      }

      if (mounted) {
        setState(() => _isDownloading = false);
        log('✅ Download process completed');
      }
    }
  }

  Future<String?> _downloadRemoteDocument(String url) async {
    log('📡 Starting remote document download');
    log('  - URL: $url');

    try {
      final directory = await getTemporaryDirectory();
      log('  - Temp directory: ${directory.path}');

      final extension = url.split('.').last.split('?').first;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final target = File(
        '${directory.path}/direct_deposit_form_$timestamp.$extension',
      );
      log('  - Target path: ${target.path}');

      log('  - Starting download...');
      await _dio.download(
        url,
        target.path,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = (received / total * 100).toStringAsFixed(1);
            log('  - Download progress: $progress% ($received/$total bytes)');
          }
        },
      );
      log('  - Download completed');

      final exists = await target.exists();
      log('  - File exists after download: $exists');

      if (!exists) {
        log('❌ Downloaded file not found at: ${target.path}');
        throw Exception('Downloaded file not found');
      }

      final fileSize = await target.length();
      log('  - Downloaded file size: $fileSize bytes');
      log('✅ Remote document download successful');

      return target.path;
    } catch (e, stackTrace) {
      log('❌ Error downloading remote document: $e');
      log('  - Stack trace: $stackTrace');
      throw Exception('Failed to download document: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.hasSource && !_isDownloading;

    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: isEnabled ? _handleDownload : null,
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
