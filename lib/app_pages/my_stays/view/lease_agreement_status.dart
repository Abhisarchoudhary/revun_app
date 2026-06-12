import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class LeaseAgreementStatus extends StatelessWidget {
  const LeaseAgreementStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).leaseAgreementTitle,),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          12.verticalSpace,
          RichText(text: TextSpan(
            text: AppLocalizations.of(context).leaseAgreementClick,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            children: [
              TextSpan(text: AppLocalizations.of(context).leaseAgreementSendReminderQuoted,style: AppTextStyleSU.semiBold14(AppColors.primaryText)),
              TextSpan(text: AppLocalizations.of(context).leaseAgreementNotifyTenantsSign),
            ]
          ),),
          16.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppCommonOutlineButton(
              borderRadius: BorderRadius.circular(16),
              borderWidth: 1.5,
              text: '', onPressed: () {},child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.string('''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>'''),
                12.horizontalSpace,
                Text(AppLocalizations.of(context).leaseAgreementSendReminder,style: AppTextStyleSU.semiBold18(AppColors.primaryText),)
              ],
            ),),
          ),
          42.verticalSpace,
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 24,horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context).leaseAgreementDocumentOverview,style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
            24.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context).leaseAgreementDocumentName,style: AppTextStyleSU.regular18(AppColors.subTextColor),),
                Text(AppLocalizations.of(context).leaseAgreementTitle,style: AppTextStyleSU.regular16(AppColors.primaryText),),
              ],
            ),
            24.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context).leaseAgreementDocumentId,style: AppTextStyleSU.regular18(AppColors.subTextColor),),
                Text("2906D29B-ACD82-ER_JM",style: AppTextStyleSU.regular16(AppColors.primaryText),),
              ],
            ),
            24.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context).leaseAgreementNumberOfSigners,style: AppTextStyleSU.regular18(AppColors.subTextColor),),
                Text("3",style: AppTextStyleSU.regular16(AppColors.primaryText),),
              ],
            ),
            24.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context).leaseAgreementCreated,style: AppTextStyleSU.regular18(AppColors.subTextColor),),
                Text("Mar 3, 2025 10:29 EST",style: AppTextStyleSU.regular16(AppColors.primaryText),),
              ],
            ),
            40.verticalSpace,
            Text(AppLocalizations.of(context).leaseAgreementSigners,style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
            24.verticalSpace,
            InkWell(
              onTap: () {},
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Stack(
                    alignment: AlignmentGeometry.xy(.8, .9),
                    children: [
                      Image(
                        image: AssetImage("assets/my_stays/profile1.png"),
                        height: 88.h,
                        width: 88.w,
                      ),
                      SvgIcon(assetPath: ImagePath.blueVerifyTickIcon)
                    ],
                  ),
                  SizedBox(width: 12),
                  Text(
                    "Mark A",
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  Spacer(),
                  Text(AppLocalizations.of(context).leaseAgreementSigned,style: AppTextStyleSU.regular16(AppColors.blueSegment),),
                  8.horizontalSpace,
                  Icon(Icons.keyboard_arrow_down,size: 24,)
                ],
              ),
            ),
            24.verticalSpace,
            InkWell(
              onTap: () {},
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Stack(
                    alignment: AlignmentGeometry.xy(.8, .9),
                    children: [
                      Image(
                        image: AssetImage("assets/my_stays/profile1.png"),
                        height: 88.h,
                        width: 88.w,
                      ),
                      SvgIcon(assetPath: ImagePath.blueVerifyTickIcon)
                    ],
                  ),
                  SizedBox(width: 12),
                  Text(
                    "John D",
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  Spacer(),
                  Text(AppLocalizations.of(context).leaseAgreementSigned,style: AppTextStyleSU.regular16(AppColors.blueSegment),),
                  8.horizontalSpace,
                  Icon(Icons.keyboard_arrow_down,size: 24,)
                ],
              ),
            ),
            32.verticalSpace,
            Text(AppLocalizations.of(context).leaseAgreementSignedDocument,style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
            24.verticalSpace,
            Row(
              children: [
                SvgPicture.string('''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.5469 28.181C14.5469 28.181 15.458 23.6344 16.3655 23.6344C17.273 23.6344 18.3115 28.181 19.0935 28.181C19.8755 28.181 20.0665 26.3624 20.9122 26.3624C21.7578 26.3624 21.9379 28.181 22.7308 28.181C23.5238 28.181 25.4588 26.3624 25.4588 26.3624M14.5469 10.9766H25.4588M14.5469 14.9958H25.4588M14.5469 19.0878H25.4588" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M27.2733 6.35938H12.7241C11.2175 6.35938 9.99609 7.58073 9.99609 9.08736V30.9112C9.99609 32.4178 11.2175 33.6392 12.7241 33.6392H27.2733C28.7799 33.6392 30.0013 32.4178 30.0013 30.9112V9.08736C30.0013 7.58073 28.7799 6.35938 27.2733 6.35938Z" stroke="#001D3D" stroke-width="1.75"/>
</svg>'''),
                12.verticalSpace,
                Text(AppLocalizations.of(context).leaseAgreementTitle,style: AppTextStyleSU.regular18(AppColors.primaryText),),
                Spacer(),
                SvgPicture.string('''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.4201 20.7132C10.2839 20.4975 10.2158 20.3897 10.1777 20.2234C10.1491 20.0985 10.1491 19.9015 10.1777 19.7766C10.2158 19.6103 10.2839 19.5025 10.4201 19.2868C11.5455 17.5048 14.8954 13 20.0004 13C25.1054 13 28.4553 17.5048 29.5807 19.2868C29.7169 19.5025 29.785 19.6103 29.8231 19.7766C29.8517 19.9015 29.8517 20.0985 29.8231 20.2234C29.785 20.3897 29.7169 20.4975 29.5807 20.7132C28.4553 22.4952 25.1054 27 20.0004 27C14.8954 27 11.5455 22.4952 10.4201 20.7132Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20.0004 23C21.6573 23 23.0004 21.6569 23.0004 20C23.0004 18.3431 21.6573 17 20.0004 17C18.3435 17 17.0004 18.3431 17.0004 20C17.0004 21.6569 18.3435 23 20.0004 23Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''')
              ],
            )
          ],
        ),
      ),
    );
  }
}
