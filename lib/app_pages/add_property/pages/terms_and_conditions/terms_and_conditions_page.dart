import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/property_services.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/key_access/key_access_page.dart';
import 'package:revun/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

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
      appBar: CommonAppbar(title: AppLocalizations.of(context).termsAndConditionsTitle),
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
                              _isExpanded
                                  ? AppLocalizations.of(context).termsAndConditionsShowLess
                                  : AppLocalizations.of(context).termsAndConditionsShowMore,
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
                  text: AppLocalizations.of(context).termsAndConditionsAgree,
                  width: double.infinity,
                  height: 50.h,
                  onPressed: () {
                    // Navigate to Signature page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => SignatureScreen(
                              submitText: AppLocalizations.of(context).next,
                              onSubmit: (String signature, String signatureType) async {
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
          AppLocalizations.of(context).termsAndConditionsHeading,
          style: AppTextStyleSU.semiBold18(const Color(0xFF005CE6)),
        ),
        16.verticalSpace,
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection1Title,
          AppLocalizations.of(context).termsAndConditionsSection1Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection2Title,
          AppLocalizations.of(context).termsAndConditionsSection2Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection3Title,
          AppLocalizations.of(context).termsAndConditionsSection3Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection4Title,
          AppLocalizations.of(context).termsAndConditionsSection4Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection5Title,
          AppLocalizations.of(context).termsAndConditionsSection5Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection6Title,
          AppLocalizations.of(context).termsAndConditionsSection6Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection7Title,
          AppLocalizations.of(context).termsAndConditionsSection7Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection8Title,
          AppLocalizations.of(context).termsAndConditionsSection8Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection9Title,
          AppLocalizations.of(context).termsAndConditionsSection9Content,
        ),
        _buildSection(
          AppLocalizations.of(context).termsAndConditionsSection10Title,
          AppLocalizations.of(context).termsAndConditionsSection10Content,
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
