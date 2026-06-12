import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class SelectPropertyForWorkScreen extends StatelessWidget {
  const SelectPropertyForWorkScreen({super.key});

  static Route route() => MaterialPageRoute(
    builder: (_) => const SelectPropertyForWorkScreen(),
    settings: const RouteSettings(name: '/select_property_for_work'),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 0, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: Text.rich(
                          TextSpan(
                            text: AppLocalizations.of(
                              context,
                            ).selectPropertyForWorkPrefix,
                            style: AppTextStyleSU.semiBold24(
                              AppColors.primaryText,
                            ),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).selectPropertyForWorkHighlight,
                                style: AppTextStyleSU.semiBold24(
                                  const Color(0xFF176FEB),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _buildPropertyGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: SizedBox(
                width: 48.w,
                height: 48.w,
                child: const Center(
                  child: Icon(Icons.arrow_back_ios_new, size: 20),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors.dividerColor,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                children: [
                  SvgPicture.string(
                    '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 17L11.6667 11.6667M1 7.22222C1 8.03934 1.16094 8.84845 1.47364 9.60336C1.78633 10.3583 2.24466 11.0442 2.82245 11.622C3.40023 12.1998 4.08617 12.6581 4.84108 12.9708C5.596 13.2835 6.40511 13.4444 7.22222 13.4444C8.03934 13.4444 8.84845 13.2835 9.60336 12.9708C10.3583 12.6581 11.0442 12.1998 11.622 11.622C12.1998 11.0442 12.6581 10.3583 12.9708 9.60336C13.2835 8.84845 13.4444 8.03934 13.4444 7.22222C13.4444 6.40511 13.2835 5.596 12.9708 4.84108C12.6581 4.08617 12.1998 3.40023 11.622 2.82245C11.0442 2.24466 10.3583 1.78633 9.60336 1.47364C8.84845 1.16094 8.03934 1 7.22222 1C6.40511 1 5.596 1.16094 4.84108 1.47364C4.08617 1.78633 3.40023 2.24466 2.82245 2.82245C2.24466 3.40023 1.78633 4.08617 1.47364 4.84108C1.16094 5.596 1 6.40511 1 7.22222Z" stroke="#6E7787" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  ),
                  8.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).selectPropertySearchHint,
                    style: AppTextStyleSU.regular16(
                      AppColors.activeBorderColor,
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

  Widget _buildPropertyGrid() {
    // Placeholder property data
    final properties = [
      _PropertyData(
        address: '422 Cherry Street, Toronto, ON M5A 4T3, Canada',
        tag: 'My stays',
        imagePath: ImagePath.modernHouse,
      ),
      _PropertyData(
        address: '422 Cherry Street, Toronto, ON M5A 4T3, Canada',
        tag: 'My stays',
        imagePath: ImagePath.detachedHouse,
      ),
      _PropertyData(
        address: '422 Cherry Street, Toronto, ON M5A 4T3, Canada',
        tag: 'My stays',
        imagePath: ImagePath.semiDetachedHouse,
      ),
      _PropertyData(
        address: '422 Cherry Street, Toronto, ON M5A 4T3, Canada',
        tag: 'My Investments',
        imagePath: ImagePath.townHouse,
      ),
      _PropertyData(
        address: '422 Cherry Street, Toronto, ON M5A 4T3, Canada',
        tag: 'My Investments',
        imagePath: ImagePath.fullHouse,
      ),
    ];

    return Wrap(
      spacing: 5.w,
      runSpacing: 5.h,
      children: properties.map((p) => _PropertyCard(property: p)).toList(),
    );
  }
}

class _PropertyData {
  final String address;
  final String tag;
  final String imagePath;

  const _PropertyData({
    required this.address,
    required this.tag,
    required this.imagePath,
  });
}

class _PropertyCard extends StatelessWidget {
  final _PropertyData property;

  const _PropertyCard({required this.property});

  @override
  Widget build(BuildContext context) {
    final cardSize = (MediaQuery.of(context).size.width - 5) / 2;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MaintenanceIssueDetailsScreen(),
          ),
        );
      },
      child: SizedBox(
        width: cardSize,
        height: cardSize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(property.imagePath, fit: BoxFit.cover),
            // Tag at top-left
            Positioned(
              top: 8.h,
              left: 8.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryText.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16.w,
                          color: Colors.white,
                        ),
                        2.horizontalSpace,
                        Text(
                          property.tag,
                          style: AppTextStyleSU.regular12(Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Address bar at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3.55, sigmaY: 3.55),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    color: AppColors.primaryText.withValues(alpha: 0.3),
                    child: Text(
                      property.address,
                      style: AppTextStyleSU.regular12(Colors.white),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
