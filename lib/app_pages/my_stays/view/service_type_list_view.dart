import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class ServiceTypeListView extends StatelessWidget {
  const ServiceTypeListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).myStaysService),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(AppLocalizations.of(context).myStaysSelectServiceType,style: AppTextStyleSU.semiBold24(AppColors.primaryText),),
            16.verticalSpace,
            Expanded(child: GridView.builder(
              itemCount: serviceList[0]['serviceList'].length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,mainAxisSpacing: 15,crossAxisSpacing: 15,mainAxisExtent: 124.h), itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Image.asset(ImagePath.serviceImage,height: 160.h,fit: BoxFit.cover,),
                    Container(
                      height: 160.h,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25), // WCAG friendly
                      ),
                    ),
                    ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15,sigmaY: 15),
                        child: Container(
                          height: 24.h,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(.16)
                          ),
                          child: Text(serviceList[0]['serviceList'][index]['title'],style: AppTextStyleSU.regular14(AppColors.textWhiteColor),),
                        ),
                      ),
                    )
                  ],
                ),
              );
            },))
          ],
        ),
      ),
    );
  }
}
