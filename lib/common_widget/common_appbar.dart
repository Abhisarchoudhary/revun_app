import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class CommonAppbar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final String? title;
  final Widget? titleWidget;
  final Color backgroundColor;
  final List<Widget>? actions;
  final Widget? leading;
  final VoidCallback? onBackPressed;
  final double? fontSize;

  const CommonAppbar({
    super.key,
    this.onMenuPressed,
    this.title,
    this.titleWidget,
    this.backgroundColor = Colors.white,
    this.actions,
    this.leading,
    this.onBackPressed,
    this.fontSize,
  }) : assert(
         title != null || titleWidget != null,
         'Either title or titleWidget must be provided',
       );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      scrolledUnderElevation: 0,
      actionsPadding: EdgeInsets.only(left: 16),
      leading:
          leading ??
          IconButton(
            icon: Padding(
              padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
              child: SvgPicture.asset(
                ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
            onPressed: onBackPressed ?? () => Navigator.pop(context),
          ),
      title:
          titleWidget ??
          Text(title!, style: AppTextStyleSU.semiBold16(AppColors.primaryText)),
      centerTitle: true,
      actions: actions,
    );
  }
}
