import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class ReserveRoleSelectionView extends StatefulWidget {
  const ReserveRoleSelectionView({super.key});

  @override
  State<ReserveRoleSelectionView> createState() =>
      _ReserveRoleSelectionViewState();
}

class _ReserveRoleSelectionViewState extends State<ReserveRoleSelectionView> {
  String? selectedRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: "Reserve",
        iconHeight: 40,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                RichText(
                  text: TextSpan(
                    text: "Reserve This ",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text: "Property",
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Text(
                  "Choose your role to continue with the correct reservation process.",
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
              ],
            ),
          ),
          24.verticalSpace,
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  _RoleCard(
                    title: "I'm a Tenant",
                    image: "assets/images/im_tenant.png",
                    description: "I'm reserving this property for myself.",
                    isSelected: selectedRole == 'tenant',
                    onTap: () => setState(() => selectedRole = 'tenant'),
                  ),
                  16.verticalSpace,
                  _RoleCard(
                    title: "I'm an Agent",
                    image: "assets/images/im_agent.png",
                    description:
                        "I'm reserving this property on behalf of a tenant.",
                    isSelected: selectedRole == 'agent',
                    onTap: () => setState(() => selectedRole = 'agent'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
            child: AppCommonButtonContainer(
              onPressed: () {
                NavigationService.navigateTo(
                  selectedRole == "agent"
                      ? AppRoutes.propertyNotSupportedView
                      : AppRoutes.agentDetailsView,
                  arguments: {'userRole': selectedRole},
                );
              },
              text: "Continue",
              isDisabled: selectedRole == null,
              borderRadius: BorderRadius.circular(16.r),
              height: 50.h,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String image;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.image,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 236.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          border:
              isSelected
                  ? Border.all(color: AppColors.newPrimaryColor, width: 3)
                  : null,
          image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.black.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16.h,
              left: 16.w,
              child: _RadioIndicator(isSelected: isSelected),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTextStyleSU.semiBold20(Colors.white)),
                    4.verticalSpace,
                    Text(
                      description,
                      style: AppTextStyleSU.regular14(
                        Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  final bool isSelected;

  const _RadioIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: Container(
        width: 21.w,
        height: 21.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.newPrimaryColor, width: 2),
        ),
        child:
            isSelected
                ? Center(
                  child: Container(
                    width: 12.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.newPrimaryColor,
                    ),
                  ),
                )
                : null,
      ),
    );
  }
}
