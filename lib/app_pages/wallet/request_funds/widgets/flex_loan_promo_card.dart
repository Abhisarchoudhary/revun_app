import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class FlexLoanPromoCard extends StatelessWidget {
  final VoidCallback? onDismiss;
  final VoidCallback? onGetLoan;

  const FlexLoanPromoCard({super.key, this.onDismiss, this.onGetLoan});

  static const Color _gradTop = Color(0xFFFFF8D4);
  static const Color _gradBottom = Color(0xFFFBEFB2);
  static const Color _border = Color(0xFFF2EAC2);
  static const Color _ctaBlue = Color(0xFF005CE6);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        height: 138,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_gradTop, _gradBottom],
          ),
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: Center(
                child: SizedBox(
                  height: 113.h,
                  child: Image.asset(
                    "assets/images/coin_loan.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).flexLoanRepayWithLoan,
                    style: AppTextStyleSU.regular(AppColors.primaryText, 18),
                  ),
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).flexLoanNoRepaymentLimit,
                    style: AppTextStyleSU.regular14(AppColors.secondaryText),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onGetLoan,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.of(context).flexLoanGetFlexLoan,
                          style: AppTextStyleSU.semiBold18(_ctaBlue),
                        ),
                        6.horizontalSpace,
                        Icon(Icons.chevron_right, size: 18.sp, color: _ctaBlue),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                ],
              ),
            ),
            Positioned(
              top: -2,
              right: -2,
              child: InkWell(
                onTap: onDismiss,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.close,
                    size: 16.sp,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
