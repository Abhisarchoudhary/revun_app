import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class OwnerPropertiesPage extends StatelessWidget {
  const OwnerPropertiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).ownerPropertiesTitle,
      ),
      body: ListView.separated(
        shrinkWrap: true,
          itemCount: 20,
          padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 24.h),
          itemBuilder: (context, index) {
        return Container(
          height: 128.h,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.fieldBorderColor),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              InkWell(onTap: () => NavigationService.navigateTo(AppRoutes.propertyDetailsView),child: ClipRRect(borderRadius: BorderRadiusGeometry.circular(8),child: Image.asset(tempImage[getRandomBedUpTo3()],height: 112.h,width: 138.w,fit: BoxFit.cover,))),
              15.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    8.verticalSpace,
                    Row(
                      children: [
                        Text('\$1,650',style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
                        Spacer(),
                        SvgIcon(
                          assetPath: ImagePath.newBedIcon,
                          color: AppColors.primaryColor,
                          height: 24.h,
                          width: 24.w,
                        ),
                        3.horizontalSpace,
                        Text(
                          "2",
                          style: AppTextStyleSU.regular14(AppColors.primaryColor),
                        ),
                        12.horizontalSpace,
                        SvgIcon(
                          assetPath: ImagePath.newBathIcon,
                          color: AppColors.primaryColor,
                          height: 24.h,
                          width: 24.w,
                        ),
                        3.horizontalSpace,
                        Text(
                          "2",
                          style: AppTextStyleSU.regular14(AppColors.primaryColor),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.mapOutlinePinIcon,
                          color: AppColors.primaryColor,
                          height: 16.h,
                          width: 16.w,
                        ),
                        2.horizontalSpace,
                        Text('Anywhere St, Toronto',style: AppTextStyleSU.regular16(AppColors.primaryText),),
                      ],
                    ),
                    14.verticalSpace,
                    AppCommonTextButton(
                      width: double.infinity,
                      height: 32.h,
                      padding: EdgeInsets.symmetric(vertical: 6.h,horizontal: 34.w),
                      text: "", onPressed: () {
                        NavigationService.navigateTo(AppRoutes.propertyDetailsView);
                    },
                      fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                      child: Row(
                      children: [
                          Text(AppLocalizations.of(context).propertyViewDetails, style: AppTextStyleSU.semiBold16(AppColors.primaryText),),
                          14.horizontalSpace,
                          SvgIcon(assetPath: ImagePath.rightArrow,height: 11.h,width: 5.w,),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              8.horizontalSpace,
            ],
          ),
        );
      }, separatorBuilder: (context, index) => 12.verticalSpace,),
    );
  }
}
