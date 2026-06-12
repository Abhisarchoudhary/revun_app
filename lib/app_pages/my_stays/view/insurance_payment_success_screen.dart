import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class InsurancePaymentSuccessScreen extends StatefulWidget {
  const InsurancePaymentSuccessScreen({super.key});

  @override
  State<InsurancePaymentSuccessScreen> createState() =>
      _InsurancePaymentSuccessScreenState();
}

class _InsurancePaymentSuccessScreenState
    extends State<InsurancePaymentSuccessScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.popUntil(
          context,
          (route) => route.settings.name == AppRoutes.offerInformationView,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M30 20L22 28L18 24" stroke="#5EA500" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 42C33.9411 42 42 33.9411 42 24C42 14.0589 33.9411 6 24 6C14.0589 6 6 14.0589 6 24C6 33.9411 14.0589 42 24 42Z" stroke="#5EA500" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                height: 48.h,
                width: 48.w,
              ),
              20.verticalSpace,
              Text(
                AppLocalizations.of(context).insurancePaymentSuccessTitle,
                style: AppTextStyleSU.semiBold20(
                  const Color(0xFF5EA500),
                  textHeight: 26 / 20,
                ),
                textAlign: TextAlign.center,
              ),
              12.verticalSpace,
              Text(
                AppLocalizations.of(context).insurancePaymentSuccessNoAction,
                style: AppTextStyleSU.regular16(
                  const Color(0xFF5EA500),
                  textHeight: 22 / 16,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
