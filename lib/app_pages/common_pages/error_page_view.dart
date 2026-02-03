import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class ErrorPageView extends StatelessWidget {
  final FlutterErrorDetails? errorDetails;
  const ErrorPageView({super.key, this.errorDetails});

  @override
  Widget build(BuildContext context) {
    log(
      "Error from common screen exception ==> ${errorDetails?.exceptionAsString()}",
    );

    // log("Error from common screen library ==> ${errorDetails.library}");
    // log("Error from common screen informationCollector ==> ${errorDetails.informationCollector}");
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "This page have some issue please try after some time.",
              style: AppTextStyleSU.bold18(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
            Visibility(
              visible: kDebugMode,
              child: Text(
                errorDetails?.exceptionAsString() ?? '',
                style: AppTextStyleSU.regular12(AppColors.primaryText),
              ),
            ),
            16.verticalSpace,
            AppCommonButton(
              text: "Home",
              onPressed:
                  () => NavigationService.navigateToAndRemoveAll(
                    AppRoutes.bottomNavigationBarView,
                  ),
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
