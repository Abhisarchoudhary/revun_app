import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class UserHorizontalListviewWidget extends StatelessWidget {
  const UserHorizontalListviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: 10,
      separatorBuilder: (context, index) => 8.horizontalSpace,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Container(
              height: 59.h,
              width: 60.w,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.r)
              ),
              child: Image.asset(ImagePath.profileImage1,fit: BoxFit.fill),
            ),
            8.verticalSpace,
            Text("John D.",style: AppTextStyleSU.regular12(AppColors.primaryText),)
            // ClipRRect(
            //   child: Image.asset(ImagePath.profileImage1,fit: BoxFit.fill,),
            // )
          ],
        );
      },);
  }
}
