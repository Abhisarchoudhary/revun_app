import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/my_stays/view/tenant_insurance_quote.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class TenantInsuranceOnboarding extends StatefulWidget {
  const TenantInsuranceOnboarding({super.key});

  @override
  State<TenantInsuranceOnboarding> createState() => _TenantInsuranceOnboardingState();
}

class _TenantInsuranceOnboardingState extends State<TenantInsuranceOnboarding> {

  @override
  void initState() {
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    //   showDialog(context: context, builder: (context) => _insuranceDialog(),);
    // },);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Tenant's Insurance",),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 42),
        child: AppCommonButton(text: "Get Covered Now", onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => TenantInsuranceQuote(),));
        },),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            RichText(text: TextSpan(
              text: "Get covered in ",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
              TextSpan(
                text: "minutes",
                style: AppTextStyleSU.semiBold24(AppColors.blueSegment)
              )
            ])),
            38.verticalSpace,
            _insuranceInfo(iconString: '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.0009 32.9986V24.9998C27.0009 24.7347 26.8955 24.4804 26.708 24.2928C26.5204 24.1053 26.266 24 26.0008 24H22.0002C21.7349 24 21.4805 24.1053 21.2929 24.2928C21.1054 24.4804 21 24.7347 21 24.9998V32.9986" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15 21.9983C14.9999 21.7074 15.0633 21.42 15.1858 21.1561C15.3083 20.8922 15.4869 20.6583 15.7091 20.4705L22.7102 14.4724C23.0712 14.1674 23.5286 14 24.0014 14C24.4741 14 24.9315 14.1674 25.2926 14.4724L32.2936 20.4705C32.5159 20.6583 32.6944 20.8922 32.8169 21.1561C32.9394 21.42 33.0028 21.7074 33.0027 21.9983V30.9969C33.0027 31.5273 32.792 32.0359 32.4168 32.4109C32.0417 32.7859 31.5329 32.9966 31.0024 32.9966H17.0003C16.4698 32.9966 15.961 32.7859 15.5859 32.4109C15.2107 32.0359 15 31.5273 15 30.9969V21.9983Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''', title: "Protect your belongings", description: "Coverage for your personal items including furniture, electronics, and valuables"),
            32.verticalSpace,
            _insuranceInfo(iconString: '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M33.7315 29.996L25.7302 15.9981C25.5558 15.6904 25.3028 15.4344 24.9971 15.2563C24.6913 15.0782 24.3438 14.9844 23.99 14.9844C23.6361 14.9844 23.2886 15.0782 22.9829 15.2563C22.6772 15.4344 22.4242 15.6904 22.2497 15.9981L14.2485 29.996C14.0722 30.3013 13.9797 30.6478 13.9805 31.0004C13.9813 31.3529 14.0753 31.699 14.253 32.0035C14.4306 32.3081 14.6857 32.5602 14.9923 32.7344C15.2989 32.9086 15.6461 32.9987 15.9988 32.9955H32.0012C32.3521 32.9952 32.6968 32.9025 33.0006 32.7269C33.3044 32.5512 33.5566 32.2987 33.732 31.9948C33.9073 31.6909 33.9995 31.3462 33.9994 30.9953C33.9994 30.6445 33.9069 30.2998 33.7315 29.996Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 21V25" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 29H24.01" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''', title: "Damage & repair coverage", description: "Protection against accidental damage to the rental property"),
            32.verticalSpace,
            _insuranceInfo(iconString: '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32.0024 24.9988C32.0024 29.998 28.5019 32.4977 24.3413 33.9474C24.1234 34.0212 23.8867 34.0177 23.6712 33.9374C19.5005 32.4977 16 29.998 16 24.9988V17.9998C16 17.7347 16.1054 17.4804 16.2929 17.2928C16.4805 17.1053 16.7349 17 17.0002 17C19.0005 17 21.5008 15.8002 23.2411 14.2804C23.453 14.0994 23.7225 14 24.0012 14C24.2799 14 24.5494 14.0994 24.7613 14.2804C26.5116 15.8102 29.002 17 31.0023 17C31.2675 17 31.5219 17.1053 31.7095 17.2928C31.897 17.4804 32.0024 17.7347 32.0024 17.9998V24.9988Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''', title: "Liability protection", description: "Coverage for legal claims and medical expenses if someone is injured"),
            32.verticalSpace,
            _insuranceInfo(iconString: '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.0017 14H18.0003C17.4698 14 16.961 14.2107 16.5859 14.5857C16.2107 14.9607 16 15.4693 16 15.9997V31.9973C16 32.5276 16.2107 33.0363 16.5859 33.4113C16.961 33.7863 17.4698 33.997 18.0003 33.997H30.0021C30.5326 33.997 31.0414 33.7863 31.4165 33.4113C31.7917 33.0363 32.0024 32.5276 32.0024 31.9973V18.9992L27.0017 14Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.0039 14V18C26.0039 18.5304 26.2147 19.0391 26.5899 19.4142C26.9651 19.7893 27.4739 20 28.0045 20H32.0057" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21 27L23.0006 29L27.0018 25" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''', title: "Easy & fast claims", description: "Simple claims process with quick approvals and settlements"),
            32.verticalSpace,
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.backButtonBGColor,
                borderRadius: BorderRadius.circular(12.r)
              ),
              child: Column(
                children: [
                  RichText(text: TextSpan(
                      text: "In partnership with ",
                      style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 20/16),
                      children: [
                        TextSpan(
                            text: "Apollo Insurance",
                            style: AppTextStyleSU.semiBold16(AppColors.blueSegment,textHeight: 20/16)
                        )
                      ],
                  ),
                  ),
                  16.verticalSpace,
                  Text("Terms & Conditions apply",style: AppTextStyleSU.regular14(AppColors.primaryText,textHeight: 20/14),)
                ],
              ),
            ),
            36.verticalSpace,
            Align(alignment: AlignmentGeometry.center,child: Text("Takes less than 3 minutes",style: AppTextStyleSU.regular14(AppColors.primaryText),)),
            12.verticalSpace
          ],
        ),
      ),
    );
  }

  Widget _insuranceInfo({required String iconString,required String title, required String description}) {
    return Row(
      children: [
        SvgPicture.string(iconString),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 27/18),
              ),
              4.verticalSpace,
              Text(
                description,
                style: AppTextStyleSU.regular14(AppColors.subTextColor,textHeight: 20/14),
              ),
            ],
          ),
        )
      ],
    );
  }

  _insuranceDialog() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(20),
          margin: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),color: Colors.white),
          child: Column(
            children: [
              Text("Tenant’s Insurance",style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
              24.verticalSpace,
              Text("Discover unbeatable insurance deals in Canada—secure your coverage in just two minutes! Seriously!",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 20/16),textAlign: TextAlign.center,),
              24.verticalSpace,
              ClipRRect(borderRadius: BorderRadius.circular(8.r),child: Stack(
                alignment: AlignmentGeometry.bottomCenter,
                children: [
                  Image.asset(ImagePath.propertyTempImage2,height: 239.h,width: double.infinity,fit: BoxFit.cover,),
                  ClipRRect(
                      // borderRadius: BorderRadius.circular(8.r),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        width: MediaQuery.of(context).size.width,
                          color: AppColors.iconOverlayColor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "\$${NumberFormat('#,###').format(1600)}",
                              style: AppTextStyleSU.semiBold18(
                                AppColors.textWhiteColor,
                              ),
                            ),
                            10.verticalSpace,
                            Row(
                              children: [
                                SvgPicture.asset(
                                  ImagePath.mapOutlinePinIcon,
                                  colorFilter: const ColorFilter.mode(
                                    Colors.white,
                                    BlendMode.srcIn,
                                  ),
                                  height: 16.h,
                                  width: 16.w,
                                ),
                                4.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    "Portland St. Mississauga, ON",
                                    style: AppTextStyleSU.regular16(
                                      AppColors.textWhiteColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )),
              24.verticalSpace,
              AppCommonTextButton(text: "Get covered", onPressed: () {
                Navigator.pop(context);
              },)
            ],
          ),
        ),
      ],
    );
  }
}
