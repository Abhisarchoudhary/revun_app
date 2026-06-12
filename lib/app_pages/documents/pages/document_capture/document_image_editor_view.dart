import 'dart:io';
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_capture_config.dart';
import 'package:revun/app_pages/documents/pages/government/government_image_editor_view.dart'
    show ImageEditAction;
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/loading_indicator.dart';

/// Shared crop / rotate image editor shown after an image is captured or
/// picked. The [config] decides the upload type and where the cropped file
/// is persisted. Replaces the per-type immigration / income editor copies.
class DocumentImageEditorView extends StatefulWidget {
  const DocumentImageEditorView({
    super.key,
    this.imagePath,
    this.height,
    this.width,
    this.image,
    required this.config,
  });
  final String? imagePath;
  final Image? image;
  final int? height;
  final int? width;
  final DocumentCaptureConfig config;

  @override
  State<DocumentImageEditorView> createState() =>
      _DocumentImageEditorViewState();
}

class _DocumentImageEditorViewState extends State<DocumentImageEditorView> {
  late CropController controller;
  ImageEditAction selectedAction = ImageEditAction.crop;
  late String imagePath;
  late Image image;
  bool _isLoading = false;

  @override
  void initState() {
    if (widget.image == null) {
      imagePath = widget.imagePath!;
      image = Image.file(File(imagePath));
    }
    controller = CropController(
      aspectRatio: null,
      defaultCrop:
          widget.image == null
              ? Rect.fromLTRB(0.1, 0.1, 0.9, 0.9)
              : Rect.fromLTWH(0, 0, 1, 1),
    );
    super.initState();
  }

  void onButtonClicked(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final ui.Image image = await controller.croppedBitmap();
      final file = File(
        '${(await getTemporaryDirectory()).path}/${DateTime.now().millisecondsSinceEpoch}.png',
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        file.writeAsBytesSync(byteData.buffer.asUint8List());
      }

      final cubit = context.read<DocumentsCubit>();
      widget.config.saveToState(cubit, file.path);

      bool uploadSuccess = await cubit.uploadSingleDocument(
        context: context,
        filePath: file.path,
        type: widget.config.uploadType,
        subType: widget.config.subType,
        showDialog: false,
      );

      if (uploadSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.config.successMessage),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(AppLocalizations.of(context).documentsErrorTitle),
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: widget.config.title,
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
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                20.verticalSpace,
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 488.h),
                  child: AspectRatio(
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
                  ),
                ),
                30.verticalSpace,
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
                          controller.aspectRatio = null;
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
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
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
                        child: SvgIcon(assetPath: ImagePath.deleteIcon2),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).documentsAdjustCorners,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(
                    AppColors.textgroundGrey,
                    textHeight: 20 / 14,
                  ),
                ),
                20.verticalSpace,
                AppCommonButtonContainer(
                  text: "",
                  fontStyle: AppTextStyleSU.semiBold18(
                    AppColors.textWhiteColor,
                  ),
                  backgroundColor: AppColors.newPrimaryColor,
                  onPressed: () {
                    onButtonClicked(context);
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  child:
                      _isLoading
                          ? const LoadingIndicator()
                          : Text(
                            AppLocalizations.of(context).documentsUpload,
                            style: AppTextStyleSU.semiBold16(Colors.white),
                          ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
