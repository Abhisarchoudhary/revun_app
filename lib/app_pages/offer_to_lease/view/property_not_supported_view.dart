import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class PropertyNotSupportedView extends StatelessWidget {
  const PropertyNotSupportedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).propertyNotSupportedAppBarTitle,
        iconHeight: 40,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  32.verticalSpace,
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(
                        context,
                      ).propertyNotSupportedTitlePrefix,
                      style: AppTextStyleSU.semiBold23(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).propertyNotSupportedTitleYet,
                          style: AppTextStyleSU.semiBold23(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  12.verticalSpace,
                  Text(
                    AppLocalizations.of(context).propertyNotSupportedSubtitle,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.4),
                  ),
                  24.verticalSpace,
                  _InfoBox(),
                  32.verticalSpace,
                  _WhyAgentsSection(),
                  24.verticalSpace,
                  _JoinRevunSection(),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
          _buildBottomButtons(context),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: Row(
        children: [
          Expanded(
            child: AppCommonButtonContainer(
              onPressed: () {
                NavigationService.navigateTo(
                  AppRoutes.agentDetailsView,
                  arguments: {'userRole': 'tenant'},
                );
              },
              text: AppLocalizations.of(
                context,
              ).propertyNotSupportedContinueAsTenant,
              backgroundColor: Colors.transparent,
              textColor: AppColors.newPrimaryColor,
              borderColor: Colors.transparent,
              fontStyle: AppTextStyleSU.regular18(AppColors.newPrimaryColor),
              borderRadius: BorderRadius.circular(16.r),
              height: 50.h,
            ),
          ),
          16.horizontalSpace,
          AppCommonButtonContainer(
            width: 173,
            onPressed: () {
              NavigationService.navigateTo(AppRoutes.signUpWithResume);
            },
            text: AppLocalizations.of(context).propertyNotSupportedJoinRevun,
            borderRadius: BorderRadius.circular(16.r),
            height: 50.h,
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.dividerColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.string(
            '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30091_162448)">
<path d="M8.0016 14.6673C11.6829 14.6673 14.6673 11.6829 14.6673 8.0016C14.6673 4.32025 11.6829 1.33594 8.0016 1.33594C4.32025 1.33594 1.33594 4.32025 1.33594 8.0016C1.33594 11.6829 4.32025 14.6673 8.0016 14.6673Z" stroke="#176FEB" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 5.33594V8.0026" stroke="#176FEB" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 10.6641H8.00667" stroke="#176FEB" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30091_162448">
<rect width="15.9976" height="15.9976" fill="white"/>
</clipPath>
</defs>
</svg>
''',
          ),
          8.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(
                    context,
                  ).propertyNotSupportedWhyThisHappensTitle,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(
                    context,
                  ).propertyNotSupportedWhyThisHappensBody,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WhyAgentsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: AppLocalizations.of(
              context,
            ).propertyNotSupportedWhyAgentsUsePrefix,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            children: [
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).propertyNotSupportedWhyAgentsUseRevun,
                style: AppTextStyleSU.semiBold20(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        24.verticalSpace,
        _BenefitCard(
          icon:
              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M30.988 31H30.998M30.988 31C30.366 31.617 29.238 31.464 28.446 31.464C27.474 31.464 27.006 31.654 26.313 32.347C25.723 32.937 24.932 34 23.998 34C23.064 34 22.273 32.937 21.683 32.347C20.989 31.654 20.521 31.464 19.55 31.464C18.759 31.464 17.63 31.618 17.007 31C16.38 30.378 16.534 29.244 16.534 28.448C16.534 27.441 16.314 26.978 15.597 26.262C14.531 25.196 13.998 24.662 13.998 24C13.998 23.338 14.531 22.804 15.598 21.738C16.238 21.098 16.534 20.464 16.534 19.552C16.534 18.761 16.38 17.632 16.998 17.009C17.62 16.382 18.754 16.536 19.55 16.536C20.462 16.536 21.096 16.239 21.736 15.599C22.802 14.533 23.336 14 23.998 14C24.66 14 25.194 14.533 26.26 15.6C26.9 16.24 27.534 16.536 28.446 16.536C29.237 16.536 30.366 16.382 30.989 17C31.616 17.622 31.462 18.756 31.462 19.552C31.462 20.559 31.682 21.022 32.399 21.738C33.465 22.804 33.998 23.338 33.998 24C33.998 24.662 33.465 25.196 32.398 26.262C31.682 26.979 31.462 27.442 31.462 28.448C31.462 29.244 31.615 30.378 30.988 31Z" stroke="#176FEB" stroke-width="1.5"/>
<path d="M20.998 24.893L22.798 26.5L26.998 21.5" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitQualifiedLeadsTitle,
          description: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitQualifiedLeadsDescription,
        ),
        16.verticalSpace,
        _BenefitCard(
          icon:
              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22.998 33H21.998C18.227 33 16.341 33 15.17 31.828C13.999 30.656 13.998 28.771 13.998 25V22C13.998 18.229 13.998 16.343 15.17 15.172C16.342 14.001 18.227 14 21.998 14H23.998C27.769 14 29.655 14 30.826 15.172C31.997 16.344 31.998 18.229 31.998 22V22.5M18.998 19H26.998M18.998 23.5H26.998M18.998 28H22.998M29.405 26.404C29.4522 26.2852 29.5339 26.1833 29.6397 26.1115C29.7454 26.0397 29.8702 26.0014 29.998 26.0014C30.1258 26.0014 30.2507 26.0397 30.3564 26.1115C30.4622 26.1833 30.5439 26.2852 30.591 26.404L30.628 26.497C30.8845 27.1472 31.2719 27.7377 31.7661 28.232C32.2603 28.7262 32.8509 29.1135 33.501 29.37L33.594 29.407C33.7128 29.4541 33.8147 29.5359 33.8865 29.6416C33.9583 29.7473 33.9967 29.8722 33.9967 30C33.9967 30.1278 33.9583 30.2527 33.8865 30.3584C33.8147 30.4641 33.7128 30.5459 33.594 30.593L33.501 30.63C32.8509 30.8865 32.2603 31.2738 31.7661 31.768C31.2719 32.2623 30.8845 32.8528 30.628 33.503L30.591 33.596C30.5439 33.7148 30.4622 33.8167 30.3564 33.8885C30.2507 33.9603 30.1258 33.9986 29.998 33.9986C29.8702 33.9986 29.7454 33.9603 29.6397 33.8885C29.5339 33.8167 29.4522 33.7148 29.405 33.596L29.368 33.503C29.1116 32.8528 28.7242 32.2623 28.23 31.768C27.7358 31.2738 27.1452 30.8865 26.495 30.63L26.402 30.593C26.2833 30.5459 26.1814 30.4641 26.1096 30.3584C26.0378 30.2527 25.9994 30.1278 25.9994 30C25.9994 29.8722 26.0378 29.7473 26.1096 29.6416C26.1814 29.5359 26.2833 29.4541 26.402 29.407L26.495 29.37C27.1452 29.1135 27.7358 28.7262 28.23 28.232C28.7242 27.7377 29.1116 27.1472 29.368 26.497L29.405 26.404Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitAutomatedPaperworkTitle,
          description: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitAutomatedPaperworkDescription,
        ),
        16.verticalSpace,
        _BenefitCard(
          icon:
              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.3438 28.1972L28.1727 15.3672M30.6298 23.0552L28.4297 25.2552M26.5528 27.1092L25.5738 28.0882" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round"/>
<path d="M15.1731 28.141C14.8005 27.7686 14.505 27.3265 14.3034 26.8399C14.1018 26.3533 13.998 25.8317 13.998 25.305C13.998 24.7783 14.1018 24.2567 14.3034 23.7701C14.505 23.2835 14.8005 22.8414 15.1731 22.469L22.4671 15.175C22.8394 14.8025 23.2816 14.507 23.7682 14.3054C24.2548 14.1038 24.7763 14 25.3031 14C25.8298 14 26.3513 14.1038 26.8379 14.3054C27.3245 14.507 27.7667 14.8025 28.1391 15.175L32.8231 19.859C33.1956 20.2314 33.4911 20.6735 33.6927 21.1601C33.8943 21.6467 33.9981 22.1683 33.9981 22.695C33.9981 23.2217 33.8943 23.7433 33.6927 24.2299C33.4911 24.7165 33.1956 25.1586 32.8231 25.531L25.5291 32.825C25.1567 33.1975 24.7145 33.493 24.2279 33.6946C23.7413 33.8962 23.2198 34 22.6931 34C22.1663 34 21.6448 33.8962 21.1582 33.6946C20.6716 33.493 20.2294 33.1975 19.8571 32.825L15.1731 28.141Z" stroke="#176FEB" stroke-width="1.5"/>
<path d="M15.998 34H31.998" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''',
          title: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitIntegratedPaymentsTitle,
          description: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitIntegratedPaymentsDescription,
        ),
        16.verticalSpace,
        _BenefitCard(
          icon:
              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.498 24C14.498 19.522 14.498 17.282 15.889 15.891C17.28 14.5 19.519 14.5 23.998 14.5C28.476 14.5 30.716 14.5 32.107 15.891C33.498 17.282 33.498 19.521 33.498 24C33.498 28.478 33.498 30.718 32.107 32.109C30.716 33.5 28.477 33.5 23.998 33.5C19.52 33.5 17.28 33.5 15.889 32.109C14.498 30.718 14.498 28.479 14.498 24Z" stroke="#176FEB" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M14.498 26.5H15.037C15.509 26.5 15.745 26.5 15.951 26.401C16.156 26.303 16.303 26.118 16.598 25.749L17.998 24L19.498 26.5L20.998 23L23.498 28L26.998 21L28.998 24.5L30.498 23L31.943 25.168C32.195 25.546 32.321 25.735 32.505 25.849C32.5417 25.8717 32.5797 25.892 32.619 25.91C32.817 26 33.044 26 33.498 26" stroke="#176FEB" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M26.998 14.5V17.5M26.998 33.5V26.5" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.998 22C27.5503 22 27.998 21.5523 27.998 21C27.998 20.4477 27.5503 20 26.998 20C26.4458 20 25.998 20.4477 25.998 21C25.998 21.5523 26.4458 22 26.998 22Z" stroke="#176FEB" stroke-width="1.5" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitAllTransactionsTitle,
          description: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitAllTransactionsDescription,
        ),
        16.verticalSpace,
        _BenefitCard(
          icon:
              '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M20.498 22.5H27.498M20.498 26H27.498M23.998 33C28.9686 33 32.998 28.9706 32.998 24C32.998 19.0294 28.9686 15 23.998 15C19.0275 15 14.998 19.0294 14.998 24C14.998 25.1971 15.2318 26.3397 15.6561 27.3845C15.7373 27.5845 15.7779 27.6845 15.796 27.7653C15.8138 27.8443 15.8202 27.9028 15.8203 27.9839C15.8203 28.0667 15.8052 28.1569 15.7752 28.3374L15.1822 31.8952C15.1201 32.2678 15.089 32.4541 15.1468 32.5888C15.1974 32.7067 15.2913 32.8007 15.4092 32.8512C15.5439 32.909 15.7302 32.878 16.1028 32.8159L19.6607 32.2229C19.8411 32.1928 19.9314 32.1778 20.0142 32.1778C20.0952 32.1778 20.1537 32.1843 20.2328 32.202C20.3136 32.2201 20.4136 32.2607 20.6135 32.3419C21.6584 32.7663 22.8009 33 23.998 33Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          title: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitBuiltInCommunicationTitle,
          description: AppLocalizations.of(
            context,
          ).propertyNotSupportedBenefitBuiltInCommunicationDescription,
        ),
      ],
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final String icon;
  final String title;
  final String description;

  const _BenefitCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.string(icon),
        8.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
              4.verticalSpace,
              Text(
                description,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor,
                ).copyWith(height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JoinRevunSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: AppLocalizations.of(
                context,
              ).propertyNotSupportedJoinSectionJoin,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              children: [
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).propertyNotSupportedJoinSectionRevun,
                  style: AppTextStyleSU.semiBold18(AppColors.newPrimaryColor),
                ),
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).propertyNotSupportedJoinSectionToManage,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
              ],
            ),
          ),
          10.verticalSpace,
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular14(
                AppColors.subTextColor,
              ).copyWith(height: 1.3),
              children: [
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).propertyNotSupportedJoinSectionAgentsCanJoin,
                  style: AppTextStyleSU.semiBold14(
                    AppColors.subTextColor,
                  ).copyWith(height: 1.3),
                ),
                TextSpan(
                  text: AppLocalizations.of(
                    context,
                  ).propertyNotSupportedJoinSectionCompleteDigitally,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
