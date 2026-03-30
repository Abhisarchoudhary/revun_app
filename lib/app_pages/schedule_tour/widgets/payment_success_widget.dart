import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.string('''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 24L21 30L33 18M44 24C44 35.0457 35.0457 44 24 44C12.9543 44 4 35.0457 4 24C4 12.9543 12.9543 4 24 4C35.0457 4 44 12.9543 44 24Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
            20.verticalSpace,
            Text(
              "The payment is complete",
              style: AppTextStyleSU.semiBold20(Color(0xFF5EA500)),
              textAlign: TextAlign.center,
            ),
            12.verticalSpace,
            Text(
              "No further action is required from you.",
              style: AppTextStyleSU.regular16(Color(0xFF5EA500)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
