import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_sign_agreement_page.dart';
import 'package:rypm_app/app_pages/my_stays/view/lease_agreement_status.dart';
import 'package:rypm_app/app_pages/my_stays/view/tenant_insurance_onboarding.dart';
import 'package:rypm_app/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

import '../../../utils/image_path.dart';
import '../../../utils/svg_icon.dart';

class OfferInformationView extends StatefulWidget {
  final bool? buttonshow;
  const OfferInformationView({super.key, this.buttonshow});

  @override
  State<OfferInformationView> createState() => _OfferInformationViewState();
}

class _OfferInformationViewState extends State<OfferInformationView> with TickerProviderStateMixin {

  late TabController _tabController;
  bool isSigned = false;
  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Lease Information",
      ),

      body: Column(
        children: [
          SizedBox(
            height: 40.h,
            child: TabBar(
              onTap: (value) => setState((){}),
              controller: _tabController,
              isScrollable: true,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(
                  color: AppColors.primaryText,
                  width: 2, // thickness of indicator
                ),
              ),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.label,
              labelPadding: EdgeInsets.zero,
              labelColor: AppColors.primaryText,
              unselectedLabelColor: AppColors.lightText,tabAlignment: TabAlignment.start,
              tabs: List.generate(
                ['Information', 'Documents', 'Tenants/occupants'].length,
                    (index) =>
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0,horizontal: 12),
                      child: Stack(
                        alignment: AlignmentGeometry.xy(1.3, -1),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              [
                                'Information',
                                'Documents',
                                'Tenants/Occupants'
                              ][index],
                              style: _tabController.index == index ? AppTextStyleSU
                                  .semiBold16(AppColors.primaryText) : AppTextStyleSU
                                  .regular16(AppColors.primaryText),
                            ),
                          ),
                          if(index == 1)
                            SvgPicture.string('''<svg width="11" height="11" viewBox="0 0 11 11" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.5 3.5V5.5M5.5 7.5H5.505M10.5 5.5C10.5 8.26142 8.26142 10.5 5.5 10.5C2.73858 10.5 0.5 8.26142 0.5 5.5C0.5 2.73858 2.73858 0.5 5.5 0.5C8.26142 0.5 10.5 2.73858 10.5 5.5Z" stroke="#E7000B" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''')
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
                      // 24.verticalSpace,
                      // Text(
                      //   "Lease premises",
                      //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      // ),
                      // 24.verticalSpace,
                      // Container(
                      //   // padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      //   decoration: BoxDecoration(
                      //     borderRadius: BorderRadius.circular(16.r),
                      //     // border: Border.all(color: AppColors.fieldBorderColor),
                      //   ),
                      //   child: Column(
                      //     children: [
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             "Address",
                      //             style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      //           ),
                      //           Text(
                      //             "2500 Portland St",
                      //             style: AppTextStyleSU.regular16(AppColors.primaryText),
                      //           ),
                      //         ],
                      //       ),
                      //       // 12.verticalSpace,
                      //       // Container(
                      //       //   height: 1,
                      //       //   width: double.infinity,
                      //       //   color: AppColors.fieldBorderColor,
                      //       // ),
                      //       24.verticalSpace,
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             "Unit No.",
                      //             style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      //           ),
                      //           Text(
                      //             "101",
                      //             style: AppTextStyleSU.regular16(AppColors.primaryText),
                      //           ),
                      //         ],
                      //       ),
                      //       // 12.verticalSpace,
                      //       // Container(
                      //       //   height: 1,
                      //       //   width: double.infinity,
                      //       //   color: AppColors.fieldBorderColor,
                      //       // ),
                      //       24.verticalSpace,
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             "City",
                      //             style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      //           ),
                      //           Text(
                      //             "Toronto",
                      //             style: AppTextStyleSU.regular16(AppColors.primaryText),
                      //           ),
                      //         ],
                      //       ),
                      //       24.verticalSpace,
                      //       // Container(
                      //       //   height: 1,
                      //       //   width: double.infinity,
                      //       //   color: AppColors.fieldBorderColor,
                      //       // ),
                      //       // 12.verticalSpace,
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             "Province",
                      //             style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      //           ),
                      //           Text(
                      //             "ON",
                      //             style: AppTextStyleSU.regular16(AppColors.primaryText),
                      //           ),
                      //         ],
                      //       ),
                      //       24.verticalSpace,
                      //       // Container(
                      //       //   height: 1,
                      //       //   width: double.infinity,
                      //       //   color: AppColors.fieldBorderColor,
                      //       // ),
                      //       // 12.verticalSpace,
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             "Postal Code",
                      //             style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      //           ),
                      //           Text(
                      //             "L5B 1N4",
                      //             style: AppTextStyleSU.regular16(AppColors.primaryText),
                      //           ),
                      //         ],
                      //       ),
                      //       24.verticalSpace,
                      //       // Container(
                      //       //   height: 1,
                      //       //   width: double.infinity,
                      //       //   color: AppColors.fieldBorderColor,
                      //       // ),
                      //       // 12.verticalSpace,
                      //       Row(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         children: [
                      //           Text(
                      //             "Country",
                      //             style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      //           ),
                      //           Text(
                      //             "Canada",
                      //             style: AppTextStyleSU.regular16(AppColors.primaryText),
                      //           ),
                      //         ],
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      32.verticalSpace,
                      Text(
                        "Lease Summery",
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Monthly rent",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "CA \$2,000",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Additional prepaid rent",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "CA \$6,000",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Account no.",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "4194986262",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                          // 28.verticalSpace,
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   children: [
                          //     Text(
                          //       "Months of prepaid rent",
                          //       style: AppTextStyleSU.regular16(AppColors.subTextColor),
                          //     ),
                          //     Text(
                          //       "CA \$6,000",
                          //       style: AppTextStyleSU.regular16(AppColors.primaryText),
                          //     ),
                          //   ],
                          // ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Monthly rent due",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "On the 1st",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Move-In-Date",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "15/05/2024",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Lease end date",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "01/05/2025",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                          28.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Renewable terms",
                                style: AppTextStyleSU.regular16(AppColors.subTextColor),
                              ),
                              Text(
                                "Month to month",
                                style: AppTextStyleSU.regular16(AppColors.primaryText),
                              ),
                            ],
                          ),
                        ],
                      ),
                      32.verticalSpace,
                      Text(
                        "Deposits & Pre-payments",
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Last months rent",
                            style: AppTextStyleSU.regular16(AppColors.subTextColor),
                          ),
                          Text(
                            "CA \$2,200.00",
                            style: AppTextStyleSU.regular16(AppColors.primaryText),
                          ),
                        ],
                      ),
                      28.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Key Deposit",
                            style: AppTextStyleSU.regular16(AppColors.subTextColor),
                          ),
                          Text(
                            "CA \$250.00",
                            style: AppTextStyleSU.regular16(AppColors.primaryText),
                          ),
                        ],
                      ),
                      28.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Pre-payment of Rent",
                            style: AppTextStyleSU.regular16(AppColors.subTextColor),
                          ),
                          Text(
                            "CA \$6,000.00",
                            style: AppTextStyleSU.regular16(AppColors.primaryText),
                          ),
                        ],
                      ),
                      24.verticalSpace,
                      Text(
                        "Parking and Storage",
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
                                SvgIcon(assetPath: ImagePath.unitParkingIcon, height: 30.h, width: 30.w),
                                16.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    "Parking",
                                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                                  ),
                                ),
                                Text(
                                  "2",
                                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                                ),
                              ],
                            ),
                            28.verticalSpace,
                            Row(
                              children: [
                                SvgIcon(assetPath: ImagePath.unitLockerIcon, height: 30.h, width: 30.w),
                                16.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    "Storage/locker",
                                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                                  ),
                                ),
                                Text(
                                  "1",
                                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      32.verticalSpace,
                
                      Text(
                        "Included Utilities",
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
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildUtilityRow(
                              "assets/my_stays/electricity.png",
                              'Electricity',
                              85,
                              'Toronto hydro',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/water.png",
                              'Water',
                              50,
                              'City of Toronto',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/gas.png",
                              'Gas',
                              60,
                              'Enbridge',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/hotwater.png",
                              'Hot water tank',
                              80,
                              'Reliance',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/wifi.png",
                              'Internet',
                              100,
                              'Rogers',
                            ),
                            _buildUtilityRow(
                              "assets/my_stays/tv.png",
                              'Cable TV',
                              00,
                              'Rogers',
                            ),
                          ],
                        ),
                      ),
                      32.verticalSpace,

                      Text(
                        "Contingencies",
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      24.verticalSpace,
                      Text("Blinds must be installed in all rooms, and the property should be professionally cleaned.",style: AppTextStyleSU.regular16(AppColors.subTextColor),),
                      // if (!widget.buttonshow!)
                      //   AppCommonButton(
                      //     width: double.infinity,
                      //     text: "Confirm & Next",
                      //     onPressed: () {
                      //       NavigationService.navigateTo(AppRoutes.termsAndConditionView);
                      //     },
                      //   ),
                      24.verticalSpace,
                    ],
                  ),
                ),
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.0,vertical: 32.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 32.verticalSpace,
                      Text(
                        "Lease documents",
                        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      ),
                      32.verticalSpace,
                      InkWell(
                        onTap: () async {
                          bool? isDone = await Navigator.push(context, MaterialPageRoute(builder: (context) => OfferSignAgreementPage(),));
                          if(isDone == true) {
                            setState(() {
                              isSigned = true;
                            });
                          }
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
                              "Offer to Lease",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            // Text("75%",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                            8.horizontalSpace,
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                          ],
                        ),
                      ),
                      if(isSigned)
                      Column(
                        children: [
                                                24.verticalSpace,
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => LeaseAgreementStatus(),));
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
                              "Lease Agreement",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Text("Required",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                            8.horizontalSpace,
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => TenantInsuranceOnboarding(),));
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
                              "Tenant Insurance",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Text("Required",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                            8.horizontalSpace,
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                          ],
                        ),
                      ),
                          24.verticalSpace,
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "This will be working after Integration",
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                SvgPicture.asset(ImagePath.electricityIcon),
                                12.horizontalSpace,
                                Text(
                                  "Electricity",
                                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                                ),
                                Spacer(),
                                Text("Required",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                                8.horizontalSpace,
                                Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                              ],
                            ),
                          ),
                      24.verticalSpace,
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This will be working after Integration",
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            SvgPicture.asset(ImagePath.unitWaterIcon),
                            12.horizontalSpace,
                            Text(
                              "Water",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Text("Required",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                            8.horizontalSpace,
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This will be working after Integration",
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            SvgPicture.asset(ImagePath.unitGasIcon),
                            12.horizontalSpace,
                            Text(
                              "Gas",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Text("Required",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                            8.horizontalSpace,
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This will be working after Integration",
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            SvgPicture.asset(ImagePath.unitHotWaterTankIcon),
                            12.horizontalSpace,
                            Text(
                              "Hot water tank",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Text("Required",style: AppTextStyleSU.regular12(AppColors.errorTextColor),),
                            8.horizontalSpace,
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,),
                          ],
                        ),
                      ),
                        ],
                      ),
                      42.verticalSpace,
                      Text(
                        "Tenants’ Documents",
                        style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      ),
                      32.verticalSpace,
                      InkWell(
                        onTap: () => NavigationService.navigateTo(AppRoutes.accountDetailsView,arguments: {"initialIndex":0}),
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
                              "John D.",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,)
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TenantProfileScreen(profileName: 'Emily C.'),)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Stack(
                              alignment: AlignmentGeometry.xy(.8, .9),
                              children: [
                                Image(
                                  image: AssetImage("assets/my_stays/name.png"),

                                  height: 88.h,
                                  width: 88.w,
                                ),
                                SvgIcon(assetPath: ImagePath.blueVerifyTickIcon)
                              ],
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Emily C.",
                              style: AppTextStyleSU.regular18(AppColors.primaryText),
                            ),
                            Spacer(),
                            Icon(Icons.arrow_forward_ios_outlined,size: 16,)
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      44.verticalSpace,

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Tenants",
                                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                              ),
                              // InkWell(
                              //   onTap: () {
                              //       ScaffoldMessenger.of(context).showSnackBar(
                              //         SnackBar(
                              //           content: Text(
                              //             "This will be working after Integration",
                              //           ),
                              //         ),
                              //       );
                              //   },
                              //     child: SvgIcon(assetPath: ImagePath.addCircleIcon))
                            ],
                          ),
                      32.verticalSpace,
                      Column(
                        children: [
                          InkWell(
                            onTap: () => NavigationService.navigateTo(AppRoutes.accountDetailsView,arguments: {"initialIndex":0}),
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
                                  "John D.",
                                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                                ),
                                Spacer(),
                                Icon(Icons.arrow_forward_ios_outlined,size: 16,)
                              ],
                            ),
                          ),
                          24.verticalSpace,
                          InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TenantProfileScreen(profileName: 'Emily C.'),)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Stack(
                                  alignment: AlignmentGeometry.xy(.8, .9),
                                  children: [
                                    Image(
                                      image: AssetImage("assets/my_stays/name.png"),

                                      height: 88.h,
                                      width: 88.w,
                                    ),
                                    SvgIcon(assetPath: ImagePath.blueVerifyTickIcon)
                                  ],
                                ),
                                SizedBox(width: 12),
                                Text(
                                  "Emily C.",
                                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                                ),
                                Spacer(),
                                Icon(Icons.arrow_forward_ios_outlined,size: 16,)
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
                            "Occupants",
                            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                          ),
                          // InkWell(
                          //     onTap: () {
                          //       ScaffoldMessenger.of(context).showSnackBar(
                          //         SnackBar(
                          //           content: Text(
                          //             "This will be working after Integration",
                          //           ),
                          //         ),
                          //       );
                          //     },
                          //     child: SvgIcon(assetPath: ImagePath.addCircleIcon))
                        ],
                      ),
                      16.verticalSpace,
                      Column(
                        children: [
                          InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TenantProfileScreen(profileName: 'Olivia G'),)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Image(
                                  image: AssetImage("assets/my_stays/name.png"),

                                  height: 48.h,
                                  width: 48.w,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Olivia G",
                                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                                ),
                                Spacer(),
                                Icon(Icons.arrow_forward_ios_outlined,size: 16,)
                              ],
                            ),
                          ),
                          16.verticalSpace,
                          InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TenantProfileScreen(profileName: 'Anima S'),)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Image(
                                  image: AssetImage("assets/my_stays/name.png"),

                                  height: 48.h,
                                  width: 48.w,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Anima S",
                                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                                ),
                                Spacer(),
                                Icon(Icons.arrow_forward_ios_outlined,size: 16,)
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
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
                  child: Text(
                    percentage == 0 ? "00%" : '$percentage%',
                    style: AppTextStyleSU.semiBold10(const Color(0xFF001D3D)),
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
