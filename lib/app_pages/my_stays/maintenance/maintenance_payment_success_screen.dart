import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class MaintenancePaymentSuccessScreen extends StatefulWidget {
  const MaintenancePaymentSuccessScreen({super.key});

  @override
  State<MaintenancePaymentSuccessScreen> createState() =>
      _MaintenancePaymentSuccessScreenState();
}

class _MaintenancePaymentSuccessScreenState
    extends State<MaintenancePaymentSuccessScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () async {
      if (mounted) {
        Navigator.of(context).pop(true);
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
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 24L21 30L33 18M44 24C44 35.0457 35.0457 44 24 44C12.9543 44 4 35.0457 4 24C4 12.9543 12.9543 4 24 4C35.0457 4 44 12.9543 44 24Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).maintenancePaymentSuccessTitle,
                style: AppTextStyleSU.semiBold20(const Color(0xFF5EA500)),
                textAlign: TextAlign.center,
              ),
              12.verticalSpace,
              Text(
                AppLocalizations.of(context).maintenancePaymentSuccessSubtitle,
                style: AppTextStyleSU.regular16(const Color(0xFF5EA500)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
