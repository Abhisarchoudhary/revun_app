import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class ContactListItem extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String? imageAsset;
  final bool showCheckbox;
  final bool isSelected;
  final VoidCallback? onTap;

  const ContactListItem({
    super.key,
    required this.name,
    this.imageUrl,
    this.imageAsset,
    this.showCheckbox = false,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: isSelected ? AppColors.dividerColor : Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            _buildAvatar(),
            16.horizontalSpace,
            Expanded(
              child: Text(
                name,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ),
            if (showCheckbox) _buildCheckbox(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.selectedBGColor,
      ),
      child: ClipOval(
        child: Image.asset(
          imageAsset ?? ImagePath.person1,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppTextStyleSU.bold16(AppColors.textSecondary),
      ),
    );
  }

  Widget _buildCheckbox() {
    return SvgPicture.string(
      isSelected ? _checkedSvg : _uncheckedSvg,
      height: 24.h,
      width: 24.w,
    );
  }

  static const _checkedSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2" y="2" width="20" height="20" rx="3" fill="#176FEB"/>
<path d="M7 12L10.5 15.5L17 9" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const _uncheckedSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2.75" y="2.75" width="18.5" height="18.5" rx="2.25" stroke="#D1D5DC" stroke-width="1.5"/>
</svg>''';
}

class ContactSectionHeader extends StatelessWidget {
  final String title;

  const ContactSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 20.h, bottom: 8.h),
      child: Text(title, style: AppTextStyleSU.bold16(AppColors.textSecondary)),
    );
  }
}
