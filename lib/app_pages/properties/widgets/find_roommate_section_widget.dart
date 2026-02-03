import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/profile/login_first.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:rypm_app/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:rypm_app/common_widget/roommate_loading_dialog.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class FindRoommateSectionWidget extends StatelessWidget {
  const FindRoommateSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (token == null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginToContinue(title: "Roommates"),
            ),
          );
        } else {
          RoommateLoadingDialogHelper.show(context);
          final cubit = context.read<RoommateProfileCubit>();
          await cubit.fetchRoommatePreferences();
          RoommateLoadingDialogHelper.hide(context);

          if (cubit.state.fetchedPreferences?.isCompleted == true) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RoommateDashboardPage(),
              ),
            );
          } else {
            NavigationService.navigateTo(AppRoutes.findARoommateView);
          }
        }
        // NavigationService.navigateTo(AppRoutes.findARoommateView);
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text("This feature is under development."),
        //     duration: Duration(seconds: 2),
        //   ),
        // );
      },
      child: Container(
        height: 87.h,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.fieldBorderColor),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, 6, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                ImagePath.findRoommate,
                height: 76.h,
                width: 114.w,
                fit: BoxFit.cover,
              ),
              Text(
                "Find a roommates",
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
              Icon(Icons.arrow_forward_ios,size: 16,),
            ],
          ),
        ),
      ),
    );
  }
}
