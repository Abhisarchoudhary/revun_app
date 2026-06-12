import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/invite_tenant/pages/lease_agreements_detail_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/occupant_info_detail_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/pet_info_detail_view.dart';
import 'package:revun/app_pages/my_investments/offers/counter_offer/counter_offer_view.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_action_bottom_sheet.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_decline_confirmation_dialog.dart';
import 'package:revun/app_pages/my_stays/give_notice/legal_notices_view.dart';
import 'package:revun/app_pages/my_stays/services/utility_document_upload_screen.dart';
import 'package:revun/app_pages/my_stays/view/lease_agreement_status.dart';
import 'package:revun/app_pages/my_stays/view/tenant_insurance_onboarding.dart';
import 'package:revun/app_pages/my_stays/view/tenant_insurance_overview_screen.dart';
import 'package:revun/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

import '../../../utils/image_path.dart';
import '../../../utils/svg_icon.dart';

class OfferInformationView extends StatefulWidget {
  final bool? buttonshow;
  final String? status;
  final int index;

  const OfferInformationView({
    this.index = 0,
    super.key,
    this.buttonshow,
    this.status,
  });

  static MaterialPageRoute route({
    bool? buttonShow,
    String? status,
    int index = 0,
  }) {
    return MaterialPageRoute(
      builder:
          (context) => OfferInformationView(
            buttonshow: buttonShow,
            status: status,
            index: index,
          ),
      settings: RouteSettings(name: AppRoutes.offerInformationView),
    );
  }

  @override
  State<OfferInformationView> createState() => _OfferInformationViewState();
}

