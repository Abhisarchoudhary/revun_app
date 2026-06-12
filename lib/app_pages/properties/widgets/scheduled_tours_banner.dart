import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class SimilarListingsNearbyBanner extends StatelessWidget {
  final List<Tour> tours;
  final VoidCallback? onClearFilter;

  const SimilarListingsNearbyBanner({
    super.key,
    required this.tours,
    this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final upcomingTours =
        tours.where((t) {
          final status = t.propertyScheduleStatus;
          return status == PropertyScheduleStatus.pending ||
              status == PropertyScheduleStatus.confirmed;
        }).toList();

    if (upcomingTours.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      width: getScreenWidth() - 32,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 9.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).scheduledToursBannerScheduleMore,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).scheduledToursBannerToursSuffix,
                    style: AppTextStyleSU.semiBold20(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            4.verticalSpace,
            Text(
              AppLocalizations.of(context).scheduledToursBannerSimilarListings,
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
            10.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      children: [
                        _FilterChip(
                          label: AppLocalizations.of(context).scheduledToursBannerNearby,
                        ),
                        8.horizontalSpace,
                        _FilterChip(
                          label: AppLocalizations.of(context).scheduledToursBannerTwoBed,
                        ),
                        8.horizontalSpace,
                        _FilterChip(
                          label: AppLocalizations.of(context).scheduledToursBannerTwoBath,
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onClearFilter,
                  child: Container(
                    width: 84.w,
                    height: 40.h,
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFFBEC2CC),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context).scheduledToursBannerClearAll,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;

  const _FilterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32.h,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: AppTextStyleSU.regular14(const Color(0xFF0C3A7B)),
      ),
    );
  }
}
