import 'dart:io';
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/documents/pages/government/government_image_editor_view.dart'
    show ImageEditAction;
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../../../common_widget/loading_indicator.dart';

class ImmigrationImageEditorView extends StatefulWidget {
  const ImmigrationImageEditorView({
    super.key,
    this.imagePath,
    this.height,
    this.width,
    this.image,
    required this.immigrationDocument,
  });
  final String? imagePath;
  final Image? image;
  final int? height;
  final int? width;
  final ImmigrationDocument immigrationDocument;

  @override
  State<ImmigrationImageEditorView> createState() =>
      _ImmigrationImageEditorViewState();
}

class _ImmigrationImageEditorViewState
    extends State<ImmigrationImageEditorView> {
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

      context.read<DocumentsCubit>().setImmigrationDocument(
        file.path,
        widget.immigrationDocument.id,
      );

      bool uploadSuccess = await context
          .read<DocumentsCubit>()
          .uploadSingleDocument(
            context: context,
            filePath: file.path,
            type: 'Immigration',
            subType: 'immigration_document',
            showDialog: false,
          );

      if (uploadSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Immigration document uploaded successfully!'),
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
              title: Text('Error'),
              content: Text(
                'An error occurred while processing the image. Please try again.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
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
        title: "Immigration",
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
                              title: "Delete This Photo?",
                              subtitle:
                                  "Are you sure you want to Delete This Photo?",
                              btn2Text: "Delete",
                              btn1Text: "Cancel",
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
                  "Please adjust the corners to ensure the document fits perfectly within the lines for an accurate capture.",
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
                            "Upload",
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
                              height: 16.h,
                              width: 16.w,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  20.verticalSpace,
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Material(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (btn1Click != null) {
                                btn1Click!();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Container(
                              height: 42,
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
                        ),
                        16.horizontalSpace,
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (btn2Click != null) {
                                btn2Click!();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Container(
                              height: 42,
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
