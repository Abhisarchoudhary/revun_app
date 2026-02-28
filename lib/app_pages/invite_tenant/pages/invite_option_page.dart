import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class InviteOptionPage extends StatefulWidget {
  const InviteOptionPage({super.key});

  @override
  State<InviteOptionPage> createState() => _InviteOptionPageState();
}

class _InviteOptionPageState extends State<InviteOptionPage> {

  bool? findExistingUser;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CommonAppbar(
          title: "Add Occupant",
        ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
              32.verticalSpace,
            RichText(text: TextSpan(
              text: "How would you like to add this ",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              children: [
                TextSpan(
                  text: "occupant",
                  style: AppTextStyleSU.semiBold24(AppColors.blueSegment)
                ),
                TextSpan(
                  text: "?",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText)
                ),
              ],),),
            24.verticalSpace,
            Text("Choose one of the options below to add this person to your application.",style: AppTextStyleSU.regular16(AppColors.secondaryText,textHeight: 22/16).copyWith(letterSpacing: -.2),),
            24.verticalSpace,
            InkWell(
              onTap: () {
                setState(() {
                  findExistingUser = false;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16,vertical: 13),
                decoration: findExistingUser == false ? BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.dividerColor,
                  border: Border.all(color: AppColors.primaryColor,width: 2),
                ) : BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.fieldBorderColor,width: 1.5),
                ),
                child: Row(
                  children: [
                    SvgIcon(assetPath: ImagePath.accountBottomIcon,color: AppColors.primaryColor,),
                    12.horizontalSpace,
                    Text("Invite Occupant to RYPM",style: AppTextStyleSU.regular16(AppColors.primaryText),)
                  ],
                ),
              ),
            ),
            16.verticalSpace,
            InkWell(onTap: () {
              setState(() {
                findExistingUser = true;
              });
            },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16,vertical: 13),
                decoration: findExistingUser == true ? BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.dividerColor,
                  border: Border.all(color: AppColors.primaryColor,width: 2),
                ) : BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.fieldBorderColor,width: 1.5),
                ),
                child: Row(
                  children: [
                    SvgPicture.string('''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.4678 1.48145C11.7708 1.21072 12.2292 1.21072 12.5322 1.48145L14.7246 3.44043C15.1127 3.78704 15.6074 3.9913 16.127 4.02051L19.0615 4.18555C19.4672 4.20835 19.7916 4.53281 19.8145 4.93848L19.9795 7.87305C20.0087 8.3926 20.213 8.88727 20.5596 9.27539L22.5186 11.4678C22.7893 11.7708 22.7893 12.2292 22.5186 12.5322L20.5596 14.7246C20.213 15.1127 20.0087 15.6074 19.9795 16.127L19.8145 19.0615C19.7916 19.4672 19.4672 19.7916 19.0615 19.8145L16.127 19.9795C15.6074 20.0087 15.1127 20.213 14.7246 20.5596L12.5322 22.5186C12.2292 22.7893 11.7708 22.7893 11.4678 22.5186L9.27539 20.5596C8.88727 20.213 8.3926 20.0087 7.87305 19.9795L4.93848 19.8145C4.53281 19.7916 4.20835 19.4672 4.18555 19.0615L4.02051 16.127C3.9913 15.6074 3.78704 15.1127 3.44043 14.7246L1.48145 12.5322C1.21072 12.2292 1.21072 11.7708 1.48145 11.4678L3.44043 9.27539C3.78704 8.88727 3.9913 8.3926 4.02051 7.87305L4.18555 4.93848C4.20835 4.53281 4.53281 4.20835 4.93848 4.18555L7.87305 4.02051C8.3926 3.9913 8.88727 3.78704 9.27539 3.44043L11.4678 1.48145Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M8.52734 12.2344L11.0273 14.7344L16.0273 9.73438" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',color: AppColors.primaryColor,),
                    12.horizontalSpace,
                    Text("Find Existing User",style: AppTextStyleSU.regular16(AppColors.primaryText),)
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 42),
        child: AppCommonButton(
          isDisabled: findExistingUser == null,
          text: "Continue", onPressed: () {
            if(findExistingUser == false) {
              NavigationService.navigateTo(AppRoutes.addOccupantsView);
            } else {
              NavigationService.navigateTo(AppRoutes.addExistingView);
            }
        },),
      ),
    );
  }
}
