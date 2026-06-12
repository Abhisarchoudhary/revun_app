import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:revun/l10n/gen/app_localizations.dart';

import '../../common_widget/app_bar_common.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';

class KnowThePlace extends StatelessWidget {
  const KnowThePlace({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).knowThePlace,
      ),

      body: SingleChildScrollView(
        padding:  EdgeInsets.all(16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context).knowThePlaceDesc, style: AppTextStyleSU.regular16(AppColors.primaryText,).copyWith(height: 1.4)),
          ],
        ),
      ),
    );
  }
}
