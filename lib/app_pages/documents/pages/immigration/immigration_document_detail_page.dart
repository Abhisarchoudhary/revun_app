import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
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

class ImmigrationDocumentDetailPageView extends StatefulWidget {
  final String documentTitle;
  final ImmigrationDocument immigrationDocument;

  const ImmigrationDocumentDetailPageView({
    super.key,
    required this.documentTitle,
    required this.immigrationDocument,
  });

  @override
  State<ImmigrationDocumentDetailPageView> createState() =>
      _ImmigrationDocumentDetailPageViewState();
}

class _ImmigrationDocumentDetailPageViewState
    extends State<ImmigrationDocumentDetailPageView> {
  bool _isExpanded = false;

  final List<String> _sampleImages = [
    ImagePath.immigrationDummyImg12,
    ImagePath.immigrationDummyImg13,
    ImagePath.immigrationDummyImg14,
  ];

  void _showFullscreenImage([String? imagePath]) {
    final image = imagePath ?? _sampleImages[0];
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
                imageProvider: AssetImage(image),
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

  void _handleReplaceTap(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => CustomConfirmDialog(
            title: AppLocalizations.of(context).immigrationReplaceItemTitle,
            description:
                AppLocalizations.of(context).immigrationReplaceItemMessage,
            confirmText: AppLocalizations.of(context).immigrationReplace,
            onConfirm: () {
              Navigator.pop(context);
              context
                  .read<DocumentsCubit>()
                  .onClickImmigrationDocumentUploadIcon(
                    context,
                    widget.immigrationDocument,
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
          AppLocalizations.of(context).immigrationTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final updatedImmigrationDocument =
              state.immigrationDocument ?? widget.immigrationDocument;

          final documentUrl = updatedImmigrationDocument.immigrationDoc;
          final hasDocument = documentUrl != null && documentUrl.isNotEmpty;

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  // Sample Document Preview Section
                  _buildSampleDocumentPreview(),
                  24.verticalSpace,
                  // Instructions
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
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
                                    AppLocalizations.of(
                                      context,
                                    ).immigrationLetterIntro,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).immigrationLetterIntroBold,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                  textHeight: 24 / 16,
                                ),
                              ),
                              if (!_isExpanded)
                                TextSpan(
                                  text: " a",
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                    textHeight: 24 / 16,
                                  ),
                                ),
                              if (!_isExpanded) TextSpan(text: "...."),
                            ],
                          ),
                        ),
                        if (_isExpanded) ...[
                          Text(
                            AppLocalizations.of(
                              context,
                            ).immigrationLetterDetails,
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
                              _isExpanded
                                  ? AppLocalizations.of(context).immigrationReadLess
                                  : AppLocalizations.of(context).immigrationReadMore,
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
                  // Immigration Document Upload Section
                  _ImmigrationDocumentSection(
                    hasDocument: hasDocument,
                    documentUrl: documentUrl,
                    documentTitle: widget.documentTitle,
                    immigrationDocument: updatedImmigrationDocument,
                    onUpload: () {
                      context
                          .read<DocumentsCubit>()
                          .onClickImmigrationDocumentUploadIcon(
                            context,
                            updatedImmigrationDocument,
                          );
                    },
                    onReplace: () => _handleReplaceTap(context),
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

  Widget _buildSampleDocumentPreview() {
    return SizedBox(
      height: 227.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _sampleImages.length,
        itemBuilder: (context, index) {
          final imagePath = _sampleImages[index];
          return Container(
            margin: EdgeInsets.only(
              left: index == 0 ? 0 : 8.w,
              right: index == _sampleImages.length - 1 ? 0 : 8.w,
            ),
            decoration: BoxDecoration(
              color: AppColors.fieldBorderColor,
              border: Border.all(
                color: AppColors.activeBorderColor,
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: GestureDetector(
                onTap: () {
                  _showFullscreenImage(imagePath);
                },
                child: Container(
                  width: 321.w,
                  height: 227.h,
                  decoration: BoxDecoration(
                    color: AppColors.dividerColor,
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.contain,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: InkWell(
                          onTap: () {
                            _showFullscreenImage(imagePath);
                          },
                          child: Container(
                            padding: EdgeInsets.all(8.w),
                            // decoration: BoxDecoration(
                            //   color: Colors.black.withOpacity(0.3),
                            //   borderRadius: BorderRadius.circular(8.r),
                            // ),
                            child: SvgIcon(
                              assetPath: ImagePath.expanded1,
                              height: 20.h,
                              width: 20.w,
                              // color: AppColors.textWhiteColor,
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 32.h,
                        child: ClipRect(
                          child: BackdropFilter(
                            filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              alignment: Alignment.center,
                              color: AppColors.primaryColor.withOpacity(0.3),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).immigrationSampleDocument,
                                    style: AppTextStyleSU.regular16(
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
            ),
          );
        },
      ),
    );
  }
}

class _ImmigrationDocumentSection extends StatelessWidget {
  final bool hasDocument;
  final String? documentUrl;
  final String documentTitle;
  final ImmigrationDocument immigrationDocument;
  final VoidCallback onUpload;
  final VoidCallback onReplace;

  const _ImmigrationDocumentSection({
    required this.hasDocument,
    this.documentUrl,
    required this.documentTitle,
    required this.immigrationDocument,
    required this.onUpload,
    required this.onReplace,
  });

  Widget _buildUploadPlaceholder(BuildContext context) {
    return GestureDetector(
      onTap: onUpload,
      child: Container(
        height: 204.h,
        width: 321.w,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.dividerColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.w),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                documentTitle,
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
              AppLocalizations.of(context).immigrationUploadOrScanDocument,
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
            12.verticalSpace,
            Text(
              AppLocalizations.of(context).immigrationPdfJpegPngOnly,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  bool get _isPdf {
    final url = documentUrl;
    if (url == null || url.isEmpty) return false;
    return url.toLowerCase().split('?').first.endsWith('.pdf');
  }

  /// PDF file name from the document URL, e.g.
  /// "1779258885481_Salary Invoice Aug Nohit sharma.pdf".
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

  Widget _buildDocumentPreview(BuildContext context) {
    return GestureDetector(
      onTap: onReplace,
      child: Container(
        height: 204.h,
        width: double.infinity,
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
              Positioned.fill(child: _buildPreviewContent()),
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
                            _isPdf ? _pdfFileName : documentTitle,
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
              // Expand icon, same as the sample document preview above.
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
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 44.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(8.r),
                onTap:
                    isEnabled
                        ? () {
                          showDialog(
                            context: context,
                            builder:
                                (context) => CustomConfirmDialog(
                                  title:
                                      AppLocalizations.of(
                                        context,
                                      ).immigrationReplaceItemTitle,
                                  description:
                                      AppLocalizations.of(
                                        context,
                                      ).immigrationReplaceItemMessage,
                                  confirmText:
                                      AppLocalizations.of(
                                        context,
                                      ).immigrationReplace,
                                  onConfirm: () {
                                    Navigator.pop(context);
                                    onReplace();
                                  },
                                  cancelText:
                                      AppLocalizations.of(context).cancel,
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
                        AppLocalizations.of(context).immigrationReplace,
                        style: AppTextStyleSU.regular18(textColor),
                      ),
                    ],
                  ),
                ),
              ),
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
                        AppLocalizations.of(context).immigrationUpload,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _DownloadImmigrationDocumentButton(documentPath: documentUrl),
            ],
          ),
        ),
      ],
    );
  }
}

class _DownloadImmigrationDocumentButton extends StatefulWidget {
  final String? documentPath;

  const _DownloadImmigrationDocumentButton({this.documentPath});

  bool get hasSource => documentPath != null && documentPath!.isNotEmpty;

  @override
  State<_DownloadImmigrationDocumentButton> createState() =>
      _DownloadImmigrationDocumentButtonState();
}

class _DownloadImmigrationDocumentButtonState
    extends State<_DownloadImmigrationDocumentButton> {
  static final Dio _dio = Dio();
  bool _isDownloading = false;

  Future<void> _handleDownload() async {
    log('📥 Download immigration document button tapped');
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

      if (filePath == null || filePath.isEmpty) {
        throw Exception('Document not available');
      }

      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Document file not found');
      }

      final isPdf = filePath.toLowerCase().endsWith('.pdf');
      log('  - Is PDF: $isPdf');

      if (isPdf) {
        log('📄 Sharing PDF document...');
        await Share.shareXFiles([
          XFile(filePath),
        ], text: 'Immigration Document');
        log('✅ PDF shared successfully');
        ShowAppMessage.showToast(
          AppLocalizations.of(context).immigrationPdfSharedSuccessfully,
          type: ToastType.success,
        );
      } else {
        log('💾 Saving image to gallery...');
        final saved = await DeviceStorage.saveDocumentToGallery(filePath);

        if (saved) {
          log('✅ Document saved successfully');
          ShowAppMessage.showToast(
            AppLocalizations.of(context).immigrationDocumentSavedToPhotos,
            type: ToastType.success,
          );
        } else {
          log('❌ Failed to save document (returned false)');
          ShowAppMessage.showToast(
            AppLocalizations.of(context).immigrationUnableToSaveDocument,
            type: ToastType.error,
          );
        }
      }
    } on DioException catch (e) {
      log('❌ DioException: ${e.type}');
      log('  - Message: ${e.message}');
      ShowAppMessage.showToast(
        "Failed to download document: ${e.message ?? 'Network error'}",
        type: ToastType.error,
      );
    } catch (e, stackTrace) {
      log('❌ Unexpected error: $e');
      log('  - Stack trace: $stackTrace');
      ShowAppMessage.showToast(
        "Document download failed: ${e.toString()}",
        type: ToastType.error,
      );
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
        '${directory.path}/immigration_document_$timestamp.$extension',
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
            AppLocalizations.of(context).immigrationDownload,
            style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }
}
