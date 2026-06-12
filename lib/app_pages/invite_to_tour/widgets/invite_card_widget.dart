import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class InviteCardWidget extends StatelessWidget {
  final String eventTitle;
  final String tourType;
  final String address;
  final String date;
  final String time;
  final String? eventImageUrl;
  final VoidCallback? onCancelInvite;

  const InviteCardWidget({
    super.key,
    required this.eventTitle,
    required this.tourType,
    required this.address,
    required this.date,
    required this.time,
    this.eventImageUrl,
    this.onCancelInvite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 296.w),
      decoration: BoxDecoration(
        color: AppColors.dividerColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildEventImage(),
          _buildEventDetails(),
          _buildCancelButton(context),
          8.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildEventImage() {
    return Padding(
      padding: EdgeInsets.all(8.w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          children: [
            Container(
              height: 180.h,
              width: double.infinity,
              color: AppColors.selectedBGColor,
              child: Image.asset(
                "assets/images/house-investments-elements-assortment.png",
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 42.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.3),
                ),
                child: Center(
                  child: Text(
                    eventTitle,
                    style: AppTextStyleSU.bold16(Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventDetails() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Column(
        children: [
          _buildDetailRow(_userIconSvg, tourType),
          12.verticalSpace,
          _buildDetailRow(_locationIconSvg, address),
          12.verticalSpace,
          _buildDetailRow(_calendarIconSvg, date),
          12.verticalSpace,
          _buildDetailRow(_clockIconSvg, time),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String svgIcon, String text) {
    return Row(
      children: [
        SvgPicture.string(svgIcon, height: 18.h, width: 18.w),
        8.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: SizedBox(
        width: double.infinity,
        height: 36.h,
        child: OutlinedButton(
          onPressed: onCancelInvite,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: AppColors.primaryColor, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Text(
            AppLocalizations.of(context).inviteToTourCancelInvite,
            style: AppTextStyleSU.bold16(AppColors.primaryColor),
          ),
        ),
      ),
    );
  }

  static const _userIconSvg =
      '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 15.75c0-1.532 0-2.298-.353-2.886a2.25 2.25 0 0 0-.761-.761C13.298 11.75 12.532 11.75 11 11.75H7c-1.532 0-2.298 0-2.886.353a2.25 2.25 0 0 0-.761.761C3 13.452 3 14.218 3 15.75M12.25 5.5a3.25 3.25 0 1 1-6.5 0 3.25 3.25 0 0 1 6.5 0z" stroke="#001D3D" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const _locationIconSvg =
      '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 9.75a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z" stroke="#001D3D" stroke-width="1.2"/>
<path d="M9 16.5s5.25-4.222 5.25-8.625a5.25 5.25 0 0 0-10.5 0C3.75 12.278 9 16.5 9 16.5z" stroke="#001D3D" stroke-width="1.2"/>
</svg>''';

  static const _calendarIconSvg =
      '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.75 1.5v3M5.25 1.5v3M1.5 7.5h15M3 3h12a1.5 1.5 0 0 1 1.5 1.5v10.5a1.5 1.5 0 0 1-1.5 1.5H3a1.5 1.5 0 0 1-1.5-1.5V4.5A1.5 1.5 0 0 1 3 3z" stroke="#001D3D" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/>
<circle cx="5.25" cy="10.5" r="0.75" fill="#001D3D"/>
<circle cx="9" cy="10.5" r="0.75" fill="#001D3D"/>
<circle cx="12.75" cy="10.5" r="0.75" fill="#001D3D"/>
</svg>''';

  static const _clockIconSvg =
      '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 6v3l2 1m5-1a7 7 0 1 1-14 0 7 7 0 0 1 14 0z" stroke="#001D3D" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}
