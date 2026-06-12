import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

///Created by Lovepreet Singh on 13/04/26

class AgreementRequiredDialog extends StatelessWidget {
  const AgreementRequiredDialog({super.key});

  /// Shows the agreement required prompt.
  /// Returns `true` if accepted, `null` if dismissed via X.
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => const AgreementRequiredDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
      child: Container(
        color: AppColors.primaryColor.withValues(alpha: 0.2),
        alignment: Alignment.center,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            color: Colors.white,
          ),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Lock icon + Title/Subtitle
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.string(
                        '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 10V8C17 5.23858 14.7614 3 12 3C9.23858 3 7 5.23858 7 8V10M12 14.5V16.5M8.8 21H15.2C16.8802 21 17.7202 21 18.362 20.673C18.9265 20.3854 19.3854 19.9265 19.673 19.362C20 18.7202 20 17.8802 20 16.2V14.8C20 13.1198 20 12.2798 19.673 11.638C19.3854 11.0735 18.9265 10.6146 18.362 10.327C17.7202 10 16.8802 10 15.2 10H8.8C7.11984 10 6.27976 10 5.63803 10.327C5.07354 10.6146 4.6146 11.0735 4.32698 11.638C4 12.2798 4 13.1198 4 14.8V16.2C4 17.8802 4 18.7202 4.32698 19.362C4.6146 19.9265 5.07354 20.3854 5.63803 20.673C6.27976 21 7.11984 21 8.8 21Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        height: 24,
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context).agreementRequiredTitle,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryColor,
                              ),
                            ),
                            12.verticalSpace,
                            Text(
                              AppLocalizations.of(context).agreementTermOfUse,
                              style: AppTextStyleSU.regular16(
                                AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Space for close button
                      40.horizontalSpace,
                    ],
                  ),
                  24.verticalSpace,
                  // Body text
                  Text(
                    AppLocalizations.of(context).agreementRequiredBody,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                      textHeight: 1.5,
                    ),
                  ),
                  24.verticalSpace,
                  // Accept button
                  GestureDetector(
                    onTap: () async {
                      final navigator = Navigator.of(context);
                      await AuthServices.updateTrrebAgreement();
                      navigator.pop(true);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 36.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppLocalizations.of(context).agreementAccept,
                        style: AppTextStyleSU.bold16(AppColors.blueSegment),
                      ),
                    ),
                  ),
                ],
              ),
              // Close button
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: SvgPicture.string(
                    '''<svg width="28" height="28" viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 7L7 21M7 7L21 21" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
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

class AgreementDialog extends StatelessWidget {
  const AgreementDialog({super.key});

  /// Shows the TRREB agreement dialog.
  /// Returns `true` if accepted, `false` if rejected, `null` if dismissed.
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => const AgreementDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.2),
        ),
        child: Container(
          margin: EdgeInsets.fromLTRB(20.w, 130.h, 20.w, 140.h),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + subtitle
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).agreementTrrebBoardName,
                      style: AppTextStyleSU.bold16(AppColors.primaryColor),
                    ),
                    TextSpan(
                      text: AppLocalizations.of(context).agreementTrrebAbbreviation,
                      style: AppTextStyleSU.bold16(AppColors.newPrimaryColor),
                    ),
                  ],
                ),
              ),
              16.verticalSpace,
              Text(
                AppLocalizations.of(context).agreementTermOfUse,
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
              32.verticalSpace,
              // Scrollable body text
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    AppLocalizations.of(context).agreementTrrebTermsBody,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                      textHeight: 1.375,
                    ),
                  ),
                ),
              ),
              32.verticalSpace,
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(false),
                      child: Container(
                        height: 36.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppLocalizations.of(context).agreementReject,
                          style: AppTextStyleSU.bold16(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        await AuthServices.updateTrrebAgreement();
                        navigator.pop(true);
                      },
                      child: Container(
                        height: 36.h,
                        decoration: BoxDecoration(
                          color: AppColors.newPrimaryColor,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppLocalizations.of(context).agreementAccept,
                          style: AppTextStyleSU.bold16(Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
