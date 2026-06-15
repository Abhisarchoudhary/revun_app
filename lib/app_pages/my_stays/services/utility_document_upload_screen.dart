import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/my_stays/services/utility_camera_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/storage.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

enum UtilityType { electricity, water, gas, hotWaterTank }

class UtilityDocumentUploadScreen extends StatefulWidget {
  final UtilityType utilityType;

  /// Stay this document belongs to. Required to upload/list via the API; when
  /// null the screen falls back to a local-only preview (no upload).
  final String? tenantStayId;

  /// Already-uploaded file URL, used to render the document immediately while
  /// the latest version is (re)fetched from the API.
  final String? existingUrl;

  const UtilityDocumentUploadScreen({
    super.key,
    required this.utilityType,
    this.tenantStayId,
    this.existingUrl,
  });

  static Route route(
    UtilityType utilityType, {
    String? tenantStayId,
    String? existingUrl,
  }) => MaterialPageRoute(
    builder: (_) => UtilityDocumentUploadScreen(
      utilityType: utilityType,
      tenantStayId: tenantStayId,
      existingUrl: existingUrl,
    ),
    settings: const RouteSettings(name: '/utility_document_upload_screen'),
  );

  @override
  State<UtilityDocumentUploadScreen> createState() =>
      _UtilityDocumentUploadScreenState();
}

