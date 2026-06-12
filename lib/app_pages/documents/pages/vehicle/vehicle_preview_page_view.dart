import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:revun/utils/storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/vehicle/vehicle_detail_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class VehiclePreviewPageView extends StatefulWidget {
  const VehiclePreviewPageView({super.key});

  @override
  State<VehiclePreviewPageView> createState() => _VehiclePreviewPageViewState();
}

class _VehiclePreviewPageViewState extends State<VehiclePreviewPageView> {
  bool _isExpanded = false;

  int _calculateProgress(VehicleDocs vehicleDoc) {
    return (vehicleDoc.vehicleDoc != null && vehicleDoc.vehicleDoc!.isNotEmpty)
        ? 100
        : 0;
  }

  void _openVehicleDialog(int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VehicleDetailPage(vehicleIndex: index),
      ),
    );
  }

  void onDelete(VehicleDocs vehicleDocs) {
    showDialog(
      context: context,
      builder: (context) {
        return DeleteDialog(
          showCloseButton: true,
          title: AppLocalizations.of(context).documentsDeleteItemConfirmTitle,
          subtitle:
              AppLocalizations.of(context).documentsDeleteItemConfirmSubtitle,
          btn2Text: AppLocalizations.of(context).documentsReplace,
          btn2Click: () {
            Navigator.pop(context);
            context.read<DocumentsCubit>().onClickVehicleDocUploadIcon(
              context,
              vehicleDocs,
            );
          },
          btn1Text: AppLocalizations.of(context).documentsDelete,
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
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).documentsOwnershipOfVehicle,
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          List<VehicleDocs>? vehicleDocs = state.vehicleDocsList;
          if (vehicleDocs == null || vehicleDocs.isEmpty) {
            return Center(
              child: Text(
                AppLocalizations.of(context).documentsNoVehiclesFound,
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
                                text: AppLocalizations.of(
                                  context,
                                ).documentsVehicleOwnershipDescPart1,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).documentsVehicleOwnershipDescLegal,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                  textHeight: 24 / 16,
                                ),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).documentsVehicleOwnershipDescPart2,
                              ),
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
                                  text: AppLocalizations.of(
                                    context,
                                  ).documentsVehicleOwnershipDescCertificate,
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
                              _isExpanded
                                  ? AppLocalizations.of(context).documentsReadLess
                                  : AppLocalizations.of(context).documentsReadMore,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryColor,
                              ).copyWith(decoration: TextDecoration.underline),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).documentsSelectVehicleToUploadOwnership,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 16,
                      ),
                    ),
                  ),
                  24.verticalSpace,
                  // Vehicle List with Progress
                  ...vehicleDocs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final vehicleDoc = entry.value;
                    final progress = _calculateProgress(vehicleDoc);
                    final title =
                        "${vehicleDoc.make ?? 'Vehicle'} - ${vehicleDoc.numberPlate ?? ''}";

                    return InkWell(
                      onTap: () => _openVehicleDialog(index),
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 48.w,
                              height: 48.h,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 48.w,
                                    height: 48.h,
                                    child: CircularProgressIndicator(
                                      value: progress / 100,
                                      strokeWidth: 4,
                                      backgroundColor:
                                          AppColors.fieldBorderColor,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                  if (progress == 100)
                                    SizedBox(
                                      width: 38.w,
                                      height: 38.h,
                                      child: Icon(
                                        Icons.check,
                                        color: AppColors.primaryColor,
                                        size: 25.sp,
                                      ),
                                    )
                                  else
                                    Text(
                                      "$progress%",
                                      style: AppTextStyleSU.semiBold12(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            16.horizontalSpace,
                            Expanded(
                              child: Text(
                                title,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            8.horizontalSpace,
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.primaryColor,
                              size: 24.sp,
                            ),
                          ],
                        ),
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
        await Share.shareXFiles(
          [XFile(filePath)],
          text: AppLocalizations.of(context).documentsVehicleDocument,
        );
        log('✅ PDF shared successfully');
        ShowAppMessage.showToast(
          AppLocalizations.of(context).documentsPdfSharedSuccessfully,
          type: ToastType.success,
        );
      } else {
        log('💾 Saving image to gallery...');
        final saved = await DeviceStorage.saveDocumentToGallery(filePath);

        if (saved) {
          log('✅ Image saved successfully');
          ShowAppMessage.showToast(
            AppLocalizations.of(context).documentsImageSavedToPhotos,
            type: ToastType.success,
          );
        } else {
          log('❌ Failed to save image (returned false)');
          ShowAppMessage.showToast(
            AppLocalizations.of(context).documentsFailedToSaveImage,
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
            AppLocalizations.of(context).documentsDownload,
            style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }
}
