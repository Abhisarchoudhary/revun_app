import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class DeleteFromWishlistDialog extends StatelessWidget {
  final String titleText;
  final String? confirmSubText;
  final VoidCallback onDeletePressed;
  final VoidCallback onCancelPressed;
  const DeleteFromWishlistDialog({
    super.key,
    required this.titleText,
    required this.onDeletePressed,
    this.confirmSubText,
    required this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    titleText ?? AppLocalizations.of(context).wishlistDeleteFromWishlistTitle,
                    style: AppTextStyleSU.semiBold20(AppColors.textBlackColor),
                  ),
                  24.verticalSpace,
                  // Text("This will remove property from this collection and move them to Ontario. Properties will still be saved in “$wishlistName”",style: AppTextStyleSU.regular14(AppColors.textBlackColor),),
                  Text(
                    confirmSubText ?? AppLocalizations.of(context).wishlistDeleteConfirmSubtext,
                    style: AppTextStyleSU.regular16(AppColors.textBlackColor,textHeight: 1.25),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: AppCommonTextButton(
                          text: AppLocalizations.of(context).cancel,
                          onPressed: onCancelPressed,
                          borderRadius: BorderRadius.circular(16.r),
                          fontStyle: AppTextStyleSU.regular18(AppColors.primaryText),
                        ),
                      ),
                      24.horizontalSpace,
                      Expanded(
                        child: AppCommonTextButton(
                          text: AppLocalizations.of(context).wishlistDelete,
                          onPressed: onDeletePressed,
                          borderRadius: BorderRadius.circular(16.r),
                          textColor: AppColors.errorColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
