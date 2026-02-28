import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/lease_agreement_details.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});

  @override
  State<SignaturePage> createState() => _SignaturePageState();
}

class _SignaturePageState extends State<SignaturePage> {
  final GlobalKey<SfSignaturePadState> _signatureKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Signature"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            32.verticalSpace,
            Align(
              alignment: AlignmentGeometry.centerLeft,
              child: RichText(text: TextSpan(children: [
                TextSpan(text: "Choose how you want to",style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
                TextSpan(text: " sign",style: AppTextStyleSU.semiBold20(AppColors.blueSegment)),
              ],),),
            ),
            24.verticalSpace,
            Container(
              height: 124.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.blueSegment.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r)
              ),
              child: Center(child: Text("Draw signature",style: AppTextStyleSU.semiBold16(AppColors.blueSegment),)),
            ),
            28.verticalSpace,
            Text("Or draw your signature below",style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
            24.verticalSpace,
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(width: 2, color: AppColors.primaryColor)
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SfSignaturePad(
                    key: _signatureKey,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ),
            16.verticalSpace,
            RichText(text: TextSpan(children: [
              TextSpan(text: "I confirm",style: AppTextStyleSU.semiBold14(AppColors.primaryText)),
              TextSpan(text: " my electronic signature/initials are legally valid.",style: AppTextStyleSU.regular14(AppColors.primaryText)),
            ],),),
            28.verticalSpace,
            AppCommonButton(
              width: double.infinity,
              text: "Submit", onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => LeaseAgreementDetails(),));
            },),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }
}
