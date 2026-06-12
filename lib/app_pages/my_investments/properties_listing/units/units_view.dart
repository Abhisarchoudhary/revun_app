import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/multi_status_request_indicator.dart';
import 'package:revun/app_pages/my_investments/properties_listing/units/unit_detail_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class UnitsView extends StatefulWidget {
  const UnitsView({super.key});

  @override
  State<UnitsView> createState() => _UnitsViewState();
}

class _UnitsViewState extends State<UnitsView> {
  int totalUnits = 19;
  int occupiedUnits = 16;
  int vacantUnits = 3;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {},
            child: Row(
              children: [
                Row(
                  children: [
                    SvgPicture.string(
                      '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 19.9815V23.3281C8 27.7281 8 29.9281 9.36667 31.2948C10.7333 32.6615 12.9333 32.6615 17.3333 32.6615H22.6667C27.0667 32.6615 29.2667 32.6615 30.6333 31.2948C32 29.9281 32 27.7281 32 23.3281V19.9815C32 17.7388 32 16.6188 31.5253 15.6481C31.0507 14.6775 30.1653 13.9895 28.3973 12.6135L25.7307 10.5401C22.9773 8.39879 21.6 7.32812 20 7.32812C18.4 7.32812 17.0227 8.39879 14.2693 10.5401L11.6027 12.6135C9.83333 13.9895 8.94933 14.6775 8.47467 15.6481C8 16.6188 8 17.7388 8 19.9815Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.6654 23.9948C22.6654 23.2875 22.3844 22.6093 21.8843 22.1092C21.3842 21.6091 20.7059 21.3281 19.9987 21.3281C19.2915 21.3281 18.6132 21.6091 18.1131 22.1092C17.613 22.6093 17.332 23.2875 17.332 23.9948C17.332 24.702 17.613 25.3803 18.1131 25.8804C18.6132 26.3805 19.2915 26.6615 19.9987 26.6615C20.7059 26.6615 21.3842 26.3805 21.8843 25.8804C22.3844 25.3803 22.6654 24.702 22.6654 23.9948Z" stroke="#001D3D" stroke-width="2" stroke-linejoin="round"/>
</svg>
''',
                    ),
                    8.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).unitsTitle,
                      style: AppTextStyleSU.regular20(AppColors.primaryText),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  "$totalUnits",
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
                12.horizontalSpace,
                Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ),
          16.verticalSpace,
          _graphAndStats(),
          24.verticalSpace,
          _buildHorizontalUnitsList(),
        ],
      ),
    );
  }

  Widget _graphAndStats() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(
        width: 160.w,
        height: 160.h,
        child: MultiStatusRequestIndicator(
          data: [
            MultiStatusData(
              value: occupiedUnits.toDouble(),
              color: AppColors.blueSegment,
            ),
            MultiStatusData(
              value: vacantUnits.toDouble(),
              color: AppColors.subTextColor,
            ),
          ],
          labelValue: RichText(
            text: TextSpan(
              text: totalUnits.toInt().toString(),
              style: AppTextStyleSU.semiBold28(AppColors.primaryText),
              children: [
                TextSpan(
                  text: "%",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
              ],
            ),
          ),
          label: AppLocalizations.of(context).unitsOccupied,
        ),
      ),
      16.horizontalSpace,
      // Property Type Counts
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildPropertyTypeChip(
              AppLocalizations.of(context).unitsOccupied,
              occupiedUnits,
              isSelected: false,
              bgColor: AppColors.blueSegment,
            ),
            12.verticalSpace,
            _buildPropertyTypeChip(
              AppLocalizations.of(context).unitsVacant,
              vacantUnits,
              bgColor: AppColors.subTextColor,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildPropertyTypeChip(
    String label,
    int count, {
    bool isSelected = false,
    required Color bgColor,
  }) => Container(
    width: 169.w,
    height: 40.h,
    padding: EdgeInsets.fromLTRB(12, 4, 4, 4),
    decoration: BoxDecoration(
      color: isSelected ? AppColors.primaryColor : Colors.transparent,
      borderRadius: BorderRadius.circular(8.r),
      border: Border.all(
        color: isSelected ? AppColors.primaryColor : AppColors.fieldBorderColor,
        width: 1.5.w,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyleSU.regular18(
            isSelected ? Colors.white : AppColors.subTextColor,
          ),
        ),
        Spacer(),
        Container(
          width: 40.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            count > 9 ? "$count" : "0$count",
            style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
          ),
        ),
      ],
    ),
  );

  Widget _buildHorizontalUnitsList() {
    final List<Map<String, String>> units = [
      {"img": ImagePath.aboveGround, "title": "Unit 704"},
      {"img": ImagePath.basement, "title": "Unit 705"},
      {"img": ImagePath.coachHome, "title": "Unit 654"},
      {"img": ImagePath.fourPlexUnit, "title": "Unit 701"},
    ];

    return SizedBox(
      height: 216.h, // height of each card to match Figma
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: units.length,
        separatorBuilder: (_, __) => 12.horizontalSpace,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Navigator.of(context).push(UnitDetailView.route());
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                width: 300.w, // Figma width
                height: 216.h, // Figma height
                child: Stack(
                  children: [
                    // Background image with left: -4px shift
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: 300.w,
                        height: 216.h,
                        child: Image.asset(
                          units[index]["img"]!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // Bottom blur bar
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(16.r),
                          bottomRight: Radius.circular(16.r),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                          child: Container(
                            height: 40.h,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            color: const Color(0x4D001D3D),
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SvgPicture.string(
                                  '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2 7.99854V9.67188C2 11.8719 2 12.9719 2.68333 13.6552C3.36667 14.3385 4.46667 14.3385 6.66667 14.3385H9.33333C11.5333 14.3385 12.6333 14.3385 13.3167 13.6552C14 12.9719 14 11.8719 14 9.67188V7.99854C14 6.87721 14 6.31721 13.7627 5.83187C13.5253 5.34654 13.0827 5.00254 12.1987 4.31454L10.8653 3.27787C9.48867 2.20721 8.8 1.67188 8 1.67188C7.2 1.67188 6.51133 2.20721 5.13467 3.27787L3.80133 4.31454C2.91667 5.00254 2.47467 5.34654 2.23733 5.83187C2 6.31721 2 6.87721 2 7.99854Z" stroke="white" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33464 10.0052C9.33464 9.65159 9.19416 9.31245 8.94411 9.0624C8.69406 8.81235 8.35492 8.67188 8.0013 8.67188C7.64768 8.67188 7.30854 8.81235 7.05849 9.0624C6.80844 9.31245 6.66797 9.65159 6.66797 10.0052C6.66797 10.3588 6.80844 10.698 7.05849 10.948C7.30854 11.1981 7.64768 11.3385 8.0013 11.3385C8.35492 11.3385 8.69406 11.1981 8.94411 10.948C9.19416 10.698 9.33464 10.3588 9.33464 10.0052Z" stroke="white" stroke-linejoin="round"/>
</svg>
''',
                                ),
                                4.horizontalSpace,
                                Text(
                                  units[index]["title"]!,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
