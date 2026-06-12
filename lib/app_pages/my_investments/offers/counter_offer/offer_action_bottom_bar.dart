import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class OfferActionBottomBar extends StatelessWidget {
  final String? declineLabel;
  final String? acceptLabel;
  final VoidCallback? onDecline;
  final VoidCallback? onAccept;
  final bool isAcceptEnabled;

  const OfferActionBottomBar({
    super.key,
    this.declineLabel,
    this.acceptLabel,
    this.onDecline,
    this.onAccept,
    this.isAcceptEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(8.r),
        topRight: Radius.circular(8.r),
      ),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 42.h),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Button(
                  label:
                      declineLabel ??
                      AppLocalizations.of(context).offerActionDecline,
                  onTap: onDecline,
                  filled: false,
                ),
                _Button(
                  label:
                      acceptLabel ??
                      AppLocalizations.of(context).offerActionAccept,
                  onTap: isAcceptEnabled ? onAccept : null,
                  filled: true,
                  disabled: !isAcceptEnabled,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool disabled;

  const _Button({
    required this.label,
    required this.onTap,
    required this.filled,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        filled
            ? (disabled
                ? AppColors.disableButtonColor
                : AppColors.newPrimaryColor)
            : Colors.transparent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 50.h,
        width: 173.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(
          label,
          style: AppTextStyleSU.semiBold18(
            filled && disabled
                ? AppColors.disableButtonTextColor
                : Colors.white,
          ),
        ),
      ),
    );
  }
}
