import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/profile/login_first.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:revun/common_widget/roommate_loading_dialog.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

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
              builder:
                  (context) => LoginToContinue(
                    title: AppLocalizations.of(context).roommateLoginTitle,
                  ),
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
                AppLocalizations.of(context).findRoommateTitle,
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
