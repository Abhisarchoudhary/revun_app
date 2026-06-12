import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/view/insurance_information_screen.dart';
import 'package:revun/app_pages/my_stays/view/tenant_insurance_details.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class TenantInsuranceQuote extends StatefulWidget {
  const TenantInsuranceQuote({super.key});

  @override
  State<TenantInsuranceQuote> createState() => _TenantInsuranceQuoteState();
}

class _TenantInsuranceQuoteState extends State<TenantInsuranceQuote> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(2);

  final List<String> _coverageLabels = ["Basic \$0", "\$5k", "\$10k", "\$15k"];
  final List<String> _coveragePrices = [
    "\$22.00",
    "\$25.00",
    "\$27.00",
    "\$29.00",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).tenantInsuranceTitle,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InsuranceInformationScreen(),
                  ),
                );
              },
              child: SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 16V12M12 8H12.01M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                height: 24.h,
                width: 24.w,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _selectedIndex,
        builder: (context, selected, _) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 42),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _deductibleInfoBox(),
                22.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: RichText(
                        text: TextSpan(
                          text: _coveragePrices[selected],
                          style: AppTextStyleSU.semiBold40(
                            AppColors.primaryText,
                            textHeight: 50 / 40,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).tenantInsurancePerMonth,
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: AppCommonButton(
                        text: AppLocalizations.of(context).next,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TenantInsuranceDetails(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RichText(
                text: TextSpan(
                  text:
                      AppLocalizations.of(context).tenantInsuranceYourInsurance,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).tenantInsuranceQuote,
                      style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            Image.asset(
              ImagePath.insuranceImage,
              height: 200.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
              child: Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).tenantInsuranceSelectYour,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                          textHeight: 20 / 16,
                        ),
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).tenantInsurancePersonalPropertyCoverage,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.subTextColor,
                              textHeight: 20 / 16,
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).tenantInsuranceLimit,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                              textHeight: 20 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    20.verticalSpace,
                    ValueListenableBuilder<int>(
                      valueListenable: _selectedIndex,
                      builder: (context, selected, _) {
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _coverageOption(
                                    index: 0,
                                    label: _coverageLabels[0],
                                    isSelected: selected == 0,
                                  ),
                                ),
                                15.horizontalSpace,
                                Expanded(
                                  child: _coverageOption(
                                    index: 1,
                                    label: _coverageLabels[1],
                                    isSelected: selected == 1,
                                  ),
                                ),
                              ],
                            ),
                            12.verticalSpace,
                            Row(
                              children: [
                                Expanded(
                                  child: _coverageOption(
                                    index: 2,
                                    label: _coverageLabels[2],
                                    isSelected: selected == 2,
                                    showBestValueIcon: true,
                                  ),
                                ),
                                15.horizontalSpace,
                                Expanded(
                                  child: _coverageOption(
                                    index: 3,
                                    label: _coverageLabels[3],
                                    isSelected: selected == 3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverageOption({
    required int index,
    required String label,
    required bool isSelected,
    bool showBestValueIcon = false,
  }) {
    return GestureDetector(
      onTap: () => _selectedIndex.value = index,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.blueSegment.withValues(alpha: 0.04)
                  : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color:
                isSelected ? AppColors.blueSegment : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            _radioIndicator(isSelected),
            10.horizontalSpace,
            Expanded(
              child: Text(
                label,
                style:
                    isSelected
                        ? AppTextStyleSU.semiBold16(
                          AppColors.primaryText,
                          textHeight: 24 / 16,
                        )
                        : AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                          textHeight: 24 / 16,
                        ),
              ),
            ),
            if (showBestValueIcon && isSelected)
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.7451 13C20.4473 11.9905 20.8712 10.8139 20.9742 9.58853C21.0772 8.36316 20.8555 7.13229 20.3315 6.01982C19.8076 4.90734 18.9998 3.95252 17.9895 3.25146C16.9793 2.55041 15.8021 2.12785 14.5767 2.02634C13.3512 1.92482 12.1206 2.14793 11.0087 2.67319C9.89684 3.19846 8.94297 4.00736 8.2431 5.01845C7.54324 6.02955 7.12207 7.20718 7.022 8.43279C6.92193 9.6584 7.14648 10.8887 7.67306 12" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M14 6C12.895 6 12 6.672 12 7.5C12 8.328 12.895 9 14 9C15.105 9 16 9.672 16 10.5C16 11.328 15.105 12 14 12M14 6C14.87 6 15.612 6.417 15.886 7M14 6V5M14 12C13.13 12 12.388 11.583 12.114 11M14 12V13" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round"/>
<path d="M3 14H5.395C5.689 14 5.979 14.066 6.242 14.194L8.284 15.182C8.547 15.309 8.837 15.375 9.132 15.375H10.174C11.182 15.375 12 16.166 12 17.142C12 17.182 11.973 17.216 11.934 17.227L9.393 17.93C8.93705 18.056 8.45087 18.0119 8.025 17.806L5.842 16.75M12 16.5L16.593 15.089C16.9929 14.9663 17.4213 14.9731 17.817 15.1083C18.2128 15.2435 18.5558 15.5003 18.797 15.842C19.166 16.352 19.016 17.084 18.478 17.394L10.963 21.731C10.728 21.867 10.4678 21.9537 10.1982 21.9858C9.92866 22.018 9.65537 21.9949 9.395 21.918L3 20.02" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                height: 24.h,
                width: 24.w,
              ),
          ],
        ),
      ),
    );
  }

  Widget _radioIndicator(bool isSelected) {
    return Container(
      height: 20.h,
      width: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.blueSegment : AppColors.blueSegment,
          width: isSelected ? 6 : 1.5,
        ),
        color: Colors.white,
      ),
    );
  }

  Widget _deductibleInfoBox() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.backButtonBGColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.string(
            '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30613_110341)">
<path d="M8.0016 14.6673C11.6829 14.6673 14.6673 11.6829 14.6673 8.0016C14.6673 4.32025 11.6829 1.33594 8.0016 1.33594C4.32025 1.33594 1.33594 4.32025 1.33594 8.0016C1.33594 11.6829 4.32025 14.6673 8.0016 14.6673Z" stroke="#6A7282" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 5.33594V8.0026" stroke="#6A7282" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 10.6641H8.00667" stroke="#6A7282" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30613_110341">
<rect width="15.9976" height="15.9976" fill="white"/>
</clipPath>
</defs>
</svg>
''',
            height: 16.h,
            width: 16.w,
          ),
          8.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor,
                  textHeight: 20 / 14,
                ),
                children: [
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceDeductibleStandard,
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceDeductibleAmount,
                    style: AppTextStyleSU.semiBold14(
                      AppColors.subTextColor,
                      textHeight: 20 / 14,
                    ),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).tenantInsuranceDeductibleApplies,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
