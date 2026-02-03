import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/svg_icon.dart';

class FeatureRow extends StatelessWidget {
  final String title1;
  final String value1;
  final String title2;
  final String value2;
  final String iconPath;
  final String iconPath2;

  const FeatureRow({
    super.key,
    required this.title1,
    required this.value1,
    required this.title2,
    required this.value2,
    required this.iconPath,
    required this.iconPath2,
  });

  @override
  Widget build(BuildContext context) {
  return  Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 5,
          child: FeatureTile(title: title1, value: value1, iconPath: iconPath,isPropertyDetails: true),
        ),
        4.horizontalSpace,
        Flexible(
          flex: 6,
          child: FeatureTile(title: title2, value: value2, iconPath: iconPath2,isPropertyDetails: true),
        ),
      ],
    );
  }
}

class FeatureRowDetailed extends StatelessWidget {
  final String title1;
  final String value1;
  final String title2;
  final String value2;
  final String iconPath;
  final String iconPath2;

  const FeatureRowDetailed({
    super.key,
    required this.title1,
    required this.value1,
    required this.title2,
    required this.value2,
    required this.iconPath,
    required this.iconPath2,
  });

  @override
  Widget build(BuildContext context) {
    return  Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          // flex: 8,
          child: FeatureTile(title: title1, value: value1, iconPath: iconPath,isPropertyDetails: false),
        ),
        // 4.horizontalSpace,
        Expanded(
          // flex:12 ,
          child: FeatureTile(title: title2, value: value2, iconPath: iconPath2,isPropertyDetails: false),
        ),
      ],
    );
  }
}

class FeatureTile extends StatelessWidget {
  final String title;
  final String value;
  final String iconPath;
  final bool isPropertyDetails;

  const FeatureTile({
    super.key,
    required this.title,
    required this.value,
    required this.iconPath,
    required this.isPropertyDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgIcon(assetPath: iconPath, height: 24.h,width: 24.w,),

        8.horizontalSpace,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular12(AppColors.primaryText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // 4.verticalSpace,
              Text(
                value,
                style: AppTextStyleSU.regular12(
                  AppColors.lightText,
                ),
                maxLines: isPropertyDetails ? 1 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
