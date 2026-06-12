import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class SearchResultItem extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final bool isVerified;
  final VoidCallback? onInviteTap;

  const SearchResultItem({
    super.key,
    required this.name,
    this.imageUrl,
    this.isVerified = false,
    this.onInviteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          _buildAvatar(),
          12.horizontalSpace,
          Expanded(
            child: Text(
              name,
              style: AppTextStyleSU.bold16(AppColors.primaryText),
            ),
          ),
          _buildInviteButton(context),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return SizedBox(
      width: 56.w,
      height: 56.h,
      child: Stack(
        children: [
          Container(
            width: 56.w,
            height: 56.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.selectedBGColor,
            ),
            child: ClipOval(
              child: Image.asset(ImagePath.person3, fit: BoxFit.cover),
            ),
          ),
          if (isVerified)
            Positioned(
              bottom: 0,
              right: 0,
              child: SvgPicture.string(
                _verifiedBadgeSvg,
                height: 16.h,
                width: 16.w,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppTextStyleSU.bold20(AppColors.textSecondary),
      ),
    );
  }

  Widget _buildInviteButton(BuildContext context) {
    return GestureDetector(
      onTap: onInviteTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.string(_plusIconSvg, height: 16.h, width: 16.w),
            4.horizontalSpace,
            Text(
              AppLocalizations.of(context).inviteToTourInvite,
              style: AppTextStyleSU.bold16(AppColors.newPrimaryColor),
            ),
          ],
        ),
      ),
    );
  }

  static const _verifiedBadgeSvg =
      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.93 1.412a2.89 2.89 0 0 1 4.14 0l.234.242a2.89 2.89 0 0 0 1.28.746l.327.097a2.89 2.89 0 0 1 2.027 3.313l-.072.332a2.89 2.89 0 0 0 .134 1.474l.122.31a2.89 2.89 0 0 1-1.24 3.617l-.293.173a2.89 2.89 0 0 0-1.077 1.077l-.173.293a2.89 2.89 0 0 1-3.617 1.24l-.31-.122a2.89 2.89 0 0 0-1.474-.134l-.332.072a2.89 2.89 0 0 1-3.313-2.027l-.097-.327a2.89 2.89 0 0 0-.746-1.28l-.242-.234a2.89 2.89 0 0 1 0-4.14l.242-.234a2.89 2.89 0 0 0 .746-1.28l.097-.327A2.89 2.89 0 0 1 5.598 1.34l.332.072z" fill="#176FEB"/>
<path d="M5.5 8.25L7 9.75l3.5-3.5" stroke="white" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const _plusIconSvg =
      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 3.333v9.334M3.333 8h9.334" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}
