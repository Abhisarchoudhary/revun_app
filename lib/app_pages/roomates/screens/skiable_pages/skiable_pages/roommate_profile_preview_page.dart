import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/roommate_detailed_profile_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';

import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

import 'package:revun/utils/svg_icon.dart';

class RoommateProfilePreviewPage extends StatefulWidget {
  final bool? isEdit;
  final bool? isPropertyPreferences;
  const RoommateProfilePreviewPage({
    super.key,
    required this.isEdit,
    this.isPropertyPreferences,
  });

  @override
  State<RoommateProfilePreviewPage> createState() =>
      _RoommateProfilePreviewPageState();
}

class _RoommateProfilePreviewPageState
    extends State<RoommateProfilePreviewPage> {
  @override
  void initState() {
    super.initState();
    // Fetch preferences when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🔍 Fetching roommate preferences...');
      context.read<RoommateProfileCubit>().fetchRoommatePreferences();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).roommatePreviewTitle),
      body: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
        builder: (context, state) {
          if (state.isLoadingPreferences) {
            return Center(child: AppLoader());
          }

          final preferences = state.fetchedPreferences;
          final tenant = preferences?.tenant;

          // Debug logging for image
          print('🖼️ Tenant profile photo: ${tenant?.profilePhoto}');

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  15.verticalSpace,
                  // Hero Image
                  // ✅ Hero Image
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => RoommateDetailedProfilePage(
                                name:
                                    tenant != null
                                        ? "${tenant.firstName} ${tenant.lastName.isNotEmpty ? tenant.lastName[0] : ''}."
                                        : "John D.",
                              ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        16.r,
                      ), // ✅ ensures image corners are rounded
                      child: Container(
                        height: 621.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Stack(
                          children: [
                            // Background Image
                            state.profilePhotoUrl != null
                                ? Image.network(
                                  state.profilePhotoUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 621.h,
                                  errorBuilder: (context, error, stackTrace) {
                                    print(
                                      '❌ Error loading network image: $error',
                                    );
                                    return Image.asset(
                                      "assets/temp_images/RYPM App V2 Frame 1410089700.png",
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
                                    return SizedBox(
                                      height: 621.h,
                                      width: double.infinity,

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
                                        ),
                                      ),
                                    );
                                  },
                                )
                                : Image.asset(
                                  "assets/temp_images/RYPM App V2 Frame 1410089700.png",
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 621.h,
                                ),
                            // ✅ Text and Info Section (unchanged)
                            Positioned(
                              bottom: 85.h,
                              left: 16.w,
                              right: 16.w,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            tenant != null
                                                ? "${tenant.firstName} ${tenant.lastName.isNotEmpty ? tenant.lastName[0] : ''}."
                                                : "John D.",
                                            style: AppTextStyleSU.semiBold20(
                                              Colors.white,
                                            ),
                                          ),
                                          8.horizontalSpace,
                                          SvgIcon(
                                            assetPath:
                                                ImagePath.verifiedGreenIcon,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        _calculateAge(preferences),
                                        style: AppTextStyleSU.semiBold20(
                                          Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  10.verticalSpace,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          SvgIcon(assetPath: ImagePath.bag),
                                          10.horizontalSpace,
                                          Text(
                                            _getJobTitle(preferences),
                                            style: AppTextStyleSU.regular16(
                                              Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        _getGender(preferences),
                                        style: AppTextStyleSU.regular16(
                                          Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // ✅ Blurred Footer Section
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: ClipRRect(
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(16.r),
                                  bottomRight: Radius.circular(16.r),
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 15,
                                    sigmaY: 15,
                                  ),
                                  child: Container(
                                    height: 84.h,
                                    width: double.infinity,
                                    color: AppColors.blackColor.withOpacity(
                                      0.7,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 12.h,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            SvgIcon(
                                              assetPath:
                                                  ImagePath.personCircleIcon,
                                              height: 20.h,
                                              width: 20.w,
                                            ),
                                            10.horizontalSpace,
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).roommateSingleOccupant,
                                              style: AppTextStyleSU.regular16(
                                                Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        12.verticalSpace,
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            SvgIcon(
                                              assetPath: ImagePath.home,
                                              color: AppColors.textWhiteColor,
                                              height: 20.h,
                                              width: 20.w,
                                            ),
                                            10.horizontalSpace,
                                            Padding(
                                              padding: EdgeInsets.only(
                                                top: 5.h,
                                              ),
                                              child: Text(
                                                "Move-in: ${_formatMoveInDate(preferences?.moveInDate)}",
                                                style: AppTextStyleSU.regular16(
                                                  Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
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
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isEdit == true) ...[
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 25.h),
              child: Row(
                children: [
                  // Skip button
                  Expanded(
                    flex: 3,
                    child: AppCommonButton(
                      height: 50.h,
                      text: AppLocalizations.of(context).roommateEditButton,
                      onPressed: () {
                        if (widget.isPropertyPreferences == true) {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                        } else {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                        }
                      },
                      borderColor: AppColors.primaryColor,
                      backgroundColor: Colors.white,
                      textColor: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Save & Next button
                  Expanded(
                    flex: 7,
                    child: AppCommonButton(
                      height: 50.h,
                      text: AppLocalizations.of(context).confirm,
                      onPressed: () {
                        if (widget.isPropertyPreferences == true) {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                        } else {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                        }
                      },

                      borderColor: AppColors.primaryColor,

                      backgroundColor: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (widget.isEdit != true) ...[
            // Save & Next button
            Padding(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                bottom: 12.h,
                top: 12.h,
              ),
              child: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
                builder: (context, state) {
                  final cubit = context.read<RoommateProfileCubit>();
                  return AppCommonButton(
                    width: double.infinity,
                    height: 50.h,
                    text:
                        state.isSavingPreferences
                            ? ""
                            : AppLocalizations.of(context).done,
                    onPressed:
                        state.isSavingPreferences
                            ? () {}
                            : () async {
                              // Call API with is_completed: true
                              await cubit.saveRoommatePreferences(
                                isCompleted: true,
                              );

                              // Navigate after API call completes
                              if (mounted) {
                                Navigator.popUntil(
                                  context,
                                  (route) => route.isFirst,
                                );

                                // Navigate to dashboard page
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            const RoommateDashboardPage(),
                                  ),
                                );
                              }
                            },
                    borderColor: AppColors.primaryColor,
                    backgroundColor: AppColors.primaryColor,
                    child: state.isSavingPreferences ? const AppLoader() : null,
                  );
                },
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: PercentageStepIndicator(
                currentStep: 5,
                totalSteps: 5,
                percentageCompleted: 100,
              ),
            ),
            20.verticalSpace,
          ],
        ],
      ),
    );
  }

  String _calculateAge(dynamic preferences) {
    // First try to get age from personal information
    if (preferences?.tenant?.personalInformations?.age != null) {
      return preferences.tenant.personalInformations.age.toString();
    }

    // Fallback to calculating from move-in date
    final moveInDate = preferences?.moveInDate;
    if (moveInDate == null || moveInDate.isEmpty) return "25";

    try {
      final date = DateTime.parse(moveInDate);
      final now = DateTime.now();
      final age = now.year - date.year;
      return age.toString();
    } catch (e) {
      return "25";
    }
  }

  String _getJobTitle(dynamic preferences) {
    if (preferences?.bestDescribeWorkSetup != null &&
        preferences.bestDescribeWorkSetup.isNotEmpty) {
      return preferences.bestDescribeWorkSetup.first;
    }
    return "Software Engineer";
  }

  String _getGender(dynamic preferences) {
    if (preferences?.tenant?.personalInformations?.gender != null) {
      return preferences.tenant.personalInformations.gender;
    }
    return "Male";
  }

  String _formatMoveInDate(String? moveInDate) {
    if (moveInDate == null || moveInDate.isEmpty) return "01 May 2025";

    try {
      final date = DateTime.parse(moveInDate);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return "${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}";
    } catch (e) {
      return "01 May 2025";
    }
  }
}
