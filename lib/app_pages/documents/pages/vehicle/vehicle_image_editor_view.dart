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

class VehicleImageEditorView extends StatefulWidget {
  const VehicleImageEditorView({
    super.key,
    this.imagePath,
    this.height,
    this.width,
    this.image,
    required this.vehicleDocs,
  });
  final String? imagePath;
  final Image? image;
  final int? height;
  final int? width;
  final VehicleDocs vehicleDocs;

  @override
  State<VehicleImageEditorView> createState() => _VehicleImageEditorViewState();
}

class _VehicleImageEditorViewState extends State<VehicleImageEditorView> {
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

  // Updated onButtonClicked method for VehicleImageEditorView
  // void onButtonClicked() async {
  //   if (selectedAction == ImageEditAction.crop && widget.image == null) {
  //     controller.croppedImage().then((croppedImage) {
  //       Navigator.of(context).pushReplacement(
  //         MaterialPageRoute(
  //           builder: (context) {
  //             return VehicleImageEditorView(
  //               image: croppedImage,
  //               height: widget.height,
  //               width: widget.width,
  //               vehicleDocs: widget.vehicleDocs,
  //             );
  //           },
  //         ),
  //       );
  //     });
  //   } else {
  //     // Show processing dialog
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (context) => Center(
  //         child: Container(
  //           padding: EdgeInsets.all(20),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(10),
  //           ),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               CircularProgressIndicator(color: AppColors.primaryColor),
  //               SizedBox(height: 16),
  //               Text('Processing image...', style: AppTextStyleSU.regular14(AppColors.primaryText)),
  //             ],
  //           ),
  //         ),
  //       ),
  //     );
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
  //     context.read<DocumentsCubit>().setVehicleDocs(
  //       file.path,
  //       widget.vehicleDocs.id,
  //     );
  //
  //     // Determine the subType based on the vehicle make and number plate
  //     String subType = '';
  //     String makeFormatted = widget.vehicleDocs.make?.toLowerCase().replaceAll(' ', '_') ?? '';
  //     String plateFormatted = widget.vehicleDocs.numberPlate?.toLowerCase().replaceAll(' ', '_') ?? '';
  //
  //     if (makeFormatted.contains('honda')) {
  //       subType = 'vehicle_honda_${plateFormatted}';
  //     } else if (makeFormatted.contains('bmw')) {
  //       subType = 'vehicle_bmw_${plateFormatted}';
  //     } else {
  //       // Fallback subType if make doesn't match known patterns
  //       subType = 'vehicle_${widget.vehicleDocs.id}_${makeFormatted}';
  //     }
  //
  //     // Upload the image immediately
  //     bool uploadSuccess = await context.read<DocumentsCubit>().uploadSingleDocument(
  //       context: context,
  //       filePath: file.path,
  //       type: 'Vehicle_Documents',
  //       subType: subType,
  //       showDialog: true,
  //     );
  //
  //     if (uploadSuccess) {
  //       // Show success message
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Vehicle ownership document uploaded successfully!'),
  //           backgroundColor: Colors.green,
  //           duration: Duration(seconds: 2),
  //         ),
  //       );
  //
  //       // Navigate to preview page
  //       Navigator.of(context).push(
  //         MaterialPageRoute(
  //           builder: (context) {
  //             return VehiclePreviewPageView();
  //           },
  //         ),
  //       );
  //     } else {
  //       // Show error and retry dialog
  //       showDialog(
  //         context: context,
  //         builder: (context) => AlertDialog(
  //           title: Text('Upload Failed'),
  //           content: Text('Failed to upload the vehicle ownership document. Would you like to try again?'),
  //           actions: [
  //             TextButton(
  //               onPressed: () {
  //                 Navigator.pop(context);
  //                 // Navigate to preview page even if upload failed (document is saved locally)
  //                 Navigator.of(context).push(
  //                   MaterialPageRoute(
  //                     builder: (context) {
  //                       return VehiclePreviewPageView();
  //                     },
  //                   ),
  //                 );
  //               },
  //               child: Text('Skip'),
  //             ),
  //             TextButton(
  //               onPressed: () async {
  //                 Navigator.pop(context);
  //                 // Retry upload
  //                 bool retrySuccess = await context.read<DocumentsCubit>().uploadSingleDocument(
  //                   context: context,
  //                   filePath: file.path,
  //                   type: 'Vehicle_Documents',
  //                   subType: subType,
  //                   showDialog: true,
  //                 );
  //
  //                 if (retrySuccess) {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(
  //                       content: Text('Vehicle document uploaded successfully!'),
  //                       backgroundColor: Colors.green,
  //                       duration: Duration(seconds: 2),
  //                     ),
  //                   );
  //
  //                   // Navigate to preview page
  //                   Navigator.of(context).push(
  //                     MaterialPageRoute(
  //                       builder: (context) {
  //                         return VehiclePreviewPageView();
  //                       },
  //                     ),
  //                   );
  //                 }
  //               },
  //               child: Text('Retry'),
  //             ),
  //           ],
  //         ),
  //       );
  //     }
  //   }
  // }

  void onButtonClicked(BuildContext context) async {
    // Set loading state immediately
    setState(() {
      _isLoading = true;
    });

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
      context.read<DocumentsCubit>().setVehicleDocs(
        file.path,
        widget.vehicleDocs.id,
      );

      // Determine the subType based on the vehicle make and number plate
      String subType = '';
      String makeFormatted =
          widget.vehicleDocs.make?.toLowerCase().replaceAll(' ', '_') ?? '';
      String plateFormatted =
          widget.vehicleDocs.numberPlate?.toLowerCase().replaceAll(' ', '_') ??
          '';

      if (makeFormatted.contains('honda')) {
        subType = 'vehicle_honda_${plateFormatted}';
      } else if (makeFormatted.contains('bmw')) {
        subType = 'vehicle_bmw_${plateFormatted}';
      } else {
        // Fallback subType if make doesn't match known patterns
        subType = 'vehicle_${widget.vehicleDocs.id}_${makeFormatted}';
      }

      // Upload the image immediately without showing dialog
      bool uploadSuccess = await context
          .read<DocumentsCubit>()
          .uploadSingleDocument(
            context: context,
            filePath: file.path,
            type: 'Vehicle_Documents',
            subType: subType,
            showDialog: false, // Don't show dialog
          );

      if (uploadSuccess) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vehicle ownership document uploaded successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      // Show error dialog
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
      // Reset loading state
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
        title: "Honda civic - ABCX 123",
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
                // Text(
                //   "Please adjust the corners to ensure the document fits perfectly within the lines for an accurate capture.",
                //   textAlign: TextAlign.center,
                //   style: AppTextStyleSU.regular14(
                //     AppColors.lightText,
                //     textHeight: 20 / 14,
                //   ),
                // ),
                16.verticalSpace,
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
