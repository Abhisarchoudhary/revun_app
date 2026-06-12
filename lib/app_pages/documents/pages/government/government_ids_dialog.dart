part of '../../documents_view.dart';

class CanadianIdUploadDialog extends StatelessWidget {
  final GovernmentDocumentType documentType;

  const CanadianIdUploadDialog({super.key, required this.documentType});

  @override
  Widget build(BuildContext context) {
    final String title =
        documentType == GovernmentDocumentType.canadianId
            ? "Canadian ID"
            : "Secondary ID";

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
      child: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final frontUrl =
              documentType == GovernmentDocumentType.canadianId
                  ? state.governmentIds?.canadianIdFront
                  : state.governmentIds?.secondaryIdFront;

          final backUrl =
              documentType == GovernmentDocumentType.canadianId
                  ? state.governmentIds?.canadianIdBack
                  : state.governmentIds?.secondaryIdBack;

          final bool hasFrontDoc = frontUrl != null && frontUrl.isNotEmpty;
          final bool hasBackDoc = backUrl != null && backUrl.isNotEmpty;

          return Container(
            decoration: BoxDecoration(
              color: AppColors.textWhiteColor,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 24.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: Color(0xFFE8E9EB),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 16.sp,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      // Front Side
                      _buildDocumentSide(
                        context: context,
                        title: AppLocalizations.of(context).documentsFrontSideTitle,
                        subtitle1: "Upload $title",
                        subtitle2:
                            AppLocalizations.of(context).documentsPdfJpegPngOnly,
                        iconPath: ImagePath.identityCardIcon,
                        documentUrl: frontUrl,
                        documentSide: DocumentSide.front,
                      ),

                      16.verticalSpace,

                      // Front Side Action buttons (only show if document exists)
                      // if (hasFrontDoc)
                      _buildActionButtons(
                        context: context,
                        hasDocument: hasFrontDoc,
                        documentSide: DocumentSide.front,
                        documentUrl: frontUrl,
                      ),

                      16.verticalSpace,

                      // Back Side
                      _buildDocumentSide(
                        context: context,
                        title: AppLocalizations.of(context).documentsBackSideTitle,
                        subtitle1: "Upload $title",
                        subtitle2:
                            AppLocalizations.of(context).documentsPdfJpegPngOnly,
                        iconPath: ImagePath.uploadBackIcon,
                        documentUrl: backUrl,
                        documentSide: DocumentSide.back,
                      ),

                      16.verticalSpace,

                      // Back Side Action buttons (only show if document exists)
                      // if (hasBackDoc)
                      _buildActionButtons(
                        context: context,
                        hasDocument: hasBackDoc,
                        documentSide: DocumentSide.back,
                        documentUrl: backUrl,
                      ),

                      24.verticalSpace,
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButtons({
    required BuildContext context,
    required bool hasDocument,
    required DocumentSide documentSide,
    required String? documentUrl,
  }) {
    return Row(
      children: [
        // Replace Button
        Expanded(
          child: AbsorbPointer(
            absorbing: !hasDocument, // ✅ Disable interaction when no document
            child: Opacity(
              opacity: hasDocument ? 1.0 : 0.5, // ✅ Visual feedback
              child: AppCommonButtonContainer(
                height: 50.h,
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return GovernmentIdCameraView(
                          documentSide: documentSide,
                          documentType: documentType,
                        );
                      },
                    ),
                  );
                },
                text: AppLocalizations.of(context).documentsReplace,
                borderRadius: BorderRadius.circular(16.r),
                backgroundColor:
                    hasDocument
                        ? Colors.transparent
                        : Color(0xFFF3F4F6), // ✅ Gray when disabled
                textColor:
                    hasDocument
                        ? AppColors.primaryColor
                        : Color(0xFFB0B0B0), // ✅ Gray text when disabled
                borderColor:
                    hasDocument
                        ? AppColors.primaryColor
                        : Color(0xFFE8E9EB), // ✅ Gray border when disabled
                borderWidth: 1.5,
                fontStyle: AppTextStyleSU.semiBold14(
                  hasDocument ? AppColors.primaryColor : Color(0xFFB0B0B0),
                ),
              ),
            ),
          ),
        ),
        12.horizontalSpace,

        // Download Button
        Expanded(
          child: AbsorbPointer(
            absorbing: !hasDocument, // ✅ Disable interaction when no document
            child: Opacity(
              opacity: hasDocument ? 1.0 : 0.5, // ✅ Visual feedback
              child: AppCommonButtonContainer(
                height: 50.h,
                onPressed: () {
                  if (documentUrl != null && documentUrl.isNotEmpty) {
                    _downloadDocument(context, documentUrl);
                  }
                },
                text: AppLocalizations.of(context).documentsDownload,
                borderRadius: BorderRadius.circular(16.r),
                backgroundColor:
                    hasDocument
                        ? AppColors.primaryColor
                        : Color(0xFFF3F4F6), // ✅ Gray when disabled
                textColor:
                    hasDocument
                        ? AppColors.textWhiteColor
                        : Color(0xFFB0B0B0), // ✅ Gray text when disabled
                fontStyle: AppTextStyleSU.semiBold14(
                  hasDocument ? AppColors.textWhiteColor : Color(0xFFB0B0B0),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentSide({
    required BuildContext context,
    required String title,
    required String subtitle1,
    required String subtitle2,
    required String iconPath,
    required String? documentUrl,
    required DocumentSide documentSide,
  }) {
    final bool hasDocument = documentUrl != null && documentUrl.isNotEmpty;

    return Container(
      height: 230.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Color(0xFFE8E9EB), width: 1.5.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title header

          // Upload/Preview Section
          if (!hasDocument) ...[
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text(
                title,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
            // Upload button (centered)
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return GovernmentIdCameraView(
                          documentSide: documentSide,
                          documentType: documentType,
                        );
                      },
                    ),
                  );
                },
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cloud_upload_outlined,
                          color: AppColors.textWhiteColor,
                          size: 20.sp,
                        ),
                      ),
                      12.verticalSpace,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(iconPath, width: 32.w, height: 32.h),
                          8.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subtitle1,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                subtitle2,
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ] else ...[
            // ✅ Image preview with blur bottom bar (exactly like your code)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16.r),
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Image preview
                    FlexibleImageWidget(
                      imagePath: documentUrl,
                      fit: BoxFit.cover,
                      height: 230.h,
                      width: context.width - 32.w,
                    ),
                    // FlexibleImageWidget(
                    //   imagePath: documentUrl,
                    //   fit: BoxFit.cover,
                    //   height: double.infinity,
                    //   width: double.infinity,
                    // ),

                    // Blurred bottom bar with info and actions
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(16.r),
                      ),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          height: 46.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.primaryText.withAlpha(76),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 6.h,
                            ),
                            child: Row(
                              children: [
                                // PDF/Document icon
                                SvgIcon(
                                  assetPath: ImagePath.pdfIcon,
                                  height: 16.h,
                                  width: 16.w,
                                ),
                                8.horizontalSpace,

                                // Document title
                                Expanded(
                                  child: Text(
                                    "${documentType == GovernmentDocumentType.canadianId ? 'Canadian' : 'Secondary'} ID ($title)",
                                    style: AppTextStyleSU.semiBold14(
                                      AppColors.textWhiteColor,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                // Download button
                                // InkWell(
                                //   onTap: () {
                                //     _downloadDocument(context, documentUrl);
                                //   },
                                //   child: SvgIcon(
                                //     assetPath: ImagePath.downloadIconCircle,
                                //     height: 24.h,
                                //     width: 24.w,
                                //   ),
                                // ),
                                16.horizontalSpace,

                                // ✅ Delete button
                                InkWell(
                                  onTap: () {
                                    _showDeleteConfirmation(
                                      context: context,
                                      documentSide: documentSide,
                                    );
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
            ),
          ],
        ],
      ),
    );
  }

  // ✅ Delete confirmation dialog (using your existing DeleteDialog pattern)
  void _showDeleteConfirmation({
    required BuildContext context,
    required DocumentSide documentSide,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(context).documentsDeleteItemConfirmTitle,
          subtitle:
              AppLocalizations.of(context).documentsDeleteItemConfirmSubtitle,
          btn2Text: AppLocalizations.of(context).documentsReplace,
          btn2Click: () {
            Navigator.pop(dialogContext); // Close delete dialog
            Navigator.pop(context); // Close upload dialog
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return GovernmentIdCameraView(
                    documentSide: documentSide,
                    documentType: documentType,
                  );
                },
              ),
            );
          },
          btn1Text: AppLocalizations.of(context).documentsDelete,
          btn1Click: () {
            Navigator.pop(dialogContext); // Close delete dialog
            context.read<DocumentsCubit>().deleteGovernmentId(
              context,
              documentSide,
              documentType: documentType,
            );
          },
        );
      },
    );
  }

  // ✅ Download document helper method
  void _downloadDocument(BuildContext context, String documentUrl) {
    ScaffoldMessenger.of(
      Navigator.of(context, rootNavigator: true).context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).documentsFeatureUnderDevelopment,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.blackColor,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 2),
      ),
    );

    // Implement actual download logic here
    // You can use packages like:
    // - url_launcher
    // - dio for downloading
    // - path_provider for saving to device
  }
}

extension on BuildContext {
  get width => MediaQuery.of(this).size.width;
}
