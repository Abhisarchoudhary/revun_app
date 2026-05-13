import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_investments/offers/offers_list_view.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/models/offer/offer.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class OffersView extends StatefulWidget {
  const OffersView({super.key});

  @override
  State<OffersView> createState() => _OffersViewState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => OffersView(),
      settings: RouteSettings(name: "/offers_view"),
    );
  }
}

class _OffersViewState extends State<OffersView> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);
  final List<Offer> offers = [
    Offer(
      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "19h 59m",
      status: "Pending",
      agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1650,
      property: Property(
        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
        name: "422 Cherry Street, Toronto, ON M5A 4T3",
        address: "422 Cherry Street, Toronto, ON M5A 4T3",
        latitude: "43.6494",
        longitude: "-79.3551",
        thumbnailImage:
            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
    Offer(
      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
      expiresIn: "",
      status: "Declined",
      agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      offerAmount: 1650,
      property: Property(
        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
        name: "422 Cherry Street, Toronto, ON M5A 4T3",
        address: "422 Cherry Street, Toronto, ON M5A 4T3",
        latitude: "43.6494",
        longitude: "-79.3551",
        thumbnailImage:
            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
        city: "Toronto",
        isTaskScheduled: false,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.offersOnboardingSeen,
      pages: _offersOnboardingPages(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CommonAppbar(
          title: "Offers",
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
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: _tabBars(),
            ),
            24.verticalSpace,
            OffersListView(offers),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  List<OnboardingPageData> _offersOnboardingPages() {
    const assetPath = 'assets/tutorial/offers';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Time-Sensitive ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Offers',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Review incoming offers, see key details, and respond before they expire.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Review',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Offers',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Compare rent, move-in dates, and terms side by side to make an informed decision.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Lease Info',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Organized',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'View tenant details, occupants, and documents in one clear place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Decline or ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Counter',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Decline an offer or send a counter with updated rent, terms, or dates.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Counter',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' an Offer',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Adjust rent, move-in date, or conditions and send a counter offer instantly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Flexible ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Signature',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Sign electronically using a secure and legally valid digital signature.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Signing the ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Deal',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Once accepted, all parties can review and sign digitally in one flow.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Review',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Government ID',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Confirm tenant identity with verified government-issued ID.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'ID ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Verification',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'ID details are checked for accuracy and authenticity, matching extraction.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/9.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Review ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Credit Report',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Review the tenant\'s credit score to assess financial reliability.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/10.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Rental ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Protection',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Protect your property, income, and peace of mind with rental protection.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/11.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  Widget _tabBars() {
    final tabs = [" All", " Pending", " Approved", " Declined"];
    final tabValues = [offers.length, 0, 0, 0];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final bool isActive = value == index;

              final String countText =
                  tabValues[index] > 0 ? "  ${tabValues[index]} " : " ";

              final TextSpan span = TextSpan(
                text: tabs[index],
                style:
                    isActive
                        ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                        : AppTextStyleSU.regular16(AppColors.secondaryText),
                children: [
                  if (countText.isNotEmpty)
                    TextSpan(
                      text: countText,
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                ],
              );

              final TextPainter textPainter = TextPainter(
                text: span,
                maxLines: 1,
                textDirection: TextDirection.ltr,
              )..layout();

              final double textWidth = textPainter.width;

              return GestureDetector(
                onTap: () => _selectedIndex.value = index,
                child: Padding(
                  padding: EdgeInsets.only(right: 16.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(text: span),
                      12.verticalSpace,
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 2.h,
                        width: isActive ? textWidth : 0,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
