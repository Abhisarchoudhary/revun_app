import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LackingFundsDialog extends StatelessWidget {
  final double maxLoanAmount;

  const LackingFundsDialog({super.key, this.maxLoanAmount = 4375});

  static Future<bool?> show(
    BuildContext context, {
    double maxLoanAmount = 4375,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      barrierDismissible: true,
      builder: (_) => LackingFundsDialog(maxLoanAmount: maxLoanAmount),
    );
  }

  String _money(double v) {
    final fixed = v.toStringAsFixed(0);
    final reversed = fixed.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    return '\$${buf.toString().split('').reversed.join('')}';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: const SizedBox.expand(),
            ),
          ),
          Center(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7D6),
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      16.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: RichText(
                                  text: TextSpan(
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    ).copyWith(height: 1.5),
                                    children: [
                                      TextSpan(
                                        text:
                                            '${AppLocalizations.of(context).lackingFundsTitle}\n',
                                      ),
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(
                                              context,
                                            ).lackingFundsGetLoanUpTo,
                                      ),
                                      TextSpan(
                                        text: _money(maxLoanAmount),
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.newPrimaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.of(context).pop(false),
                              child: Icon(
                                Icons.close,
                                size: 20.sp,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.h),
                        child: Text(
                          AppLocalizations.of(context).lackingFundsNoRepaymentLimit,
                          style: AppTextStyleSU.regular14(
                            AppColors.secondaryText,
                          ),
                        ),
                      ),
                      210.verticalSpace,
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(true),
                        child: Container(
                          height: 50.h,
                          margin: EdgeInsets.symmetric(horizontal: 16.h),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.newPrimaryColor,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Text(
                            AppLocalizations.of(context).lackingFundsGetFlexLoan,
                            style: AppTextStyleSU.semiBold18(Colors.white),
                          ),
                        ),
                      ),
                      16.verticalSpace,
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 71,
                    child: SizedBox(
                      height: 230.h,
                      child: Image.asset(
                        "assets/images/coin_loan.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
