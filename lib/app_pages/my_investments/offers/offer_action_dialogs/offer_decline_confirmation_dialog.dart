import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum DeclineOfferFrom { owner, tenant }

class OfferDeclineConfirmationDialog extends StatelessWidget {
  final String? title;
  final String? description;
  final String? positiveBtn;

  final DeclineOfferFrom declineOfferFrom;

  const OfferDeclineConfirmationDialog(
    this.declineOfferFrom, {
    this.title,
    this.description,
    this.positiveBtn,
    super.key,
  });

  static Future<bool> show(
    BuildContext context, {
    String? title,
    String? description,
    String? positiveBtn,
    DeclineOfferFrom declineOfferFrom = DeclineOfferFrom.tenant,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.3),
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: OfferDeclineConfirmationDialog(
              declineOfferFrom,
              title: title,
              description: description,
              positiveBtn: positiveBtn,
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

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
              title ?? AppLocalizations.of(context).offerDeclineConfirmTitle,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold24(const Color(0xFF0B2545)),
            ),
            const SizedBox(height: 24),
            Text(
              description ??
                  'The ${declineOfferFrom.name} will be notified that their\noffer was declined.',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(
                const Color(0xFF0B2545),
              ).copyWith(height: 1.3),
            ),
            24.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 55.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(false),
                    child: Text(
                      AppLocalizations.of(context).offerDeclineConfirmBack,
                      style: AppTextStyleSU.semiBold16(const Color(0xFF0B2545)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop(true);
                    },
                    child: Text(
                      positiveBtn ??
                          AppLocalizations.of(context).offerDeclineConfirmAction,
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
