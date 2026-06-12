import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/add_property/pages/listing_property/feature_accordion_item.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class OfferInformationTab extends StatefulWidget {
  const OfferInformationTab({super.key});

  @override
  State<OfferInformationTab> createState() => _OfferInformationTabState();
}

class _OfferInformationTabState extends State<OfferInformationTab> {
  final Map<String, bool> propertyFeatures = {};

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        primary: true,
        child: Column(
          children: [
            _getDetailView(AppLocalizations.of(context).offerInfoSummaryTitle, {
              AppLocalizations.of(context).offerInfoMonthlyRent: "CA \$2,000",
              AppLocalizations.of(context).offerInfoAdditionalPrepaidRent:
                  "CA \$6,000",
              AppLocalizations.of(context).offerInfoMonthlyRentDue:
                  AppLocalizations.of(context).offerInfoOnThe1st,
              AppLocalizations.of(context).offerInfoMoveInDate: "15/05/2024",
              AppLocalizations.of(context).offerInfoLeaseEndDate: "01/05/2025",
              AppLocalizations.of(context).offerInfoRenewableTerms:
                  AppLocalizations.of(context).offerInfoMonthToMonth,
            }),
            42.verticalSpace,
            _getDetailView(
              AppLocalizations.of(context).offerInfoDepositsPrePaymentsTitle,
              {
                AppLocalizations.of(context).offerInfoLastMonthsRent:
                    "CA \$2,200.00",
                AppLocalizations.of(context).offerInfoKeyDeposit: "CA \$250.00",
                AppLocalizations.of(context).offerInfoPrePaymentOfRent:
                    "CA \$6,000.00",
              },
            ),
            42.verticalSpace,
            _parkingAndStorage(),
            16.verticalSpace,
            FeatureAccordionItem(
              title: AppLocalizations.of(context).offerInfoIncludedUtilities,
              isExpanded: true,
              showExpandedIcon: false,
              children: [
                UtilityRow(
                  iconPath: ImagePath.unitElectricityIcon,
                  title: AppLocalizations.of(context).offerInfoUtilityElectricity,
                  subtitle: AppLocalizations.of(context).offerInfoProviderName,
                  percentage: 0.85,
                ),
                UtilityRow(
                  iconPath: ImagePath.unitWaterIcon,
                  title: AppLocalizations.of(context).offerInfoUtilityWater,
                  subtitle: AppLocalizations.of(context).offerInfoProviderName,
                  percentage: 0.50,
                ),
                UtilityRow(
                  iconPath: ImagePath.unitGasIcon,
                  title: AppLocalizations.of(context).offerInfoUtilityGas,
                  subtitle: AppLocalizations.of(context).offerInfoProviderName,
                  percentage: 0.60,
                ),
                UtilityRow(
                  iconPath: ImagePath.unitHotWaterTankIcon,
                  title: AppLocalizations.of(context).offerInfoUtilityHotWaterTank,
                  subtitle: AppLocalizations.of(context).offerInfoProviderName,
                  percentage: 0.80,
                ),
                UtilityRow(
                  iconPath: ImagePath.unitInternetIcon,
                  title: AppLocalizations.of(context).offerInfoUtilityInternet,
                  subtitle: AppLocalizations.of(context).offerInfoProviderName,
                  percentage: 1.0,
                ),
                UtilityRow(
                  iconPath: ImagePath.unitCableTVIcon,
                  title: AppLocalizations.of(context).offerInfoUtilityCableTv,
                  subtitle: AppLocalizations.of(context).offerInfoProviderName,
                  percentage: 0.0,
                  isLast: true,
                ),
              ],
            ),
            8.verticalSpace,
            _contingenciesView(),
            148.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _getDetailView(String title, Map<String, String> details) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyleSU.semiBold20(AppColors.primaryColor)),
          24.verticalSpace,
          Column(
            children:
                details.entries.map((entry) {
                  final isLast = entry.key == details.keys.toList().last;
                  return Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          entry.key,
                          style: AppTextStyleSU.regular18(
                            AppColors.subTextColor,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          entry.value,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _parkingAndStorage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).offerInfoParkingAndStorage,
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
          ),
          24.verticalSpace,
          Column(
            children: [
              _parkingStorageRow(
                icon:
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<mask id="mask0_316_134885" style="mask-type:luminance" maskUnits="userSpaceOnUse" x="6" y="6" width="28" height="28">
<path d="M6.66406 6.66928H33.3307V33.3359H6.66406V6.66928Z" fill="white"/>
</mask>
<g mask="url(#mask0_316_134885)">
<path d="M28.3033 22.9219H11.7188L13.0895 17.4388C13.2634 16.7432 13.8884 16.2552 14.6054 16.2552H25.4167C26.1336 16.2552 26.7586 16.7432 26.9325 17.4388L28.3033 22.9219Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.9154 16.25H17.082L17.9154 13.3333H22.082L22.9154 16.25Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.3307 29.5859V32.5547H10.4141V27.0859" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M29.5807 27.0859V32.5547H26.6641V29.5859" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M29.5807 27.0859L26.6641 29.5859H13.3307L10.4141 27.0859V24.4818C10.4141 23.6189 11.1136 22.9193 11.9766 22.9193H28.0403C28.9032 22.9193 29.5807 23.723 29.5807 24.5859V27.0859Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M29.5834 20H27.5742" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.4453 20H10.4141" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15 22.5052C15 21.1245 16.1193 20.0052 17.5 20.0052C18.8807 20.0052 20 21.1245 20 22.5052V22.9219H15V22.5052Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.75 26.25H14.5833" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.2474 26.25H25.4141" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.9154 29.5859L22.082 26.2526H17.9154L17.082 29.5859H22.9154Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M32.5534 10.4219H7.44922L9.16797 7.45313H30.8346L32.5534 10.4219Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.44922 32.5547H32.5534V10.4193H7.44922V32.5547Z" stroke="#001D3D" stroke-width="1.28" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
</g>
</svg>
''',
                title: AppLocalizations.of(context).offerInfoParking,
                value: "2",
              ),
              16.verticalSpace,
              _parkingStorageRow(
                icon:
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.7518 7.65244C26.2536 9.65039 29.6659 12.2755 31.4299 13.7919C32.3215 14.5585 32.8187 15.6617 32.8796 16.8358C32.9649 18.448 33.0669 20.9711 33.0669 23.7307C33.0669 26.367 32.9736 28.8907 32.8915 30.5987C32.8646 31.197 32.6137 31.7632 32.1887 32.185C31.7638 32.6069 31.1957 32.8536 30.5973 32.8761C28.5054 32.9613 24.932 33.064 20.0003 33.064C15.0679 33.064 11.4945 32.9607 9.40257 32.8767C8.15813 32.8269 7.16879 31.8432 7.10844 30.5987C6.99705 28.311 6.93875 26.0211 6.93359 23.7307C6.93359 20.9711 7.03626 18.448 7.12026 16.8358C7.18248 15.6617 7.67902 14.5585 8.57066 13.7919C10.3347 12.2749 13.7475 9.65039 18.2487 7.65244C18.8002 7.4077 19.3969 7.28125 20.0003 7.28125C20.6036 7.28125 21.2003 7.4077 21.7518 7.65244Z" stroke="#001D3D" stroke-width="1.6" stroke-linejoin="round"/>
<path d="M29.0528 32.9287C29.1797 31.5785 29.3346 29.1929 29.3346 25.5939C29.3346 22.606 29.2276 20.6641 29.1193 19.4601C29.0204 18.3705 28.3017 17.5193 27.2228 17.337C25.9037 17.113 23.6575 16.8828 20.0013 16.8828C16.3451 16.8828 14.0995 17.113 12.7798 17.337C11.7009 17.5193 10.9816 18.3699 10.8833 19.4601C10.7744 20.6641 10.668 22.606 10.668 25.5939C10.668 29.1929 10.8229 31.5785 10.9498 32.9287" stroke="#001D3D" stroke-width="1.6" stroke-linejoin="round"/>
<path d="M13.8207 26.1003C13.858 25.5428 14.2407 25.1271 14.797 25.0674C15.2524 25.0176 15.9244 24.9766 16.8926 24.9766C17.8608 24.9766 18.5328 25.0183 18.9883 25.0674C19.5445 25.1271 19.9278 25.5428 19.9652 26.1003C19.9869 26.4332 20.0037 26.8787 20.0037 27.4655C20.0037 28.0522 19.9869 28.4977 19.9645 28.8306C19.9272 29.3881 19.5445 29.8038 18.9883 29.8635C18.5328 29.9133 17.8608 29.9543 16.8926 29.9543C15.9244 29.9543 15.2524 29.9127 14.797 29.8635C14.2407 29.8038 13.8574 29.3881 13.8201 28.8306C13.7921 28.3761 13.7792 27.9208 13.7815 27.4655C13.7815 26.8787 13.7983 26.4332 13.8207 26.1003Z" stroke="#001D3D" stroke-width="1.6" stroke-linejoin="round"/>
<path d="M20.0373 26.1015C20.0746 25.544 20.4573 25.1284 21.0136 25.0686C21.469 25.0188 22.141 24.9778 23.1092 24.9778C24.0774 24.9778 24.7494 25.0195 25.2048 25.0686C25.7611 25.1284 26.1444 25.544 26.1817 26.1015C26.2035 26.4344 26.2203 26.8799 26.2203 27.4667C26.2203 28.0534 26.2035 28.4989 26.1811 28.8318C26.1438 29.3893 25.7611 29.805 25.2048 29.8647C24.7494 29.9145 24.0774 29.9556 23.1092 29.9556C22.141 29.9556 21.469 29.9139 21.0136 29.8647C20.4573 29.805 20.074 29.3893 20.0367 28.8318C20.0087 28.3773 19.9958 27.922 19.9981 27.4667C19.9981 26.8799 20.0149 26.4344 20.0373 26.1015ZM16.9262 21.1237C16.9635 20.5662 17.3462 20.1506 17.9024 20.0908C18.3579 20.0411 19.0299 20 19.9981 20C20.9663 20 21.6383 20.0417 22.0937 20.0908C22.65 20.1506 23.0333 20.5662 23.0706 21.1237C23.0924 21.4566 23.1092 21.9021 23.1092 22.4889C23.1092 23.0756 23.0924 23.5212 23.07 23.854C23.0327 24.4116 22.65 24.8272 22.0937 24.8869C21.6383 24.9367 20.9663 24.9778 19.9981 24.9778C19.0299 24.9778 18.3579 24.9361 17.9024 24.8869C17.3462 24.8272 16.9629 24.4116 16.9256 23.854C16.8976 23.3995 16.8847 22.9442 16.887 22.4889C16.887 21.9021 16.9038 21.4566 16.9262 21.1237Z" stroke="#001D3D" stroke-width="1.6" stroke-linejoin="round"/>
</svg>
''',
                title: AppLocalizations.of(context).offerInfoStorageLocker,
                value: "1",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _parkingStorageRow({
    required String icon,
    required String title,
    required String value,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SvgPicture.string(icon),
      16.horizontalSpace,
      Expanded(
        child: Text(
          title,
          style: AppTextStyleSU.regular18(AppColors.primaryColor),
        ),
      ),
      Text(value, style: AppTextStyleSU.regular16(AppColors.primaryColor)),
    ],
  );

  Widget _contingenciesView() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).offerInfoContingencies,
          style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).offerInfoContingenciesDescription,
          style: AppTextStyleSU.regular16(AppColors.subTextColor),
        ),
      ],
    ),
  );
}
