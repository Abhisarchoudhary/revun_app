import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class LoginToContinue extends StatelessWidget {
  final String title;

  const LoginToContinue({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: title,
        onBack: () {
          Navigator.pop(context, false);
        },
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            100.verticalSpace,
            SvgIcon(assetPath: ImagePath.logoIcon, width: 91.w, height: 110.h),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).loginFirstTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).loginFirstSubtitleLine1,
              style: AppTextStyleSU.regular14(AppColors.lightText),
              textAlign: TextAlign.center,
            ),
            5.verticalSpace,
            Text(
              AppLocalizations.of(context).loginFirstSubtitleLine2,
              style: AppTextStyleSU.regular14(AppColors.lightText),
              textAlign: TextAlign.center,
            ),
            32.verticalSpace,
            SizedBox(
              width: double.infinity,
              height: 48,
              child: AppCommonButton(
                text: '',
                elevation: 0,
                onPressed: () async {
                  NavigationService.navigateToAndRemoveAll(AppRoutes.loginView);
                },
                child: Text(
                  AppLocalizations.of(context).loginFirstButton,
                  style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                ),
              ),
            ),
            32.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.of(context).loginFirstNoAccount,
                  style: AppTextStyleSU.regular12(AppColors.primaryText),
                ),
                GestureDetector(
                  onTap: () {
                    NavigationService.navigateToAndRemoveAll(
                      AppRoutes.bottomNavigationBarView,
                    );
                  },
                  child: Text(
                    " ${AppLocalizations.of(context).loginFirstSignUp}",
                    style: AppTextStyleSU.bold12(AppColors.primaryText),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
