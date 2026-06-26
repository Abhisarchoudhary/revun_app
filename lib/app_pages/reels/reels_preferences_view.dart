import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Reels filter / "Manage preferences" screen (Figma 514-8744). Opened from the
/// filter icon on the reels feed. Tunes which reels the feed surfaces.
class ReelsPreferencesView extends StatefulWidget {
  const ReelsPreferencesView({super.key});

  @override
  State<ReelsPreferencesView> createState() => _ReelsPreferencesViewState();
}

class _ReelsPreferencesViewState extends State<ReelsPreferencesView> {
  // Toggle state, keyed by preference. Defaults on (matches the design).
  static const Map<String, bool> _defaults = {
    'propertyTours': true,
    'investmentRoi': true,
    'maintenanceDiy': true,
    'neighborhoodGuides': true,
    'followMyCity': true,
    'radiusSlider': true,
  };

  late final Map<String, bool> _values = Map<String, bool>.from(_defaults);

  void _reset() => setState(
    () =>
        _values
          ..clear()
          ..addAll(_defaults),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CommonAppbar(title: "Manage preferences"),
      body: ListView(
        padding: EdgeInsets.only(bottom: 42.h),
        children: [
          _sectionTitle("Primary"),
          _toggleRow(
            'propertyTours',
            "Property Tours",
            "New listings, walk-throughs.",
          ),
          _toggleRow(
            'investmentRoi',
            "Investment & ROI",
            "Market trends, property valuation tips.",
          ),
          _toggleRow(
            'maintenanceDiy',
            "Maintenance & DIY",
            "How-to videos for repairs.",
          ),
          _toggleRow(
            'neighborhoodGuides',
            "Neighborhood Guides",
            "Local amenities, school zones, city life.",
          ),
          _sectionTitle("Location"),
          _toggleRow(
            'followMyCity',
            "Follow My City",
            "Show reels only from my current city (e.g., Toronto, GTA).",
          ),
          _toggleRow(
            'radiusSlider',
            "Radius Slider",
            "Show reels only from my current city (e.g., Toronto, GTA).",
          ),
          _sectionTitle("Properties"),
          _arrowRow("Type", onTap: () {}),
          _arrowRow("Price Range", onTap: () {}),
          16.verticalSpace,
          _resetRow(),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
      ),
    );
  }

  Widget _toggleRow(String key, String title, String description) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Row(
        children: [
          Expanded(child: _titleAndDescription(title, description)),
          16.horizontalSpace,
          _toggle(
            _values[key] ?? false,
            () => setState(() => _values[key] = !(_values[key] ?? false)),
          ),
        ],
      ),
    );
  }

  /// Pill toggle matching the rental-preferences "Furnished" switch
  /// (see furnished_section_widget.dart).
  Widget _toggle(bool value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50.w,
        height: 30.h,
        decoration: BoxDecoration(
          color: value ? const Color(0xFFD6E5FB) : AppColors.disableButtonColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              left: value ? 14.w : -5.w,
              top: 3.h,
              child: Container(
                width: 40.w,
                height: 24.h,
                decoration: BoxDecoration(
                  color: value ? AppColors.blueSegment : Colors.white,
                  shape: BoxShape.circle,
                ),
                child:
                    value
                        ? Center(
                          child: Icon(
                            Icons.check,
                            color: AppColors.textWhiteColor,
                            size: 16,
                          ),
                        )
                        : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _arrowRow(String title, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ),
            16.horizontalSpace,
            Icon(
              Icons.chevron_right,
              size: 22.sp,
              color: AppColors.primaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleAndDescription(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyleSU.regular18(AppColors.primaryText)),
        8.verticalSpace,
        Text(
          description,
          style: AppTextStyleSU.regular14(
            AppColors.secondaryText,
          ).copyWith(height: 1.2),
        ),
      ],
    );
  }

  Widget _resetRow() {
    return InkWell(
      onTap: _reset,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.refresh, size: 20.sp, color: AppColors.secondaryText),
            8.horizontalSpace,
            Text(
              "Reset",
              style: AppTextStyleSU.regular18(AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}
