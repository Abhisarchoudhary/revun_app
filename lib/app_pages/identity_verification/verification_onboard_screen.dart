import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/persona_service.dart';
import 'package:revun/app_pages/identity_verification/persona/persona_verification_launcher.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class VerificationOnboardView extends StatefulWidget {
  const VerificationOnboardView({super.key});

  @override
  State<VerificationOnboardView> createState() =>
      _VerificationOnboardViewState();
}

class _VerificationOnboardViewState extends State<VerificationOnboardView> {
  bool _isLoading = false;

  /// "Add ID" tap → start a Persona inquiry on the backend, then launch the
  /// native Persona SDK with the returned inquiry id + session token.
  Future<void> _startPersonaVerification() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final response = await PersonaService.start();

    // start() returns null and shows an error toast on failure.
    if (!mounted) return;
    if (response?.data == null || !response!.data!.isValid) {
      setState(() => _isLoading = false);
      if (response != null) {
        ShowAppMessage.showToast(
          "Couldn't start verification. Please try again.",
          type: ToastType.error,
        );
      }
      return;
    }

    final data = response.data!;
    final result = await PersonaVerificationLauncher().launch(
      inquiryId: data.inquiryId,
      sessionToken: data.sessionToken,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case PersonaResult.completed:
        NavigationService.navigateTo(AppRoutes.youAreVerifiedView);
        break;
      case PersonaResult.failed:
        ShowAppMessage.showToast(
          "Verification could not be completed. Please try again.",
          type: ToastType.error,
        );
        break;
      case PersonaResult.error:
        ShowAppMessage.showToast(
          "Something went wrong during verification. Please try again.",
          type: ToastType.error,
        );
        break;
      case PersonaResult.canceled:
        // User backed out — stay on this screen, no message needed.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).identityVerificationTitle,
        fontSize: 16.sp,
      ),
      bottomNavigationBar: Container(
        height: 104,
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
        child: AppCommonButton(
          height: 50.h,
          text: AppLocalizations.of(context).identityVerificationAddId,
          isLoading: _isLoading,
          borderColor: Colors.transparent,
          backgroundColor: AppColors.newPrimaryColor,
          fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
          onPressed: _startPersonaVerification,
          width: double.infinity,
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              RichText(
                text: TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).identityVerificationVerifyYour,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(
                        context,
                      ).identityVerificationIdentity,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).identityVerificationRequiredSafety,
                style: AppTextStyleSU.semiBold18(
                  AppColors.primaryText,
                  textHeight: 24 / 18,
                ),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).identityVerificationUploadPhotoId,
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor,
                  textHeight: 1.6,
                ),
              ),
              24.verticalSpace,
              Stack(
                children: [
                  Image.asset(
                    ImagePath.identityVerificationImage,
                    height: 369.h,
                    fit: BoxFit.fitHeight,
                  ),
                  Positioned(
                    top: 60.h,
                    left: 50.w,
                    child: SvgPicture.asset(
                      ImagePath.poweredByRevunTenant,
                      height: 45.h,
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              8.verticalSpace,
              RichText(
                text: TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).identityVerificationHandledPerPolicy,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(
                        context,
                      ).identityVerificationPrivacyPolicy,
                      style: AppTextStyleSU.regular14(AppColors.primaryColor),
                    ),
                    TextSpan(
                      text: ".",
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                ),
              ),
              104.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
