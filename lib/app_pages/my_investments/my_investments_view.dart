import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:rypm_app/app_pages/my_investments/offers/offers_view.dart';
import 'package:rypm_app/app_pages/my_investments/properties_list.dart';
import 'package:rypm_app/app_pages/my_investments/services/services_view.dart';
import 'package:rypm_app/app_pages/my_investments/tours/tours_view.dart';
import 'package:rypm_app/app_pages/my_investments/transactions/transactions_screen.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class MyInvestmentsView extends StatefulWidget {
  const MyInvestmentsView({super.key});

  @override
  State<MyInvestmentsView> createState() => _MyInvestmentsViewState();
}

class _MyInvestmentsViewState extends State<MyInvestmentsView> {
  // Sample data - replace with actual data from API
  String portfolioNumber = "89198141";
  int propertyCount = 0;
  int maintenanceCount = 0;
  double occupancyPercentage = 0.1;
  int condosCount = 0;
  int housesCount = 0;
  int apartmentsCount = 0;
  double netIncome = 0.0;
  double income = 0.0;
  double expenses = 0.0;

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.investmentsOnboardingScreen,
      pages: _investmentOnboardingPages(),
      bottomPadding: 18.h,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CommonAppbar(
          title: "My Investments",
          actions: [
            IconButton(
              onPressed: () {
                // Handle menu action
              },
              icon: SvgIcon(
                assetPath: ImagePath.more,
                height: 18.h,
                width: 4.w,
                color: AppColors.primaryText,
              ),
            ),
            12.horizontalSpace,
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                // Portfolio Section
                _buildPortfolioSection(),
                32.verticalSpace,
                // Action Buttons
                _buildActionButtons(),
                32.verticalSpace,
                // Properties Section
                _buildPropertiesSection(),
                32.verticalSpace,
                // Maintenance Section
                _buildMaintenanceSection(),
                32.verticalSpace,
                // Transactions Section
                _buildTransactionsSection(),
                16.verticalSpace,
                Text(
                  "Net income",
                  style: AppTextStyleSU.regular14(AppColors.secondaryText),
                ),
                8.verticalSpace,
                Text(
                  "\$0.00",
                  style: AppTextStyleSU.regular24(AppColors.primaryText),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Income",
                            style: AppTextStyleSU.regular14(
                              AppColors.secondaryText,
                            ),
                          ),
                          8.verticalSpace,
                          Text(
                            "\$0.00",
                            style: AppTextStyleSU.regular20(
                              AppColors.blueSegment,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Expenses",
                            style: AppTextStyleSU.regular14(
                              AppColors.secondaryText,
                            ),
                          ),
                          8.verticalSpace,
                          Text(
                            "\$0.00",
                            style: AppTextStyleSU.regular20(
                              AppColors.errorTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                24.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<OnboardingPageData> _investmentOnboardingPages() {
    var assetPath = 'assets/tutorial/investments';

    return [
      OnboardingPageData(
        title: 'Your Investment, At a Glance',
        description:
            'See all your properties in one place. Track occupancy, activity, and performance.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Edit Your Unit, Anytime',
        description:
            'Update your unit details, pricing, features, and information whenever you need.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Scheduled Tours',
        description:
            'View upcoming showings, who is attending, and when each tour is happening.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Offers & Approvals',
        description:
            'Review new offers, see their status, and respond before they expire.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Maintenance Overview',
        description:
            'Track all maintenance requests by priority and status, from submission to completion.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Your Financial Overview',
        description:
            'See how much you earned, what was spent, and what remains. Tap a month for details.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Guarantee Your Rent',
        description:
            'Protect your rental income with coverage for missed rent and property damage.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'All Services in One Place',
        description:
            'Access property management, tenant placement, maintenance, insurance, and more.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  Widget _buildPortfolioSection() {
    return Row(
      children: [
        SvgPicture.string(
          '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.7772 31.1128V12.224C27.7772 9.46618 27.2016 8.89062 24.4438 8.89062H17.7772C15.0194 8.89062 14.4438 9.46618 14.4438 12.224V22.7795M27.7772 31.1128V15.5573H31.1105C33.8683 15.5573 34.4438 16.1328 34.4438 18.8906V31.1128H27.7772ZM27.7772 31.1128H14.4438" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20 13.3359H22.2222M20 16.6693H22.2222M20 20.0026H22.2222" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M32.2251 18.8906H34.4473M32.2251 22.224H34.4473M32.2251 25.5573H34.4473" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.8871 31.112V26.6675C23.8871 25.6198 23.8871 25.0964 23.5615 24.7709C23.236 24.4453 22.7127 24.4453 21.6649 24.4453H20.5538C19.506 24.4453 18.9827 24.4453 18.6571 24.7709C18.3315 25.0964 18.3315 25.6198 18.3315 26.6675V31.112" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M5.89542 24.6684C5.67613 24.8908 5.5541 25.1913 5.55618 25.5038C5.55826 25.8163 5.68428 26.1151 5.90652 26.3346C6.12876 26.554 6.42902 26.6762 6.74123 26.6741C7.05344 26.672 7.35204 26.5459 7.57134 26.3234L11.1118 22.7802L14.6635 26.3346C14.7735 26.4432 14.9039 26.5291 15.0472 26.5873C15.1904 26.6455 15.3437 26.6749 15.4983 26.6738C15.6529 26.6727 15.8057 26.6412 15.9481 26.581C16.0906 26.5207 16.2197 26.4331 16.3283 26.3229C16.4368 26.2127 16.5226 26.0822 16.5808 25.9389C16.6389 25.7955 16.6683 25.6421 16.6672 25.4874C16.6662 25.3327 16.6346 25.1797 16.5745 25.0372C16.5143 24.8947 16.4267 24.7654 16.3166 24.6568L12.0552 20.392C11.9313 20.2676 11.784 20.1689 11.6219 20.1016C11.4597 20.0343 11.2858 19.9998 11.1103 20C10.9347 20.0002 10.7609 20.0351 10.5989 20.1028C10.4369 20.1705 10.2899 20.2695 10.1662 20.3943L5.89542 24.6684Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.5538 26.6719V30.0041C15.5538 30.2987 15.4369 30.5812 15.2287 30.7895C15.0206 30.9978 14.7383 31.1149 14.4439 31.1149H7.78468C7.49032 31.1149 7.20802 30.9978 6.99988 30.7895C6.79174 30.5812 6.6748 30.2987 6.6748 30.0041V26.6719" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.2198 31.1149V27.7826C12.2198 27.488 12.1028 27.2055 11.8947 26.9972C11.6865 26.7889 11.4042 26.6719 11.1099 26.6719C10.8155 26.6719 10.5332 26.7889 10.3251 26.9972C10.1169 27.2055 10 27.488 10 27.7826V31.1149" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        ),
        8.horizontalSpace,
        Text(
          "Portfolio No.",
          style: AppTextStyleSU.regular20(AppColors.primaryText),
        ),
        Spacer(),
        Text(
          portfolioNumber,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            icon:
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27 20.7721C25.5 19.3876 21.4995 18.9271 21.4995 21.6961C21.4995 24.4651 27 23.0806 27 25.8481C27 28.6156 22.5 28.6171 21 26.7706M24 28.0561V30.0031M24 19.6726V18.0031M9 18.0031L23.598 10.7041C23.7228 10.6418 23.8605 10.6094 24 10.6094C24.1395 10.6094 24.2772 10.6418 24.402 10.7041L39 18.0031" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M36 22.5V34.5C36 35.2956 35.6839 36.0587 35.1213 36.6213C34.5587 37.1839 33.7956 37.5 33 37.5H15C14.2044 37.5 13.4413 37.1839 12.8787 36.6213C12.3161 36.0587 12 35.2956 12 34.5V22.5" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            title: "Offers",
            badge: null,
            onTap: () {
              Navigator.of(context).push(OffersView.route());
            },
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: _buildActionButton(
            icon:
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M34.6055 9.0498C36.0317 9.0498 37.1924 10.2104 37.1924 11.6367V12.7021L37.2256 12.7139C38.2293 13.0699 38.9502 14.0285 38.9502 15.1523V36.3633C38.9502 37.7896 37.7896 38.9502 36.3633 38.9502H11.6367C10.2104 38.9502 9.0498 37.7896 9.0498 36.3633V15.1523C9.0498 14.0285 9.77073 13.0699 10.7744 12.7139L10.8076 12.7021V11.6367C10.8076 10.2104 11.9683 9.0498 13.3945 9.0498C14.8208 9.0498 15.9814 10.2104 15.9814 11.6367V12.5654H17.8975V11.6367C17.8975 10.2104 19.0581 9.0498 20.4844 9.0498C21.9106 9.0498 23.0713 10.2104 23.0713 11.6367V12.5654H24.9287V11.6367C24.9287 10.2104 26.0894 9.0498 27.5156 9.0498C28.9419 9.0498 30.1025 10.2104 30.1025 11.6367V12.5654H32.0186V11.6367C32.0186 10.2104 33.1792 9.0498 34.6055 9.0498ZM15.833 14.2568C15.477 15.2605 14.5184 15.9814 13.3945 15.9814C12.3674 15.9814 11.4779 15.3795 11.0605 14.5098L11.0303 14.4453L10.9805 14.4961C10.8123 14.6642 10.708 14.8962 10.708 15.1523V36.3633C10.708 36.8755 11.1245 37.292 11.6367 37.292H36.3633C36.8755 37.292 37.292 36.8755 37.292 36.3633V15.1523C37.292 14.8961 37.1875 14.6642 37.0195 14.4961L36.9697 14.4453L36.9395 14.5098C36.5221 15.3795 35.6325 15.9814 34.6055 15.9814C33.4817 15.9814 32.523 15.2605 32.167 14.2568L32.1553 14.2236H29.9658L29.9541 14.2568C29.5981 15.2605 28.6395 15.9814 27.5156 15.9814C26.3918 15.9814 25.4331 15.2605 25.0771 14.2568L25.0654 14.2236H22.9346L22.9229 14.2568C22.5668 15.2605 21.6082 15.9814 20.4844 15.9814C19.3605 15.9814 18.4019 15.2605 18.0459 14.2568L18.0342 14.2236H15.8447L15.833 14.2568ZM13.3945 10.708C12.8823 10.708 12.4658 11.1245 12.4658 11.6367V13.3945C12.4658 13.9068 12.8823 14.3232 13.3945 14.3232C13.9068 14.3232 14.3232 13.9068 14.3232 13.3945V11.6367C14.3232 11.1245 13.9068 10.708 13.3945 10.708ZM20.4844 10.708C19.9721 10.708 19.5557 11.1245 19.5557 11.6367V13.3945C19.5557 13.9068 19.9721 14.3232 20.4844 14.3232C20.9966 14.3232 21.4131 13.9068 21.4131 13.3945V11.6367C21.4131 11.1245 20.9966 10.708 20.4844 10.708ZM27.5156 10.708C27.0034 10.708 26.5869 11.1245 26.5869 11.6367V13.3945C26.5869 13.9068 27.0034 14.3232 27.5156 14.3232C28.0279 14.3232 28.4443 13.9068 28.4443 13.3945V11.6367C28.4443 11.1245 28.0279 10.708 27.5156 10.708ZM34.6055 10.708C34.0932 10.708 33.6768 11.1245 33.6768 11.6367V13.3945C33.6768 13.9068 34.0932 14.3232 34.6055 14.3232C35.1177 14.3232 35.5342 13.9068 35.5342 13.3945V11.6367C35.5342 11.1245 35.1177 10.708 34.6055 10.708Z" fill="#001D3D" stroke="white" stroke-width="0.1"/>
<path d="M15.0312 23.8477V22.5C16.3008 22.3763 17.1862 22.1712 17.6875 21.8848C18.1888 21.5918 18.5632 20.9049 18.8105 19.8242H20.1973V33.75H18.3223V23.8477H15.0312ZM26.7207 30.1855C26.8379 31.1882 27.3034 31.8815 28.1172 32.2656C28.5339 32.4609 29.0156 32.5586 29.5625 32.5586C30.6042 32.5586 31.3757 32.2266 31.877 31.5625C32.3783 30.8984 32.6289 30.1628 32.6289 29.3555C32.6289 28.3789 32.3294 27.6237 31.7305 27.0898C31.138 26.556 30.4251 26.2891 29.5918 26.2891C28.9863 26.2891 28.4655 26.4062 28.0293 26.6406C27.5996 26.875 27.2318 27.2005 26.9258 27.6172L25.4023 27.5293L26.4668 20H33.7324V21.6992H27.7852L27.1895 25.5859C27.515 25.3385 27.8242 25.153 28.1172 25.0293C28.638 24.8145 29.2402 24.707 29.9238 24.707C31.2064 24.707 32.2936 25.1204 33.1855 25.9473C34.0775 26.7741 34.5234 27.8223 34.5234 29.0918C34.5234 30.4134 34.1133 31.5788 33.293 32.5879C32.4792 33.597 31.1771 34.1016 29.3867 34.1016C28.2474 34.1016 27.2383 33.7826 26.3594 33.1445C25.487 32.5 24.9987 31.5137 24.8945 30.1855H26.7207Z" fill="#001D3D"/>
</svg>
''',
            title: "Tours",
            badge: null,
            onTap: () {
              Navigator.of(context).push(ToursView.route());
            },
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: _buildActionButton(
            icon:
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M20.4425 40.0021C22.0114 40.0021 23.2834 38.7302 23.2834 37.1612C23.2834 35.5922 22.0114 34.3203 20.4425 34.3203C18.8735 34.3203 17.6016 35.5922 17.6016 37.1612C17.6016 38.7302 18.8735 40.0021 20.4425 40.0021Z" stroke="#001D3D" stroke-width="2"/>
<path d="M33.7003 40.0021C35.2693 40.0021 36.5412 38.7302 36.5412 37.1612C36.5412 35.5922 35.2693 34.3203 33.7003 34.3203C32.1313 34.3203 30.8594 35.5922 30.8594 37.1612C30.8594 38.7302 32.1313 40.0021 33.7003 40.0021Z" stroke="#001D3D" stroke-width="2"/>
<path d="M8.13281 8.75H11.9207L18.557 29.5833H33.7009" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.0814 24.848L13.4375 13.4844H37.1249C37.2751 13.4842 37.4231 13.5197 37.5568 13.588C37.6905 13.6563 37.806 13.7553 37.8939 13.8771C37.9818 13.9988 38.0395 14.1397 38.0622 14.2881C38.0849 14.4365 38.072 14.5881 38.0245 14.7306L34.8674 24.2003C34.8046 24.3887 34.6841 24.5527 34.523 24.669C34.3619 24.7852 34.1683 24.8478 33.9696 24.848H17.0814Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            title: "Services",
            badge: null,
            onTap: () {
              Navigator.of(context).push(ServicesView.route());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5.w),
        ),
        child: Stack(
          alignment: AlignmentGeometry.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
              child: Column(
                children: [
                  // SvgIcon(
                  //   assetPath: icon,
                  //   width: 30.w,
                  //   height: 30.h,
                  // ),
                  SvgPicture.string(icon),
                  8.verticalSpace,
                  Text(
                    title,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ],
              ),
            ),
            if (badge != null)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Color(0x1AE7000B),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badge,
                    style: AppTextStyleSU.regular12(Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PropertiesList()),
              ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.string(
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8.22144 31.4535H32.3334M16.2748 8.54688H23.2921C24.2512 8.54723 25.171 8.9285 25.8491 9.60684C26.5272 10.2852 26.9081 11.2051 26.9081 12.1642V31.4535H12.6574V12.1642C12.6574 11.2048 13.0385 10.2847 13.7169 9.60637C14.3953 8.92799 15.3154 8.54688 16.2748 8.54688Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.1787 13.3672H22.3867M17.1787 18.1899H22.3867M26.9081 16.3805H27.8241C28.7835 16.3805 29.7035 16.7616 30.3819 17.44C31.0603 18.1184 31.4414 19.0385 31.4414 19.9979V31.4512M9.47475 31.4512V22.4085M9.47475 22.4085C9.23723 22.4085 9.00271 22.3624 8.78327 22.2715C8.56383 22.1806 8.36444 22.0474 8.19649 21.8794C8.02854 21.7115 7.89532 21.5121 7.80442 21.2927C7.71353 21.0732 7.66675 20.838 7.66675 20.6005V18.7925C7.66675 18.555 7.71353 18.3198 7.80442 18.1004C7.89532 17.8809 8.02854 17.6816 8.19649 17.5136C8.36444 17.3456 8.56383 17.2124 8.78327 17.1215C9.00271 17.0306 9.2379 16.9839 9.47541 16.9839C9.71293 16.9839 9.94812 17.0306 10.1676 17.1215C10.387 17.2124 10.5864 17.3456 10.7543 17.5136C10.9223 17.6816 11.0555 17.8809 11.1464 18.1004C11.2373 18.3198 11.2841 18.555 11.2841 18.7925V20.6005C11.2841 20.838 11.2373 21.0732 11.1464 21.2927C11.0555 21.5121 10.9223 21.7115 10.7543 21.8794C10.5864 22.0474 10.387 22.1806 10.1676 22.2715C9.94812 22.3624 9.71227 22.4085 9.47475 22.4085ZM19.5907 23.0112H20.0241C20.2616 23.0112 20.4968 23.058 20.7163 23.1489C20.9357 23.2399 21.1351 23.3732 21.303 23.5412C21.4709 23.7092 21.6041 23.9087 21.6948 24.1282C21.7856 24.3477 21.8323 24.583 21.8321 24.8205V31.4512H17.7814V24.8205C17.7812 24.5829 17.8279 24.3475 17.9188 24.1279C18.0097 23.9083 18.1429 23.7088 18.311 23.5407C18.479 23.3727 18.6785 23.2394 18.8981 23.1486C19.1177 23.0577 19.3531 23.011 19.5907 23.0112Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  ),
                  8.horizontalSpace,
                  Text(
                    "Properties",
                    style: AppTextStyleSU.regular20(AppColors.primaryText),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "$propertyCount   ",
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ],
          ),
        ),
        24.verticalSpace,
        Row(
          children: [
            // Occupancy Circle
            SizedBox(
              width: 160.w,
              height: 186.h,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: CircularPercentIndicator(
                      radius: 85.r,
                      lineWidth: 8.0,
                      percent: occupancyPercentage / 100,
                      // percent: occupancyPercentage / 100,
                      center: Text(
                        "${occupancyPercentage.toInt()}%",
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                      progressColor: AppColors.primaryColor,
                      backgroundColor: AppColors.fieldBorderColor,
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                  ),
                  Positioned(
                    // bottom: 0,
                    child: Text(
                      "\nOccupancy",
                      style: AppTextStyleSU.regular16(AppColors.subTextColor),
                    ),
                  ),
                ],
              ),
            ),
            16.horizontalSpace,
            // Property Type Counts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildPropertyTypeChip(
                    "Condos",
                    condosCount,
                    isSelected: false,
                    bgColor: AppColors.primaryText,
                  ),
                  8.verticalSpace,
                  _buildPropertyTypeChip(
                    "Houses",
                    housesCount,
                    bgColor: AppColors.subTextColor,
                  ),
                  8.verticalSpace,
                  _buildPropertyTypeChip(
                    "Apartments",
                    apartmentsCount,
                    bgColor: AppColors.lightText,
                  ),
                ],
              ),
            ),
          ],
        ),
        16.verticalSpace,
        // Property Cards
        if (propertyCount == 0)
          _buildEmptyPropertyCard()
        else
          _buildPropertyCard(
            image: ImagePath.propertyTempImage2,
            address: "123, Portland St. Mississauga, ON",
            status: null,
          ),
      ],
    );
  }

  Widget _buildPropertyTypeChip(
    String label,
    int count, {
    bool isSelected = false,
    required Color bgColor,
  }) {
    return Container(
      width: 169.w,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color:
              isSelected ? AppColors.primaryColor : AppColors.fieldBorderColor,
          width: 1.5.w,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyleSU.regular14(
              isSelected ? Colors.white : AppColors.primaryText,
            ),
          ),
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              count.toString().padLeft(1, '0'),
              style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPropertyCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            ImagePath.createWishlistImage,
            height: 216.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            width: MediaQuery.of(context).size.width,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.r),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: 48.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                  child: Text(
                    'Add property',
                    style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 60.h,
            width: 64.h,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(.5),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
            ),
            child: SvgPicture.asset(
              ImagePath.addIcon,
              height: 24.h,
              width: 24.h,
              fit: BoxFit.scaleDown,
              color: AppColors.textWhiteColor,
            ),
          ),
        ],
      ),
    );
    // return Container(
    //   height: 216.h,
    //   decoration: BoxDecoration(
    //     borderRadius: BorderRadius.circular(16.r),
    //     image: DecorationImage(
    //       image: AssetImage(ImagePath.propertyTempImage2),
    //       fit: BoxFit.cover,
    //       colorFilter: ColorFilter.mode(
    //         Colors.black.withOpacity(0.3),
    //         BlendMode.darken,
    //       ),
    //     ),
    //   ),
    //   child: Stack(
    //     children: [
    //       Positioned(
    //         bottom: 0,
    //         left: 0,
    //         right: 0,
    //         child: Container(
    //           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
    //           decoration: BoxDecoration(
    //             color: AppColors.primaryColor.withOpacity(0.9),
    //             borderRadius: BorderRadius.only(
    //               bottomLeft: Radius.circular(16.r),
    //               bottomRight: Radius.circular(16.r),
    //             ),
    //           ),
    //           child: Row(
    //             mainAxisAlignment: MainAxisAlignment.center,
    //             children: [
    //               Container(
    //                 width: 48.w,
    //                 height: 48.h,
    //                 decoration: BoxDecoration(
    //                   color: Colors.white,
    //                   shape: BoxShape.circle,
    //                 ),
    //                 child: Icon(
    //                   Icons.add,
    //                   color: AppColors.primaryColor,
    //                   size: 24.sp,
    //                 ),
    //               ),
    //               12.horizontalSpace,
    //               Text(
    //                 "Add property",
    //                 style: AppTextStyleSU.semiBold16(Colors.white),
    //               ),
    //             ],
    //           ),
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }

  Widget _buildPropertyCard({
    required String image,
    required String address,
    String? status,
  }) {
    return Container(
      height: 200.h,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
      ),
      child: Stack(
        children: [
          if (status != null)
            Positioned(
              top: 12.h,
              left: 12.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  status,
                  style: AppTextStyleSU.regular12(Colors.white),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
              ),
              child: Row(
                children: [
                  SvgIcon(
                    assetPath: ImagePath.mapPinIcon,
                    width: 16.w,
                    height: 16.h,
                    color: Colors.white,
                  ),
                  8.horizontalSpace,
                  Expanded(
                    child: Text(
                      address,
                      style: AppTextStyleSU.regular14(Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SvgPicture.string(
                  '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 14L18.5 18.5M14 14H11L10 11L11 10L14 11V14ZM27.259 10.741L24.6314 13.3686C24.2354 13.7646 24.0373 13.9627 23.9632 14.191C23.8979 14.3918 23.8979 14.6082 23.9632 14.809C24.0373 15.0373 24.2354 15.2354 24.6314 15.6314L24.8686 15.8686C25.2646 16.2646 25.4627 16.4627 25.691 16.5368C25.8918 16.6021 26.1082 16.6021 26.309 16.5368C26.5373 16.4627 26.7354 16.2646 27.1314 15.8686L29.5893 13.4107C29.854 14.0549 30 14.7604 30 15.5C30 18.5376 27.5376 21 24.5 21C24.1338 21 23.7759 20.9642 23.4298 20.8959C22.9436 20.8001 22.7005 20.7521 22.5532 20.7668C22.3965 20.7824 22.3193 20.8059 22.1805 20.8802C22.0499 20.9501 21.919 21.081 21.657 21.343L14.5 28.5C13.6716 29.3284 12.3284 29.3284 11.5 28.5C10.6716 27.6716 10.6716 26.3284 11.5 25.5L18.657 18.343C18.919 18.081 19.0499 17.9501 19.1198 17.8195C19.1941 17.6807 19.2176 17.6035 19.2332 17.4468C19.2479 17.2995 19.1999 17.0564 19.1041 16.5702C19.0358 16.2241 19 15.8662 19 15.5C19 12.4624 21.4624 10 24.5 10C25.5055 10 26.448 10.2698 27.259 10.741ZM20.0001 22.9999L25.5 28.4999C26.3284 29.3283 27.6716 29.3283 28.5 28.4999C29.3284 27.6715 29.3284 26.3283 28.5 25.4999L23.9753 20.9753C23.655 20.945 23.3427 20.8872 23.0408 20.8043C22.6517 20.6975 22.2249 20.7751 21.9397 21.0603L20.0001 22.9999Z" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                8.horizontalSpace,
                Text(
                  "Maintenance",
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  "$maintenanceCount   ",
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ],
        ),
        16.verticalSpace,
        if (maintenanceCount == 0)
          _buildEmptyMaintenanceCard()
        else
          _buildMaintenanceCard(
            image: ImagePath.propertyTempImage2,
            title: "Cleaning",
            priority: "High Priority",
            status: "Completed",
            date: "15-12-25",
          ),
      ],
    );
  }

  Widget _buildEmptyMaintenanceCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            ImagePath.createWishlistImage,
            height: 160.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            width: MediaQuery.of(context).size.width,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.r),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: 48.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                  child: Text(
                    'Add request',
                    style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 60.h,
            width: 64.h,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(.5),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.textWhiteColor, width: 1.5.w),
            ),
            child: SvgPicture.asset(
              ImagePath.addIcon,
              height: 24.h,
              width: 24.h,
              fit: BoxFit.scaleDown,
              color: AppColors.textWhiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceCard({
    required String image,
    required String title,
    required String priority,
    required String status,
    required String date,
  }) {
    return Container(
      height: 150.h,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 12.h,
            left: 12.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(title, style: AppTextStyleSU.regular12(Colors.white)),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.priority_high, color: Colors.red, size: 16.sp),
                      4.horizontalSpace,
                      Text(
                        priority,
                        style: AppTextStyleSU.regular12(Colors.white),
                      ),
                      12.horizontalSpace,
                      Container(
                        width: 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      4.horizontalSpace,
                      Text(
                        status,
                        style: AppTextStyleSU.regular12(Colors.white),
                      ),
                    ],
                  ),
                  4.verticalSpace,
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Colors.white, size: 14.sp),
                      4.horizontalSpace,
                      Text(date, style: AppTextStyleSU.regular12(Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(TransactionsScreen.route());
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.string(
                    '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29 29H12.6C12.0399 29 11.7599 29 11.546 28.891C11.3578 28.7951 11.2049 28.6422 11.109 28.454C11 28.2401 11 27.9601 11 27.4V11M29 15L23.5657 20.4343C23.3677 20.6323 23.2687 20.7313 23.1545 20.7684C23.0541 20.8011 22.9459 20.8011 22.8455 20.7684C22.7313 20.7313 22.6323 20.6323 22.4343 20.4343L20.5657 18.5657C20.3677 18.3677 20.2687 18.2687 20.1545 18.2316C20.0541 18.1989 19.9459 18.1989 19.8455 18.2316C19.7313 18.2687 19.6323 18.3677 19.4343 18.5657L15 23M29 15H25M29 15V19" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                  ),
                  8.horizontalSpace,
                  Text(
                    "Transactions",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                ],
              ),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
        16.verticalSpace,
        if (income == 0 && expenses == 0)
          Text(
            "Transactions will appear once rent or expenses are processed.",
            style: AppTextStyleSU.regular14(
              AppColors.subTextColor,
              textHeight: 20 / 16,
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Net income",
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
              4.verticalSpace,
              Text(
                "\$${netIncome.toStringAsFixed(2)}",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              ),
              16.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Income",
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor,
                          ),
                        ),
                        4.verticalSpace,
                        Text(
                          "\$${income.toStringAsFixed(2)}",
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Expenses",
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor,
                          ),
                        ),
                        4.verticalSpace,
                        Text(
                          "\$${expenses.toStringAsFixed(2)}",
                          style: AppTextStyleSU.semiBold18(
                            AppColors.errorColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              16.verticalSpace,
              // Simple Chart Placeholder
              Container(
                height: 150.h,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.fieldBorderColor),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Text(
                    "Chart will be displayed here",
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
