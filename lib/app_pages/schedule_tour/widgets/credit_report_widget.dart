import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/roomates/screens/roommate_source_of_income_page.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

enum CreditReportFor {
  tours,
  stays,
  documentVault;

  static CreditReportFor fromString(String value) {
    switch (value) {
      case "stays":
        return stays;
      case "tours":
        return tours;
      case "documentVault":
        return documentVault;
      default:
        return tours;
    }
  }
}

class CreditReportWidget extends StatefulWidget {
  final Map<String, dynamic>? arguments;

  const CreditReportWidget({super.key, this.arguments});

  @override
  State<CreditReportWidget> createState() => _CreditReportWidgetState();
}

class _CreditReportWidgetState extends State<CreditReportWidget> {
  List<Map<String, dynamic>> detailsList(BuildContext context) => [
    {
      "image":
          '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.9998 11.723C14.7581 12.2341 12.797 13.5834 11.5184 15.4944C10.2399 17.4053 9.74091 19.7329 10.1238 22M16.9998 11.723L13.9998 10.5M16.9998 11.723L15.9998 14.5M27.0638 24.5C27.6814 23.2571 28.0018 21.8878 27.9998 20.5C27.9998 16.04 24.7568 12.339 20.4998 11.624M27.0638 24.5L29.9998 22.5M27.0638 24.5L25.4998 21.5M11.5158 25.5C12.3375 26.7314 13.4505 27.7408 14.7561 28.4386C16.0617 29.1364 17.5194 29.501 18.9998 29.5C21.2141 29.5028 23.3513 28.6864 24.9998 27.208M11.5158 25.5H14.9998M11.5158 25.5V29" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      "title": AppLocalizations.of(context).scheduleTourReusableReportTitle,
      "subTitle": AppLocalizations.of(context).scheduleTourReusableReportSubtitle,
    },
    {
      "image":
          '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.5 26.5H25.5M14.5 23H25.5M22.684 9.54C23.1325 9.68 24.5725 10.251 26.6525 12.2795C28.6125 14.191 29.246 15.5485 29.432 16.0645C29.4735 17.185 29.5 18.49 29.5 20C29.5 24.0325 29.3125 26.602 29.1415 28.107C29.0165 29.208 28.19 30.031 27.09 30.1595C25.6825 30.324 23.3835 30.5 20 30.5C16.6165 30.5 14.3175 30.324 12.91 30.16C11.81 30.031 10.9835 29.208 10.8585 28.107C10.6875 26.602 10.5 24.032 10.5 20C10.5 15.968 10.6875 13.398 10.8585 11.893C10.9835 10.792 11.81 9.969 12.91 9.84C14.3175 9.6765 16.6165 9.5 20 9.5C20.985 9.5 21.878 9.515 22.684 9.54Z" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M14.5 19.4338C15.786 17.4688 16.8585 16.6058 17.448 16.2438C17.7265 16.0723 18.063 16.1843 18.208 16.4778C18.5395 17.1503 18.853 18.0743 19.0765 18.8078C19.2085 19.2378 19.8365 19.3303 20.113 18.9753C21.226 17.5473 22.75 16.2498 22.75 16.2498M24.7835 17.1598C25.0035 15.9978 25.012 14.9783 24.9935 14.4383C24.9904 14.3247 24.9438 14.2166 24.8635 14.1362C24.7832 14.0558 24.6751 14.0091 24.5615 14.0058C23.6493 13.9782 22.7367 14.0486 21.8395 14.2158C21.4625 14.2873 21.3375 14.7468 21.6095 15.0183L23.9815 17.3908C24.253 17.6623 24.712 17.5368 24.7835 17.1598Z" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      "title": AppLocalizations.of(context).scheduleTourEquifaxCreditScoreTitle,
      "subTitle": AppLocalizations.of(context).scheduleTourEquifaxCreditScoreSubtitle,
    },
    {
      "image":
          '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 18L19.108 10.81C19.3621 10.6095 19.6763 10.5005 20 10.5005C20.3237 10.5005 20.6379 10.6095 20.892 10.81L24.5 13.658V12C24.5 11.7348 24.6054 11.4805 24.7929 11.2929C24.9804 11.1054 25.2348 11 25.5 11H26.5C26.7652 11 27.0196 11.1054 27.2071 11.2929C27.3946 11.4805 27.5 11.7348 27.5 12V16.026L30 18M28 19.5V23.5C28 26.328 28 27.743 27.121 28.621C26.243 29.5 24.828 29.5 22 29.5H18C15.172 29.5 13.757 29.5 12.879 28.621C12 27.743 12 26.328 12 23.5V19.5" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M16.002 22.5005L18.502 25.0005L24.002 19.0005" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      "title": AppLocalizations.of(context).scheduleTourAddGuarantorTitle,
      "subTitle": AppLocalizations.of(context).scheduleTourAddGuarantorSubtitle,
    },
  ];

