import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/my_stays/view/insurance_payment_screen.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class TenantInsuranceDetails extends StatelessWidget {
  TenantInsuranceDetails({super.key});

  final ValueNotifier<bool> _propertyExpanded = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _tenantExpanded = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _insuranceExpanded = ValueNotifier<bool>(true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Tenant's Insurance"),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 42),
        child: AppCommonButton(
          width: double.infinity,
          text: "Proceed to Payment",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InsurancePaymentScreen(),
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(
              "Summary",
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryText,
                textHeight: 32 / 24,
              ),
            ),
            24.verticalSpace,
            // Card 1: Property Details + Tenants Detail
            _buildCard(
              child: Column(
                children: [
                  _expandableHeader(
                    title: "Property Details",
                    notifier: _propertyExpanded,
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _propertyExpanded,
                    builder: (context, expanded, _) {
                      if (!expanded) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                        child: Column(
                          children: [
                            _detailRow("Property type", "Apartment"),
                            24.verticalSpace,
                            _detailRow("Unit type", "2 Bedrooms"),
                            24.verticalSpace,
                            _detailRow("Address", "123 King St W, Toronto"),
                            24.verticalSpace,
                            _detailRow("Province", "Ontario"),
                            8.verticalSpace,
                          ],
                        ),
                      );
                    },
                  ),
                  _expandableHeader(
                    title: "Tenants Detail",
                    notifier: _tenantExpanded,
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _tenantExpanded,
                    builder: (context, expanded, _) {
                      if (!expanded) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                        child: Column(
                          children: [
                            _detailRow("Policy holder name", "John Doe"),
                            24.verticalSpace,
                            _detailRow("Number of tenants", "1"),
                            24.verticalSpace,
                            _detailRow("Tenant type", "Individual"),
                            24.verticalSpace,
                            _detailRow("Employment status", "Employed"),
                            24.verticalSpace,
                            _detailRow("Pets", "No"),
                            8.verticalSpace,
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            // Card 2: Insurance Details
            _buildCard(
              child: Column(
                children: [
                  _expandableHeader(
                    title: "Insurance Details",
                    notifier: _insuranceExpanded,
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _insuranceExpanded,
                    builder: (context, expanded, _) {
                      if (!expanded) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                        child: Column(
                          children: [
                            _detailRow("Property Coverage", "\$10k"),
                            24.verticalSpace,
                            _detailRow("Bodily Injury Liability", "\$1M"),
                            24.verticalSpace,
                            _detailRow("Property Damage Liability", "\$100k"),
                            24.verticalSpace,
                            _detailRow("Deductible", "\$500"),
                            16.verticalSpace,
                            _editQuoteButton(context),
                            8.verticalSpace,
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            // Card 3: Monthly Price Breakdown (always visible)
            _buildCard(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Monthly Price Breakdown",
                      style: AppTextStyleSU.semiBold18(
                        AppColors.primaryText,
                        textHeight: 40 / 18,
                      ),
                    ),
                    16.verticalSpace,
                    _detailRow("Monthly Premium", "\$27.00"),
                    24.verticalSpace,
                    _detailRow("Tax (13% HST) ", "\$1.99"),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Total",
                            style: AppTextStyleSU.regular18(
                              AppColors.primaryText,
                              textHeight: 20 / 18,
                            ),
                          ),
                        ),
                        Text(
                          "\$28.99",
                          style: AppTextStyleSU.semiBold20(
                            AppColors.primaryText,
                            textHeight: 24 / 20,
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                  ],
                ),
              ),
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: child,
    );
  }

  Widget _expandableHeader({
    required String title,
    required ValueNotifier<bool> notifier,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, expanded, _) {
        return InkWell(
          onTap: () => notifier.value = !expanded,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style:
                        expanded
                            ? AppTextStyleSU.semiBold18(
                              AppColors.primaryText,
                              textHeight: 40 / 18,
                            )
                            : AppTextStyleSU.regular18(
                              AppColors.primaryText,
                              textHeight: 40 / 18,
                            ),
                  ),
                ),
                Container(
                  height: 40.h,
                  width: 40.w,
                  decoration: BoxDecoration(
                    color: expanded ? AppColors.backButtonBorderColor : null,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Center(
                    child: SvgIcon(
                      assetPath:
                          expanded
                              ? ImagePath.upArrowIcon
                              : ImagePath.downArrowIcon,
                      height: 6.h,
                      width: 12.w,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyleSU.regular18(
              AppColors.subTextColor,
              textHeight: 20 / 18,
            ),
          ),
        ),
        Text(
          value,
          style: AppTextStyleSU.regular16(
            AppColors.primaryText,
            textHeight: 24 / 16,
          ),
        ),
      ],
    );
  }

  Widget _editQuoteButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Row(
        children: [
          SvgPicture.string(
            '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22 14.0003L18 10.0003M6.5 25.5003L9.88437 25.1243C10.2979 25.0783 10.5046 25.0553 10.6978 24.9928C10.8693 24.9373 11.0324 24.8589 11.1829 24.7597C11.3525 24.6479 11.4995 24.5008 11.7937 24.2066L25 11.0003C26.1046 9.89573 26.1046 8.10487 25 7.0003C23.8955 5.89573 22.1046 5.89573 21 7.0003L7.79373 20.2066C7.49955 20.5008 7.35246 20.6478 7.24064 20.8174C7.14143 20.9679 7.06301 21.131 7.00751 21.3025C6.94496 21.4957 6.92198 21.7024 6.87604 22.1159L6.5 25.5003Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          ),
          4.horizontalSpace,
          Text(
            "Edit quote",
            style: AppTextStyleSU.regular16(
              AppColors.blueSegment,
              textHeight: 20 / 16,
            ),
          ),
        ],
      ),
    );
  }
}
