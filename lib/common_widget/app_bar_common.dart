import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:revun/l10n/gen/app_localizations.dart';

import '../theme/app_colors.dart';
import '../utils/app_textstyle_su.dart';
import 'app_underline_text.dart';

class AppBarCommon extends StatelessWidget implements PreferredSizeWidget {
  final String assetPath;
  final double iconHeight;
  final String titleText;
  final TextStyle? titleTextStyle;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  const AppBarCommon({
    super.key,
    required this.assetPath,
    required this.iconHeight,
    required this.titleText,
    this.titleTextStyle,
    this.onBack,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AppBar(
        title: Text(titleText, style: titleTextStyle ?? AppTextStyleSU.semiBold16(AppColors.primaryText)),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0.0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Padding(
            padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
            child: SvgPicture.asset(
              assetPath,
              height: 40.h,
              width: 40.w,
            ),
          ),
          onPressed: onBack ?? () => Navigator.pop(context),
        ),
        actions: [
          onSkip != null
              ? TextButton(
                onPressed: onSkip, // <-- define this callback in your widget
                child: AppUnderlinedText(
                  text: AppLocalizations.of(context).commonSkip,
                  style: AppTextStyleSU.regular14(
                    AppColors.primaryColor,
                    isUnderline: true,
                    textHeight: .75
                  ),underlineSpacing: 1,
                  underlineColor: AppColors.primaryColor,
                ),
              )
              : SizedBox(),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
