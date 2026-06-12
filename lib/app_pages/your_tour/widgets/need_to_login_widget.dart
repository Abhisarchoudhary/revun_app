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
          SvgIcon(assetPath: ImagePath.logoIcon, height: 110.h),
          24.verticalSpace,
          Text(
            AppLocalizations.of(context).tourLoginToRevunTitle,
            style: AppTextStyleSU.semiBold18(AppColors.textBlackColor),
          ),
          16.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 74.w),
            child: Text(
              description ??
                  AppLocalizations.of(context).tourLoginRequiredDescription,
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
              text: AppLocalizations.of(context).tourLoginToContinueButton,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          32.verticalSpace,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTextStyleSU.regular14(
                AppColors.lightText,
                textHeight: 20 / 14,
              ),
              children: [
                TextSpan(
                  text: AppLocalizations.of(context).tourNoAccountPrompt,
                ),
                TextSpan(
                  text: AppLocalizations.of(context).tourSignUpLink,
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
