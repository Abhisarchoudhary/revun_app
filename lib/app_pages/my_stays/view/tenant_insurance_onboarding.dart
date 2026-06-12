import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_stays/view/tenant_insurance_quote.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class TenantInsuranceOnboarding extends StatefulWidget {
  const TenantInsuranceOnboarding({super.key});

  @override
  State<TenantInsuranceOnboarding> createState() =>
      _TenantInsuranceOnboardingState();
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
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).tenantInsuranceTitle,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 42),
        child: AppCommonButton(
          text: AppLocalizations.of(context).tenantInsuranceGetStarted,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TenantInsuranceQuote()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).tenantInsuranceGetCoveredIn,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text:
                          AppLocalizations.of(context).tenantInsuranceMinutes,
                      style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            Image.asset(
              "assets/images/tenant_insurance.png",
              height: 200,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
            38.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _insuranceInfo(
                    iconString:
                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.0009 32.9986V24.9998C27.0009 24.7347 26.8955 24.4804 26.708 24.2928C26.5204 24.1053 26.266 24 26.0008 24H22.0002C21.7349 24 21.4805 24.1053 21.2929 24.2928C21.1054 24.4804 21 24.7347 21 24.9998V32.9986" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15 21.9983C14.9999 21.7074 15.0633 21.42 15.1858 21.1561C15.3083 20.8922 15.4869 20.6583 15.7091 20.4705L22.7102 14.4724C23.0712 14.1674 23.5286 14 24.0014 14C24.4741 14 24.9315 14.1674 25.2926 14.4724L32.2936 20.4705C32.5159 20.6583 32.6944 20.8922 32.8169 21.1561C32.9394 21.42 33.0028 21.7074 33.0027 21.9983V30.9969C33.0027 31.5273 32.792 32.0359 32.4168 32.4109C32.0417 32.7859 31.5329 32.9966 31.0024 32.9966H17.0003C16.4698 32.9966 15.961 32.7859 15.5859 32.4109C15.2107 32.0359 15 31.5273 15 30.9969V21.9983Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    title:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceProtectBelongingsTitle,
                    description:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceProtectBelongingsDesc,
                  ),
                  32.verticalSpace,
                  _insuranceInfo(
                    iconString:
                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32.0024 24.9988C32.0024 29.998 28.5019 32.4977 24.3413 33.9474C24.1234 34.0212 23.8867 34.0177 23.6712 33.9374C19.5005 32.4977 16 29.998 16 24.9988V17.9998C16 17.7347 16.1054 17.4804 16.2929 17.2928C16.4805 17.1053 16.7349 17 17.0002 17C19.0005 17 21.5008 15.8002 23.2411 14.2804C23.453 14.0994 23.7225 14 24.0012 14C24.2799 14 24.5494 14.0994 24.7613 14.2804C26.5116 15.8102 29.002 17 31.0023 17C31.2675 17 31.5219 17.1053 31.7095 17.2928C31.897 17.4804 32.0024 17.7347 32.0024 17.9998V24.9988Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    title:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceLiabilityTitle,
                    description:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceLiabilityDesc,
                  ),
                  32.verticalSpace,
                  _insuranceInfo(
                    iconString:
                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M33.7315 29.996L25.7302 15.9981C25.5558 15.6904 25.3028 15.4344 24.9971 15.2563C24.6913 15.0782 24.3438 14.9844 23.99 14.9844C23.6361 14.9844 23.2886 15.0782 22.9829 15.2563C22.6772 15.4344 22.4242 15.6904 22.2497 15.9981L14.2485 29.996C14.0722 30.3013 13.9797 30.6478 13.9805 31.0004C13.9813 31.3529 14.0753 31.699 14.253 32.0035C14.4306 32.3081 14.6857 32.5602 14.9923 32.7344C15.2989 32.9086 15.6461 32.9987 15.9988 32.9955H32.0012C32.3521 32.9952 32.6968 32.9025 33.0006 32.7269C33.3044 32.5512 33.5566 32.2987 33.732 31.9948C33.9073 31.6909 33.9995 31.3462 33.9994 30.9953C33.9994 30.6445 33.9069 30.2998 33.7315 29.996Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 21V25" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 29H24.01" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    title:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceLivingExpensesTitle,
                    description:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceLivingExpensesDesc,
                  ),
                  32.verticalSpace,
                  _insuranceInfo(
                    iconString:
                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.0017 14H18.0003C17.4698 14 16.961 14.2107 16.5859 14.5857C16.2107 14.9607 16 15.4693 16 15.9997V31.9973C16 32.5276 16.2107 33.0363 16.5859 33.4113C16.961 33.7863 17.4698 33.997 18.0003 33.997H30.0021C30.5326 33.997 31.0414 33.7863 31.4165 33.4113C31.7917 33.0363 32.0024 32.5276 32.0024 31.9973V18.9992L27.0017 14Z" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.0039 14V18C26.0039 18.5304 26.2147 19.0391 26.5899 19.4142C26.9651 19.7893 27.4739 20 28.0045 20H32.0057" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21 27L23.0006 29L27.0018 25" stroke="#005CE6" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    title:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceNoCreditChecksTitle,
                    description:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceNoCreditChecksDesc,
                  ),
                  32.verticalSpace,
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF93B55).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).tenantInsuranceInPartnershipWith,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                                textHeight: 20 / 16,
                              ),
                            ),
                            8.horizontalSpace,
                            SvgPicture.string(
                              '''<svg width="86" height="20" viewBox="0 0 86 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30613_110272)">
<path d="M41.3934 7.07031L38.255 16.6149H36.1134L34.3319 10.8365L32.5596 16.6149H30.4734L27.3811 7.07031H29.7626L31.5903 12.9872H31.6642L33.418 7.07031H35.338L37.1103 12.9872H37.1842L38.9565 7.07031H41.3934Z" fill="#F93B55"/>
<path d="M44.7267 16.7996C43.8097 16.7996 43.0436 16.5473 42.4282 16.0427C41.8128 15.538 41.5051 14.818 41.5051 13.8827C41.5051 12.8365 41.8928 12.0427 42.6682 11.5011C43.4497 10.9534 44.6867 10.6704 46.379 10.6519L47.5697 10.6334V10.0611C47.5697 9.6242 47.4405 9.28882 47.182 9.05497C46.9297 8.81497 46.5359 8.69805 46.0005 8.7042C45.6067 8.71036 45.2313 8.80266 44.8744 8.98113C44.5236 9.15959 44.2836 9.47036 44.1544 9.91343H41.9113C41.9605 8.87959 42.3759 8.11651 43.1574 7.6242C43.939 7.1319 44.9267 6.88574 46.1205 6.88574C47.5851 6.88574 48.6221 7.15651 49.2313 7.69805C49.8467 8.23343 50.1544 8.96882 50.1544 9.9042V16.615H47.902L47.6805 14.9719C47.3544 15.6611 46.9451 16.138 46.4528 16.4027C45.9667 16.6673 45.3913 16.7996 44.7267 16.7996ZM45.6313 15.0273C45.9574 15.0273 46.2682 14.9534 46.5636 14.8057C46.859 14.6519 47.099 14.455 47.2836 14.215C47.4744 13.9688 47.5697 13.7073 47.5697 13.4304V12.018L46.6005 12.0365C46.1513 12.0427 45.7328 12.095 45.3451 12.1934C44.9574 12.2919 44.6436 12.458 44.4036 12.6919C44.1697 12.9196 44.0528 13.2273 44.0528 13.615C44.0528 14.058 44.2036 14.4057 44.5051 14.658C44.8128 14.9042 45.1882 15.0273 45.6313 15.0273Z" fill="#F93B55"/>
<path d="M55.1257 16.7815C54.4181 16.7815 53.8581 16.6984 53.4457 16.5323C53.0396 16.3661 52.7381 16.1477 52.5411 15.8769C52.3442 15.6 52.2181 15.2954 52.1627 14.9631C52.1073 14.6246 52.0796 14.2831 52.0796 13.9384V2.89844H54.7196V13.6061C54.7196 13.9569 54.7965 14.2431 54.9504 14.4646C55.1042 14.6861 55.3873 14.8184 55.7996 14.8615L56.2519 14.8892V16.5508C56.0673 16.6184 55.8765 16.6738 55.6796 16.7169C55.4888 16.76 55.3042 16.7815 55.1257 16.7815Z" fill="#F93B55"/>
<path d="M57.5486 16.616V7.07136H60.1978V8.41905C60.4194 8.07443 60.7486 7.75136 61.1855 7.44982C61.6224 7.14213 62.2163 6.98828 62.967 6.98828C63.5517 6.98828 64.0963 7.10213 64.6009 7.32982C65.1117 7.55751 65.524 7.91751 65.8378 8.40982C66.1517 8.89597 66.3086 9.5329 66.3086 10.3206V16.616H63.6132V10.6529C63.6132 10.136 63.4563 9.74828 63.1424 9.48982C62.8347 9.23136 62.4624 9.10213 62.0255 9.10213C61.5824 9.10213 61.1732 9.21905 60.7978 9.4529C60.4286 9.68674 60.244 10.0375 60.244 10.5052V16.616H57.5486Z" fill="#F93B55"/>
<path d="M71.4218 16.7995C70.8372 16.7995 70.2649 16.6795 69.7049 16.4395C69.1511 16.1995 68.6926 15.8488 68.3295 15.3872C67.9665 14.9195 67.7849 14.3472 67.7849 13.6703V7.07031H70.4803V13.3288C70.4803 13.7719 70.6249 14.1349 70.9141 14.418C71.2034 14.7011 71.628 14.8426 72.188 14.8426C72.7111 14.8426 73.1295 14.7072 73.4434 14.4365C73.7572 14.1595 73.9141 13.7749 73.9141 13.2826V7.07031H76.5818V16.6149H74.5511L74.2372 14.7226C74.1265 15.2826 73.9172 15.7134 73.6095 16.0149C73.308 16.3103 72.9603 16.5134 72.5665 16.6242C72.1788 16.7411 71.7972 16.7995 71.4218 16.7995Z" fill="#F93B55"/>
<path d="M84.1303 8.9433H82.0072L82.0256 14.0295C82.0256 14.3802 82.0933 14.6018 82.2287 14.6941C82.3641 14.7802 82.5795 14.8233 82.8749 14.8233H84.158V16.4848C84.0287 16.5402 83.8349 16.5925 83.5764 16.6418C83.3179 16.691 82.9549 16.7156 82.4872 16.7156C81.6503 16.7156 81.001 16.6079 80.5395 16.3925C80.0841 16.1771 79.7672 15.8756 79.5887 15.4879C79.4103 15.1002 79.321 14.651 79.321 14.1402V8.9433H77.7703V7.06945H79.4133L80.0872 4.18945H82.0072V7.06022H84.1303V8.9433Z" fill="#F93B55"/>
<path d="M16.0583 5.97702C17.985 5.87622 19.5147 6.95902 20.3429 7.62952C21.4154 8.49878 18.9755 10.4209 18.2874 10.6532C17.6782 10.8589 16.989 11.2457 16.6714 11.6138C17.6701 11.7992 21.5278 12.6447 20.8492 14.2554C20.6862 14.6323 20.3171 14.8339 19.9266 14.7637C14.447 13.7558 10.7695 14.1984 3.47034 19.479C2.55879 20.156 1.91135 19.0727 2.05 18.2476C2.19311 17.396 2.97471 15.1888 4.95628 13.173C3.26388 13.341 1.16192 13.0156 0.337863 11.3325C-0.414051 9.78598 0.190558 8.17155 1.14887 6.90644C2.01765 5.75635 3.17588 2.54165 1.53822 1.43813C1.18608 1.20085 0.139422 0.78379 0.179331 0.422783C0.214279 0.106647 0.699226 0.0108987 1.53822 -0.000586079C2.39329 -0.0122901 3.66557 0.238115 4.9496 0.885217C8.14375 2.49497 6.49902 5.86355 4.95628 8.11905C3.95314 9.5857 2.90393 12.3232 5.88194 11.8456C8.23868 11.4675 12.9721 10.2131 13.8676 7.52032C13.6314 7.22573 12.5698 6.20339 13.2305 5.84558C14.2904 5.27149 15.4147 5.65275 16.0583 5.97702Z" fill="#F93B55"/>
</g>
<defs>
<clipPath id="clip0_30613_110272">
<rect width="85.2308" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                              height: 20.h,
                            ),
                            8.horizontalSpace,
                            Text(
                              "Insurance",
                              style: AppTextStyleSU.regular16(
                                const Color(0xFFF93B55),
                                textHeight: 20 / 16,
                              ),
                            ),
                          ],
                        ),
                        16.verticalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).tenantInsuranceTermsApply,
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 20 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  36.verticalSpace,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _insuranceInfo({
    required String iconString,
    required String title,
    required String description,
  }) {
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
                style: AppTextStyleSU.regular18(
                  AppColors.primaryText,
                  textHeight: 27 / 18,
                ),
              ),
              4.verticalSpace,
              Text(
                description,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor,
                  textHeight: 20 / 14,
                ),
              ),
            ],
          ),
        ),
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
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white,
          ),
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context).tenantInsuranceTitle,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).tenantInsuranceDialogSubtitle,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
                textAlign: TextAlign.center,
              ),
              24.verticalSpace,
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Stack(
                  alignment: AlignmentGeometry.bottomCenter,
                  children: [
                    Image.asset(
                      ImagePath.propertyTempImage2,
                      height: 239.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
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
                ),
              ),
              24.verticalSpace,
              AppCommonTextButton(
                text: AppLocalizations.of(context).tenantInsuranceGetCovered,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
