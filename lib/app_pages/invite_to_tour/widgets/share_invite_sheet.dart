import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ShareInviteSheet extends StatelessWidget {
  final VoidCallback? onCopyLink;
  final VoidCallback? onSendInApp;
  final VoidCallback? onGenerateQRCode;
  final VoidCallback? onCancel;

  const ShareInviteSheet({
    super.key,
    this.onCopyLink,
    this.onSendInApp,
    this.onGenerateQRCode,
    this.onCancel,
  });

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (_) => const ShareInviteSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.newPrimaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            boxShadow: [
              BoxShadow(
                color: AppColors.textWhiteColor.withValues(alpha: 0.3),
                blurRadius: 5,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHandle(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    16.verticalSpace,
                    _buildShareViaSection(context),
                    18.verticalSpace,
                    _buildActionsSection(context),
                    12.verticalSpace,
                    _buildCancelButton(context),
                    42.verticalSpace,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        margin: EdgeInsets.only(top: 8.h),
        width: 36.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: const Color(0xFF99A1AF),
          borderRadius: BorderRadius.circular(100.r),
        ),
      ),
    );
  }

  Widget _buildShareViaSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteToTourShareVia,
          style: AppTextStyleSU.semiBold14(AppColors.subTextColor).copyWith(
            letterSpacing: 0.325,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
        12.verticalSpace,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children:
                _shareOptions.map((option) {
                  return Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: _ShareOptionItem(
                      svgIcon: option['icon']!,
                      label: option['label']!,
                      color: Color(int.parse(option['color']!)),
                      onTap: () {},
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteToTourActions,
          style: AppTextStyleSU.semiBold14(AppColors.subTextColor).copyWith(
            letterSpacing: 0.325,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
        12.verticalSpace,
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(width: 0.8, color: Color(0xFFF3F4F6)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _ActionItem(
                svgIcon: _copyLinkSvg,
                label: AppLocalizations.of(context).inviteToTourCopyLink,
                onTap: onCopyLink,
                showTopRadius: true,
              ),
              _ActionItem(
                svgIcon: _sendInAppSvg,
                label: AppLocalizations.of(context).inviteToTourSendInApp,
                onTap: onSendInApp,
              ),
              _ActionItem(
                svgIcon: _generateQrSvg,
                label: AppLocalizations.of(context).inviteToTourGenerateQrCode,
                onTap: onGenerateQRCode,
                showBottomRadius: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return GestureDetector(
      onTap: onCancel ?? () => Navigator.pop(context),
      child: Container(
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            AppLocalizations.of(context).inviteToTourCancel,
            style: AppTextStyleSU.semiBold16(
              const Color(0xFF2B7FFF),
            ).copyWith(fontFamily: 'Inter', fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  static final List<Map<String, String>> _shareOptions = [
    {'icon': _messagesSvg, 'label': 'Messages', 'color': '0xFF34C759'},
    {'icon': _whatsappSvg, 'label': 'WhatsApp', 'color': '0xFF25D366'},
    {'icon': _mailSvg, 'label': 'Mail', 'color': '0xFF007AFF'},
    {'icon': _instagramSvg, 'label': 'Instagram', 'color': '0xFFE4405F'},
    {'icon': _facebookSvg, 'label': 'Facebook', 'color': '0xFF1877F2'},
    {'icon': _xSvg, 'label': 'X', 'color': '0xFF000000'},
    {'icon': _telegramSvg, 'label': 'Telegram', 'color': '0xFF0088CC'},
  ];

  static const _messagesSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.9 20C9.80858 20.9791 12.0041 21.2443 14.0909 20.7478C16.1777 20.2514 18.0186 19.0259 19.2818 17.2922C20.545 15.5586 21.1474 13.4308 20.9806 11.2922C20.8137 9.15366 19.8886 7.14502 18.3718 5.62824C16.855 4.11146 14.8464 3.1863 12.7078 3.01946C10.5693 2.85263 8.44147 3.45509 6.70782 4.71829C4.97417 5.98149 3.74869 7.82236 3.25222 9.90916C2.75575 11.996 3.02094 14.1915 4 16.1L2 22L7.9 20Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _whatsappSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_29671_174605)">
<path d="M17.4716 14.382C17.1746 14.233 15.7136 13.515 15.4416 13.415C15.1686 13.316 14.9706 13.267 14.7716 13.565C14.5746 13.862 14.0046 14.531 13.8316 14.729C13.6586 14.928 13.4846 14.952 13.1876 14.804C12.8906 14.654 11.9326 14.341 10.7976 13.329C9.91464 12.541 9.31764 11.568 9.14464 11.27C8.97164 10.973 9.12664 10.812 9.27464 10.664C9.40864 10.531 9.57264 10.317 9.72064 10.144C9.86964 9.97004 9.91864 9.84604 10.0186 9.64704C10.1176 9.44904 10.0686 9.27604 9.99364 9.12704C9.91864 8.97804 9.32464 7.51504 9.07764 6.92004C8.83564 6.34104 8.59064 6.42004 8.40864 6.41004C8.23564 6.40204 8.03764 6.40004 7.83864 6.40004C7.64064 6.40004 7.31864 6.47404 7.04664 6.77204C6.77464 7.06904 6.00664 7.78804 6.00664 9.25104C6.00664 10.713 7.07164 12.126 7.21964 12.325C7.36864 12.523 9.31564 15.525 12.2966 16.812C13.0056 17.118 13.5586 17.301 13.9906 17.437C14.7026 17.664 15.3506 17.632 15.8616 17.555C16.4326 17.47 17.6196 16.836 17.8676 16.142C18.1156 15.448 18.1156 14.853 18.0406 14.729C17.9666 14.605 17.7696 14.531 17.4716 14.382ZM12.0496 21.785H12.0456C10.2754 21.7852 8.53772 21.3092 7.01464 20.407L6.65364 20.193L2.91264 21.175L3.91064 17.527L3.67564 17.153C2.68608 15.5773 2.16258 13.7537 2.16564 11.893C2.16664 6.44304 6.60164 2.00904 12.0536 2.00904C14.6936 2.00904 17.1756 3.03904 19.0416 4.90704C19.9623 5.82366 20.6921 6.91377 21.1886 8.11428C21.6852 9.3148 21.9388 10.6019 21.9346 11.901C21.9316 17.351 17.4976 21.785 12.0496 21.785ZM20.4626 3.48804C19.3608 2.37896 18.0499 1.49958 16.6057 0.900841C15.1616 0.302105 13.613 -0.00407625 12.0496 4.09775e-05C5.49464 4.09775e-05 0.159641 5.33504 0.156641 11.892C0.156641 13.988 0.703641 16.034 1.74464 17.837L0.0566406 24L6.36164 22.346C8.10523 23.296 10.0591 23.7938 12.0446 23.794H12.0496C18.6036 23.794 23.9396 18.459 23.9426 11.901C23.9475 10.3383 23.6424 8.79014 23.0451 7.34607C22.4477 5.90201 21.57 4.59071 20.4626 3.48804Z" fill="#0A0A0A"/>
</g>
<defs>
<clipPath id="clip0_29671_174605">
<rect width="24" height="24" fill="white"/>
</clipPath>
</defs>
</svg>
''';

  static const _mailSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M20 4H4C2.89543 4 2 4.89543 2 6V18C2 19.1046 2.89543 20 4 20H20C21.1046 20 22 19.1046 22 18V6C22 4.89543 21.1046 4 20 4Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22 7L13.03 12.7C12.7213 12.8934 12.3643 12.996 12 12.996C11.6357 12.996 11.2787 12.8934 10.97 12.7L2 7" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>

''';

  static const _instagramSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 2H7C4.23858 2 2 4.23858 2 7V17C2 19.7614 4.23858 22 7 22H17C19.7614 22 22 19.7614 22 17V7C22 4.23858 19.7614 2 17 2Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.9997 11.3703C16.1231 12.2025 15.981 13.0525 15.5935 13.7993C15.206 14.5461 14.5929 15.1517 13.8413 15.53C13.0898 15.9082 12.2382 16.0399 11.4075 15.9062C10.5768 15.7726 9.80947 15.3804 9.21455 14.7855C8.61962 14.1905 8.22744 13.4232 8.09377 12.5925C7.96011 11.7619 8.09177 10.9102 8.47003 10.1587C8.84829 9.40716 9.45389 8.79404 10.2007 8.40654C10.9475 8.01904 11.7975 7.87689 12.6297 8.0003C13.4786 8.12619 14.2646 8.52176 14.8714 9.12861C15.4782 9.73545 15.8738 10.5214 15.9997 11.3703Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.5 6.5H17.51" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _facebookSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M18 2H15C13.6739 2 12.4021 2.52678 11.4645 3.46447C10.5268 4.40215 10 5.67392 10 7V10H7V14H10V22H14V14H17L18 10H14V7C14 6.73478 14.1054 6.48043 14.2929 6.29289C14.4804 6.10536 14.7348 6 15 6H18V2Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _xSvg = '''''';

  static const _telegramSvg = '''''';

  static const _copyLinkSvg =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.667 6.66602H8.33366C7.41318 6.66602 6.66699 7.41221 6.66699 8.33268V16.666C6.66699 17.5865 7.41318 18.3327 8.33366 18.3327H16.667C17.5875 18.3327 18.3337 17.5865 18.3337 16.666V8.33268C18.3337 7.41221 17.5875 6.66602 16.667 6.66602Z" stroke="#4A5565" stroke-width="1.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M3.33366 13.3327C2.41699 13.3327 1.66699 12.5827 1.66699 11.666V3.33268C1.66699 2.41602 2.41699 1.66602 3.33366 1.66602H11.667C12.5837 1.66602 13.3337 2.41602 13.3337 3.33268" stroke="#4A5565" stroke-width="1.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _sendInAppSvg =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.1135 18.0711C12.1452 18.15 12.2002 18.2174 12.2712 18.2641C12.3423 18.3108 12.4259 18.3347 12.5109 18.3325C12.5959 18.3303 12.6781 18.3022 12.7467 18.2519C12.8152 18.2016 12.8668 18.1316 12.8943 18.0511L18.311 2.21781C18.3377 2.14397 18.3428 2.06406 18.3257 1.98744C18.3086 1.91081 18.27 1.84064 18.2145 1.78513C18.159 1.72961 18.0888 1.69106 18.0122 1.67397C17.9356 1.65688 17.8557 1.66197 17.7818 1.68864L1.9485 7.10531C1.86808 7.13289 1.79802 7.18441 1.74772 7.25295C1.69743 7.3215 1.66931 7.40379 1.66713 7.48878C1.66495 7.57377 1.68883 7.65739 1.73555 7.72842C1.78226 7.79945 1.84959 7.85448 1.9285 7.88614L8.53683 10.5361C8.74574 10.6198 8.93554 10.7449 9.0948 10.9038C9.25406 11.0628 9.37948 11.2524 9.4635 11.4611L12.1135 18.0711Z" stroke="#4A5565" stroke-width="1.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.2114 1.78906L9.09473 10.9049" stroke="#4A5565" stroke-width="1.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _generateQrSvg =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2" y="2" width="6" height="6" rx="1" stroke="#001D3D" stroke-width="1.5"/>
<rect x="12" y="2" width="6" height="6" rx="1" stroke="#001D3D" stroke-width="1.5"/>
<rect x="2" y="12" width="6" height="6" rx="1" stroke="#001D3D" stroke-width="1.5"/>
<path d="M12 12h3v3h-3zM17 12v6h-2M17 15h-2" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}

class _ShareOptionItem extends StatelessWidget {
  final String svgIcon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareOptionItem({
    required this.svgIcon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 60.w,
        child: Column(
          children: [
            Container(
              width: 56.w,
              height: 56.h,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(child: SvgPicture.string(svgIcon)),
            ),
            4.verticalSpace,
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.sp,
                color: AppColors.subHeadingText,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final String svgIcon;
  final String label;
  final VoidCallback? onTap;
  final bool showTopRadius;
  final bool showBottomRadius;

  const _ActionItem({
    required this.svgIcon,
    required this.label,
    this.onTap,
    this.showTopRadius = false,
    this.showBottomRadius = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        padding: EdgeInsets.only(left: 16.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          border: Border(
            bottom: BorderSide(color: AppColors.fieldBorderColor, width: 0.8),
          ),
          borderRadius: BorderRadius.only(
            topLeft: showTopRadius ? Radius.circular(16.r) : Radius.zero,
            topRight: showTopRadius ? Radius.circular(16.r) : Radius.zero,
            bottomLeft: showBottomRadius ? Radius.circular(16.r) : Radius.zero,
            bottomRight: showBottomRadius ? Radius.circular(16.r) : Radius.zero,
          ),
        ),
        child: Row(
          children: [
            SvgPicture.string(svgIcon, height: 20.h, width: 20.w),
            12.horizontalSpace,
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF101828),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
