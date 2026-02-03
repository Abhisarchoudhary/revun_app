import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class PaymentSuccessPage extends StatefulWidget {
  const PaymentSuccessPage({super.key});

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  @override
  void initState() {
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pop(context);
      Navigator.pop(context);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            108.verticalSpace,
            Image.asset(ImagePath.paymentSuccess, height: 250.h, width: 250.w),
            Text(
              "Payment\nSuccessful",
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
                textHeight: 33 / 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
