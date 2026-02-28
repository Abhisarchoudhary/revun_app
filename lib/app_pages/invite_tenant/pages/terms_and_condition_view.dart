  import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/image_path.dart';
import '../../../utils/svg_icon.dart';

class TermAndConditionArgs {
  final VoidCallback onAgreed;
  final Widget? percentageStepIndicator;
  TermAndConditionArgs({required this.onAgreed, this.percentageStepIndicator});
}

class TermsAndConditionView extends StatefulWidget {
  const TermsAndConditionView({super.key, this.args});
  final TermAndConditionArgs? args;

  @override
  State<TermsAndConditionView> createState() => _TermsAndConditionViewState();
}

class _TermsAndConditionViewState extends State<TermsAndConditionView> {
  bool toggleAgreement = false;
  bool isShowMore = false;
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool("FromOfferToLease", true);
        Navigator.pop(context);
        return true;
      },

      child: Scaffold(
        appBar: CommonAppbar(
          titleWidget: Text(
            "Terms & Condition",
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: InkWell(
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool("FromOfferToLease", true);
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 40.h,
                width: 40.w,
                child: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              16.verticalSpace,
              Container(
                // height: 450.h,
                decoration: BoxDecoration(
                  border:
                      isShowMore ? null : Border.all(color: AppColors.fieldBorderColor),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.h),
                          // decoration: BoxDecoration(
                          //   border: Border.all(
                          //     color: AppColors.disableButtonColor,
                          //   ),
                          //   borderRadius: BorderRadius.circular(16.r),
                          // ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Section 1 - Leased premises",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              16.verticalSpace,
                              Text(
                                "In consideration of the rents, covenants and obligations stipulated here in, the tenant offers to lease from the owner for the tenant's use and occupation as a residential property and for no other purpose, those premises known as and located at the 101-2500 Portland St Mississauga ON L5B 1N4 Canada.",
                                style: AppTextStyleSU.regular15(
                                  AppColors.primaryText,
                                  textHeight: 20 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        16.verticalSpace,
                        Container(
                          padding: EdgeInsets.all(16.h),
                          // decoration: BoxDecoration(
                          //   border: Border.all(
                          //     color: AppColors.disableButtonColor,
                          //   ),
                          //   borderRadius: BorderRadius.circular(16.r),
                          // ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Section 2 - Lease terms",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              16.verticalSpace,

                              !isShowMore
                                  ? Text(
"By proceeding with this rental, you agree to a monthly rent of CA \$3,000, payable on the 1st day of each month, with CA \$6,000 of prepaid rent required at the start of the lease. The lease term begins on May 15, 2024, and will end on April 30, 2025. This rental includes two parking spaces and one storage/locker unit.\nThe following utilities are included and \n\n\n",
                                    style: AppTextStyleSU.regular15(
                                      AppColors.primaryText,
                                      textHeight: 1.3,
                                    ),
                                  )
                                  : Text(
                                    "By proceeding with this rental, you agree to a monthly rent of CA \$3,000, payable on the 1st day of each month, with CA \$6,000 of prepaid rent required at the start of the lease. The lease term begins on May 15, 2024, and will end on April 30, 2025. This rental includes two parking spaces and one storage/locker unit.\n\n\nThe following utilities are included and covered as part of the tenancy: electricity (85%), water (50%), gas (60%), hot water tank (80%), internet (100%), and cable TV (0%). By accepting these terms, you acknowledge responsibility for timely rent payments and agree to the coverage limits specified for included utilities.",
                                    style: AppTextStyleSU.regular15(
                                      AppColors.primaryText,
                                      textHeight: 1.3,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(16.h),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 3 - Deposit and prepaid rent",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                    textHeight: 1.25,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "The tenant agrees to pay CA \$3,000.00 as the last month's rent (the 'deposit') within twenty-four (24) hours of the agreement being accepted by the owner. The tenant further agrees to pay CA \$3,000.00 as the first month's rent no later than three (3) calendar days after the agreement is accepted by the owner. If the commencement date of the tenancy is before the 20th calendar day of the month, no additional prorated rent is required. However, if the commencement date falls on or after the 20th calendar day of the month, the tenant agrees to pay an additional prorated rent of CA \$1479.45 for the remaining days of that month. The tenant voluntarily offers to make a prepayment of CA \$6,000.00 to be applied toward the last months of rent, in addition to the first month's rent and last month's rent, and acknowledges that this prepayment was not requested, demanded, or recommended by the owner or their agents. Finally, the tenant agrees to pay a refundable key deposit of CA \$250.00 to cover the cost of replacing any keys, remote entry devices, or access cards if they are not returned to the owner at the end of the tenancy.",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(16.h),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 4 -  Tenant obligations",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "Once executed by the tenant, this agreement is irrevocable by the tenant for a period of three (3) calendar days. By executing this agreement, the tenant makes a binding offer to enter into a formal lease agreement with the owner for the leased premises, using the standard form of lease approved by the Province of Ontario, along with the additional terms and conditions of RYPM. The standard form of lease and RYPM’s terms and conditions are available to the tenant upon request. By signing this agreement, the tenant warrants that all information provided is accurate and reflects their financial condition as of the date of execution. The tenant further warrants that no bankruptcy proceedings are in progress or anticipated. The tenant is only obligated to pay the last month's rent deposit and sign the lease agreement if the offer is accepted by the owner. `",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  "Obligations of the tenant: ",
                                  style: AppTextStyleSU.semiBold15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  "the Tenant acknowledges the following obligations and timelines for compliance, provided the offer is accepted by the Owner:",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.2,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  "Obligations due within 1 calendar days of acceptance:",
                                  style: AppTextStyleSU.semiBold15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                multiTextWidget([
                                  "Payment of the Last Month's Rent deposit.",
                                  "Execution of the Standard Form of Lease, including RYPM's terms and conditions.",
                                ]),
                                // 8.verticalSpace,
                                Text(
                                  "Obligations due within 3 calendar days of acceptance: ",
                                  style: AppTextStyleSU.semiBold15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "1. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            "Payment of the first month's rent and any additional months rent voluntarily offered in  section-2 of this agreement \n",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),

                                      TextSpan(
                                        text: "2. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            "Payment of a refundable \$250.00 key deposit. \n",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "3. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryColor,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            "Submission of all supporting documents, including verifiable income documentation, as outlined on our",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                6.verticalSpace,
                                Text(
                                  "“My details”",
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "4. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "Proof of ",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "Tenant insurance",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryColor,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: " on the Leased Premises.\n",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "5. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            "Proof of all applicable utility transfers. Failure to fulfill any of these obligations shall constitute a ",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "material breach",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryColor,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: " of this Agreement.",
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                6.verticalSpace,
                                Text(
                                  "Material breach and consequences:",
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                6.verticalSpace,
                                Text(
                                  "A material breach occurs if the Tenant: ",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                multiTextWidget([
                                  "Fails to provide required supporting documents within the specified timeframes or if the provided documents do not match the stated income or credit score.",
                                  "Fails to meet the obligations outlined in this Agreement within the stipulated timelines.",
                                  "Provides inaccurate or incomplete information regarding their financial condition or eligibility.",
                                ]),
                                Text(
                                  "Consequences of a material breach:",
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                6.verticalSpace,
                                multiTextWidget([
                                  "The Tenant forfeits their right to possession of the Leased Premises.",
                                  "The Tenant is liable for damages, which include a penalty fee equal to one (1) month’s rent, as outlined in Section 2, and a \$195 setup fee. All fees are subject to HST. ",
                                  "Any amounts already paid by the Tenant, including deposits, may be retained by RYPM to cover administrative costs and damages incurred by the Owner and/or RYPM. Additionally, if the Leased Premises cannot be re-leased by the proposed lease commencement date or at the original rental amount, the Tenant shall be responsible for compensating the Owner for any resulting loss of income. Right to Substitute a Tenant In the event of a material breach, the Tenant has the right to propose a replacement Tenant, provided the replacement Tenant meets or exceeds the original Tenant’s qualifications in terms of monthly income and credit score, as set forth in this Agreement. The acceptance of the replacement Tenant is subject to the Owner's sole discretion and written approval. By signing this Agreement, the Tenant agrees to the terms outlined above and acknowledges their obligations and liabilities in the event of non-compliance or breach.",
                                ]),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 5 - Owner acceptance",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "The execution of this Agreement by the Tenant forms an Agreement to Leased Premises. The Agreement must be accepted by the Owner prior to the formation of a legally binding contract. The owner may decline the Tenant's Agreement to Lease for any reason..",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 6 - Electronic communication",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "This Agreement and any agreements, notices or other communications contemplated thereby may be transmitted by means of electronic systems, in which case signatures shall be deemed to be original. The transmission of this Agreement by the Owner by electronic means shall be deemed to confirm that the Owner has retained a true copy of the Agreement. If this Agreement has been signed with an electronic signature the parties here to consent and agree to the use of such electronic signature with respect to this Agreement pursuant to the Electronic Commerce Act 200, S.O. 2000, c17 as amended from time to time.",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 7 - Binding agreement",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "This agreement to Lease constitutes a contract and an obligation to proceed with further actions by the Parties towards the execution of a formal lease agreement between the Landlord and the Tenant based on the terms and conditions here in contained and in the form and contents of the mandatory Ontario Residential Tenant Agreement (Standard Form of Lease). The Landlord and Tenant acknowledge that prior to executing this Agreement that they have been given the opportunity to seek independent legal advice with respect to the Agreement. The Landlord and Tenant agree that the terms contained in the Tenant Application Form and Offer to Lease Application shall form part of this contract. This includes, but is not limited to, the delivery of financial and further required documents, and the fundamental breach which shall arise from a failure to strictly comply with the same, including damages which may be recoverable as against the Tenant. The Landlord and Tenant represent that the individual signing this Agreement has the authority to do so and to legally bind them to this Agreement.",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 8 - Credit reporting",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "The tenant acknowledges and agrees that the Owner has the right to report payment history, including timely payments, late payments, and non-payment of rent or other charges related to this Agreement, to credit reporting agencies or other financial institutions that track rental payment history. The Tenant further acknowledges that failure to make payments in accordance with the terms of this Agreement may negatively impact their credit rating. The Owner is not liable for any consequences arising from such credit reporting.",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 9 - Forum and severability",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "This agreement shall be governed by the laws of the Province of Ontario. If any provision of this Agreement is invalid or unenforceable, the invalidity or enforceability of such provision will not affect the enforceability of the remaining provisions of this Agreement and the said impugned provisions shall be severed from the agreement.",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),

                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Section 10 - Contingences",
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  "This agreement is contingent upon a deep cleaning of all appliances and bathrooms, surface cleaning of all hard surfaces prior to the move-in date. In addition, blinds must be installed in all rooms, and the property should be maintained in a clean and presentable condition.",
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Faded overlay
                    Visibility(
                      visible: !isShowMore,
                      child: Positioned(
                        bottom: 0,
                        left: 1,
                        right: 1,
                        child: Container(
                          height: 48.h,
                          width: double.infinity,
                          color: Colors.white,
                          // decoration: BoxDecoration(
                          //   borderRadius: const BorderRadius.vertical(
                          //     bottom: Radius.circular(16),
                          //   ),
                          //   gradient: LinearGradient(
                          //     begin: Alignment.topCenter,
                          //     end: Alignment.bottomCenter,
                          //     colors: [
                          //       Colors.white.withOpacity(0.0),
                          //       Colors.white.withOpacity(0.9),
                          //       Colors.white.withOpacity(0.9),
                          //       Colors.white,
                          //     ],
                          //   ),
                          // ),
                          alignment: Alignment.bottomCenter,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                isShowMore = true;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                'Show More',
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              32.verticalSpace,
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: 24.h,
            top: 8.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 2.h),
                    child: Checkbox(
                      value: toggleAgreement,
                      activeColor: AppColors.primaryColor,
                      checkColor: Colors.white,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (value) {
                        setState(() {
                          toggleAgreement = value ?? false;
                        });
                      },
                    ),
                  ),
                  // 8.horizontalSpace,
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "I have read and agree to the",
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                              textHeight: 20 / 14,
                            ),
                          ),
                          TextSpan(
                            text: " terms and conditions",
                            style: AppTextStyleSU.semiBold14(
                              AppColors.primaryText,
                              textHeight: 20 / 14,
                            ),
                          ),
                          TextSpan(
                            text: " of the offer to lease.",
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryColor,
                              textHeight: 20 / 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              24.verticalSpace,
              AppCommonButton(
                isDisabled: !toggleAgreement,
                width: double.infinity,
                text: "Agree & Continue",
                onPressed: () {
                  if (widget.args?.onAgreed != null) {
                    widget.args?.onAgreed();
                    return;
                  }
                  if (toggleAgreement) {
                    NavigationService.navigateTo(AppRoutes.tokenAmountView);
                  }
                },
              ),
              16.verticalSpace,
              widget.args?.percentageStepIndicator ??
                  PercentageStepIndicator(
                    totalSteps: 5,
                    currentStep: 4,
                    percentageCompleted: 100,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget multiTextWidget(List<String> texts) {
    return RichText(
      text: TextSpan(
        children:
            texts.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              return TextSpan(
                children: [
                  TextSpan(
                    text: '${index + 1}. ', // 1-based index
                    style: AppTextStyleSU.semiBold15(
                      AppColors.primaryText,
                      textHeight: 1.3,
                    ),
                  ),
                  TextSpan(
                    text: '$text\n', // Add line break after each item
                    style: AppTextStyleSU.regular15(
                      AppColors.primaryText,
                      textHeight: 1.3,
                    ),
                  ),
                ],
              );
            }).toList(),
      ),
    );
  }
}
