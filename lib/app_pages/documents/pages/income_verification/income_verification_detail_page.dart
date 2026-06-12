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
import 'package:revun/utils/storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/common_widget/custom_confirmation_dialog.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../flexible_image_widget.dart';

class IncomeVerificationDetailPageView extends StatelessWidget {
  final String title;
  final int incomeVerificationIndex;
  final IncomeVerification incomeVerification;

  const IncomeVerificationDetailPageView({
    super.key,
    required this.title,
    required this.incomeVerificationIndex,
    required this.incomeVerification,
  });

  void _handleReplaceTap(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => CustomConfirmDialog(
            title: AppLocalizations.of(context).incomeVerificationReplaceTitle,
            description:
                AppLocalizations.of(
                  context,
                ).incomeVerificationReplaceDescription,
            confirmText: AppLocalizations.of(context).incomeVerificationReplace,
            confirmTextColor: AppColors.primaryColor,
            onConfirm: () {
              Navigator.pop(context);
              context
                  .read<DocumentsCubit>()
                  .onClickIncomeVerificationDocUploadIcon(
                    context,
                    incomeVerification,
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
          AppLocalizations.of(context).incomeVerificationLetterTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          // Get the latest income verification data
          final updatedIncomeVerification =
              state.incomeVerificationList?[incomeVerificationIndex] ??
              incomeVerification;

          final documentUrl = updatedIncomeVerification.incomeVerificationDoc;
          final hasDocument = documentUrl != null && documentUrl.isNotEmpty;

          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              24.verticalSpace,
              // Income source title
              // Padding(
              //   padding: EdgeInsets.only(bottom: 16.h),
              //   child: Text(
              //     title,
              //     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              //   ),
              // ),
              // 10.verticalSpace,
              // Income Verification Document Section
              _IncomeVerificationSection(
                title: title,
                hasDocument: hasDocument,
                documentUrl: documentUrl,
                incomeVerification: updatedIncomeVerification,
                onUpload: () {
                  context
                      .read<DocumentsCubit>()
                      .onClickIncomeVerificationDocUploadIcon(
                        context,
                        updatedIncomeVerification,
                      );
                },
                onReplace: () => _handleReplaceTap(context),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _IncomeVerificationSection extends StatelessWidget {
  final bool hasDocument;
  final String? documentUrl;
  final String title;
  final IncomeVerification incomeVerification;
  final VoidCallback onUpload;
  final VoidCallback onReplace;

  const _IncomeVerificationSection({
    required this.title,
    required this.hasDocument,
    this.documentUrl,
    required this.incomeVerification,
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

        // Replace and Download buttons (only show when document exists)
        if (hasDocument) ...[
          20.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Replace text with icon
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
                          AppLocalizations.of(context).incomeVerificationReplace,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Download button
                _DownloadIncomeVerificationButton(documentPath: documentUrl),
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
                    AppLocalizations.of(
                      context,
                    ).incomeVerificationUploadOrScan,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                ),

                12.verticalSpace,

                // PDF, JPEG or PNG only text
                Center(
                  child: Text(
                    AppLocalizations.of(context).incomeVerificationFileFormats,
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
                          AppLocalizations.of(context).incomeVerificationReplace,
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
                        AppLocalizations.of(context).incomeVerificationUpload,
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
                          // document title otherwise.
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
}

class _DownloadIncomeVerificationButton extends StatefulWidget {
  final String? documentPath;

  const _DownloadIncomeVerificationButton({this.documentPath});

  bool get hasSource => documentPath != null && documentPath!.isNotEmpty;

  @override
  State<_DownloadIncomeVerificationButton> createState() =>
      _DownloadIncomeVerificationButtonState();
}

class _DownloadIncomeVerificationButtonState
    extends State<_DownloadIncomeVerificationButton> {
  static final Dio _dio = Dio();
  bool _isDownloading = false;

  Future<void> _handleDownload() async {
    log('📥 Download income verification button tapped');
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
        await Share.shareXFiles([
          XFile(filePath),
        ], text: AppLocalizations.of(context).incomeVerificationDocumentShareText);
        log('✅ PDF shared successfully');
        ShowAppMessage.showToast(
          AppLocalizations.of(context).incomeVerificationPdfShared,
          type: ToastType.success,
        );
      } else {
        log('💾 Saving image to gallery...');
        final saved = await DeviceStorage.saveDocumentToGallery(filePath);

        if (saved) {
          log('✅ Image saved successfully');
          ShowAppMessage.showToast(
            AppLocalizations.of(context).incomeVerificationImageSaved,
            type: ToastType.success,
          );
        } else {
          log('❌ Failed to save image (returned false)');
          ShowAppMessage.showToast(
            AppLocalizations.of(context).incomeVerificationImageSaveFailed,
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
        'income_verification_${DateTime.now().millisecondsSinceEpoch}.$extension';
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
              AppLocalizations.of(context).incomeVerificationDownload,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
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
