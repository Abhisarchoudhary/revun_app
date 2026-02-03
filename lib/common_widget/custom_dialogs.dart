import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class CustomDialogs {
  /// Shows a success dialog with consistent styling
  static void showSuccessDialog({
    required BuildContext context,
    required String message,
    String? buttonText,
    VoidCallback? onButtonPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Dialog(
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Success icon
                  Container(
                    width: 64.w,
                    height: 64.h,
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: Colors.green, size: 32.w),
                  ),
                  16.verticalSpace,
                  // Message
                  Text(
                    message,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  // Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      onButtonPressed?.call();
                    },
                    child: Text(
                      buttonText ?? "OK",
                      style: AppTextStyleSU.semiBold16(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Shows a confirmation dialog with consistent styling
  static void showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            contentPadding: EdgeInsets.all(16.w),
            content: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: BoxConstraints(maxWidth: 400.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    title,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                  16.verticalSpace,
                  // Message
                  Text(
                    message,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  // Action buttons
                  Row(
                    children: [
                      // Cancel button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            onCancel?.call();
                          },
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: AppColors.lightGrayBorderColor,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                cancelText ?? "Cancel",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      12.horizontalSpace,
                      // Confirm button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            onConfirm?.call();
                          },
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                confirmText ?? "Confirm",
                                style: AppTextStyleSU.semiBold16(Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  /// Shows a customizable dislike dialog
  static void showDislikeDialog({
    required BuildContext context,
    String? title1,
    String? title2,
    String? message1,
    String? message2,
    TextSpan? message1RichText,
    TextSpan? message2RichText,
    String? leftButtonText,
    String? rightButtonText,
    VoidCallback? onLeftButtonTap,
    VoidCallback? onRightButtonTap,
    VoidCallback? onCloseTap,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            contentPadding: EdgeInsets.all(16.w),
            content: Container(
              width:
                  MediaQuery.of(context).size.width *
                  0.85, // 85% of screen width
              constraints: BoxConstraints(
                maxWidth: 400.w, // Maximum width constraint
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(),
                      Column(
                        children: [
                          // Title
                          Text(
                            title1 ?? "Swiped left",
                            style: AppTextStyleSU.regular20(
                              AppColors.primaryText,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            title2 ?? "Not interested",
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          onCloseTap?.call();
                        },
                        child: Container(
                          width: 24.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: AppColors.primaryText,
                            size: 20.w,
                          ),
                        ),
                      ),
                    ],
                  ),

                  16.verticalSpace,

                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "You've chosen ",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        TextSpan(
                          text: "not to connect",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        TextSpan(
                          text: " with this profile as a roommate.",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  if (message2RichText != null)
                    RichText(
                      textAlign: TextAlign.center,
                      text: message2RichText,
                    )
                  else
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "This profile will now appear in your \n",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 20 / 16,
                            ),
                          ),
                          TextSpan(
                            text: "Disliked List.",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 20 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  24.verticalSpace,
                  // Action buttons
                  Row(
                    children: [
                      // Left button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            onLeftButtonTap?.call();
                          },
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.primaryColor),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                leftButtonText ?? "Disliked List",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      12.horizontalSpace,
                      // Right button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            onRightButtonTap?.call();
                          },
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20.w,
                                ),
                                8.horizontalSpace,
                                Text(
                                  rightButtonText ?? "Dislike",
                                  style: AppTextStyleSU.semiBold16(
                                    Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  static void showLikeDialog({
    required BuildContext context,
    String? title1,
    String? title2,
    String? message1,
    String? message2,
    TextSpan? message1RichText,
    TextSpan? message2RichText,
    String? leftButtonText,
    String? rightButtonText,
    VoidCallback? onLeftButtonTap,
    VoidCallback? onRightButtonTap,
    VoidCallback? onCloseTap,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            contentPadding: EdgeInsets.all(16.w),
            content: Container(
              width:
                  MediaQuery.of(context).size.width *
                  0.85, // 85% of screen width
              constraints: BoxConstraints(
                maxWidth: 400.w, // Maximum width constraint
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(),
                      Column(
                        children: [
                          // Title
                          Text(
                            title1 ?? "",
                            style: AppTextStyleSU.regular20(
                              AppColors.primaryText,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            title2 ?? "interested",
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          onCloseTap?.call();
                        },
                        child: Container(
                          width: 24.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: AppColors.primaryText,
                            size: 20.w,
                          ),
                        ),
                      ),
                    ],
                  ),

                  16.verticalSpace,

                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              "You’ve shown interest in this profile as a potential roommate.",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  if (message2RichText != null)
                    RichText(
                      textAlign: TextAlign.center,
                      text: message2RichText,
                    )
                  else
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "This profile is now saved in your ",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 20 / 16,
                            ),
                          ),
                          TextSpan(
                            text: "Liked List.",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 20 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  24.verticalSpace,
                  // Action buttons
                  Row(
                    children: [
                      // Left button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            onLeftButtonTap?.call();
                          },
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.primaryColor),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                leftButtonText ?? "Disliked List",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      12.horizontalSpace,
                      // Right button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            onRightButtonTap?.call();
                          },
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.star,
                                  color: AppColors.textWhiteColor,
                                  size: 24.w,
                                ),
                                8.horizontalSpace,
                                Text(
                                  rightButtonText ?? "Dislike",
                                  style: AppTextStyleSU.semiBold16(
                                    Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class ShowLikedDialog extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ShowLikedDialog({
    super.key,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(),
                  Column(
                    children: [
                      Text(
                        "Swiped left",
                        style: AppTextStyleSU.regular20(
                          AppColors.textBlackColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      4.verticalSpace,
                      Text(
                        "Not interested",
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textBlackColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2.13, sigmaY: 2.13),
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 16.w),
                            child: Container(
                              width: 28.w,
                              height: 28.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0x4D001D3D), // #001D3D4D
                              ),
                              child: Icon(
                                Icons.close,
                                color: AppColors.textWhiteColor,
                                size: 18.w,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Close Icon (top-right)
              24.verticalSpace,

              // Description
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "You've chosen ",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text: "not to connect",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text: " with this profile as a roommate.",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ],
                ),
              ),
              16.verticalSpace,
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "This profile will now appear in your \n",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text: "Disliked List.",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,

              // Buttons row
              Row(
                children: [
                  // Outlined "Disliked List" button
                  Expanded(
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.primaryColor),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Center(
                          child: Text(
                            "Disliked List",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: OutlinedButton(
                  //     style: OutlinedButton.styleFrom(
                  //       foregroundColor: const Color(0xFF001C3D),
                  //       side: const BorderSide(
                  //         color: Color(0xFF001C3D),
                  //         width: 1.5,
                  //       ),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12.r),
                  //       ),
                  //       padding: const EdgeInsets.symmetric(
                  //         horizontal: 24,
                  //         vertical: 17,
                  //       ),
                  //     ),
                  //     onPressed: onCancel,
                  //     child: Text(
                  //       "Disliked List",
                  //       style: AppTextStyleSU.semiBold16(
                  //         const Color(0xFF001C3D),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  12.horizontalSpace,

                  // Filled "Dislike" button
                  Expanded(
                    child: GestureDetector(
                      onTap: onConfirm,
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.clear,
                              color: AppColors.textWhiteColor,
                              size: 24.w,
                            ),
                            8.horizontalSpace,
                            Text(
                              "Dislike",
                              style: AppTextStyleSU.semiBold16(Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShowDislikedDialog extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ShowDislikedDialog({
    super.key,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(),
                  Column(
                    children: [
                      Text(
                        "Swiped right",
                        style: AppTextStyleSU.regular20(
                          AppColors.textBlackColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      4.verticalSpace,
                      Text(
                        "Interested",
                        style: AppTextStyleSU.semiBold20(
                          AppColors.textBlackColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2.13, sigmaY: 2.13),
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 16.w),
                            child: Container(
                              width: 28.w,
                              height: 28.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0x4D001D3D), // #001D3D4D
                              ),
                              child: Icon(
                                Icons.close,
                                color: AppColors.textWhiteColor,
                                size: 18.w,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Align(
                  //   alignment: Alignment.topRight,
                  //   child: GestureDetector(
                  //     onTap: () => Navigator.pop(context),
                  //     child: Padding(
                  //       padding: EdgeInsets.only(bottom: 16.w),
                  //       child: Container(
                  //         width: 28.w,
                  //         height: 28.w,
                  //         decoration: const BoxDecoration(
                  //           shape: BoxShape.circle,
                  //           color: Color(0xFFF2F4F7),
                  //         ),
                  //         child: Icon(
                  //           Icons.close,
                  //           color: AppColors.textWhiteColor,
                  //           size: 18.w,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),

              // Close Icon (top-right)
              24.verticalSpace,

              // Description
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          "You’ve shown interest in this profile as a potential roommate.",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ],
                ),
              ),
              16.verticalSpace,
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "This profile is now saved in your ",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                    TextSpan(
                      text: "Liked List.",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,

              // Buttons row
              Row(
                children: [
                  // Outlined "Disliked List" button
                  Expanded(
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.primaryColor),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Center(
                          child: Text(
                            "Liked List",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: OutlinedButton(
                  //     style: OutlinedButton.styleFrom(
                  //       foregroundColor: const Color(0xFF001C3D),
                  //       side: const BorderSide(
                  //         color: Color(0xFF001C3D),
                  //         width: 1.5,
                  //       ),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12.r),
                  //       ),
                  //       padding: const EdgeInsets.symmetric(
                  //         horizontal: 24,
                  //         vertical: 17,
                  //       ),
                  //     ),
                  //     onPressed: onCancel,
                  //     child: Text(
                  //       "Liked Listt",
                  //       style: AppTextStyleSU.semiBold16(
                  //         const Color(0xFF001C3D),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  12.horizontalSpace,

                  // Filled "Dislike" button
                  Expanded(
                    child: GestureDetector(
                      onTap: onConfirm,
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgIcon(
                              assetPath: ImagePath.star,
                              height: 22.h,
                              width: 22.w,
                              color: AppColors.textWhiteColor,
                            ),
                            // Icon(
                            //   Icons.star,
                            //   color: AppColors.textWhiteColor,
                            //   size: 24.w,
                            // ),
                            10.horizontalSpace,
                            Padding(
                              padding: EdgeInsets.only(top: 6.h),
                              child: Text(
                                "Like",
                                style: AppTextStyleSU.semiBold16(Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: ElevatedButton.icon(
                  //     icon: Icon(Icons.star, size: 24.w, color: Colors.white),
                  //     label: Padding(
                  //       padding: EdgeInsets.only(top: 6.h),
                  //       child: Text(
                  //         "Like",
                  //         style: AppTextStyleSU.semiBold16(
                  //           AppColors.textWhiteColor,
                  //         ),
                  //       ),
                  //     ),

                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: const Color(0xFF001C3D),
                  //       foregroundColor: Colors.white,
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12.r),
                  //       ),
                  //       padding: const EdgeInsets.symmetric(
                  //         horizontal: 24,
                  //         vertical: 17,
                  //       ),
                  //     ),
                  //     onPressed: onConfirm,
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
