import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class LeaseAgreementDetails extends StatelessWidget {
  const LeaseAgreementDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Lease Agreement", style: AppTextStyleSU.semiBold16(AppColors.primaryText)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            24.verticalSpace,
            Image.asset(ImagePath.leaseAgreementImage),
            24.verticalSpace,
            Text("Thank you for completing and signing your Offer to Lease Agreement.",style: AppTextStyleSU.semiBold18(AppColors.primaryText,textHeight: 24/18),textAlign: TextAlign.center,),
            24.verticalSpace,
            Text("Your Offer to Lease Agreement has been forwarded\nto the next party for signing.",style: AppTextStyleSU.regular15(AppColors.primaryText,textHeight: 20/16), textAlign: TextAlign.center,),
            Spacer(),
            AppCommonButton(
              width: double.infinity,
              text: "Done", onPressed: () {
              Navigator.pop(context,true);
              Navigator.pop(context, true);
              Navigator.pop(context, true);
            },),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }
}
