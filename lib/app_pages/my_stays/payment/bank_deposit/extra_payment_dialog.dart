import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ExtraPaymentDialog extends StatelessWidget {
  final double extraAmount;

  const ExtraPaymentDialog({super.key, required this.extraAmount});

  static Future<void> show(BuildContext context, double extra) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => ExtraPaymentDialog(extraAmount: extra),
    );
  }

  String _money(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '\$$whole.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        width: getScreenWidth() - 32,
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).extraPaymentTitle,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold(AppColors.primaryText, 18),
            ),
            16.verticalSpace,
            Text(
              'We noticed that you have made\n${_money(extraAmount)} of extra payment than the\ndue.',
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 22.4 / 16),
            ),
            12.verticalSpace,
            Text(
              AppLocalizations.of(context).extraPaymentWalletNote,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(height: 22.4 / 16),
            ),
            20.verticalSpace,
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 24.w),
              ),
              child: Text(
                AppLocalizations.of(context).extraPaymentOkay,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
