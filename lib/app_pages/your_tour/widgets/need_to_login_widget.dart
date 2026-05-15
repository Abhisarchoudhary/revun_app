part of '../your_tour_view.dart';

class NeedToLoginWidget extends StatelessWidget {
  final String? description;
  const NeedToLoginWidget({super.key, this.description});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgIcon(
            assetPath: ImagePath.logoIcon,
            color: AppColors.primaryColor,
            height: 110.h,
          ),
          24.verticalSpace,
          Text(
            "Log in to Revun",
            style: AppTextStyleSU.semiBold18(AppColors.textBlackColor),
          ),
          16.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 74.w),
            child: Text(
              description ??
                  "You need to be logged in to see your scheduled tours and consultations.",
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular14(
                AppColors.lightText,
                textHeight: 20 / 14,
              ),
            ),
          ),
          32.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: AppCommonButtonContainer(
              onPressed: () {
                NavigationService.navigateTo(AppRoutes.loginView);
              },
              text: "Log in to continue",
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          40.verticalSpace,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTextStyleSU.regular14(
                AppColors.lightText,
                textHeight: 20 / 14,
              ),
              children: [
                const TextSpan(text: "Don't have an account? "),
                TextSpan(
                  text: "Sign up",
                  style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
                  recognizer:
                      TapGestureRecognizer()
                        ..onTap = () {
                          NavigationService.navigateTo(AppRoutes.signUpEmail);
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
