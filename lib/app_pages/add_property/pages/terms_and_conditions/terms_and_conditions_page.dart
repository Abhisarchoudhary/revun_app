import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/api/api_service/property_services.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/pages/key_access/key_access_page.dart';
import 'package:rypm_app/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';

class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  bool _isExpanded = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Terms and Conditions"),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  8.verticalSpace,
                  // Content Container
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFF3F4F6),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _isExpanded
                            ? _buildTermsContent()
                            : Container(
                              constraints: BoxConstraints(maxHeight: 540.h),
                              child: ClipRect(
                                child: OverflowBox(
                                  minHeight: 0,
                                  maxHeight: double.infinity,
                                  alignment: Alignment.topCenter,
                                  child: _buildTermsContent(),
                                ),
                              ),
                            ),
                        // Button
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                              if (!_isExpanded) {
                                _scrollController.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.only(top: 16.h),
                            color: Colors.white,
                            alignment: Alignment.center,
                            child: Text(
                              _isExpanded ? "Show Less" : "Show More",
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom Section
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: const BoxDecoration(
              color: Colors.white,
              // border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
            ),
            child: Column(
              children: [
                12.verticalSpace,
                AppCommonButtonContainer(
                  text: "Agree",
                  width: double.infinity,
                  height: 50.h,
                  onPressed: () {
                    // Navigate to Signature page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => SignatureScreen(
                              submitText: "Next",
                              onSubmit: (String signature) async {
                                final cubit = context.read<AddPropertyCubit>();
                                final propertyId = cubit.state.propertyId;

                                if (isApiIntegrationDone) {
                                  if (propertyId != null) {
                                    cubit.showLoadingDialog();
                                    final result =
                                        await PropertyServices.signDocument(
                                          propertyId: propertyId,
                                          signatureData: signature,
                                        );
                                    if (context.mounted)
                                      Navigator.pop(context); // dismiss loading

                                    if (result == null) return;
                                  }
                                }

                                if (context.mounted) {
                                  cubit.initKeyAccess();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => const KeyAccessPage(),
                                    ),
                                  );
                                }
                              },
                            ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  borderColor: Colors.transparent,
                  backgroundColor: AppColors.primaryColor,
                  textColor: Colors.white,
                ),
                12.verticalSpace,
                _buildProgressBar(),
                4.verticalSpace,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyleSU.semiBold18(AppColors.primaryColor)),
        16.verticalSpace,
        Text(
          content,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
            textHeight: 1.4,
          ),
          textAlign: TextAlign.left,
        ),
        30.verticalSpace,
      ],
    );
  }

  Widget _buildTermsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Property Access Agreement heading
        Text(
          "Property Access Agreement",
          style: AppTextStyleSU.semiBold18(const Color(0xFF005CE6)),
        ),
        16.verticalSpace,
        _buildSection(
          "Section 1 - Leased premises",
          "In consideration of the rents, covenants and obligations stipulated here in, the tenant offers to lease from the owner for the tenant's use and occupation as a residential property and for no other purpose, those premises known as and located at the 101-2500 Portland St Mississauga ON L5B 1N4 Canada.",
        ),
        _buildSection(
          "Section 2 - Lease terms",
          "By proceeding with this rental, you agree to a monthly rent of CA \$3,000, payable on the 1st day of each month, with CA \$6,000 of prepaid rent required at the start of the lease. The lease term begins on May 15, 2024, and will end on April 30, 2025. This rental includes two parking spaces and one storage/locker unit. The following utilities are included and covered as part of the tenancy: electricity (85%), water (50%), gas (60%), hot water tank (80%), internet (100%), and cable TV (0%). By accepting these terms, you acknowledge responsibility for timely rent payments and agree to the coverage limits specified for included utilities.",
        ),
        _buildSection(
          "Section 3 - Deposit and prepaid rent",
          "The tenant agrees to pay CA \$3,000.00 as the last month's rent (the \"deposit\") within twenty-four (24) hours of the agreement being accepted by the owner. The tenant further agrees to pay CA \$3,000.00 as the first month's rent no later than three (3) calendar days after the agreement is accepted by the owner. If the commencement date of the tenancy is before the 20th calendar day of the month, no additional prorated rent is required. However, if the commencement date falls on or after the 20th calendar day of the month, the tenant agrees to pay an additional prorated rent of CA \$1479.45 for the remaining days of that month. The tenant voluntarily offers to make a prepayment of CA \$6,000.00 to be applied toward the last months of rent, in addition to the first month's rent and last month's rent, and acknowledges that this prepayment was not requested, demanded, or recommended by the owner or their agents. Finally, the tenant agrees to pay a refundable key deposit of CA \$250.00 to cover the cost of replacing any keys, remote entry devices, or access cards if they are not returned to the owner at the end of the tenancy.",
        ),
        _buildSection(
          "Section 4 - Tenant obligations",
          "Once executed by the tenant, this agreement is irrevocable by the tenant for a period of three (3) calendar days. By executing this agreement, the tenant makes a binding offer to enter into a formal lease agreement with the owner for the leased premises, using the standard form of lease approved by the Province of Ontario, along with the additional terms and conditions of Revun. The standard form of lease and Revun's terms and conditions are available to the tenant upon request. By signing this agreement, the tenant warrants that all information provided is accurate and reflects their financial condition as of the date of execution. The tenant further warrants that no bankruptcy proceedings are in progress or anticipated. The tenant is only obligated to pay the last month's rent deposit and sign the lease agreement if the offer is accepted by the owner. Obligations of the tenant: The tenant acknowledges the following obligations and timelines for compliance, provided the offer is accepted by the owner: Obligations due within 1 calendar days of acceptance: 1. Payment of the last month's rent. 2. Execution of the standard form of lease, including Revun's terms and conditions. Obligations due within 3 calendar days of acceptance: 1. Payment of the first month's rent and any additional months rent voluntarily offered in section-2 of this agreement. 2. Payment of a refundable \$250.00 key deposit. 3. Submission of all supporting documents, including verifiable income documentation, as outlined on our “My details”. 4. Proof of tenant insurance on the leased Premises. 5. Proof of all applicable utility transfers. Failure to fulfill any of these obligations shall constitute a material breach of this agreement. Material breach and consequences: A material breach occurs if the tenant: 1. Fails to provide required supporting documents within the specified timeframes or if the provided documents do not match the stated income or credit score. 2. Fails to meet the obligations outlined in this agreement within the stipulated timelines. 3. Provides inaccurate or incomplete information regarding their financial condition or eligibility. Consequences of a material breach: 1. The tenant forfeits their right to possession of the leased premises. 2. The tenant is liable for damages, which include a penalty fee equal to one (1) month's rent, as outlined in Section 2, and a \$195 setup fee. All fees are subject to HST. 3. Any amounts already paid by the tenant, including deposits, may be retained by Revun to cover administrative costs and damages incurred by the owner and/or Revun. Additionally, if the leased premises cannot be re-leased by the proposed lease commencement date or at the original rental amount, the tenant shall be responsible for compensating the owner for any resulting loss of income. Right to substitute a tenant in the event of a material breach, the tenant has the right to propose a replacement tenant, provided the replacement tenant meets or exceeds the original tenant's qualifications in terms of monthly income and credit score, as set forth in this agreement. The acceptance of the replacement tenant is subject to the owner's sole discretion and written approval. By signing this agreement, the tenant agrees to the terms outlined above and acknowledges their obligations and liabilities in the event of non-compliance or breach.",
        ),
        _buildSection(
          "Section 5 - Owner acceptance",
          "The execution of this Agreement by the Tenant forms an Agreement to Leased Premises. The Agreement must be accepted by the Owner prior to the formation of a legally binding contract. The owner may decline the Tenant's Agreement to Lease for any reason.",
        ),
        _buildSection(
          "Section 6 - Electronic communication",
          "This agreement and any agreements, notices or other communications contemplated thereby may be transmitted by means of electronic systems, in which case signatures shall be deemed to be original. The transmission of this agreement by the owner by electronic means shall be deemed to confirm that the owner has retained a true copy of the agreement. If this agreement has been signed with an electronic signature the parties here to consent and agree to the use of such electronic signature with respect to this agreement pursuant to the Electronic Commerce Act 200, S.O. 2000, c17 as amended from time to time.",
        ),
        _buildSection(
          "Section 7 - Binding agreement",
          "This agreement to lease constitutes a contract and an obligation to proceed with further actions by the parties towards the execution of a formal lease agreement between the landlord and the tenant based on the terms and conditions herein contained and in the form and contents of the mandatory Ontario residential tenant agreement (Standard form of lease). The landlord and tenant acknowledge that prior to executing this agreement that they have been given the opportunity to seek independent legal advice with respect to the agreement. The landlord and tenant agree that the terms contained in the tenant application form and offer to lease application shall form part of this contract. This includes, but is not limited to, the delivery of financial and further required documents, and the fundamental breach which shall arise from a failure to strictly comply with the same, including damages which may be recoverable as against the tenant. The landlord and tenant represent that the individual signing this agreement has the authority to do so and to legally bind them to this agreement.",
        ),
        _buildSection(
          "Section 8 - Credit reporting",
          "The tenant acknowledges and agrees that the owner has the right to report payment history, including timely payments, late payments, and non-payment of rent or other charges related to this agreement, to credit reporting agencies or other financial institutions that track rental payment history. The tenant further acknowledges that failure to make payments in accordance with the terms of this agreement may negatively impact their credit rating. The owner is not liable for any consequences arising from such credit reporting.",
        ),
        _buildSection(
          "Section 9 - Forum and severability",
          "This agreement shall be governed by the laws of the province of Ontario. If any provision of this agreement is invalid or unenforceable, the invalidity or enforceability of such provision will not affect the enforceability of the remaining provisions of this agreement and the said impugned provisions shall be severed from the agreement.",
        ),
        _buildSection(
          "Section 10 - Contingences",
          "This agreement is contingent upon a deep cleaning of all appliances and bathrooms, surface cleaning of all hard surfaces prior to the move-in date. In addition, blinds must be installed in all rooms, and the property should be maintained in a clean and presentable condition.",
        ),
        40.verticalSpace,
      ],
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, first 4 active
    return Row(
      children: List.generate(5, (index) {
        final isActive = index <= 3;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  isActive ? AppColors.primaryColor : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
