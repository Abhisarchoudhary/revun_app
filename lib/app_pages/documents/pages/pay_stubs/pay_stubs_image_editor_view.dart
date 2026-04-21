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
import 'package:rypm_app/common_widget/delete_dialog.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../../../common_widget/loading_indicator.dart';

class PayStubsImageEditorView extends StatefulWidget {
  const PayStubsImageEditorView({
    super.key,
    this.imagePath,
    this.height,
    this.width,
    this.image,
    required this.payStubsDocs,
    required this.index,
  });
  final String? imagePath;
  final Image? image;
  final int? height;
  final int? width;
  final PayStubsDocs payStubsDocs;
  final int index;

  @override
  State<PayStubsImageEditorView> createState() =>
      _PayStubsImageEditorViewState();
}

class _PayStubsImageEditorViewState extends State<PayStubsImageEditorView> {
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

  // Updated onButtonClicked method for PayStubsImageEditorView
  // void onButtonClicked() async {
  //   if (selectedAction == ImageEditAction.crop && widget.image == null) {
  //     controller.croppedImage().then((croppedImage) {
  //       Navigator.of(context).pushReplacement(
  //         MaterialPageRoute(
  //           builder: (context) {
  //             return PayStubsImageEditorView(
  //               image: croppedImage,
  //               height: widget.height,
  //               width: widget.width,
  //               payStubsDocs: widget.payStubsDocs,
  //               index: widget.index,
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
  //     context.read<DocumentsCubit>().setPayStubsDocs(
  //       file.path,
  //       widget.payStubsDocs.id,
  //       widget.index,
  //     );
  //
  //     // Determine the subType based on the pay stub title and index
  //     String subType = '';
  //     if (widget.payStubsDocs.title?.toLowerCase().contains('royal york') == true) {
  //       subType = 'royal_york_pay_stub_${widget.index + 1}'; // index is 0-based, subType uses 1-based
  //     } else if (widget.payStubsDocs.title?.toLowerCase().contains('td bank') == true) {
  //       subType = 'td_bank_pay_stub_${widget.index + 1}';
  //     } else {
  //       subType = 'pay_stub_${widget.payStubsDocs.id}_${widget.index + 1}';
  //     }
  //
  //     // Upload the image immediately
  //     bool uploadSuccess = await context.read<DocumentsCubit>().uploadSingleDocument(
  //       context: context,
  //       filePath: file.path,
  //       type: 'Pay_Stubs',
  //       subType: subType,
  //       showDialog: true,
  //     );
  //
  //     if (uploadSuccess) {
  //       // Show success message
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Pay stub uploaded successfully!'),
  //           backgroundColor: Colors.green,
  //           duration: Duration(seconds: 2),
  //         ),
  //       );
  //
  //       // Navigate to preview page
  //       Navigator.of(context).push(
  //         MaterialPageRoute(
  //           builder: (context) {
  //             return PayStubsPreviewPageView();
  //           },
  //         ),
  //       );
  //     } else {
  //       // Show error and retry dialog
  //       showDialog(
  //         context: context,
  //         builder: (context) => AlertDialog(
  //           title: Text('Upload Failed'),
  //           content: Text('Failed to upload the pay stub. Would you like to try again?'),
  //           actions: [
  //             TextButton(
  //               onPressed: () {
  //                 Navigator.pop(context);
  //                 // Navigate to preview page even if upload failed (document is saved locally)
  //                 Navigator.of(context).push(
  //                   MaterialPageRoute(
  //                     builder: (context) {
  //                       return PayStubsPreviewPageView();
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
  //                   type: 'Pay_Stubs',
  //                   subType: subType,
  //                   showDialog: true,
  //                 );
  //
  //                 if (retrySuccess) {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(
  //                       content: Text('Pay stub uploaded successfully!'),
  //                       backgroundColor: Colors.green,
  //                       duration: Duration(seconds: 2),
  //                     ),
  //                   );
  //
  //                   // Navigate to preview page
  //                   Navigator.of(context).push(
  //                     MaterialPageRoute(
  //                       builder: (context) {
  //                         return PayStubsPreviewPageView();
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
      context.read<DocumentsCubit>().setPayStubsDocs(
        file.path,
        widget.payStubsDocs.id,
        widget.index,
      );

      // Determine the subType based on the pay stub title and index
      String subType = '';
      if (widget.payStubsDocs.title?.toLowerCase().contains('royal york') ==
          true) {
        subType =
            'royal_york_pay_stub_${widget.index + 1}'; // index is 0-based, subType uses 1-based
      } else if (widget.payStubsDocs.title?.toLowerCase().contains('td bank') ==
          true) {
        subType = 'td_bank_pay_stub_${widget.index + 1}';
      } else {
        subType = 'pay_stub_${widget.payStubsDocs.id}_${widget.index + 1}';
      }

      // Upload the image immediately without showing dialog
      bool uploadSuccess = await context
          .read<DocumentsCubit>()
          .uploadSingleDocument(
            context: context,
            filePath: file.path,
            type: 'Pay_Stubs',
            subType: subType,
            showDialog: false, // Don't show dialog
          );

      if (uploadSuccess) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pay stub uploaded successfully!'),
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
        title: "Pay Stubs",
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
