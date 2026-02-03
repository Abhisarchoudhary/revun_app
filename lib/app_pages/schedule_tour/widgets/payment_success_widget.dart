import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class PaymentSuccessWidget extends StatefulWidget {
  final Map<String, dynamic>? arguments;
  const PaymentSuccessWidget({super.key, this.arguments});

  @override
  State<PaymentSuccessWidget> createState() => _PaymentSuccessWidgetState();
}

class _PaymentSuccessWidgetState extends State<PaymentSuccessWidget> {
  void initState() {
    super.initState();
    print("widget.LLLL ==> ${widget.arguments?['isRoommate']}");
    if (widget.arguments?['isRoommate'] == true) {
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.pop(context);
        Navigator.pop(context);
        Navigator.pop(context);
        Navigator.of(context).pushNamed(AppRoutes.roommateSourceOfIncomeView);
      });
    } else {
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.pop(context, true);
        Navigator.pop(context, true);
        Navigator.pop(context,true);
        // context.read<ScheduleTourCubit>().continueToNextStep3(false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 69.w),
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            160.verticalSpace,
            Image.asset(
              ImagePath.paymentSuccessImage,
              height: 245.h,
              width: 247.w,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 35.w),
              child: Text(
                "Payment \nSuccessful",
                style: AppTextStyleSU.semiBold24(
                  AppColors.primaryText,
                  textHeight: 1.47,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
