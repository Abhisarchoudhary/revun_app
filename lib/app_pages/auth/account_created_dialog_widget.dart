import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class AccountCreatedDialogWidget extends StatelessWidget {
  const AccountCreatedDialogWidget({super.key});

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
              padding: EdgeInsets.all(24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppLocalizations.of(context).authAccountCreatedSuccess,style: AppTextStyleSU.semiBold20(AppColors.primaryText,textHeight: 1.5),textAlign: TextAlign.center,),
                  20.verticalSpace,
                  Image.asset(ImagePath.splashImage, height: 110, width: 91,color: AppColors.primaryColor,),
                  16.verticalSpace,
                  Text(AppLocalizations.of(context).authLoginToRevun,style: AppTextStyleSU.semiBold24(AppColors.primaryText),),
                  24.verticalSpace,
                  AppCommonButton(
                    width: double.infinity,
                    height: 50.h,
                    fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                    text: AppLocalizations.of(context).authLoginNow, onPressed: () {
                    // NavigationService.goBack;
                    // NavigationService.navigatePopUntil(AppRoutes.loginView);
                    NavigationService.navigateToReplacementAndRemove(AppRoutes.loginWithEmailView,untilRouteName: AppRoutes.loginView,argument: {
                      'comingFrom': AuthType.loginWithEmail.name.toString(),
                      'email': '',
                    },);
                  },),
                  24.verticalSpace,
                  GestureDetector(onTap: () {
                    NavigationService.navigatePopUntil(AppRoutes.loginView);
                    NavigationService.navigateTo(AppRoutes.bottomNavigationBarView);
                  },child: Text(AppLocalizations.of(context).skip,style: AppTextStyleSU.semiBold18(AppColors.primaryText),))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