class _OfferInformationViewState extends State<OfferInformationView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool isSigned = false;
  String notify = "notify";

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    if (widget.index != 0) {
      _tabController.index = widget.index;
    }
    ;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).offerInfoLeaseInformation,
      ),
      extendBody: widget.buttonshow == true,
      bottomNavigationBar: widget.buttonshow == true ? _buildActionBar() : null,
      body: Column(
        children: [
          SizedBox(
            height: 40.h,
            child: TabBar(
              onTap: (value) => setState(() {}),
              controller: _tabController,
              isScrollable: false,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(color: AppColors.primaryText, width: 2),
              ),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.label,
              labelPadding: EdgeInsets.zero,
              labelColor: AppColors.primaryText,
              unselectedLabelColor: AppColors.lightText,
              tabs: List.generate(
                ['Information', 'Documents', 'People & Pets'].length,
                (index) => SizedBox(
                  width: getScreenWidth() / 3,
                  child: Stack(
                    alignment: AlignmentGeometry.xy(1.3, -1),
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            [
                              AppLocalizations.of(context).offerInfoTabInformation,
                              AppLocalizations.of(context).offerInfoTabDocuments,
                              AppLocalizations.of(context).offerInfoTabPeoplePets,
                            ][index],
                            style:
                                _tabController.index == index
                                    ? AppTextStyleSU.semiBold16(
                                      AppColors.primaryText,
                                    )
                                    : AppTextStyleSU.regular16(
                                      AppColors.primaryText,
                                    ),
                          ),
                        ),
                      ),
                      if (index == 1 &&
                          widget.status !=
                              OfferStatus.active.getFormattedStatus())
                        Positioned(
                          top: 5,
                          right: 10,
                          child: SvgPicture.string(
                            '''<svg width="11" height="11" viewBox="0 0 11 11" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.5 3.5V5.5M5.5 7.5H5.505M10.5 5.5C10.5 8.26142 8.26142 10.5 5.5 10.5C2.73858 10.5 0.5 8.26142 0.5 5.5C0.5 2.73858 2.73858 0.5 5.5 0.5C8.26142 0.5 10.5 2.73858 10.5 5.5Z" stroke="#E7000B" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              controller: _tabController,
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).offerInfoLeaseSummary,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context).offerInfoMonthlyRent,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                "CA \$2,000",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).offerInfoAdditionalPrepaidRent,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                "CA \$6,000",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context).offerInfoLeaseNo,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                "4194986262",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).offerInfoMonthlyRentDue,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                AppLocalizations.of(context).offerInfoOnThe1st,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context).offerInfoMoveInDate,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                "15/05/2024",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).offerInfoLeaseEndDate,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                "01/05/2025",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).offerInfoRenewableTerms,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ),
                              ),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).offerInfoMonthToMonth,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).offerInfoDepositsPrepayments,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).offerInfoLastMonthsRent,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                          Text(
                            "CA \$2,200.00",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      28.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).offerInfoKeyDeposit,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                          Text(
                            "CA \$250.00",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      28.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).offerInfoPrepaymentOfRent,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                          Text(
                            "CA \$6,000.00",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(context).offerInfoParkingAndStorage,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Container(
                        // padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                        // decoration: BoxDecoration(
                        //   borderRadius: BorderRadius.circular(16.r),
                        //   border: Border.all(color: AppColors.fieldBorderColor),
                        // ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.unitParkingIcon,
                                  height: 30.h,
                                  width: 30.w,
                                ),
                                16.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).offerInfoParking,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ),
                                Text(
                                  "2",
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            28.verticalSpace,
                            Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.unitLockerIcon,
                                  height: 30.h,
                                  width: 30.w,
                                ),
                                16.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).offerInfoStorageLocker,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ),
                                Text(
                                  "1",
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      32.verticalSpace,

                      Text(
                        AppLocalizations.of(context).offerInfoIncludedUtilities,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildUtilityRow(
                              "assets/my_stays/electricity.png",
                              AppLocalizations.of(context).offerInfoElectricity,
                              85,
                              'Toronto hydro',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/water.png",
                              AppLocalizations.of(context).offerInfoWater,
                              50,
                              'City of Toronto',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/gas.png",
                              AppLocalizations.of(context).offerInfoGas,
                              60,
                              'Enbridge',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/hotwater.png",
                              AppLocalizations.of(context).offerInfoHotWaterTank,
                              80,
                              'Reliance',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/wifi.png",
                              AppLocalizations.of(context).offerInfoInternet,
                              100,
                              'Rogers',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/tv.png",
                              AppLocalizations.of(context).offerInfoCableTv,
                              00,
                              'Rogers',
                            ),
                          ],
                        ),
                      ),
                      32.verticalSpace,

                      Text(
                        AppLocalizations.of(context).offerInfoContingencies,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(context).offerInfoContingenciesDesc,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                        ).copyWith(height: 1.3),
                      ),
                      24.verticalSpace,
                      widget.buttonshow == true
                          ? 100.verticalSpace
                          : 0.verticalSpace,
                    ],
                  ),
                ),
                _documents(),
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        44.verticalSpace,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context).offerInfoTenants,
                              style: AppTextStyleSU.semiBold20(
                                AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                        32.verticalSpace,
                        Column(
                          children: [
                            InkWell(
                              onTap:
                                  () => NavigationService.navigateTo(
                                    AppRoutes.accountDetailsView,
                                    arguments: {"initialIndex": 0},
                                  ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Stack(
                                    alignment: AlignmentGeometry.xy(.8, .9),
                                    children: [
                                      Image(
                                        image: AssetImage(
                                          "assets/my_stays/profile1.png",
                                        ),

                                        height: 88.h,
                                        width: 88.w,
                                      ),
                                      SvgIcon(
                                        assetPath: ImagePath.blueVerifyTickIcon,
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "John D.",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_outlined,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                            24.verticalSpace,
                            InkWell(
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => TenantProfileScreen(
                                            image:
                                                "assets/my_stays/profile5.png",
                                            profileName: 'Monica S.',
                                            signed: true,
                                          ),
                                    ),
                                  ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Stack(
                                    alignment: AlignmentGeometry.xy(.8, .9),
                                    children: [
                                      Image(
                                        image: AssetImage(
                                          "assets/my_stays/profile5.png",
                                        ),

                                        height: 88.h,
                                        width: 88.w,
                                      ),
                                      SvgIcon(
                                        assetPath: ImagePath.blueVerifyTickIcon,
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Monica S.",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_outlined,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                            24.verticalSpace,
                            InkWell(
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => TenantProfileScreen(
                                            image: "assets/my_stays/name.png",
                                            profileName: 'Emily C.',
                                            signed: false,
                                          ),
                                    ),
                                  ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Stack(
                                    alignment: AlignmentGeometry.xy(.8, .9),
                                    children: [
                                      Image(
                                        image: AssetImage(
                                          "assets/my_stays/name.png",
                                        ),

                                        height: 88.h,
                                        width: 88.w,
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Emily C.",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_outlined,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        32.verticalSpace,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context).offerInfoOccupants,
                              style: AppTextStyleSU.semiBold20(
                                AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                        16.verticalSpace,
                        Column(
                          children: [
                            InkWell(
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => OccupantInfoDetailView(
                                            name: 'Olivia G',
                                            gender: 'Female',
                                            maritalStatus: 'Single',
                                            age: '17',
                                            relationship: 'Sister',
                                          ),
                                    ),
                                  ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="#F6F7F8"/>
<path d="M31 21C31 20.0807 30.8189 19.1705 30.4672 18.3212C30.1154 17.4719 29.5998 16.7003 28.9497 16.0503C28.2997 15.4002 27.5281 14.8846 26.6788 14.5328C25.8295 14.1811 24.9193 14 24 14C23.0807 14 22.1705 14.1811 21.3212 14.5328C20.4719 14.8846 19.7003 15.4002 19.0503 16.0503C18.4002 16.7003 17.8846 17.4719 17.5328 18.3212C17.1811 19.1705 17 20.0807 17 21C17 22.8565 17.7375 24.637 19.0503 25.9497C20.363 27.2625 22.1435 28 24 28C25.8565 28 27.637 27.2625 28.9497 25.9497C30.2625 24.637 31 22.8565 31 21Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M44 24C44 12.954 35.046 4 24 4C12.954 4 4 12.954 4 24C4 35.046 12.954 44 24 44C35.046 44 44 35.046 44 24Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M36 40C36 36.8174 34.7357 33.7652 32.4853 31.5147C30.2348 29.2643 27.1826 28 24 28C20.8174 28 17.7652 29.2643 15.5147 31.5147C13.2643 33.7652 12 36.8174 12 40" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Olivia G",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_outlined,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                            16.verticalSpace,
                            InkWell(
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => OccupantInfoDetailView(
                                            name: 'Anima S',
                                            gender: 'Female',
                                            maritalStatus: 'Single',
                                            age: '22',
                                            relationship: 'Friend',
                                          ),
                                    ),
                                  ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="#F6F7F8"/>
<path d="M31 21C31 20.0807 30.8189 19.1705 30.4672 18.3212C30.1154 17.4719 29.5998 16.7003 28.9497 16.0503C28.2997 15.4002 27.5281 14.8846 26.6788 14.5328C25.8295 14.1811 24.9193 14 24 14C23.0807 14 22.1705 14.1811 21.3212 14.5328C20.4719 14.8846 19.7003 15.4002 19.0503 16.0503C18.4002 16.7003 17.8846 17.4719 17.5328 18.3212C17.1811 19.1705 17 20.0807 17 21C17 22.8565 17.7375 24.637 19.0503 25.9497C20.363 27.2625 22.1435 28 24 28C25.8565 28 27.637 27.2625 28.9497 25.9497C30.2625 24.637 31 22.8565 31 21Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M44 24C44 12.954 35.046 4 24 4C12.954 4 4 12.954 4 24C4 35.046 12.954 44 24 44C35.046 44 44 35.046 44 24Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M36 40C36 36.8174 34.7357 33.7652 32.4853 31.5147C30.2348 29.2643 27.1826 28 24 28C20.8174 28 17.7652 29.2643 15.5147 31.5147C13.2643 33.7652 12 36.8174 12 40" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Anima S",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    Icons.arrow_forward_ios_outlined,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        32.verticalSpace,
                        Text(
                          AppLocalizations.of(context).offerInfoPets,
                          style: AppTextStyleSU.semiBold20(
                            AppColors.primaryText,
                          ),
                        ),
                        16.verticalSpace,
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          child: InkWell(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => PetInfoDetailView(
                                          name: "Maxy",
                                          type: "Cat",
                                          breed: "British Shorthair",
                                          weight: "12 lbs",
                                          gender: "Male",
                                          neutered: "Yes",
                                          imagePath:
                                              "assets/images/maxy_cat.png",
                                        ),
                                  ),
                                ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(24.r),
                                  child: Image.asset(
                                    "assets/images/maxy_cat.png",
                                    height: 48.h,
                                    width: 48.w,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                10.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    "Maxy - Cat",
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_outlined,
                                  size: 16,
                                  color: AppColors.primaryText,
                                ),
                              ],
                            ),
                          ),
                        ),
                        32.verticalSpace,
                        widget.buttonshow == true
                            ? 100.verticalSpace
                            : 0.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _documents() {
    if (widget.status == OfferStatus.approved.getFormattedStatus()) {
      return _approvedDocuments();
    }
    if (widget.status == OfferStatus.active.getFormattedStatus() ||
        widget.status == OfferStatus.noticeGiven.getFormattedStatus()) {
      return _activeDocuments();
    }

    return _defaultDocuments();
  }

  Widget _approvedDocuments() => SingleChildScrollView(
    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).offerInfoLeaseDocuments,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        _buildLeaseDocRow(
          icon: SvgPicture.string('''
<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.3333 15.9987V10.6654C25.3333 6.89473 25.3333 5.00806 24.1613 3.8374C22.9907 2.66406 21.104 2.66406 17.3333 2.66406H12C8.22933 2.66406 6.34267 2.66406 5.172 3.8374C4 5.00806 4 6.89473 4 10.6641V21.3307C4 25.1041 4 26.9894 5.172 28.1601C6.34267 29.3321 8.22933 29.3321 12 29.3321H14.6667" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33594 19.9974H14.6693M9.33594 14.6641H20.0026M19.3359 2.66406H10.0026C10.0026 4.5494 10.0026 5.49206 10.5893 6.0774C11.1733 6.66406 12.1159 6.66406 14.0026 6.66406H15.3359C17.2213 6.66406 18.1639 6.66406 18.7493 6.0774C19.3359 5.49206 19.3359 4.5494 19.3359 2.66406ZM20.9853 28.8681L18.6693 29.3307L19.1319 27.0147C19.2253 26.5441 19.4573 26.1134 19.7973 25.7747L25.2173 20.3534C25.33 20.2405 25.4638 20.151 25.6112 20.0899C25.7585 20.0288 25.9164 19.9973 26.0759 19.9973C26.2354 19.9973 26.3934 20.0288 26.5407 20.0899C26.6881 20.151 26.8219 20.2405 26.9346 20.3534L27.6466 21.0654C27.7595 21.1781 27.849 21.3119 27.9101 21.4593C27.9712 21.6066 28.0027 21.7646 28.0027 21.9241C28.0027 22.0836 27.9712 22.2415 27.9101 22.3889C27.849 22.5362 27.7595 22.67 27.6466 22.7827L22.2266 28.2027C21.8887 28.5437 21.4563 28.7754 20.9853 28.8681Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
          title: AppLocalizations.of(context).offerInfoLeaseAgreements,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) =>
                        LeaseAgreementsDetailView(status: widget.status),
              ),
            );
          },
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.string('''
<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.33203 24.6396L6.91832 29.2956C7.73983 29.9795 8.77506 30.354 9.84403 30.3539H24.5709C25.6223 30.3539 26.4749 29.5013 26.4749 28.4498C26.4749 26.347 24.7697 24.6396 22.6646 24.6396H12.4269M19.0052 2.35385C18.7021 2.35385 18.4114 2.47426 18.1971 2.68858C17.9827 2.90291 17.8623 3.1936 17.8623 3.49671V6.71271H14.6486C14.3455 6.71271 14.0548 6.83311 13.8405 7.04744C13.6262 7.26177 13.5057 7.55246 13.5057 7.85556V11.5698C13.5057 11.873 13.6262 12.1636 13.8405 12.378C14.0548 12.5923 14.3455 12.7127 14.6486 12.7127H17.8623V15.9264C17.8623 16.2295 17.9827 16.5202 18.1971 16.7345C18.4114 16.9489 18.7021 17.0693 19.0052 17.0693H22.7195C23.0226 17.0693 23.3133 16.9489 23.5276 16.7345C23.7419 16.5202 23.8623 16.2295 23.8623 15.9264V12.7127H27.076C27.3791 12.7127 27.6698 12.5923 27.8842 12.378C28.0985 12.1636 28.2189 11.873 28.2189 11.5698V7.85556C28.2189 7.55246 28.0985 7.26177 27.8842 7.04744C27.6698 6.83311 27.3791 6.71271 27.076 6.71271H23.8623V3.49442C23.8623 3.19132 23.7419 2.90062 23.5276 2.6863C23.3133 2.47197 23.0226 2.35156 22.7195 2.35156L19.0052 2.35385Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8.18917 22.3549L9.90346 24.0692C10.1286 24.2943 10.3958 24.4729 10.69 24.5947C10.9841 24.7166 11.2994 24.7793 11.6177 24.7793C11.9361 24.7793 12.2514 24.7166 12.5455 24.5947C12.8396 24.4729 13.1069 24.2943 13.332 24.0692C13.5572 23.8441 13.7357 23.5768 13.8576 23.2827C13.9794 22.9885 14.0421 22.6733 14.0421 22.3549C14.0421 22.0365 13.9794 21.7213 13.8576 21.4271C13.7357 21.133 13.5572 20.8657 13.332 20.6406L10.6715 17.9801C9.81435 17.1227 8.65178 16.6409 7.43946 16.6406H1.33203" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
          title: AppLocalizations.of(context).offerInfoTenantInsurance,
          showRequired: true,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TenantInsuranceOnboarding(),
              ),
            );
          },
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.electricityIcon),
          title: AppLocalizations.of(context).offerInfoElectricity,
          showRequired: true,
          onTap:
              () => Navigator.push(
                context,
                UtilityDocumentUploadScreen.route(UtilityType.electricity),
              ),
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.unitWaterIcon),
          title: AppLocalizations.of(context).offerInfoWater,
          showRequired: true,
          onTap:
              () => Navigator.push(
                context,
                UtilityDocumentUploadScreen.route(UtilityType.water),
              ),
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.unitGasIcon),
          title: AppLocalizations.of(context).offerInfoGas,
          showRequired: true,
          onTap:
              () => Navigator.push(
                context,
                UtilityDocumentUploadScreen.route(UtilityType.gas),
              ),
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.unitHotWaterTankIcon),
          title: AppLocalizations.of(context).offerInfoHotWaterTank,
          showRequired: true,
          onTap:
              () => Navigator.push(
                context,
                UtilityDocumentUploadScreen.route(UtilityType.hotWaterTank),
              ),
        ),
      ],
    ),
  );

  Widget _activeDocuments() => SingleChildScrollView(
    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).offerInfoLeaseDocuments,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        24.verticalSpace,
        _buildLeaseDocRow(
          icon: SvgPicture.string('''
<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.3333 15.9987V10.6654C25.3333 6.89473 25.3333 5.00806 24.1613 3.8374C22.9907 2.66406 21.104 2.66406 17.3333 2.66406H12C8.22933 2.66406 6.34267 2.66406 5.172 3.8374C4 5.00806 4 6.89473 4 10.6641V21.3307C4 25.1041 4 26.9894 5.172 28.1601C6.34267 29.3321 8.22933 29.3321 12 29.3321H14.6667" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33594 19.9974H14.6693M9.33594 14.6641H20.0026M19.3359 2.66406H10.0026C10.0026 4.5494 10.0026 5.49206 10.5893 6.0774C11.1733 6.66406 12.1159 6.66406 14.0026 6.66406H15.3359C17.2213 6.66406 18.1639 6.66406 18.7493 6.0774C19.3359 5.49206 19.3359 4.5494 19.3359 2.66406ZM20.9853 28.8681L18.6693 29.3307L19.1319 27.0147C19.2253 26.5441 19.4573 26.1134 19.7973 25.7747L25.2173 20.3534C25.33 20.2405 25.4638 20.151 25.6112 20.0899C25.7585 20.0288 25.9164 19.9973 26.0759 19.9973C26.2354 19.9973 26.3934 20.0288 26.5407 20.0899C26.6881 20.151 26.8219 20.2405 26.9346 20.3534L27.6466 21.0654C27.7595 21.1781 27.849 21.3119 27.9101 21.4593C27.9712 21.6066 28.0027 21.7646 28.0027 21.9241C28.0027 22.0836 27.9712 22.2415 27.9101 22.3889C27.849 22.5362 27.7595 22.67 27.6466 22.7827L22.2266 28.2027C21.8887 28.5437 21.4563 28.7754 20.9853 28.8681Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
          title: AppLocalizations.of(context).offerInfoLeaseAgreements,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) =>
                        LeaseAgreementsDetailView(status: widget.status),
              ),
            );
          },
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(
            ImagePath.legalCheckIcon,
            width: 32.w,
            height: 32.h,
          ),
          title: AppLocalizations.of(context).offerInfoLegalNotices,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LegalNoticesView()),
            );
          },
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.string('''
<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.33203 24.6396L6.91832 29.2956C7.73983 29.9795 8.77506 30.354 9.84403 30.3539H24.5709C25.6223 30.3539 26.4749 29.5013 26.4749 28.4498C26.4749 26.347 24.7697 24.6396 22.6646 24.6396H12.4269M19.0052 2.35385C18.7021 2.35385 18.4114 2.47426 18.1971 2.68858C17.9827 2.90291 17.8623 3.1936 17.8623 3.49671V6.71271H14.6486C14.3455 6.71271 14.0548 6.83311 13.8405 7.04744C13.6262 7.26177 13.5057 7.55246 13.5057 7.85556V11.5698C13.5057 11.873 13.6262 12.1636 13.8405 12.378C14.0548 12.5923 14.3455 12.7127 14.6486 12.7127H17.8623V15.9264C17.8623 16.2295 17.9827 16.5202 18.1971 16.7345C18.4114 16.9489 18.7021 17.0693 19.0052 17.0693H22.7195C23.0226 17.0693 23.3133 16.9489 23.5276 16.7345C23.7419 16.5202 23.8623 16.2295 23.8623 15.9264V12.7127H27.076C27.3791 12.7127 27.6698 12.5923 27.8842 12.378C28.0985 12.1636 28.2189 11.873 28.2189 11.5698V7.85556C28.2189 7.55246 28.0985 7.26177 27.8842 7.04744C27.6698 6.83311 27.3791 6.71271 27.076 6.71271H23.8623V3.49442C23.8623 3.19132 23.7419 2.90062 23.5276 2.6863C23.3133 2.47197 23.0226 2.35156 22.7195 2.35156L19.0052 2.35385Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8.18917 22.3549L9.90346 24.0692C10.1286 24.2943 10.3958 24.4729 10.69 24.5947C10.9841 24.7166 11.2994 24.7793 11.6177 24.7793C11.9361 24.7793 12.2514 24.7166 12.5455 24.5947C12.8396 24.4729 13.1069 24.2943 13.332 24.0692C13.5572 23.8441 13.7357 23.5768 13.8576 23.2827C13.9794 22.9885 14.0421 22.6733 14.0421 22.3549C14.0421 22.0365 13.9794 21.7213 13.8576 21.4271C13.7357 21.133 13.5572 20.8657 13.332 20.6406L10.6715 17.9801C9.81435 17.1227 8.65178 16.6409 7.43946 16.6406H1.33203" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
          title: AppLocalizations.of(context).offerInfoTenantInsurance,
          showRequired: false,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TenantInsuranceOverviewScreen(),
              ),
            );
          },
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.electricityIcon),
          title: AppLocalizations.of(context).offerInfoElectricity,
          onTap: () {},
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.unitWaterIcon),
          title: AppLocalizations.of(context).offerInfoWater,
          onTap: () {},
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.unitGasIcon),
          title: AppLocalizations.of(context).offerInfoGas,
          onTap: () {},
        ),
        _buildLeaseDocRow(
          icon: SvgPicture.asset(ImagePath.unitHotWaterTankIcon),
          title: AppLocalizations.of(context).offerInfoHotWaterTank,
          onTap: () {},
        ),
      ],
    ),
  );

  Widget _buildLeaseDocRow({
    required Widget icon,
    required String title,
    bool showRequired = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: SizedBox(
          height: 48.h,
          child: Row(
            children: [
              SizedBox(width: 50.w, height: 50.h, child: Center(child: icon)),
              12.horizontalSpace,
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
              ),
              if (showRequired) ...[
                Text(
                  AppLocalizations.of(context).offerInfoRequired,
                  style: AppTextStyleSU.regular12(
                    AppColors.errorTextColor,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
                8.horizontalSpace,
              ],
              Icon(Icons.arrow_forward_ios_outlined, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _defaultDocuments() => SingleChildScrollView(
    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).offerInfoLeaseDocuments,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        32.verticalSpace,
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LeaseAgreementsDetailView(),
              ),
            );
          },
          child: Row(
            children: [
              SvgPicture.string('''
                          <svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.3333 15.9987V10.6654C25.3333 6.89473 25.3333 5.00806 24.1613 3.8374C22.9907 2.66406 21.104 2.66406 17.3333 2.66406H12C8.22933 2.66406 6.34267 2.66406 5.172 3.8374C4 5.00806 4 6.89473 4 10.6641V21.3307C4 25.1041 4 26.9894 5.172 28.1601C6.34267 29.3321 8.22933 29.3321 12 29.3321H14.6667" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33594 19.9974H14.6693M9.33594 14.6641H20.0026M19.3359 2.66406H10.0026C10.0026 4.5494 10.0026 5.49206 10.5893 6.0774C11.1733 6.66406 12.1159 6.66406 14.0026 6.66406H15.3359C17.2213 6.66406 18.1639 6.66406 18.7493 6.0774C19.3359 5.49206 19.3359 4.5494 19.3359 2.66406ZM20.9853 28.8681L18.6693 29.3307L19.1319 27.0147C19.2253 26.5441 19.4573 26.1134 19.7973 25.7747L25.2173 20.3534C25.33 20.2405 25.4638 20.151 25.6112 20.0899C25.7585 20.0288 25.9164 19.9973 26.0759 19.9973C26.2354 19.9973 26.3934 20.0288 26.5407 20.0899C26.6881 20.151 26.8219 20.2405 26.9346 20.3534L27.6466 21.0654C27.7595 21.1781 27.849 21.3119 27.9101 21.4593C27.9712 21.6066 28.0027 21.7646 28.0027 21.9241C28.0027 22.0836 27.9712 22.2415 27.9101 22.3889C27.849 22.5362 27.7595 22.67 27.6466 22.7827L22.2266 28.2027C21.8887 28.5437 21.4563 28.7754 20.9853 28.8681Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
              12.horizontalSpace,
              Text(
                AppLocalizations.of(context).offerInfoLeaseAgreements,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
              Spacer(),
              8.horizontalSpace,
              Icon(Icons.arrow_forward_ios_outlined, size: 16),
            ],
          ),
        ),
        if (isSigned)
          Column(
            children: [
              24.verticalSpace,
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LeaseAgreementStatus(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    SvgPicture.string('''
                          <svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.3333 15.9987V10.6654C25.3333 6.89473 25.3333 5.00806 24.1613 3.8374C22.9907 2.66406 21.104 2.66406 17.3333 2.66406H12C8.22933 2.66406 6.34267 2.66406 5.172 3.8374C4 5.00806 4 6.89473 4 10.6641V21.3307C4 25.1041 4 26.9894 5.172 28.1601C6.34267 29.3321 8.22933 29.3321 12 29.3321H14.6667" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33594 19.9974H14.6693M9.33594 14.6641H20.0026M19.3359 2.66406H10.0026C10.0026 4.5494 10.0026 5.49206 10.5893 6.0774C11.1733 6.66406 12.1159 6.66406 14.0026 6.66406H15.3359C17.2213 6.66406 18.1639 6.66406 18.7493 6.0774C19.3359 5.49206 19.3359 4.5494 19.3359 2.66406ZM20.9853 28.8681L18.6693 29.3307L19.1319 27.0147C19.2253 26.5441 19.4573 26.1134 19.7973 25.7747L25.2173 20.3534C25.33 20.2405 25.4638 20.151 25.6112 20.0899C25.7585 20.0288 25.9164 19.9973 26.0759 19.9973C26.2354 19.9973 26.3934 20.0288 26.5407 20.0899C26.6881 20.151 26.8219 20.2405 26.9346 20.3534L27.6466 21.0654C27.7595 21.1781 27.849 21.3119 27.9101 21.4593C27.9712 21.6066 28.0027 21.7646 28.0027 21.9241C28.0027 22.0836 27.9712 22.2415 27.9101 22.3889C27.849 22.5362 27.7595 22.67 27.6466 22.7827L22.2266 28.2027C21.8887 28.5437 21.4563 28.7754 20.9853 28.8681Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).offerInfoLeaseAgreement,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    Spacer(),
                    Text(
                      AppLocalizations.of(context).offerInfoRequired,
                      style: AppTextStyleSU.regular12(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_outlined, size: 16),
                  ],
                ),
              ),
              24.verticalSpace,
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TenantInsuranceOnboarding(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    SvgPicture.string('''
                          <svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.33203 24.6396L6.91832 29.2956C7.73983 29.9795 8.77506 30.354 9.84403 30.3539H24.5709C25.6223 30.3539 26.4749 29.5013 26.4749 28.4498C26.4749 26.347 24.7697 24.6396 22.6646 24.6396H12.4269M19.0052 2.35385C18.7021 2.35385 18.4114 2.47426 18.1971 2.68858C17.9827 2.90291 17.8623 3.1936 17.8623 3.49671V6.71271H14.6486C14.3455 6.71271 14.0548 6.83311 13.8405 7.04744C13.6262 7.26177 13.5057 7.55246 13.5057 7.85556V11.5698C13.5057 11.873 13.6262 12.1636 13.8405 12.378C14.0548 12.5923 14.3455 12.7127 14.6486 12.7127H17.8623V15.9264C17.8623 16.2295 17.9827 16.5202 18.1971 16.7345C18.4114 16.9489 18.7021 17.0693 19.0052 17.0693H22.7195C23.0226 17.0693 23.3133 16.9489 23.5276 16.7345C23.7419 16.5202 23.8623 16.2295 23.8623 15.9264V12.7127H27.076C27.3791 12.7127 27.6698 12.5923 27.8842 12.378C28.0985 12.1636 28.2189 11.873 28.2189 11.5698V7.85556C28.2189 7.55246 28.0985 7.26177 27.8842 7.04744C27.6698 6.83311 27.3791 6.71271 27.076 6.71271H23.8623V3.49442C23.8623 3.19132 23.7419 2.90062 23.5276 2.6863C23.3133 2.47197 23.0226 2.35156 22.7195 2.35156L19.0052 2.35385Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8.18917 22.3549L9.90346 24.0692C10.1286 24.2943 10.3958 24.4729 10.69 24.5947C10.9841 24.7166 11.2994 24.7793 11.6177 24.7793C11.9361 24.7793 12.2514 24.7166 12.5455 24.5947C12.8396 24.4729 13.1069 24.2943 13.332 24.0692C13.5572 23.8441 13.7357 23.5768 13.8576 23.2827C13.9794 22.9885 14.0421 22.6733 14.0421 22.3549C14.0421 22.0365 13.9794 21.7213 13.8576 21.4271C13.7357 21.133 13.5572 20.8657 13.332 20.6406L10.6715 17.9801C9.81435 17.1227 8.65178 16.6409 7.43946 16.6406H1.33203" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).offerInfoTenantInsurance,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    Spacer(),
                    Text(
                      AppLocalizations.of(context).offerInfoRequired,
                      style: AppTextStyleSU.regular12(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_outlined, size: 16),
                  ],
                ),
              ),
              24.verticalSpace,
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).offerInfoWorkingAfterIntegration,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    SvgPicture.asset(ImagePath.electricityIcon),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).offerInfoElectricity,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    Spacer(),
                    Text(
                      AppLocalizations.of(context).offerInfoRequired,
                      style: AppTextStyleSU.regular12(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_outlined, size: 16),
                  ],
                ),
              ),
              24.verticalSpace,
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).offerInfoWorkingAfterIntegration,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    SvgPicture.asset(ImagePath.unitWaterIcon),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).offerInfoWater,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    Spacer(),
                    Text(
                      AppLocalizations.of(context).offerInfoRequired,
                      style: AppTextStyleSU.regular12(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_outlined, size: 16),
                  ],
                ),
              ),
              24.verticalSpace,
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).offerInfoWorkingAfterIntegration,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    SvgPicture.asset(ImagePath.unitGasIcon),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).offerInfoGas,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    Spacer(),
                    Text(
                      AppLocalizations.of(context).offerInfoRequired,
                      style: AppTextStyleSU.regular12(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_outlined, size: 16),
                  ],
                ),
              ),
              24.verticalSpace,
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).offerInfoWorkingAfterIntegration,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    SvgPicture.asset(ImagePath.unitHotWaterTankIcon),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).offerInfoHotWaterTank,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    Spacer(),
                    Text(
                      AppLocalizations.of(context).offerInfoRequired,
                      style: AppTextStyleSU.regular12(AppColors.errorTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_outlined, size: 16),
                  ],
                ),
              ),
            ],
          ),
        42.verticalSpace,
        Text(
          AppLocalizations.of(context).offerInfoTenantDocuments,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        12.verticalSpace,
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
            ).copyWith(letterSpacing: 0.32, height: 22 / 16),
            children: [
              TextSpan(
                text: AppLocalizations.of(context).offerInfoUploadDocsReview,
              ),
              TextSpan(
                text: AppLocalizations.of(context).offerInfoTapNotify,
                style: AppTextStyleSU.semiBold16(
                  AppColors.subTextColor,
                ).copyWith(letterSpacing: 0.32, height: 22 / 16),
              ),
              TextSpan(
                text: AppLocalizations.of(context).offerInfoToSendReminder,
              ),
            ],
          ),
        ),
        16.verticalSpace,
        _buildTenantDocRow(
          imagePath: "assets/my_stays/profile1.png",
          name: "John D",
          hasVerifyTick: true,
          actionType: "upload",
          onAction: () => NavigationService.navigateTo(AppRoutes.documentsView),
        ),
        24.verticalSpace,
        _buildTenantDocRow(
          imagePath: "assets/my_stays/profile5.png",
          name: "Monica S",
          hasVerifyTick: true,
          actionType: notify,
          onAction: () {
            setState(() {
              notify = "notified";
            });
            ShowAppMessage.showToast("Notification sent to Ami T");
          },
        ),
        24.verticalSpace,
        _buildTenantDocRow(
          name: "Emily C",
          hasVerifyTick: false,
          actionType: notify,
          onAction: () {
            setState(() {
              notify = "notified";
            });
            ShowAppMessage.showToast("Notification sent to Emily C");
          },
        ),
        widget.buttonshow == true ? 100.verticalSpace : 0.verticalSpace,
      ],
    ),
  );

  Widget _buildActionBar() {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(8.r),
        topRight: Radius.circular(8.r),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        OfferActionBottomSheet.showSheet(
                          context,
                          onDecline: () async {
                            var result =
                                await OfferDeclineConfirmationDialog.show(
                                  context,
                                  declineOfferFrom: DeclineOfferFrom.owner,
                                );
                            if (result) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                OfferReservationView.route(
                                  Offer(
                                    id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                    createdAt: DateTime.parse(
                                      "2026-01-16T13:06:41.298Z",
                                    ),
                                    moveInDate: DateTime.parse(
                                      "2026-01-16T13:06:41.298Z",
                                    ),
                                    expiresIn: "",
                                    status:
                                        OfferStatus.declined
                                            .getFormattedStatus(),
                                    agentId:
                                        "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                    propertyId:
                                        "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                    offerAmount: 1650,
                                    property: Property(
                                      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                      name:
                                          "422 Cherry Street, Toronto, ON M5A 4T3",
                                      address:
                                          "422 Cherry Street, Toronto, ON M5A 4T3",
                                      latitude: "43.6494",
                                      longitude: "-79.3551",
                                      thumbnailImage:
                                          "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
                                      city: "Toronto",
                                      isTaskScheduled: false,
                                    ),
                                  ),
                                ),
                                (route) =>
                                    route.settings.name ==
                                    AppRoutes.bottomNavigationBarView,
                              );
                            }
                          },
                          onCounter: () {
                            Navigator.of(context).push(
                              CounterOfferView.route(
                                onNextPressed: () {
                                  NavigationService.navigateTo(
                                    AppRoutes.offerToLeaseView,
                                    arguments: {
                                      'directlyOpenOfferDetail': true,
                                      'offerStatus':
                                          OfferStatus.pending
                                              .getFormattedStatus(),
                                    },
                                  );
                                },
                                counterOfferType: CounterOfferType.owners,
                              ),
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.textWhiteColor,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppLocalizations.of(context).offerInfoDecline,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        NavigationService.navigateTo(
                          AppRoutes.offerToLeaseView,
                          arguments: {
                            'directlyOpenOfferDetail': true,
                            'offerStatus':
                                OfferStatus.approved.getFormattedStatus(),
                          },
                        );
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: AppColors.newPrimaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Accept",
                          style: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// actionType: "upload", "notify", "view", "completed"
  Widget _buildTenantDocRow({
    String? imagePath,
    required String name,
    required bool hasVerifyTick,
    required String actionType,
    required VoidCallback onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Stack(
              alignment: AlignmentGeometry.xy(.8, .9),
              children: [
                if (imagePath != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(44.r),
                    child: Image.asset(
                      imagePath,
                      height: 88.h,
                      width: 88.w,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    height: 92.h,
                    width: 92.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F7F8),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.string(
                      '''<svg width="92" height="92" viewBox="0 0 92 92" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2" y="2" width="88" height="88" rx="44" fill="#F6F7F8"/>
<path d="M58.8307 40.5052C58.8307 38.8199 58.4988 37.1511 57.8538 35.5941C57.2089 34.0371 56.2636 32.6224 55.0719 31.4307C53.8802 30.239 52.4655 29.2937 50.9085 28.6488C49.3515 28.0038 47.6827 27.6719 45.9974 27.6719C44.3121 27.6719 42.6433 28.0038 41.0863 28.6488C39.5293 29.2937 38.1145 30.239 36.9229 31.4307C35.7312 32.6224 34.7859 34.0371 34.1409 35.5941C33.496 37.1511 33.1641 38.8199 33.1641 40.5052C33.1641 43.9088 34.5161 47.173 36.9229 49.5797C39.3296 51.9865 42.5938 53.3385 45.9974 53.3385C49.401 53.3385 52.6652 51.9865 55.0719 49.5797C57.4786 47.173 58.8307 43.9088 58.8307 40.5052Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M82.6654 46.0026C82.6654 25.7516 66.2497 9.33594 45.9987 9.33594C25.7477 9.33594 9.33203 25.7516 9.33203 46.0026C9.33203 66.2536 25.7477 82.6693 45.9987 82.6693C66.2497 82.6693 82.6654 66.2536 82.6654 46.0026Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M68 75.3359C68 69.5012 65.6822 63.9054 61.5564 59.7796C57.4306 55.6538 51.8348 53.3359 46 53.3359C40.1652 53.3359 34.5695 55.6538 30.4437 59.7796C26.3179 63.9054 24 69.5012 24 75.3359" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    ),
                  ),
                if (hasVerifyTick)
                  SvgIcon(assetPath: ImagePath.blueVerifyTickIcon),
              ],
            ),
            10.horizontalSpace,
            Text(name, style: AppTextStyleSU.regular18(AppColors.primaryText)),
          ],
        ),
        GestureDetector(onTap: onAction, child: _buildDocAction(actionType)),
      ],
    );
  }

  Widget _buildDocAction(String actionType) {
    switch (actionType) {
      case "view":
        return Padding(
          padding: EdgeInsets.all(8),
          child: SvgPicture.string(
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.42012 12.7132C2.28394 12.4975 2.21584 12.3897 2.17772 12.2234C2.14909 12.0985 2.14909 11.9015 2.17772 11.7766C2.21584 11.6103 2.28394 11.5025 2.42012 11.2868C3.54553 9.50484 6.8954 5 12.0004 5C17.1054 5 20.4553 9.50484 21.5807 11.2868C21.7169 11.5025 21.785 11.6103 21.8231 11.7766C21.8517 11.9015 21.8517 12.0985 21.8231 12.2234C21.785 12.3897 21.7169 12.4975 21.5807 12.7132C20.4553 14.4952 17.1054 19 12.0004 19C6.8954 19 3.54553 14.4952 2.42012 12.7132Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.0004 15C13.6573 15 15.0004 13.6569 15.0004 12C15.0004 10.3431 13.6573 9 12.0004 9C10.3435 9 9.00041 10.3431 9.00041 12C9.00041 13.6569 10.3435 15 12.0004 15Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            height: 24.h,
            width: 24.w,
          ),
        );
      case "completed":
        return Padding(
          padding: EdgeInsets.all(8),
          child: SvgPicture.string(
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.5 12L10.5 15L16.5 9M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            height: 24.h,
            width: 24.w,
          ),
        );
      case "notify":
        return Row(
          children: [
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79642 17.4974C8.38403 18.016 9.15591 18.3307 10.0013 18.3307C10.8466 18.3307 11.6185 18.016 12.2061 17.4974M15.0013 6.66406C15.0013 5.33798 14.4745 4.06621 13.5368 3.12853C12.5991 2.19085 11.3274 1.66406 10.0013 1.66406C8.6752 1.66406 7.40343 2.19085 6.46574 3.12853C5.52806 4.06621 5.00128 5.33798 5.00128 6.66406C5.00128 9.23922 4.35167 11.0024 3.626 12.1686C3.01388 13.1523 2.70783 13.6442 2.71905 13.7814C2.73147 13.9333 2.76366 13.9912 2.88609 14.082C2.99666 14.1641 3.4951 14.1641 4.49199 14.1641H15.5106C16.5075 14.1641 17.0059 14.1641 17.1165 14.082C17.2389 13.9912 17.2711 13.9333 17.2835 13.7814C17.2947 13.6442 16.9887 13.1523 16.3766 12.1686C15.6509 11.0024 15.0013 9.23922 15.0013 6.66406Z" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              height: 20.h,
              width: 20.w,
            ),
            8.horizontalSpace,
            Text(
              "Notify",
              style: AppTextStyleSU.regular16(AppColors.newPrimaryColor),
            ),
          ],
        );
      case "notified":
        return Row(
          children: [
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79642 17.4974C8.38403 18.016 9.15591 18.3307 10.0013 18.3307C10.8466 18.3307 11.6185 18.016 12.2061 17.4974M15.0013 6.66406C15.0013 5.33798 14.4745 4.06621 13.5368 3.12853C12.5991 2.19085 11.3274 1.66406 10.0013 1.66406C8.6752 1.66406 7.40343 2.19085 6.46574 3.12853C5.52806 4.06621 5.00128 5.33798 5.00128 6.66406C5.00128 9.23922 4.35167 11.0024 3.626 12.1686C3.01388 13.1523 2.70783 13.6442 2.71905 13.7814C2.73147 13.9333 2.76366 13.9912 2.88609 14.082C2.99666 14.1641 3.4951 14.1641 4.49199 14.1641H15.5106C16.5075 14.1641 17.0059 14.1641 17.1165 14.082C17.2389 13.9912 17.2711 13.9333 17.2835 13.7814C17.2947 13.6442 16.9887 13.1523 16.3766 12.1686C15.6509 11.0024 15.0013 9.23922 15.0013 6.66406Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              height: 20.h,
              width: 20.w,
            ),
            8.horizontalSpace,
            Text(
              "Notified",
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
          ],
        );
      default: // "upload"
        return Row(
          children: [
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.33464 13.5352C2.32965 12.8625 1.66797 11.7168 1.66797 10.4167C1.66797 8.46369 3.16089 6.85941 5.06775 6.68281C5.45781 4.31011 7.51817 2.5 10.0013 2.5C12.4844 2.5 14.5448 4.31011 14.9348 6.68281C16.8417 6.85941 18.3346 8.46369 18.3346 10.4167C18.3346 11.7168 17.673 12.8625 16.668 13.5352M6.66797 13.3333L10.0013 10M10.0013 10L13.3346 13.3333M10.0013 10V17.5" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              height: 20.h,
              width: 20.w,
            ),
            8.horizontalSpace,
            Text(
              "Upload",
              style: AppTextStyleSU.regular16(AppColors.newPrimaryColor),
            ),
          ],
        );
    }
  }

  Widget _buildUtilityRow(
    String image,
    String name,
    int percentage,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image(image: AssetImage(image), height: 30.h, width: 30.w),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                4.verticalSpace,
                Text(
                  subtitle,
                  style: AppTextStyleSU.regular14(AppColors.lightText),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: percentage == 0 ? 2 / 100 : percentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF001D3D),
                  ),
                  strokeWidth: 3,
                ),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: percentage == 0 ? "00" : '$percentage',
                      style: AppTextStyleSU.semiBold12(const Color(0xFF001D3D)),
                      children: [
                        TextSpan(
                          text: '%',
                          style: AppTextStyleSU.semiBold10(
                            const Color(0xFF001D3D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
