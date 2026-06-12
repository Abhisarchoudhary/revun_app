import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class FeaturesListTileWidget extends StatelessWidget {
  final String title, subTitle, iconPath;
  final Widget? trailing;
  const FeaturesListTileWidget({super.key,required this.title,required this.subTitle,required this.iconPath, this.trailing});

  @override
  Widget build(BuildContext context) {
    if(subTitle != "false" && subTitle != "") {
      return ListTile(
      minTileHeight: 40.h,
      leading: Container(
        height: 40.h,
        width: 40.w,
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          // color: AppColors.backButtonBGColor,
          shape: BoxShape.circle,
        ),
        child: SvgPicture.asset(
            iconPath, height: 32.h, width: 33.w, fit: BoxFit.fill),
      ),
      title: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Text(
          title,
          style: AppTextStyleSU.regular18(AppColors.primaryText),
        ),
      ),
      subtitle: Text(
        subTitle == "true" ? AppLocalizations.of(context).propertyDetailsInclude : subTitle,
        // subTitle,
        style: AppTextStyleSU.regular16(AppColors.subTextColor),
      ),
      trailing: trailing,
    );
    } else {
      return Container();
    }
  }
}
