import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/my_investments/tours/tours_item.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class ToursListView extends StatelessWidget {
  final List<Tour> tours;
  final bool showAppBar;
  const ToursListView(this.tours, this.showAppBar, {super.key});

  @override
  Widget build(BuildContext context) {
    return tours.isEmpty
        ? Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: _noToursView(),
        )
        : Expanded(
          child: ListView.separated(
            shrinkWrap: true,
            primary: true,
            itemCount: tours.length,
            separatorBuilder: (context, index) => 24.verticalSpace,
            padding: EdgeInsets.only(bottom: showAppBar ? 24.h : 90.h),
            itemBuilder: (context, index) {
              return ToursItem(
                key: PageStorageKey(index),
                tour: tours[index],
                onTap: () {
                  //open tour details
                },
              );
            },
          ),
        );
  }

  Widget _noToursView() => Column(
    children: [
      Text(
        "No tour request yet",
        style: AppTextStyleSU.semiBold18(AppColors.secondaryText),
      ),
      24.verticalSpace,
      _findRightTenant(),
    ],
  );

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
