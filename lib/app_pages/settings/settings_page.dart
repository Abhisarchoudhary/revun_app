import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Settings"),
      body: Column(
        children: [
          _menuItem(
            "Account Details",
            ImagePath.settingsAccountIcon,
            onTap: () {
              NavigationService.navigateTo(AppRoutes.accountDetailPage);
            },
          ),
          _menuItem(
            "Notifications",
            ImagePath.settingsNotificationIcon,
            onTap: () {
              NavigationService.navigateTo(AppRoutes.notificationPage);
            },
          ),
          _menuItem(
            "Security",
            ImagePath.settingsSecurityIcon,
            onTap: () {
              NavigationService.navigateTo(AppRoutes.privacyPage);
            },
          ),
          _menuItem("Wallet", ImagePath.settingsWalletIcon),
          _menuItem(
            "Media",
            ImagePath.settingsMediaIcon,
            onTap: () {
              NavigationService.navigateTo(AppRoutes.mediaSettingsPage);
            },
          ),
          _menuItem(
            "Help & feedback",
            ImagePath.settingsSupportIcon,
            onTap: () {
              NavigationService.navigateTo(AppRoutes.helpAndFeedbackPage);
            },
          ),
          _menuItem("About RYPM", ImagePath.logoIcon),
          _menuItem("Refer a Friend", ImagePath.settingsReferIcon),
        ],
      ),
    );
  }
}

Widget _menuItem(String title, String iconPath, {VoidCallback? onTap}) {
  return InkWell(
    onTap: () {
      onTap?.call();
      print("Tapped → $title");
    },
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SvgPicture.asset(
            iconPath,
            width: 30.sp,
            height: 30.sp,
            // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
          ),
          SizedBox(width: 16),
          Text(title, style: AppTextStyleSU.regular18(AppColors.primaryColor)),
          Spacer(),
          Icon(
            Icons.arrow_forward_ios,
            size: 18.sp,
            color: AppColors.primaryColor,
          ),
        ],
      ),
    ),
  );
}
