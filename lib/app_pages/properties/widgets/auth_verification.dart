import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class WishlistAuthenticationBottomSheet extends StatelessWidget {
  const WishlistAuthenticationBottomSheet({super.key});

  static void show(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (context) => const WishlistAuthenticationBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WishlistAuthContainer(showBottom: true);
  }
}

class WishlistAuthContainer extends StatelessWidget {
  final bool showBottom;

  const WishlistAuthContainer({super.key, required this.showBottom});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.textWhiteColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(top: 20, right: 20, left: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 12.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                ),
              ),
              10.verticalSpace,
              Text(
                'Wishlist',
                style: AppTextStyleSU.semiBold24(
                  AppColors.primaryText,
                ).copyWith(letterSpacing: 0),
              ),
              25.verticalSpace,
              Text(
                showBottom
                    ? "Login to add properties to your wishlist"
                    : "Login to see your favorites",
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryText,
                ).copyWith(letterSpacing: 0),
              ),
              15.verticalSpace,
              Text(
                'Your wishlist is just a login away — view, edit, and save your favorites.',
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 22 / 14,
                ).copyWith(letterSpacing: 0),
              ),
              15.verticalSpace,
              SizedBox(
                width: 200,
                height: 48,
                child: AppCommonButton(
                  text: '',
                  elevation: 0,
                  onPressed: () async {
                    NavigationService.navigateToAndRemoveAll(
                      AppRoutes.loginView,
                    );
                  },
                  backgroundColor: AppColors.primaryColor,
                  disabledBackgroundColor: AppColors.lightGrayBorderColor,
                  borderRadius: BorderRadius.circular(16),
                  borderColor: AppColors.lightGrayBorderColor,
                  child: Text(
                    'Log In',
                    style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
