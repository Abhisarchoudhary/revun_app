import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class LocationPermissionWidget extends StatelessWidget {
  const LocationPermissionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      AppLocalizations.of(context).propertiesLocationPermissionTitle,
                      style: AppTextStyleSU.semiBold20(AppColors.textWhiteColor),
                    ),
                    20.verticalSpace,
                    Image.asset(ImagePath.locationPermissionImage,height: 60,width: 60,),
                    20.verticalSpace,
                    Text(
                      AppLocalizations.of(context).propertiesLocationPermissionMessage,
                      style: AppTextStyleSU.regular16(AppColors.textWhiteColor,textHeight: 1.25),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    AppCommonButton(
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(16),
                      backgroundColor: Color(0xFF001D3D),
                      text: AppLocalizations.of(context).propertiesLocationPermissionGoToSettings,
                      onPressed: () async {
                        await Geolocator.openAppSettings();
                        Navigator.pop(context);
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(AppLocalizations.of(context).propertiesLocationPermissionNoThanks,
                        style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor)
                            .copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                          height: 1.1
                        ),
                      ),
                    )
                  ],
                )
              ),
          ],
        ),
      ),
    );
  }
}
