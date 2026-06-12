import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wallet/autopay/view/setup_autopay_screen.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AutoPayIntroScreen extends StatelessWidget {
  final VoidCallback? onComplete;

  const AutoPayIntroScreen({super.key, this.onComplete});

  static const _zapIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 17.5H3.5M6.5 12H2M9 6.5H4M17 3L10.4036 12.235C10.1116 12.6438 9.96562 12.8481 9.97194 13.0185C9.97744 13.1669 10.0486 13.3051 10.1661 13.3958C10.3011 13.5 10.5522 13.5 11.0546 13.5H16L15 21L21.5964 11.765C21.8884 11.3562 22.0344 11.1519 22.0281 10.9815C22.0226 10.8331 21.9514 10.6949 21.8339 10.6042C21.6989 10.5 21.4478 10.5 20.9454 10.5H16L17 3Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _shieldIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.302 21.6145C11.5234 21.7436 11.6341 21.8082 11.7903 21.8417C11.9116 21.8677 12.0884 21.8677 12.2097 21.8417C12.3659 21.8082 12.4766 21.7436 12.698 21.6145C14.646 20.478 20 16.908 20 11.9996V8.19958C20 7.12568 20 6.58874 19.8345 6.20758C19.6662 5.82018 19.4986 5.61409 19.1536 5.37049C18.8141 5.13081 18.1486 4.9924 16.8177 4.7156C15.3508 4.41052 14.2243 3.85962 13.1944 3.0629C12.7005 2.68085 12.4536 2.48982 12.2603 2.43772C12.0564 2.38274 11.9436 2.38274 11.7397 2.43772C11.5464 2.48982 11.2995 2.68085 10.8056 3.0629C9.77572 3.85962 8.6492 4.41052 7.1823 4.7156C5.85137 4.9924 5.18591 5.13081 4.84645 5.37049C4.50142 5.61409 4.33379 5.82018 4.16554 6.20758C4 6.58874 4 7.12568 4 8.19958V11.9996C4 16.908 9.35396 20.478 11.302 21.6145Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _dollarIcon =
      '''<svg width="22" height="22" viewBox="0 0 22 22" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.75 20.75C5.227 20.75 0.75 16.273 0.75 10.75C0.75 5.227 5.227 0.75 10.75 0.75C15.228 0.75 18.976 3.693 20.25 7.75H17.75M10.9167 6.91667C9.44333 6.91667 8.25 7.81267 8.25 8.91667C8.25 10.0207 9.44333 10.9167 10.9167 10.9167C12.39 10.9167 13.5833 11.8127 13.5833 12.9167C13.5833 14.0207 12.3887 14.9167 10.9167 14.9167M10.9167 6.91667C12.0767 6.91667 13.066 7.47267 13.4313 8.25M10.9167 6.91667V5.58334M10.9167 14.9167C9.75667 14.9167 8.76733 14.3607 8.402 13.5833M10.9167 14.9167V16.25" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20.705 11.75C20.735 11.42 20.75 11.0867 20.75 10.75M13.75 20.75C14.0901 20.6373 14.4239 20.5065 14.75 20.358M19.54 15.75C19.734 15.378 19.9057 14.9933 20.055 14.596M16.942 18.979C17.2873 18.6937 17.613 18.3863 17.919 18.057" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _infoIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_252_109969)">
<path d="M10.0003 13.3327V9.99935M10.0003 6.66602H10.0087M18.3337 9.99935C18.3337 14.6017 14.6027 18.3327 10.0003 18.3327C5.39795 18.3327 1.66699 14.6017 1.66699 9.99935C1.66699 5.39698 5.39795 1.66602 10.0003 1.66602C14.6027 1.66602 18.3337 5.39698 18.3337 9.99935Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_252_109969">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>''';

  static const _externalIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.5 2.5H17.5L17.5 7.5M17.5 2.5L10.8333 9.16667M8.33333 4.16667H6.5C5.09987 4.16667 4.3998 4.16667 3.86502 4.43915C3.39462 4.67883 3.01217 5.06129 2.77248 5.53169C2.5 6.06647 2.5 6.76654 2.5 8.16667V13.5C2.5 14.9001 2.5 15.6002 2.77248 16.135C3.01217 16.6054 3.39462 16.9878 3.86502 17.2275C4.3998 17.5 5.09987 17.5 6.5 17.5H11.8333C13.2335 17.5 13.9335 17.5 14.4683 17.2275C14.9387 16.9878 15.3212 16.6054 15.5608 16.135C15.8333 15.6002 15.8333 14.9001 15.8333 13.5V11.6667" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).autoPayAppBarTitle),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 8.h),
                  child: Text(
                    AppLocalizations.of(context).autoPayIntroAutomatePayments,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  child: Text(
                    AppLocalizations.of(context).autoPayIntroSubtitle,
                    style: AppTextStyleSU.regular16(
                      AppColors.secondaryText,
                    ).copyWith(height: 1.3),
                  ),
                ),
                _benefit(
                  iconSvg: _zapIcon,
                  title:
                      AppLocalizations.of(context).autoPayIntroInstantTransfersTitle,
                  body:
                      AppLocalizations.of(context).autoPayIntroInstantTransfersBody,
                ),
                _benefit(
                  iconSvg: _shieldIcon,
                  title:
                      AppLocalizations.of(context).autoPayIntroSecureTransparentTitle,
                  body:
                      AppLocalizations.of(context).autoPayIntroSecureTransparentBody,
                ),
                _benefit(
                  iconSvg: _dollarIcon,
                  title: AppLocalizations.of(context).autoPayIntroNoLateFeesTitle,
                  body: AppLocalizations.of(context).autoPayIntroNoLateFeesBody,
                ),
                20.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context).autoPayIntroHowItWorks,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                      8.horizontalSpace,
                      SvgPicture.string(_infoIcon, width: 20.w, height: 20.w),
                    ],
                  ),
                ),
                24.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context).autoPayIntroReadTerms,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                      8.horizontalSpace,
                      SvgPicture.string(
                        _externalIcon,
                        width: 20.w,
                        height: 20.w,
                      ),
                    ],
                  ),
                ),
                32.verticalSpace,
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: AppCommonButton(
              width: double.infinity,
              text: AppLocalizations.of(context).autoPayIntroEnableButton,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SetupAutoPayScreen(onComplete: onComplete),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _benefit({
    required String iconSvg,
    required String title,
    required String body,
  }) => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F5FE),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SvgPicture.string(iconSvg, width: 24.w, height: 24.w),
          ),
        ),
        16.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              4.verticalSpace,
              Text(
                title,
                style: AppTextStyleSU.semiBold(AppColors.primaryText, 18),
              ),
              6.verticalSpace,
              Text(
                body,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                ).copyWith(height: 1.4),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
