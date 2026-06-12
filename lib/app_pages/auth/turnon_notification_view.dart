import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/navigation.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class TurnOnNotificationView extends StatelessWidget {
  const TurnOnNotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(), // Empty space at top
              /// Centered content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).notificationsTurnOnTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  14.verticalSpace,
                  Text(
                    AppLocalizations.of(context).notificationsTurnOnSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.25),
                  ),
                  44.verticalSpace,
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      final isActive = state.isButtonEnabled;
                      return SizedBox(
                        height: 50.h,
                        child: AppCommonButton(
                          padding: EdgeInsets.symmetric(horizontal: 40.w),
                          text: AppLocalizations.of(context).notificationsTurnOnButton,
                          fontStyle: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                          ),
                          onPressed: () {
                            context.read<AuthCubit>().turnOnNotificationApi(true);
                          },
                          backgroundColor: AppColors.primaryColor,
                          disabledBackgroundColor:
                              AppColors.lightGrayBorderColor,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: AppColors.lightGrayBorderColor,
                        ),
                      );
                    },
                  ),
                  24.verticalSpace,
                  GestureDetector(
                    onTap: () {
                      // handle "Not now"
                      if (context.read<AuthCubit>().state.isFromScheduleTour !=
                          true) {
                        NavigationService.navigateToAndRemoveAll(
                          AppRoutes.bottomNavigationBarView,
                        );
                      } else {
                        Navigator.of(context).popUntil(
                          (route) =>
                              route.settings.name == AppRoutes.scheduleTourView,
                        );
                      }
                    },
                    child: Text(
                      AppLocalizations.of(context).notificationsNotNow,
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                  ),
                ],
              ),

              /// Bottom fixed message
              Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: Text(
                  AppLocalizations.of(context).notificationsManageCategories,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular12(AppColors.lightText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
