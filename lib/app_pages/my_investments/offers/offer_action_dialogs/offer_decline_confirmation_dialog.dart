import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class OfferDeclineConfirmationDialog extends StatelessWidget {
  static show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.3),
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: OfferDeclineConfirmationDialog(),
          ),
        );
      },
    );
  }

  const OfferDeclineConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Decline Offer?',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold24(const Color(0xFF0B2545)),
            ),
            const SizedBox(height: 24),
            Text(
              'The tenant will be notified that their\noffer was declined.',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(const Color(0xFF0B2545)).copyWith(
                height: 1.3
              ),
            ),
            24.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 55.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      'Back',
                      style: AppTextStyleSU.semiBold16(const Color(0xFF0B2545)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context, true);
                    },
                    child: Text(
                      'Decline Offer',
                      style: AppTextStyleSU.semiBold16(const Color(0xFFD80000)),
                    ),
                  ),
                ],
              ),
            ),
            17.verticalSpace,
          ],
        ),
      ),
    );
  }
}
