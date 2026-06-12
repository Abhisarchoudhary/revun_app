import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class VehicleInfoDialog extends StatelessWidget {
  const VehicleInfoDialog({super.key});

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
              child: Material(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(
                          width: 24,
                        ), // placeholder to balance the close icon
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).documentsOwnershipOfVehicle,
                            textAlign:
                                TextAlign.center, // ensures text stays centered
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                        Container(
                          height: 24.h,
                          width: 24.w,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                            child: SvgIcon(assetPath: ImagePath.closeSVGIcon),
                          ),
                        ),
                      ],
                    ),

                    40.verticalSpace,
                    RichText(
                      text: TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).documentsVehicleOwnershipDescPart1,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 24 / 16,
                        ),
                        children: [
                          TextSpan(
                            text: AppLocalizations.of(
                              context,
                            ).documentsVehicleOwnershipDescPart2,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: AppLocalizations.of(
                              context,
                            ).documentsVehicleOwnershipDescPart3,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: AppLocalizations.of(
                              context,
                            ).documentsVehicleOwnershipDescPart4,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    10.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
