import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/app_pages/add_property/pages/work_in_progress/work_in_progress_page.dart';

class ListingSuccessPage extends StatelessWidget {
  const ListingSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Stack(
                alignment: Alignment.center,
                children: [
                   Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 40.w, // Spacer to balance if we had a back button, keeping title centered
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).listingSuccessAppBarTitle,
                    style: AppTextStyleSU.semiBold18(Colors.black),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.zero, // Remove padding to allow edge-to-edge
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    16.verticalSpace,
                    _buildPropertyCard(),
                    24.verticalSpace, 
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        children: [
                          Text(
                            AppLocalizations.of(context).listingSuccessCongratulations,
                            style: AppTextStyleSU.semiBold28(const Color(0xFF001D3D)),
                            textAlign: TextAlign.center,
                          ),
                           10.verticalSpace,
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: AppTextStyleSU.regular18(const Color(0xFF001D3D)).copyWith(
                                fontFamily: 'Helvetica',
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(text: AppLocalizations.of(context).listingSuccessYourPrefix),
                                TextSpan(
                                  text: AppLocalizations.of(context).listingSuccessProperty,
                                  style: AppTextStyleSU.semiBold18(const Color(0xFF001D3D)),
                                ),
                                TextSpan(text: AppLocalizations.of(context).listingSuccessHasBeenListedSuffix),
                              ],
                            ),
                          ),
                          54.verticalSpace,
                          _buildPreferencesTile(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom Button
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: AppCommonButtonContainer(
                text: AppLocalizations.of(context).listingSuccessMyInvestment,
                textColor: Colors.white,
                backgroundColor: const Color(0xFF001D3D),
                borderColor: Colors.transparent, // Border
                onPressed: () {
                   Navigator.push(
                     context,
                     MaterialPageRoute(
                       builder: (context) => WorkInProgressPage(
                         title: AppLocalizations.of(context).listingSuccessMyInvestment,
                         subtitle: AppLocalizations.of(context).listingSuccessInvestmentComingSoon,
                       ),
                     ),
                   );
                },
                height: 56.h,
                borderRadius: BorderRadius.circular(16.r), // Updated to 16.r
              ),
            ),
            //  2.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard() {
    return Container(
      width: double.infinity,
      height: 393.w, // Square aspect ratio based on full width (393px width in Figma)
      decoration: BoxDecoration(
        // borderRadius: BorderRadius.circular(20.r), // Removed radius for edge-to-edge
        image: const DecorationImage(
          image: AssetImage(ImagePath.modernHouse),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRect( // Rect for straight edges
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 3.55, sigmaY: 3.55),
                child: Container(
                  height: 64.h, // Fixed height from CSS
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF001D3D).withOpacity(0.3),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "\$1,650",
                              style: AppTextStyleSU.semiBold18(Colors.white).copyWith(height: 1.0),
                            ),
                            4.verticalSpace,
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                4.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    "Portland St. Mississauga, ON",
                                    style: AppTextStyleSU.regular16(Colors.white).copyWith(height: 1.0),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          _buildIconLabel(ImagePath.bedProp, "2", iconSize: 28),
                          20.horizontalSpace,
                          _buildIconLabel(ImagePath.bathTub, "2", iconSize: 22),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconLabel(String iconPath, String label, {double iconSize = 32}) {
    return Row(
      children: [
        SvgPicture.asset(
          iconPath,
          width: iconSize.w, 
          height: iconSize.w,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
        4.horizontalSpace, // Gap 4px
        Text(
          label,
          style: AppTextStyleSU.regular18(Colors.white).copyWith(height: 1.0),
        ),
      ],
    );
  }

  Widget _buildPreferencesTile() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: GestureDetector(
        onTap: () {
          // Navigate to Tenant Preferences
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Set Tenant Preferences",
                  style: AppTextStyleSU.semiBold18(const Color(0xFF001D3D)),
                ),
              6.verticalSpace, // Tighter spacing
                Text(
                  "For this property to find your exact match!",
                 style: AppTextStyleSU.regular14(const Color(0xFF6A7282)),
                ),
              ],
            ),
            Transform.flip(
              flipX: true,
              child: SvgPicture.asset(
                 ImagePath.backArrowIcon,
                 width: 18.w,
                 height: 18.w,
                 colorFilter: const ColorFilter.mode(Color(0xFF001D3D), BlendMode.srcIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