class _UtilityDocumentUploadScreenState
    extends State<UtilityDocumentUploadScreen> {
  bool _isExpanded = false;

  /// Freshly picked local file, shown immediately and while uploading.
  String? _localPath;

  /// Uploaded document URL returned by the API.
  String? _remoteUrl;

  bool _isUploading = false;

  /// The `document_type` this screen uploads/lists as.
  String get _documentType {
    switch (widget.utilityType) {
      case UtilityType.electricity:
        return 'ELECTRICITY';
      case UtilityType.water:
        return 'WATER_TRANSFER';
      case UtilityType.gas:
        return 'GAS_TRANSFER';
      case UtilityType.hotWaterTank:
        return 'HOT_WATER_TANK';
    }
  }

  @override
  void initState() {
    super.initState();
    _remoteUrl = widget.existingUrl;
    _loadExisting();
  }

  /// Fetch the latest uploaded document for this stay + type so the screen
  /// reflects the server even if it was opened without [existingUrl].
  Future<void> _loadExisting() async {
    final stayId = widget.tenantStayId;
    if (stayId == null || stayId.isEmpty) return;
    try {
      final docs = await MyStaysService.getLeaseDocuments(
        stayId,
        documentType: _documentType,
      );
      String? url;
      for (final d in docs) {
        if (d.isUploaded && d.imageUrl != null && d.imageUrl!.isNotEmpty) {
          url = d.imageUrl;
          break;
        }
      }
      if (mounted && url != null) setState(() => _remoteUrl = url);
    } catch (_) {
      // Keep whatever we already have (existingUrl) on failure.
    }
  }

  /// True for image extensions (handles URLs with query strings).
  bool _isImageSource(String pathOrUrl) {
    final clean = pathOrUrl.split('?').first.toLowerCase();
    final ext = clean.split('.').last;
    return ext == 'jpg' || ext == 'jpeg' || ext == 'png';
  }

  String get _title {
    final l10n = AppLocalizations.of(context);
    switch (widget.utilityType) {
      case UtilityType.electricity:
        return l10n.utilityTitleElectricity;
      case UtilityType.water:
        return l10n.utilityTitleWater;
      case UtilityType.gas:
        return l10n.utilityTitleGas;
      case UtilityType.hotWaterTank:
        return l10n.utilityTitleHotWaterTank;
    }
  }

  String get _docNoun {
    final l10n = AppLocalizations.of(context);
    switch (widget.utilityType) {
      case UtilityType.electricity:
        return l10n.utilityDocNounElectricity;
      case UtilityType.water:
        return l10n.utilityDocNounWater;
      case UtilityType.gas:
        return l10n.utilityDocNounGas;
      case UtilityType.hotWaterTank:
        return l10n.utilityDocNounHotWaterTank;
    }
  }

  String get _sampleImage {
    switch (widget.utilityType) {
      case UtilityType.electricity:
        return "assets/images/electricity_bill.png";
      case UtilityType.water:
        return "assets/images/water_bill.png";
      case UtilityType.gas:
        return "assets/images/gas_bill.png";
      case UtilityType.hotWaterTank:
        return "assets/images/hot_water_tank_bill.png";
    }
  }

  String get _mustIncludeText {
    final l10n = AppLocalizations.of(context);
    switch (widget.utilityType) {
      case UtilityType.electricity:
        return l10n.utilityMustIncludeElectricity;
      case UtilityType.water:
        return l10n.utilityMustIncludeWater;
      case UtilityType.gas:
        return l10n.utilityMustIncludeGas;
      case UtilityType.hotWaterTank:
        return l10n.utilityMustIncludeHotWaterTank;
    }
  }

  Future<void> _pickDocument() async {
    final path = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => UtilityCameraView(title: _title)),
    );
    if (!mounted) return;
    if (path == null || path.isEmpty) return;
    setState(() => _localPath = path);
    await _upload(path);
  }

  /// Upload the picked file for this stay + document type. On success the
  /// canonical server URL replaces the local preview.
  Future<void> _upload(String path) async {
    final stayId = widget.tenantStayId;
    // No stay context (e.g. opened standalone) → keep the local preview only.
    if (stayId == null || stayId.isEmpty) return;

    setState(() => _isUploading = true);
    try {
      final res = await MyStaysService.uploadLeaseDocument(
        tenantStayId: stayId,
        documentType: _documentType,
        file: File(path),
      );
      if (!mounted) return;
      if (res != null) {
        await _loadExisting();
        if (mounted) {
          setState(() => _localPath = null);
          ShowAppMessage.showToast(
            '$_title document uploaded',
            type: ToastType.success,
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _handleReplace() {
    const replaceConfirmSvg =
        '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.75 6.75H7.75C6.68913 6.75 5.67172 7.17143 4.92157 7.92157C4.17143 8.67172 3.75 9.68913 3.75 10.75V12.75M19.75 11.75V13.75C19.75 14.8109 19.3286 15.8283 18.5784 16.5784C17.8283 17.3286 16.8109 17.75 15.75 17.75H3.75" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M16.75 9.75L19.75 6.75L16.75 3.75M6.75 14.75L3.75 17.75L6.75 20.75" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
    showDialog(
      context: context,
      builder: (dialogContext) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context).utilityReplaceDialogTitle,
                  style: AppTextStyleSU.semiBold20(AppColors.textBlackColor),
                  textAlign: TextAlign.center,
                ),
                24.verticalSpace,
                Text(
                  AppLocalizations.of(context).utilityReplaceDialogMessage,
                  style: AppTextStyleSU.regular16(AppColors.textBlackColor),
                  textAlign: TextAlign.center,
                ),
                21.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 16.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context).cancel,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _pickDocument();
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 16.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          foregroundColor: AppColors.primaryColor,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.string(
                              replaceConfirmSvg,
                              height: 24.h,
                              width: 24.w,
                              colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor,
                                BlendMode.srcIn,
                              ),
                            ),
                            8.horizontalSpace,
                            Text(
                              AppLocalizations.of(context).utilityReplace,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSamplePreview() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.all(16.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.asset(_sampleImage, fit: BoxFit.contain),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasDocument =
        _localPath != null || (_remoteUrl != null && _remoteUrl!.isNotEmpty);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: _title),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            12.verticalSpace,
            _buildSamplePreview(),
            16.verticalSpace,
            _buildInstructions(),
            8.verticalSpace,
            _buildReadMoreToggle(),
            32.verticalSpace,
            _buildUploadCard(hasDocument),
            16.verticalSpace,
            _buildActionButtons(hasDocument),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildSamplePreview() {
    return GestureDetector(
      onTap: _showSamplePreview,
      child: Container(
        height: 200.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.activeBorderColor, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            children: [
              Center(
                child: Image.asset(
                  _sampleImage,
                  height: 200.h,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                top: 11.h,
                right: 11.w,
                child: Container(
                  height: 40.h,
                  width: 40.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.r),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: Center(
                        child: SvgIcon(
                          assetPath: ImagePath.expanded1,
                          height: 20.h,
                          width: 20.w,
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

  Widget _buildInstructions() {
    return Align(
      alignment: Alignment.centerLeft,
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.regular16(
            AppColors.primaryText,
            textHeight: 24 / 16,
          ),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).utilityInstructionsPrefix,
            ),
            TextSpan(
              text: _docNoun,
              style: AppTextStyleSU.semiBold16(
                AppColors.primaryText,
                textHeight: 24 / 16,
              ),
            ),
            TextSpan(
              text: AppLocalizations.of(context).utilityInstructionsSuffix,
            ),
            TextSpan(text: _isExpanded ? _mustIncludeText : '...'),
          ],
        ),
      ),
    );
  }

  Widget _buildReadMoreToggle() {
    return InkWell(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Text(
          _isExpanded
              ? AppLocalizations.of(context).utilityReadLess
              : AppLocalizations.of(context).utilityReadMore,
          style: AppTextStyleSU.regular16(
            AppColors.primaryText,
            isUnderline: true,
          ),
        ),
      ),
    );
  }

  Widget _buildUploadCard(bool hasDocument) {
    if (hasDocument) return _buildUploadedCard();
    return GestureDetector(
      onTap: _pickDocument,
      child: Container(
        width: 321.w,
        height: 204.h,
        decoration: BoxDecoration(
          color: AppColors.fieldBorderColor.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        ),
        padding: EdgeInsets.all(16.w),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                AppLocalizations.of(context).utilityStatement,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
            Center(child: _buildPlaceholderContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedCard() {
    return SizedBox(
      width: 321.w,
      height: 204.h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.227.r),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.activeBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(14.227.r),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: _buildUploadedContent()),
              if (_isUploading)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.35),
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                ),
              Positioned(
                top: 10.5.h,
                right: 10.5.w,
                child: GestureDetector(
                  onTap: _showUploadedPreview,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.r),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: Container(
                        height: 40.h,
                        width: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Center(
                          child: SvgIcon(
                            assetPath: ImagePath.expanded1,
                            height: 20.h,
                            width: 20.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 46.h,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Container(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyleSU.semiBold16(Colors.white),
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

  Widget _buildUploadedContent() {
    final local = _localPath;
    if (local != null) {
      if (_isImageSource(local)) {
        return Image.file(File(local), fit: BoxFit.cover);
      }
      return AbsorbPointer(
        child: SfPdfViewer.file(
          File(local),
          canShowScrollHead: false,
          canShowScrollStatus: false,
          canShowPaginationDialog: false,
          enableDoubleTapZooming: false,
          interactionMode: PdfInteractionMode.pan,
        ),
      );
    }
    final url = _remoteUrl!;
    if (_isImageSource(url)) {
      return Image.network(url, fit: BoxFit.cover);
    }
    return AbsorbPointer(
      child: SfPdfViewer.network(
        url,
        canShowScrollHead: false,
        canShowScrollStatus: false,
        canShowPaginationDialog: false,
        enableDoubleTapZooming: false,
        interactionMode: PdfInteractionMode.pan,
      ),
    );
  }

  void _showUploadedPreview() {
    final local = _localPath;
    final source = local ?? _remoteUrl;
    if (source == null) return;
    final isLocal = local != null;
    final isImage = _isImageSource(source);
    if (!isImage) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: CommonAppbar(title: _title),
            body: isLocal
                ? SfPdfViewer.file(File(source))
                : SfPdfViewer.network(source),
          ),
        ),
      );
      return;
    }
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(16.w),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: isLocal
              ? Image.file(File(source), fit: BoxFit.contain)
              : Image.network(source, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Future<void> _handleDownload() async {
    final local = _localPath;
    final url = _remoteUrl;
    final source = local ?? url;
    if (source == null) return;
    final isImage = _isImageSource(source);
    try {
      if (local != null) {
        // Local file: save images to the gallery, share other file types.
        if (isImage) {
          final saved = await DeviceStorage.saveDocumentToGallery(local);
          if (!mounted) return;
          ShowAppMessage.showToast(
            saved
                ? AppLocalizations.of(context).utilityImageSavedToPhotos
                : AppLocalizations.of(context).utilityFailedToSaveImage,
            type: saved ? ToastType.success : ToastType.error,
          );
        } else {
          await Share.shareXFiles([XFile(local)], text: '$_title document');
        }
      } else {
        // Remote document: share the URL so the user can open or save it.
        await Share.share(url!, subject: '$_title document');
      }
    } catch (e) {
      if (!mounted) return;
      ShowAppMessage.showToast(
        AppLocalizations.of(context).utilityFailedToDownloadDocument,
        type: ToastType.error,
      );
    }
  }

  Widget _buildPlaceholderContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.string(
          '''<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.8091 31.9993H35.0472M19.8091 38.0946H41.1424M19.8091 44.1898H28.952M50.2853 47.2374V25.9041L35.0472 10.666H19.8091C18.1925 10.666 16.6422 11.3082 15.4991 12.4513C14.356 13.5943 13.7139 15.1447 13.7139 16.7613V47.2374C13.7139 48.854 14.356 50.4043 15.4991 51.5474C16.6422 52.6905 18.1925 53.3327 19.8091 53.3327H44.1901C45.8066 53.3327 47.357 52.6905 48.5 51.5474C49.6431 50.4043 50.2853 48.854 50.2853 47.2374Z" stroke="#001D3D" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M35.0469 10.666V19.8089C35.0469 21.4254 35.6891 22.9758 36.8321 24.1189C37.9752 25.2619 39.5256 25.9041 41.1421 25.9041H50.285" stroke="#001D3D" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          height: 64.h,
          width: 64.w,
        ),
        17.verticalSpace,
        Text(
          AppLocalizations.of(context).utilityUploadOrScanDocument,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        8.verticalSpace,
        Text(
          AppLocalizations.of(context).utilityFileTypesOnly,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    );
  }

  Widget _buildActionButtons(bool hasDocument) {
    const replaceSvg =
        '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.4583 5.625H6.45833C5.57428 5.625 4.72643 5.97619 4.10131 6.60131C3.47619 7.22643 3.125 8.07428 3.125 8.95833V10.625M16.4583 9.79167V11.4583C16.4583 12.3424 16.1071 13.1902 15.482 13.8154C14.8569 14.4405 14.0091 14.7917 13.125 14.7917H3.125" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.9583 8.125L16.4583 5.625L13.9583 3.125M5.625 12.2917L3.125 14.7917L5.625 17.2917" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
    const uploadSvg =
        '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4 16.2422C2.79401 15.435 2 14.0602 2 12.5C2 10.1564 3.79151 8.23129 6.07974 8.01937C6.54781 5.17213 9.02024 3 12 3C14.9798 3 17.4522 5.17213 17.9203 8.01937C20.2085 8.23129 22 10.1564 22 12.5C22 14.0602 21.206 15.435 20 16.2422M8 16L12 12M12 12L16 16M12 12V21" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
    const downloadSvg =
        '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4 16.2422C2.79401 15.435 2 14.0602 2 12.5C2 10.1564 3.79151 8.23129 6.07974 8.01937C6.54781 5.17213 9.02024 3 12 3C14.9798 3 17.4522 5.17213 17.9203 8.01937C20.2085 8.23129 22 10.1564 22 12.5C22 14.0602 21.206 15.435 20 16.2422M8 12L12 16M12 16L16 12M12 16V7" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

    return SizedBox(
      width: 321.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ActionButton(
            label: AppLocalizations.of(context).utilityReplace,
            iconPath: replaceSvg,
            color: hasDocument ? AppColors.primaryText : AppColors.lightText,
            onTap: hasDocument ? _handleReplace : null,
            isBold: false,
          ),
          if (hasDocument)
            _ActionButton(
              label: AppLocalizations.of(context).utilityDownload,
              iconPath: downloadSvg,
              color: AppColors.primaryText,
              onTap: _handleDownload,
              isBold: true,
            )
          else
            _ActionButton(
              label: AppLocalizations.of(context).utilityUpload,
              iconPath: uploadSvg,
              color: AppColors.newPrimaryColor,
              onTap: _pickDocument,
              isBold: true,
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final String iconPath;
  final Color color;
  final VoidCallback? onTap;
  final bool isBold;

  const _ActionButton({
    required this.label,
    required this.iconPath,
    required this.color,
    required this.onTap,
    required this.isBold,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 50.h,
        width: 153.w,
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.string(
              iconPath,
              height: isBold ? 24.h : 20.h,
              width: isBold ? 24.w : 20.w,
              colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
            ),
            8.horizontalSpace,
            Text(
              label,
              style:
                  isBold
                      ? AppTextStyleSU.semiBold18(effectiveColor)
                      : AppTextStyleSU.regular18(effectiveColor),
            ),
          ],
        ),
      ),
    );
  }
}
