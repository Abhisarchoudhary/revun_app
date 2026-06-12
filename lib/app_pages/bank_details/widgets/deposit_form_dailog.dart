import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/app_common_button_container.dart';

class DirectDepositFormDialog extends StatefulWidget {
  final String? existingDocumentUrl;
  final File? existingDocumentFile;

  const DirectDepositFormDialog({
    super.key,
    this.existingDocumentUrl,
    this.existingDocumentFile,
  });

  @override
  State<DirectDepositFormDialog> createState() =>
      _DirectDepositFormDialogState();
}

class _DirectDepositFormDialogState extends State<DirectDepositFormDialog> {
  File? _selectedFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedFile = widget.existingDocumentFile;
  }

  @override
  Widget build(BuildContext context) {
    final hasDocument =
        _selectedFile != null || widget.existingDocumentUrl != null;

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
              child: Material(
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
                            child: SvgIcon(assetPath: ImagePath.closeSVGIcon),
                            onTap: () {
                              // Return the current state (no changes)
                              Navigator.of(context).pop(
                                _selectedFile ?? widget.existingDocumentFile,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    20.verticalSpace,
                    _isLoading
                        ? _buildLoadingState()
                        : _DirectDepositDocCard(
                          hasDocument: hasDocument,
                          documentUrl: widget.existingDocumentUrl,
                          documentFile: _selectedFile,
                          onReplace: _pickAndUpdateDepositForm,
                          onDownload: () {
                            _showSnackBar(
                              AppLocalizations.of(
                                context,
                              ).bankDetailsFeatureUnderDevelopment,
                            );
                          },
                          onDelete: _onDelete,
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 300.h,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).bankDetailsProcessingImage,
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUpdateDepositForm() async {
    setState(() {
      _isLoading = true;
    });

    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        if (await file.exists()) {
          setState(() {
            _selectedFile = file;
            _isLoading = false;
          });

          // Auto-close the dialog and return the new file
          if (context.mounted) {
            Navigator.of(context).pop(file);
          }
        } else {
          _showSnackBar(
            AppLocalizations.of(context).bankDetailsSelectedImageNotFound,
          );
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      _showSnackBar("Error selecting image: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(
            context,
          ).bankDetailsDeleteItemConfirmTitle,
          subtitle: AppLocalizations.of(
            context,
          ).bankDetailsDeleteItemConfirmSubtitle,
          btn2Text: AppLocalizations.of(context).bankDetailsReplace,
          btn2Click: () {
            Navigator.pop(dialogContext);
            _pickAndUpdateDepositForm();
          },
          btn1Text: AppLocalizations.of(context).bankDetailsDelete,
          btn1Click: () {
            Navigator.pop(dialogContext);
            // In DirectDepositFormDialog when delete button is pressed
            Navigator.of(context).pop(
              'delete',
            ); // or true if you want to keep true // Return true to indicate deletion
          },
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primaryColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _DirectDepositDocCard extends StatelessWidget {
  final bool hasDocument;
  final String? documentUrl;
  final File? documentFile;
  final VoidCallback onReplace;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _DirectDepositDocCard({
    required this.hasDocument,
    required this.documentUrl,
    required this.documentFile,
    required this.onReplace,
    required this.onDownload,
    required this.onDelete,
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
              child: AppCommonButtonContainer(
                height: 50.h,
                onPressed: onReplace,
                text:
                    hasDocument
                        ? AppLocalizations.of(context).bankDetailsReplace
                        : AppLocalizations.of(context).bankDetailsUpload,
                borderRadius: BorderRadius.circular(16.r),
                backgroundColor: Colors.transparent,
                textColor: AppColors.primaryColor,
                borderColor: AppColors.primaryColor,
                borderWidth: 1.5,
                fontStyle: AppTextStyleSU.semiBold14(AppColors.primaryColor),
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
                    text: AppLocalizations.of(context).bankDetailsDownload,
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
      onTap: onReplace,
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
              AppLocalizations.of(context).bankDetailsDirectDepositForm,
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
                      AppLocalizations.of(
                        context,
                      ).bankDetailsUploadDirectDepositForm,
                      style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(context).bankDetailsPdfJpegOrPngOnly,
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
        height: 480.h,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Display image from file or URL
            if (documentFile != null)
              Image.file(
                documentFile!,
                height: 480.h,
                width: double.infinity,
                fit: BoxFit.cover,
              )
            else if (documentUrl != null)
              Image.network(
                documentUrl!,
                height: 480.h,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildErrorContainer(context),
              ),

            // Bottom info bar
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
                            AppLocalizations.of(
                              context,
                            ).bankDetailsDirectDepositForm,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.textWhiteColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildErrorContainer(BuildContext context) {
    return Container(
      height: 480.h,
      width: double.infinity,
      color: Colors.grey[200]!,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.grey[600]!, size: 24.sp),
          8.verticalSpace,
          Text(
            AppLocalizations.of(context).bankDetailsImageNotAvailable,
            style: AppTextStyleSU.regular12(Colors.grey[600]!),
          ),
        ],
      ),
    );
  }
}
