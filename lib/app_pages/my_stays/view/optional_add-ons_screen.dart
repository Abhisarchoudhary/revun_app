import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/my_stays/view/tenant_insurance_details.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/svg_icon.dart';

class OptionalAddonsScreen extends StatelessWidget {
  OptionalAddonsScreen({super.key});

  final ValueNotifier<int?> selectedIndex = ValueNotifier<int?>(null);
  List<Map<String, dynamic>> addonsList = [
    {
      "title": "Identity theft protection",
      "description": "Covers expenses related to identity theft recovery and credit monitoring",
      "icon": '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.6693 20.3307C27.6693 18.5626 26.9669 16.8669 25.7166 15.6167C24.4664 14.3664 22.7707 13.6641 21.0026 13.6641C19.2345 13.6641 17.5388 14.3664 16.2886 15.6167C15.0383 16.8669 14.3359 18.5626 14.3359 20.3307C14.3359 22.0988 15.0383 23.7945 16.2886 25.0448C17.5388 26.295 19.2345 26.9974 21.0026 26.9974C22.7707 26.9974 24.4664 26.295 25.7166 25.0448C26.9669 23.7945 27.6693 22.0988 27.6693 20.3307Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M30.3346 36.3281C30.3346 33.8528 29.3513 31.4788 27.601 29.7285C25.8506 27.9781 23.4767 26.9948 21.0013 26.9948C18.5259 26.9948 16.152 27.9781 14.4016 29.7285C12.6513 31.4788 11.668 33.8528 11.668 36.3281M38.3346 24.1201V21.4121C36.24 21.4121 34.668 20.3281 34.668 20.3281C34.668 20.3281 33.096 21.4121 31.0013 21.4121V24.1188C31.0013 27.9121 34.668 28.9948 34.668 28.9948C34.668 28.9948 38.3346 27.9121 38.3346 24.1201Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      "price":"+\$4.99"
    },
    {
      "title": "Sewer backup coverage",
      "description": "Protection against damage from sewer or drain backups",
      "icon": '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.0013 16.9974L23.0013 22.9974M17.0013 16.9974H13.0013L11.668 12.9974L13.0013 11.6641L17.0013 12.9974V16.9974ZM34.68 12.6521L31.1765 16.1556C30.6484 16.6836 30.3844 16.9476 30.2855 17.252C30.1985 17.5198 30.1985 17.8083 30.2855 18.0761C30.3844 18.3805 30.6484 18.6445 31.1765 19.1726L31.4928 19.4889C32.0208 20.0169 32.2848 20.2809 32.5893 20.3799C32.8571 20.4669 33.1455 20.4669 33.4133 20.3799C33.7178 20.2809 33.9818 20.0169 34.5098 19.4889L37.787 16.2117C38.14 17.0706 38.3346 18.0113 38.3346 18.9974C38.3346 23.0475 35.0514 26.3307 31.0013 26.3307C30.513 26.3307 30.0359 26.283 29.5743 26.192C28.9261 26.0641 28.602 26.0002 28.4055 26.0198C28.1967 26.0406 28.0937 26.0719 27.9086 26.171C27.7346 26.2641 27.5599 26.4388 27.2107 26.788L17.668 36.3307C16.5634 37.4353 14.7725 37.4353 13.668 36.3307C12.5634 35.2261 12.5634 33.4353 13.668 32.3307L23.2107 22.788C23.5599 22.4388 23.7346 22.2641 23.8277 22.09C23.9268 21.905 23.9581 21.802 23.9789 21.5931C23.9985 21.3967 23.9346 21.0726 23.8067 20.4244C23.7157 19.9628 23.668 19.4857 23.668 18.9974C23.668 14.9473 26.9512 11.6641 31.0013 11.6641C32.342 11.6641 33.5986 12.0238 34.68 12.6521ZM25.0014 28.9973L32.3346 36.3306C33.4392 37.4351 35.2301 37.4351 36.3346 36.3306C37.4392 35.226 37.4392 33.4351 36.3346 32.3306L30.3017 26.2978C29.8746 26.2574 29.4582 26.1803 29.0557 26.0698C28.5369 25.9275 27.9679 26.0308 27.5875 26.4112L25.0014 28.9973Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      "price":"+\$7.99"
    },
    {
      "title": "Additional living expenses",
      "description": "Covers hotel and meal costs if your rental becomes uninhabitable",
      "icon": '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.0013 37V27.1333C21.0013 26.3866 21.0013 26.0132 21.1466 25.728C21.2745 25.4771 21.4784 25.2732 21.7293 25.1453C22.0145 25 22.3879 25 23.1346 25H26.868C27.6147 25 27.9881 25 28.2733 25.1453C28.5242 25.2732 28.7282 25.4771 28.856 25.728C29.0013 26.0132 29.0013 26.3866 29.0013 27.1333V37M11.668 21.6667L23.7213 12.6267C24.1803 12.2824 24.4098 12.1103 24.6619 12.0439C24.8844 11.9854 25.1182 11.9854 25.3407 12.0439C25.5928 12.1103 25.8223 12.2824 26.2813 12.6267L38.3346 21.6667M14.3346 19.6667V32.7333C14.3346 34.2268 14.3346 34.9735 14.6253 35.544C14.881 36.0457 15.2889 36.4537 15.7907 36.7094C16.3611 37 17.1078 37 18.6013 37H31.4013C32.8948 37 33.6415 37 34.212 36.7094C34.7137 36.4537 35.1217 36.0457 35.3773 35.544C35.668 34.9735 35.668 34.2268 35.668 32.7333V19.6667L27.5613 13.5867C26.6433 12.8981 26.1843 12.5539 25.6802 12.4212C25.2352 12.304 24.7674 12.304 24.3225 12.4212C23.8183 12.5539 23.3593 12.8981 22.4413 13.5867L14.3346 19.6667Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      "price":"+\$9.99"
    },
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).myStaysTenantInsurance,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            RichText(text: TextSpan(
                text: AppLocalizations.of(context).myStaysOptional,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                      text: AppLocalizations.of(context).myStaysAddOns,
                      style: AppTextStyleSU.semiBold24(AppColors.blueSegment)
                  )
                ]
            ),),
            28.verticalSpace,
            Text(AppLocalizations.of(context).myStaysEnhanceCoverage,style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 24/16),),
            24.verticalSpace,
            ListView.separated(
              shrinkWrap: true,
                itemBuilder: (context, index) {
              return ValueListenableBuilder(valueListenable: selectedIndex, builder: (context, value, child) {
                return InkWell(
                  onTap: () {
                    selectedIndex.value = index;
                  },
                  child: Container(
                    padding: EdgeInsets.fromLTRB(4, 6, 12, 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: value == index ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.string(addonsList[index]['icon']),
                        14.horizontalSpace,
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                          Text(addonsList[index]['title'],style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                          4.verticalSpace,
                          Text(addonsList[index]['description'],style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 20/16),),
                        ],)),
                        14.horizontalSpace,
                        Text(addonsList[index]['price'],style: AppTextStyleSU.regular18(AppColors.blueSegment,textHeight: 24/18),)
                      ],
                    ),
                  ),
                );
              },);
            }, separatorBuilder: (context, index) => 20.verticalSpace, itemCount: addonsList.length),
            Spacer(),
            Row(
              children: [
                Expanded(
                  child: AppCommonOutlineButton(
                    borderRadius: BorderRadius.circular(16.r),
                    fontStyle: AppTextStyleSU.regular18(AppColors.primaryText),
                    text: AppLocalizations.of(context).skip, onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TenantInsuranceDetails()),
                    );
                  },),
                ),
                15.horizontalSpace,
                Expanded(
                  child: ValueListenableBuilder(valueListenable: selectedIndex, builder: (context, value, child) => AppCommonButton(
                    isDisabled: value == null,
                    text: AppLocalizations.of(context).next, onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TenantInsuranceDetails()),
                    );
                  },),)
                )
              ],
            ),
            12.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: StepIndicator(index: 2, totalSteps: 5),
            ),
            42.verticalSpace,

          ],
        ),
      ),
    );
  }
}
