import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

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
                    SizedBox(
                      height: 40.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold20(
                                AppColors.primaryText,
                                textHeight: 24 / 20,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                borderRadius: BorderRadius.circular(50),
                                child: SvgIcon(
                                  assetPath: ImagePath.closeSVGIcon,
                                  height: 24.h,
                                  width: 24.w,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (showCloseButton == false) ...[
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                    ),
                  ],
                  24.verticalSpace,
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
                              height: 50,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              child: Center(
                                child: Text(
                                  btn1Text,
                                  style: AppTextStyleSU.regular18(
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
                              height: 50,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              child: Center(
                                child: FittedBox(
                                  child: Text(
                                    btn2Text,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.errorColor,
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
