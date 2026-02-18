import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              24.verticalSpace,
              Text(
                "No offers yet",
                style: AppTextStyleSU.semiBold18(AppColors.lightText),
              ),
              24.verticalSpace,
              _findRightTenant(),
              24.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _findRightTenant() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE8F6FF).withValues(alpha: 0.4),
            Color(0xFF809DE5).withValues(alpha: 0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(
                    "No offers yet?\nLet us find the right tenant",
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryText,
                    ).copyWith(height: 1.1),
                  ),
                  12.verticalSpace,
                  Text(
                    "• Professional photos & video\n"
                    "• Market to the MLS and more\n"
                    "• We conduct the tours\n"
                    "• We screen the tenant\n"
                    "• White glove move-in support",
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.375),
                  ),
                  16.verticalSpace,
                ],
              ),
              const Spacer(),
              SvgPicture.asset(
                "assets/svg_icons/no_offer_couple.svg",
                height: 80,
                width: 80,
              ),
            ],
          ),
          Text(
            "Pay only after the tenant moves in",
            style: AppTextStyleSU.semiBold16(
              AppColors.subTextColor,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
          16.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: Text(
                  "Learn more",
                  style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.textWhiteColor,
                  ),
                  child: Text(
                    "Hire Us!",
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
