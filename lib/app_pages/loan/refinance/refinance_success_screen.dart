import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class RefinanceSuccessScreen extends StatelessWidget {
  const RefinanceSuccessScreen({super.key});

  static const Color _green = Color(0xFF5EA500);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CommonAppbar(titleWidget: SizedBox.shrink()),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _green, width: 2),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.check_rounded, color: _green, size: 32.w),
            ),
            20.verticalSpace,
            Text(
              AppLocalizations.of(context).loanRefinanceSuccessTitle,
              style: AppTextStyleSU.semiBold20(_green),
            ),
            8.verticalSpace,
            Text(
              AppLocalizations.of(context).loanRefinanceSuccessSubtitle,
              style: AppTextStyleSU.regular16(_green),
            ),
          ],
        ),
      ),
    );
  }
}