  CreditReportFor reportFor = CreditReportFor.tours;

  @override
  void initState() {
    reportFor = CreditReportFor.fromString(
      widget.arguments?['creditReportFor'] ?? CreditReportFor.tours,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText:
            widget.arguments?['isRoommate'] == true
                ? AppLocalizations.of(context).scheduleTourRoommateProfile
                : AppLocalizations.of(context).scheduleTourCreditReportTitle,
        iconHeight: 40,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          16.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).scheduleTourStrengthenYourPrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).scheduleTourApplicationHighlight,
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
          ),
          16.verticalSpace,
          Stack(
            children: [
              Image.asset(
                reportFor == CreditReportFor.documentVault
                    ? "assets/temp_images/Revun Tenant 8 (1).jpg"
                    : ImagePath.creditReportImage,
                height: 288.h,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                bottom: 16.h,
                left: 16.w,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: ShapeDecoration(
                        color: AppColors.newSurfaceColor.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context).scheduleTourCreditReportPrice,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.textWhiteColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0.h,
                right: 0.w,
                child: Image.asset(
                  "assets/images/powered_by_single_key.png",
                  width: 132,
                  height: 61,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                32.verticalSpace,
                Column(
                  children:
                      detailsList(context).map((item) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SvgPicture.string(
                                item["image"],
                                height: 40.h,
                                width: 40.w,
                              ),
                              12.horizontalSpace,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item["title"],
                                      style: AppTextStyleSU.regular18(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                    4.verticalSpace,
                                    Text(
                                      item["subTitle"],
                                      style: AppTextStyleSU.regular14(
                                        AppColors.subTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(context).scheduleTourCreditReportDisclaimer,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                    textHeight: 20 / 16,
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                if (reportFor != CreditReportFor.documentVault) ...[
                  AppCommonOutlineButton(
                    borderRadius: BorderRadius.circular(16.r),
                    borderColor: Colors.transparent,
                    textColor: AppColors.newPrimaryColor,
                    text: AppLocalizations.of(context).scheduleTourSkip,
                    onPressed: () {
                      if (widget.arguments?['isRoommate'] == true) {
                        NavigationService.goBack;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => RoommateSourceOfIncomePage(
                                  isEdit: false,
                                  showPopUp: true,
                                ),
                          ),
                        );
                      } else {
                        // Skipping the tour credit report counts as handled, so
                        // it isn't shown again on later tour scheduling.
                        if (reportFor == CreditReportFor.tours) {
                          PreferencesManager.setBool(
                            PreferencesKeys.tourCreditReportHandled,
                            true,
                          );
                        }
                        context.read<ScheduleTourCubit>().continueToStep4();
                        Navigator.pop(context);
                      }
                    },
                  ),
                  16.horizontalSpace,
                ],
                Expanded(
                  child: AppCommonButton(
                    text: AppLocalizations.of(context).scheduleTourGetCreditReport,
                    borderColor: Colors.transparent,
                    backgroundColor: AppColors.newPrimaryColor,
                    onPressed: () {
                      NavigationService.navigateTo(
                        AppRoutes.paymentWidget,
                        arguments: {
                          "isRoommate": widget.arguments?['isRoommate'],
                          "creditReportFor": reportFor.name,
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,
          if (reportFor != CreditReportFor.stays &&
              reportFor != CreditReportFor.documentVault)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: StepIndicator(index: 3, totalSteps: 4),
            ),
          (reportFor == CreditReportFor.stays ||
                  reportFor == CreditReportFor.documentVault)
              ? 16.verticalSpace
              : 32.verticalSpace,
        ],
      ),
    );
  }
}
