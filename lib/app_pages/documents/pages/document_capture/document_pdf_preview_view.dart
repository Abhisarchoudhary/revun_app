import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/wishlist/widgets/rename_wishlist_dialog.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sfpdf;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'package:revun/l10n/gen/app_localizations.dart';

import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_capture_config.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

/// Confirm / preview screen shown after a PDF is picked for a document. The
/// user reviews the PDF and taps "Upload" to push it to the API. The [config]
/// decides the upload type and where the file is persisted.
class DocumentPdfPreviewView extends StatefulWidget {
  const DocumentPdfPreviewView({
    super.key,
    required this.pdfPath,
    required this.config,
  });

  final String pdfPath;
  final DocumentCaptureConfig config;

  @override
  State<DocumentPdfPreviewView> createState() => _DocumentPdfPreviewViewState();
}

class _DocumentPdfPreviewViewState extends State<DocumentPdfPreviewView> {
  bool _isLoading = false;

  /// Aspect ratio (width / height) of the PDF's first page. Defaults to A4
  /// portrait until the real page size is read.
  double _aspectRatio = 1 / 1.414;

  /// User-renamed display name; null until the document is renamed.
  String? _displayName;

  /// File name shown below the preview, e.g. "Canada_Immigration.pdf".
  String get _fileName => _displayName ?? widget.pdfPath.split('/').last;

  @override
  void initState() {
    super.initState();
    _loadPdfAspectRatio();
  }

  /// Reads the first page size of the PDF so the preview box can hug the
  /// document's real aspect ratio, the same way the image editor does.
  Future<void> _loadPdfAspectRatio() async {
    try {
      final bytes = await File(widget.pdfPath).readAsBytes();
      final document = sfpdf.PdfDocument(inputBytes: bytes);
      if (document.pages.count > 0) {
        final Size pageSize = document.pages[0].size;
        if (pageSize.height > 0 && mounted) {
          setState(() {
            _aspectRatio = pageSize.width / pageSize.height;
          });
        }
      }
      document.dispose();
    } catch (e) {
      // Keep the A4 portrait default on failure.
      debugPrint('Could not read PDF page size: $e');
    }
  }

  /// Trash icon: confirm, then discard the picked PDF and go back.
  void _onDiscard() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteDialog(
          title: AppLocalizations.of(context).documentPdfPreviewDiscardTitle,
          subtitle:
              AppLocalizations.of(context).documentPdfPreviewDiscardSubtitle,
          btn2Text: AppLocalizations.of(context).documentPdfPreviewDiscard,
          btn1Text: AppLocalizations.of(context).cancel,
          btn2Click: () {
            Navigator.of(dialogContext).pop(); // close dialog
            Navigator.of(context).pop(); // back to camera view
          },
          btn1Click: () => Navigator.of(dialogContext).pop(),
        );
      },
    );
  }

  /// Pencil icon: open a dialog to rename the document.
  void _onEdit() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return RenameWishlistDialog(
          wishlistName: _fileName,
          dialogTitle: AppLocalizations.of(context).documentPdfPreviewRenameTitle,
          hintText: AppLocalizations.of(context).documentPdfPreviewNameHint,
          emptyErrorText:
              AppLocalizations.of(context).documentPdfPreviewNameEmptyError,
          onCreatePressed: (value) {
            Navigator.of(dialogContext).pop();
            if (value != null && value.trim().isNotEmpty) {
              setState(() => _displayName = value.trim());
            }
          },
        );
      },
    );
  }

  Future<void> _onUpload() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final documentsCubit = context.read<DocumentsCubit>();

      final uploadSuccess = await documentsCubit.uploadSingleDocument(
        context: context,
        filePath: widget.pdfPath,
        type: widget.config.uploadType,
        subType: widget.config.subType,
        showDialog: false,
      );

      if (!mounted) return;

      if (uploadSuccess) {
        // Update local state so the detail page renders the uploaded PDF,
        // the same way the image editor does for image uploads.
        widget.config.saveToState(documentsCubit, widget.pdfPath);

        ShowAppMessage.showToast(
          widget.config.successMessage,
          type: ToastType.success,
        );

        Navigator.pop(context); // pop this preview screen
        Navigator.pop(context); // pop the camera view -> back to detail page
      } else {
        ShowAppMessage.showToast(
          AppLocalizations.of(context).documentPdfPreviewUploadFailed,
          type: ToastType.error,
        );
      }
    } catch (e) {
      if (mounted) {
        ShowAppMessage.showToast(
          AppLocalizations.of(context).documentPdfPreviewUploadError,
          type: ToastType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: widget.config.title,
        leading: InkWell(
          onTap: () => Navigator.of(context).pop(),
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
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: InkWell(
              onTap: _onDiscard,
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 30.h,
                width: 30.w,
                child: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.deleteIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            20.verticalSpace,
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 488.h),
              child: AspectRatio(
                aspectRatio: _aspectRatio,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.all(
                    8,
                  ), // small padding to prevent SfPdfViewer's built-in page frame from being clipped by the rounded corners
                  // Border drawn in front so the overscanned PDF cannot
                  // paint over it.
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      width: 1.5.w,
                      color: AppColors.lightText,
                    ),
                  ),
                  // SfPdfViewer renders the page as a card with a light
                  // frame around it. Slightly overscan + clip so that frame
                  // falls outside the rounded box instead of showing white.
                  child: Transform.scale(
                    scale: 1.06,
                    child: SfPdfViewer.file(
                      File(widget.pdfPath),
                      pageSpacing: 0,
                      canShowScrollHead: false,
                      canShowScrollStatus: false,
                      canShowPaginationDialog: false,
                    ),
                  ),
                ),
              ),
            ),
            32.verticalSpace,
            Row(
              children: [
                12.horizontalSpace,
                Expanded(
                  child: Text(
                    _fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ),
                12.horizontalSpace,
                InkWell(
                  onTap: _onEdit,
                  borderRadius: BorderRadius.circular(50),
                  child: SvgIcon(
                    assetPath: ImagePath.pencilIcon,
                    height: 24.h,
                    width: 24.w,
                    color: AppColors.newPrimaryColor,
                  ),
                ),
                12.horizontalSpace,
              ],
            ),
            63.verticalSpace,
            AppCommonButtonContainer(
              height: 50.h,
              text: "",
              isLoading: _isLoading,
              fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: _onUpload,
              borderRadius: BorderRadius.circular(16.r),
              child:
                  _isLoading
                      ? const LoadingIndicator()
                      : Text(
                        AppLocalizations.of(context).documentPdfPreviewUpload,
                        style: AppTextStyleSU.semiBold16(Colors.white),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
