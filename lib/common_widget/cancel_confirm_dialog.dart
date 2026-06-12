import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/your_tour/widgets/tour_list_widget.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart' show Tour;
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class CancelConfirmDialog extends StatelessWidget {
  final Tour tour;
  final VoidCallback firstButtonTap;
  final VoidCallback secondButtonTap;

  const CancelConfirmDialog({
    super.key,
    required this.firstButtonTap,
    required this.secondButtonTap,
    required this.tour,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(),
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      24.horizontalSpace,
                      RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(context).commonTourPrefix,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(context).commonCanceled,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.errorColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            color: AppColors.primaryColor,
                            height: 14.h,
                            width: 14.w,
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      AppLocalizations.of(context).commonTourCanceledRescheduleMessage,
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                    ),
                  ),
                  24.verticalSpace,
                  TourListWidget(
                    tour: tour,
                    showTourLabel: false,
                    showLabel: false,
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: AppCommonTextButton(
                          text: AppLocalizations.of(context).commonBrowseMoreListings,
                          onPressed: secondButtonTap,
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.newPrimaryColor,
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
      ),
    );
  }
}
