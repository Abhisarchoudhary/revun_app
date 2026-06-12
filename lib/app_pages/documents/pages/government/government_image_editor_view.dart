import 'dart:io';
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/government/government_camera_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/loading_indicator.dart';

enum ImageEditAction { crop, rotate, delete, download }

class GovernmentIdImageEditorView extends StatefulWidget {
  const GovernmentIdImageEditorView({
    super.key,
    this.imagePath,
    this.height,
    this.width,
    this.image,
    required this.documentSide,
    required this.documentType,
  });
  final String? imagePath;
  final Image? image;
  final int? height;
  final int? width;
  final DocumentSide documentSide;
  final GovernmentDocumentType documentType;

  @override
  State<GovernmentIdImageEditorView> createState() =>
      _GovernmentIdImageEditorViewState();
}

class _GovernmentIdImageEditorViewState
    extends State<GovernmentIdImageEditorView> {
  late CropController controller;
  ImageEditAction selectedAction = ImageEditAction.crop;
  late String imagePath;
  late Image image;
  @override
  void initState() {
    if (widget.image == null) {
      imagePath = widget.imagePath!;
      image = Image.file(File(imagePath));
    }
    controller = CropController(
      aspectRatio: 4 / 3,
      defaultCrop:
          widget.image == null
              ? Rect.fromLTRB(0.1, 0.1, 0.9, 0.9)
              : Rect.fromLTWH(0, 0, 1, 1),
    );
    super.initState();
  }

  // void onButtonClicked() async {
  //   if (selectedAction == ImageEditAction.crop && widget.image == null) {
  //     controller.croppedImage().then((croppedImage) {
  //       Navigator.of(context).pushReplacement(
  //         MaterialPageRoute(
  //           builder: (context) {
  //             return GovernmentIdImageEditorView(
  //               image: croppedImage,
  //               height: widget.height,
  //               width: widget.width,
  //               documentSide: widget.documentSide,
  //               documentType: widget.documentType,
  //             );
  //           },
  //         ),
  //       );
  //     });
  //   }
  //   else {
  //     // Show processing dialog
  //     // showDialog(
  //     //   context: context,
  //     //   barrierDismissible: false,
  //     //   builder: (context) => Center(
  //     //     child: Container(
  //     //       padding: EdgeInsets.all(20),
  //     //       decoration: BoxDecoration(
  //     //         color: Colors.white,
  //     //         borderRadius: BorderRadius.circular(10),
  //     //       ),
  //     //       child: Column(
  //     //         mainAxisSize: MainAxisSize.min,
  //     //         children: [
  //     //           CircularProgressIndicator(color: AppColors.primaryColor),
  //     //           SizedBox(height: 16),
  //     //           Text('Processing image...', style: AppTextStyleSU.regular14(AppColors.primaryText)),
  //     //         ],
  //     //       ),
  //     //     ),
  //     //   ),
  //     // );
  //
  //     // Crop and save the image
  //     final ui.Image image = await controller.croppedBitmap();
  //     final file = File(
  //       '${(await getTemporaryDirectory()).path}/${DateTime.now().millisecondsSinceEpoch}.png',
  //     );
  //     final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  //     if (byteData != null) {
  //       file.writeAsBytesSync(byteData.buffer.asUint8List());
  //     }
  //
  //     // Close processing dialog
  //     Navigator.of(context).pop();
  //
  //     // Save to state first
  //     context.read<DocumentsCubit>().setGovernmentId(
  //       file.path,
  //       widget.documentSide,
  //       documentType: widget.documentType,
  //     );
  //
  //     // Determine the correct type and subType
  //     String type = 'Government_id';  // Fixed type for government documents
  //     String subType = '';
  //
  //     // Determine subType based on document type and side
  //     if (widget.documentType == GovernmentDocumentType.canadianId) {
  //       subType = widget.documentSide == DocumentSide.front
  //           ? 'canadian_id_front'
  //           : 'canadian_id_back';
  //     } else if (widget.documentType == GovernmentDocumentType.secondaryId) {
  //       subType = widget.documentSide == DocumentSide.front
  //           ? 'secondary_id_front'
  //           : 'secondary_id_back';
  //     }
  //
  //     // Upload the image immediately
  //     bool uploadSuccess = await context.read<DocumentsCubit>().uploadSingleDocument(
  //       context: context,
  //       filePath: file.path,
  //       type: type,
  //       subType: subType,
  //       showDialog: false,
  //     );
  //
  //     if (uploadSuccess) {
  //       // Navigate to preview page
  //       Navigator.of(context).push(
  //         MaterialPageRoute(
  //           builder: (context) {
  //             return IdPreviewPageView(documentType: widget.documentType);
  //           },
  //         ),
  //       );
  //     } else {
  //       // Show error and stay on current page
  //       showDialog(
  //         context: context,
  //         builder: (context) => AlertDialog(
  //           title: Text('Upload Failed'),
  //           content: Text('Failed to upload the document. Would you like to try again?'),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(context),
  //               child: Text('Cancel'),
  //             ),
  //             TextButton(
  //               onPressed: () async {
  //                 Navigator.pop(context);
  //                 // Retry upload with same type and subType
  //                 await context.read<DocumentsCubit>().uploadSingleDocument(
  //                   context: context,
  //                   filePath: file.path,
  //                   type: type,
  //                   subType: subType,
  //                   showDialog: false,
  //                 );
  //               },
  //               child: Text('Retry'),
  //             ),
  //           ],
  //         ),
  //       );
  //     }
  //   }
  // }

  Future<void> _downloadImage() async {
    try {
      // Get the cropped image
      final ui.Image croppedImage = await controller.croppedBitmap();
      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        // Save to temporary directory
        final dir = await getTemporaryDirectory();
        final file = File(
          '${dir.path}/government_id_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await file.writeAsBytes(byteData.buffer.asUint8List());

        // Share the image (this will allow saving to gallery on most devices)
        await Share.shareXFiles([XFile(file.path)], text: 'Government ID');

        ShowAppMessage.showToast(
          "Image saved successfully",
          type: ToastType.success,
        );
      }
    } catch (e) {
      ShowAppMessage.showToast(
        "Failed to download image",
        type: ToastType.error,
      );
    }
  }

  void onButtonClicked(BuildContext context) async {
    if (selectedAction == ImageEditAction.crop && widget.image == null) {
      controller.croppedImage().then((croppedImage) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) {
              return GovernmentIdImageEditorView(
                image: croppedImage,
                height: widget.height,
                width: widget.width,
                documentSide: widget.documentSide,
                documentType: widget.documentType,
              );
            },
          ),
        );
      });
    } else {
      try {
        // Crop and save the image
        final ui.Image image = await controller.croppedBitmap();
        final file = File(
          '${(await getTemporaryDirectory()).path}/${DateTime.now().millisecondsSinceEpoch}.png',
        );
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          file.writeAsBytesSync(byteData.buffer.asUint8List());
        }

        // Save to state first
        context.read<DocumentsCubit>().setGovernmentId(
          file.path,
          widget.documentSide,
          documentType: widget.documentType,
        );

        // Determine the correct type and subType
        String type = 'Government_id'; // Fixed type for government documents
        String subType = '';

        // Determine subType based on document type and side
        if (widget.documentType == GovernmentDocumentType.canadianId) {
          subType =
              widget.documentSide == DocumentSide.front
                  ? 'canadian_id_front'
                  : 'canadian_id_back';
        } else if (widget.documentType == GovernmentDocumentType.secondaryId) {
          subType =
              widget.documentSide == DocumentSide.front
                  ? 'secondary_id_front'
                  : 'secondary_id_back';
        }

        // Upload the image immediately without showing dialog
        bool uploadSuccess = await context
            .read<DocumentsCubit>()
            .uploadSingleDocument(
              context: context,
              filePath: file.path,
              type: type,
              subType: subType,
              showDialog: false, // Don't show dialog
            );

        if (uploadSuccess) {
          Navigator.pop(context);
          Navigator.pop(context);
        }
      } catch (e) {
        // Show error dialog
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text(AppLocalizations.of(context).errorTitle),
                content: Text(
                  AppLocalizations.of(context).documentsImageProcessingError,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(AppLocalizations.of(context).ok),
                  ),
                ],
              ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title:
            widget.documentSide == DocumentSide.front
                ? AppLocalizations.of(context).documentsFrontOfId
                : AppLocalizations.of(context).documentsBackOfId,
        leading: InkWell(
          onTap: () {
            NavigationService.goBack;
          },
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
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final isLoading = state.isLoading ?? false;

          return Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Spacer(),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                  ),
                  child: Builder(
                    builder: (context) {
                      return AspectRatio(
                        aspectRatio:
                            widget.width != null && widget.height != null
                                ? widget.width! / widget.height!
                                : 4 / 3,
                        child: Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              width: 1.5.w,
                              color: AppColors.lightText,
                            ),
                          ),
                          child: CropImage(
                            controller: controller,
                            image: widget.image ?? image,
                            alwaysMove: true,
                            touchSize: 100,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Spacer(),
                16.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          selectedAction = ImageEditAction.crop;
                        });
                      },
                      child: Container(
                        height: 28.h,
                        width: 28.w,
                        decoration: BoxDecoration(
                          color:
                              selectedAction == ImageEditAction.crop
                                  ? AppColors.disableButtonColor
                                  : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SvgIcon(assetPath: ImagePath.cropImage),
                      ),
                    ),
                    32.horizontalSpace,
                    InkWell(
                      onTap: () {
                        setState(() {
                          selectedAction = ImageEditAction.rotate;
                          controller.rotateLeft();
                        });
                      },
                      child: Container(
                        height: 28.h,
                        width: 28.w,
                        decoration: BoxDecoration(
                          color:
                              selectedAction == ImageEditAction.rotate
                                  ? AppColors.disableButtonColor
                                  : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SvgIcon(assetPath: ImagePath.rotateImage),
                      ),
                    ),
                    32.horizontalSpace,
                    InkWell(
                      onTap: () {
                        setState(() {
                          selectedAction = ImageEditAction.delete;
                        });
                        showDialog(
                          context: context,
                          builder: (context) {
                            return DeleteDialog(
                              title:
                                  AppLocalizations.of(
                                    context,
                                  ).documentsDeletePhotoTitle,
                              subtitle:
                                  AppLocalizations.of(
                                    context,
                                  ).documentsDeletePhotoSubtitle,
                              btn2Text:
                                  AppLocalizations.of(context).documentsDelete,
                              btn1Text: AppLocalizations.of(context).cancel,
                              btn2Click: () {
                                // Navigator.of(context).pop();
                                Navigator.of(context).pop(); // Close dialog
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder:
                                        (context) => GovernmentIdCameraView(
                                          documentSide: widget.documentSide,
                                          documentType: widget.documentType,
                                        ),
                                  ),
                                );
                              },
                              btn1Click: () {
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 28.h,
                        width: 28.w,
                        decoration: BoxDecoration(
                          color:
                              selectedAction == ImageEditAction.delete
                                  ? AppColors.disableButtonColor
                                  : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SvgIcon(assetPath: ImagePath.deleteImage),
                      ),
                    ),
                    32.horizontalSpace,
                    InkWell(
                      onTap: () async {
                        setState(() {
                          selectedAction = ImageEditAction.download;
                        });
                        await _downloadImage();
                      },
                      child: Container(
                        height: 28.h,
                        width: 28.w,
                        decoration: BoxDecoration(
                          color:
                              selectedAction == ImageEditAction.download
                                  ? AppColors.disableButtonColor
                                  : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SvgIcon(assetPath: ImagePath.downloadIcon),
                      ),
                    ),
                  ],
                ),
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).documentsAdjustCornersHint,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(
                    AppColors.textgroundGrey,
                    textHeight: 20 / 14,
                  ),
                ),
                16.verticalSpace,
                Builder(
                  builder: (context) {
                    String buttonText = AppLocalizations.of(context).upload;
                    if (selectedAction == ImageEditAction.crop &&
                        widget.imagePath != null) {
                      buttonText = AppLocalizations.of(context).done;
                    }
                    return AppCommonButtonContainer(
                      text: "",
                      onPressed: () {
                        onButtonClicked(context);
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      child:
                          isLoading
                              ? const LoadingIndicator()
                              : Text(
                                buttonText,
                                style: AppTextStyleSU.semiBold16(Colors.white),
                              ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

