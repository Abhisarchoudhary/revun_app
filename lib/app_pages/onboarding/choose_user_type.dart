import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class ChooseUserType extends StatefulWidget {
  const ChooseUserType({super.key});

  @override
  State<ChooseUserType> createState() => _ChooseUserTypeState();
}

class _ChooseUserTypeState extends State<ChooseUserType> {
  static final List<_RoleData> _roles = [
    _RoleData(
      icon: ImagePath.onboardingHome,
      title: "I'm Looking for a Home",
      description:
          'Browse listings, book showings, chat, apply, pay rent, and access secure documents.',
    ),
    _RoleData(
      icon: ImagePath.onboardingProperty,
      title: 'I Own or Manage Property',
      description:
          'Find tenants, manage rentals, track maintenance, and collect payments.',
    ),
    _RoleData(
      icon: ImagePath.onboardingRealtor,
      title: "I'm a Realtor",
      description:
          'Manage leads while Revun handles paperwork, CRM and communication.',
    ),
  ];

  void _onRoleSelected(int index) {
    // TODO: Handle role selection navigation
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              _buildLanguageRow(),
              SizedBox(height: 24.h),
              SvgIcon(
                assetPath: ImagePath.logoIcon,
                width: 48.w,
                height: 48.h,
              ),
              SizedBox(height: 4.h),
              Text(
                'Revun',
                style: AppTextStyleSU.bold20(AppColors.newPrimaryColor),
              ),
              SizedBox(height: 16.h),
              _buildTitle(),
              SizedBox(height: 12.h),
              Text(
                "We'll personalize your experience based on what you want to do in Revun.",
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                  textHeight: 1.375,
                ),
              ),
              SizedBox(height: 32.h),
              Expanded(
                child: ListView.separated(
                  itemCount: _roles.length,
                  separatorBuilder: (_, __) => SizedBox(height: 16.h),
                  itemBuilder: (context, index) {
                    return _RoleCard(
                      data: _roles[index],
                      onTap: () => _onRoleSelected(index),
                    );
                  },
                ),
              ),
              _buildFooter(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.searchFieldBGColor,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                ImagePath.englishLanguageIcon,
                width: 24.w,
                height: 24.h,
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.translate,
                size: 20.w,
                color: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primaryColor,
          AppColors.newPrimaryColor,
        ],
      ).createShader(bounds),
      child: Text(
        'Choose your role to get started',
        style: AppTextStyleSU.bold24(
          Colors.white,
          textHeight: 1.375,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: AppTextStyleSU.regular14(AppColors.secondaryText),
          children: [
            const TextSpan(text: 'By continuing, you agree to our '),
            TextSpan(
              text: 'Terms of Service',
              style: AppTextStyleSU.regular14(AppColors.newPrimaryColor),
              recognizer: TapGestureRecognizer()..onTap = () {
                // TODO: Open Terms of Service
              },
            ),
            const TextSpan(text: ' and\n'),
            TextSpan(
              text: 'Privacy Policy',
              style: AppTextStyleSU.regular14(AppColors.newPrimaryColor),
              recognizer: TapGestureRecognizer()..onTap = () {
                // TODO: Open Privacy Policy
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final _RoleData data;
  final VoidCallback onTap;

  const _RoleCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FB),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFF3F4F6),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              data.icon,
              width: 40.w,
              height: 40.h,
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    data.description,
                    style: AppTextStyleSU.regular14(AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.chevron_right,
              color: AppColors.newPrimaryColor,
              size: 24.w,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleData {
  final String icon;
  final String title;
  final String description;

  const _RoleData({
    required this.icon,
    required this.title,
    required this.description,
  });
}
