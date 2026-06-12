import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/find_a_roommates/screens/find_a_roommates_page.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/roommates_edit_profile2.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/manage_roommates_page.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class RoommateDashboardPage extends StatefulWidget {
  const RoommateDashboardPage({super.key});

  @override
  State<RoommateDashboardPage> createState() => _RoommateDashboardPageState();
}

class _RoommateDashboardPageState extends State<RoommateDashboardPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = RoommateProfileCubit();
        // Fetch data immediately when cubit is created
        cubit.fetchRoommatePreferences();
        return cubit;
      },
      child: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
        builder: (context, state) {
          return Scaffold(
            appBar: CommonAppbar(
              title: AppLocalizations.of(context).roommatesTitle,
            ),
            body:
                state.isLoadingPreferences
                    ? AppLoader()
                    : Stack(
                      children: [
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Section
                              Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                AppLocalizations.of(
                                                  context,
                                                ).roommateDashboardHeadlineLead,
                                            style: AppTextStyleSU.bold20(
                                              AppColors.primaryText,
                                              textHeight: 24 / 20,
                                            ).copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                AppLocalizations.of(
                                                  context,
                                                ).roommateDashboardHeadlineTail,
                                            style: AppTextStyleSU.regular20(
                                              textHeight: 24 / 20,
                                              AppColors.primaryText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    24.verticalSpace,
                                  ],
                                ),
                              ),

                              // Profile and Manage Cards
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: Row(
                                  children: [
                                    // Profile Card
                                    Expanded(child: _buildProfileCard()),
                                    12.horizontalSpace,
                                    // Manage Card
                                    Expanded(child: _buildManageCard()),
                                  ],
                                ),
                              ),

                              20.verticalSpace,

                              // Find a Roommate Section
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: _buildFindRoommateSection(),
                              ),

                              // Bottom spacing
                              40.verticalSpace,
                            ],
                          ),
                        ),
                        // // Show loading overlay when fetching data
                        // if (state.isLoadingPreferences)
                        //   RoommateLoadingDialog(message: "Loading your profile..."),
                      ],
                    ),
          );
        },
      ),
    );
  }

  Widget _buildProfileCard() {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        final profilePhotoUrl = state.profilePhotoUrl;
        return InkWell(
          onTap: () {
            Navigator.push(
              context,

              MaterialPageRoute(
                builder:
                    (context) => EditProfile2Page(
                      isEdit: true,
                      fetchedPreferences: state.fetchedPreferences,
                    ),
              ),
            );
          },
          child: Container(
            height: 187.h,
            width: 173.w,
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 10.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey[300]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context).roommateProfileCardTitle,
                        style: AppTextStyleSU.bold18(AppColors.primaryText),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16.w,
                        color: AppColors.primaryColor,
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Center(
                  child: Stack(
                    children: [
                      BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
                        builder: (context, state) {
                          return Container(
                            height: 80.h,
                            width: 80.w,
                            decoration: BoxDecoration(shape: BoxShape.circle),
                            child:
                                profilePhotoUrl != null
                                    ? ClipOval(
                                      child: Image.network(
                                        profilePhotoUrl,
                                        fit: BoxFit.cover,
                                        width: 80.w,
                                        height: 80.h,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Image.asset(
                                            "assets/my_stays/profile1.png",
                                            fit: BoxFit.cover,
                                            width: 80.w,
                                            height: 80.h,
                                          );
                                        },
                                        loadingBuilder: (
                                          context,
                                          child,
                                          loadingProgress,
                                        ) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Container(
                                            width: 80.w,
                                            height: 80.h,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.primaryColor,
                                            ),
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                value:
                                                    loadingProgress
                                                                .expectedTotalBytes !=
                                                            null
                                                        ? loadingProgress
                                                                .cumulativeBytesLoaded /
                                                            loadingProgress
                                                                .expectedTotalBytes!
                                                        : null,
                                                color: Colors.white,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                    : Image.asset(
                                      "assets/my_stays/profile1.png",
                                      fit: BoxFit.cover,
                                      width: 80.w,
                                      height: 80.h,
                                    ),
                          );
                        },
                      ),
                      Positioned(
                        bottom: 4.h,
                        right: 0,
                        child: SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: SvgIcon(
                            assetPath: ImagePath.verifiedGreenIcon,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                20.verticalSpace,
                Center(
                  child: Text(
                    AppLocalizations.of(context).roommateUpdatePreferences,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildManageCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ManageRoommatesPage()),
        );
      },
      child: Container(
        height: 187.h,
        width: 173.w,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context).roommateManageCardTitle,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16.w,
                  color: AppColors.primaryColor,
                ),
              ],
            ),
            16.verticalSpace,
            SizedBox(
              height: 80.h,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // First image (no offset)
                  Transform.translate(
                    offset: Offset(0, 0),
                    child: Container(
                      height: 80.h,
                      width: 80.w,
                      decoration: BoxDecoration(shape: BoxShape.circle),
                      child: Image.asset(
                        "assets/svg_icons/roomates/RYPM App V2 Ellipse 203 (4).png",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // Second image (overlaps first)
                  Transform.translate(
                    offset: Offset(
                      -20.w,
                      0,
                    ), // Shift to left by 20 logical pixels
                    child: Container(
                      height: 80.h,
                      width: 80.w,
                      decoration: BoxDecoration(shape: BoxShape.circle),
                      child: Image.asset(
                        "assets/svg_icons/roomates/Ellipse 204 RYPM App V2 (1).png",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // Third image (overlaps second)
                  Transform.translate(
                    offset: Offset(
                      -40.w,
                      0,
                    ), // Shift to left by 20 logical pixels
                    child: Container(
                      height: 80.h,
                      width: 80.w,
                      decoration: BoxDecoration(shape: BoxShape.circle),
                      child: Image.asset(ImagePath.person6, fit: BoxFit.cover),
                    ),
                  ),
                ],
              ),
            ),
            14.verticalSpace,
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Text(
                      AppLocalizations.of(context).roommateMatchesLabel,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                  ),
                  8.horizontalSpace,
                  Container(
                    height: 24.h,
                    width: 24.w,
                    alignment: Alignment.center,
                    // padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      "03",
                      style: AppTextStyleSU.regular14(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFindRoommateSection() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FindARoommatesPage(isEdit: true),
          ),
        );
      },
      child: Container(
        height: 361.h,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context).roommateFindCardTitle,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16.w,
                    color: AppColors.primaryColor,
                  ),
                ],
              ),
            ),
            8.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Text(
                AppLocalizations.of(context).roommateFindCardSubtitle,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 24 / 16,
                ),
              ),
            ),
            8.verticalSpace,
            Image.asset(
              ImagePath.roommate,
              height: 202.h,
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ],
        ),
      ),
    );
  }
}
