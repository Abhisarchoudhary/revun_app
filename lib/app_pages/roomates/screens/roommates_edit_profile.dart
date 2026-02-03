import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:rypm_app/app_pages/roomates/screens/property_preferences_step1.dart';
import 'package:rypm_app/app_pages/roomates/screens/roommate_source_of_income_page.dart';
import 'package:rypm_app/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:rypm_app/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_preferences_page.dart';
import 'package:rypm_app/app_pages/roomates/screens/upload_picture_page.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/roommate_preferences_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class RoommateEditProfilePage extends StatefulWidget {
  final RoommatePreference? fetchedPreferences;
  const RoommateEditProfilePage({super.key, this.fetchedPreferences});

  @override
  State<RoommateEditProfilePage> createState() =>
      _RoommateEditProfilePageState();
}

class _RoommateEditProfilePageState extends State<RoommateEditProfilePage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = RoommateProfileCubit();
        // Fetch data immediately when cubit is created
        cubit.fetchRoommatePreferences();
        return cubit;
      },
      child: Scaffold(
        appBar: CommonAppbar(title: "Profile"),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                15.verticalSpace,

                // Hero Image
                BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
                  builder: (context, state) {
                    final profilePhotoUrl = state.profilePhotoUrl;
                    final isLoading = state.isLoadingPreferences;

                    return isLoading
                        ? SizedBox(
                          height: 621.h,
                          width: double.infinity,
                          child: Center(child: AppLoader()),
                        )
                        : profilePhotoUrl != null
                        ? Container(
                          height: 621.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            // color: AppColors.primaryColor,
                          ),
                          child: Stack(
                            children: [
                              // Background Image
                              if (profilePhotoUrl != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: Image.network(
                                    profilePhotoUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 621.h,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        ImagePath.dummyperson,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: 621.h,
                                      );
                                    },
                                    loadingBuilder: (
                                      context,
                                      child,
                                      loadingProgress,
                                    ) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        height: 621.h,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                          // color: AppColors.primaryColor,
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
                              else
                                Image.asset(
                                  ImagePath.dummyperson,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 621.h,
                                ),

                              // Overlay buttons and content
                              Positioned(
                                top: 16.h,
                                right: 16.w,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) =>
                                                const UploadPicturePage(),
                                      ),
                                    );
                                  },
                                  child: SvgIcon(
                                    assetPath: ImagePath.editProfile1,
                                    height: 40.h,
                                    width: 40.w,
                                  ),
                                ),
                              ),

                              Positioned(
                                bottom: 10.h,
                                right: 5.w,
                                left: 5.w,
                                // ✅ add right padding to give Row full width
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const RoommateSourceOfIncomePage(
                                                      isEdit: true,
                                                      showPopUp: true,
                                                    ),
                                          ),
                                        );
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 8, // adjust blur intensity
                                            sigmaY: 8,
                                          ),
                                          child: Container(
                                            height: 70.h,
                                            width: double.infinity,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                            ),

                                            decoration: BoxDecoration(
                                              color: const Color(0x4D001D3D),
                                              // semi-transparent
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Row(
                                                  children: [
                                                    SvgIcon(
                                                      assetPath:
                                                          ImagePath
                                                              .editProfile3,
                                                      height: 40.h,
                                                      width: 40.w,
                                                    ),
                                                    15.horizontalSpace,
                                                    Text(
                                                      "Source of income",
                                                      style:
                                                          AppTextStyleSU.semiBold16(
                                                            Colors.white,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                SvgIcon(
                                                  assetPath:
                                                      ImagePath.editProfile2,
                                                  height: 40.h,
                                                  width: 40.w,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    5.verticalSpace,
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const PropertyPreferencesPage(
                                                      isEdit: true,
                                                      isPropertyPreferences:
                                                          true,
                                                    ),
                                          ),
                                        );
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 10, // adjust blur intensity
                                            sigmaY: 10,
                                          ),
                                          child: Container(
                                            height: 70.h,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                            ),
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: const Color(0x4D001D3D),
                                              // add slight transparency
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Row(
                                                  children: [
                                                    SvgIcon(
                                                      assetPath:
                                                          ImagePath
                                                              .editProfile4,
                                                      height: 40.h,
                                                      width: 40.w,
                                                    ),
                                                    15.horizontalSpace,
                                                    Text(
                                                      "Property preferences",
                                                      style:
                                                          AppTextStyleSU.semiBold16(
                                                            Colors.white,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                SvgIcon(
                                                  assetPath:
                                                      ImagePath.editProfile2,
                                                  height: 40.h,
                                                  width: 40.w,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    5.verticalSpace,

                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const RoommatePreferencesPage(
                                                      isEdit: true,
                                                    ),
                                          ),
                                        );
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 8,
                                            sigmaY: 8,
                                          ), // CSS: blur(8px)
                                          child: Container(
                                            height: 70.h,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                            ),
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0x4D001D3D,
                                              ), // CSS: #001D3D4D
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Row(
                                                  children: [
                                                    SvgIcon(
                                                      assetPath:
                                                          ImagePath
                                                              .editProfile5,
                                                      height: 40.h,
                                                      width: 40.w,
                                                    ),
                                                    15.horizontalSpace,
                                                    Text(
                                                      "Roommate preferences",
                                                      style:
                                                          AppTextStyleSU.semiBold16(
                                                            Colors.white,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                SvgIcon(
                                                  assetPath:
                                                      ImagePath.editProfile2,
                                                  height: 40.h,
                                                  width: 40.w,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        : SizedBox(
                          height: 621.h,
                          width: double.infinity,
                          child: Center(child: AppLoader()),
                        );
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Save & Next button
            Padding(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                bottom: 12.h,
                top: 12.h,
              ),
              child: AppCommonButton(
                width: double.infinity,
                height: 50.h,
                text: "Done",
                onPressed: () {
                  // Navigate to dashboard page
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                borderColor: AppColors.primaryColor,
                backgroundColor: AppColors.primaryColor,
              ),
            ),

            20.verticalSpace,
          ],
        ),
      ),
    );
  }
}
