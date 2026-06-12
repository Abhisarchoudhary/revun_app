import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/screens/roommate_detailed_profile_page.dart';
import 'package:revun/app_pages/roomates/screens/roommates_edit_profile.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/roommate_preferences_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class EditProfile2Page extends StatefulWidget {
  final bool? isEdit;
  final bool? isPropertyPreferences;

  final RoommatePreference? fetchedPreferences;
  const EditProfile2Page({
    super.key,
    required this.isEdit,
    this.isPropertyPreferences,
    String? profilePhotoUrl,
    this.fetchedPreferences,
  });

  @override
  State<EditProfile2Page> createState() => _RoommateProfilePreviewPageState();
}

class _RoommateProfilePreviewPageState extends State<EditProfile2Page> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RoommateProfileCubit(),
      child: Scaffold(
        appBar: CommonAppbar(title: AppLocalizations.of(context).roommateProfileTitle),
        body: SingleChildScrollView(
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
                                  (widget
                                              .fetchedPreferences
                                              ?.tenant
                                              ?.firstName
                                              .isNotEmpty ??
                                          false)
                                      ? "${widget.fetchedPreferences?.tenant?.firstName} "
                                          "${(widget.fetchedPreferences?.tenant?.lastName.isNotEmpty ?? false) ? '${widget.fetchedPreferences?.tenant?.lastName[0]}.' : ''}"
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
                          widget.fetchedPreferences?.tenant?.profilePhoto !=
                                  null
                              ? Image.network(
                                widget
                                        .fetchedPreferences
                                        ?.tenant
                                        ?.profilePhoto ??
                                    "",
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
                                  return Container(
                                    height: 621.h,
                                    width: double.infinity,
                                    color: AppColors.primaryColor,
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
                                          _getDisplayName(
                                            widget.fetchedPreferences,
                                          ),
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
                                      _calculateAge(widget.fetchedPreferences),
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
                                          _getJobTitle(
                                            widget.fetchedPreferences,
                                          ),
                                          style: AppTextStyleSU.regular16(
                                            Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      _getGender(widget.fetchedPreferences),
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
                                  color: AppColors.blackColor.withOpacity(0.7),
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
                                            padding: EdgeInsets.only(top: 5.h),
                                            child: Text(
                                              "Move-in: ${_formatMoveInDate(widget.fetchedPreferences?.moveInDate)}",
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

          // child: Padding(
          //   padding: EdgeInsets.symmetric(horizontal: 16.w),
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       15.verticalSpace,
          //       Container(
          //         height: 621.h,
          //         width: double.infinity,
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(16.r),
          //           color: AppColors.primaryColor,
          //           image: const DecorationImage(
          //             image: AssetImage(
          //               "assets/temp_images/RYPM App V2 Frame 1410089700.png",
          //             ),
          //             fit: BoxFit.cover, // ✅ fills the container fully
          //             alignment: Alignment.center, // ✅ centers the image nicely
          //           ),
          //         ),
          //         clipBehavior:
          //             Clip.antiAlias, // ✅ makes borderRadius work properly
          //         child: Stack(
          //           children: [
          //             // ✅ all your positioned overlays stay as they are
          //             Positioned(
          //               bottom: 85.h,
          //               left: 16.w,
          //               right: 16.w,
          //               child: Column(
          //                 crossAxisAlignment: CrossAxisAlignment.start,
          //                 children: [
          //                   Row(
          //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //                     children: [
          //                       Row(
          //                         children: [
          //                           Text(
          //                             "John D.",
          //                             style: AppTextStyleSU.semiBold20(
          //                               Colors.white,
          //                             ),
          //                           ),
          //                           8.horizontalSpace,
          //                           SvgIcon(
          //                             assetPath: ImagePath.verifiedGreenIcon,
          //                           ),
          //                         ],
          //                       ),
          //                       Text(
          //                         "25",
          //                         style: AppTextStyleSU.semiBold20(
          //                           Colors.white,
          //                         ),
          //                       ),
          //                     ],
          //                   ),
          //                   10.verticalSpace,
          //                   Row(
          //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //                     children: [
          //                       Row(
          //                         children: [
          //                           SvgIcon(assetPath: ImagePath.bag),
          //                           10.horizontalSpace,
          //                           Text(
          //                             "Software Engineer",
          //                             style: AppTextStyleSU.regular16(
          //                               Colors.white,
          //                             ),
          //                           ),
          //                         ],
          //                       ),
          //                       Text(
          //                         "Male",
          //                         style: AppTextStyleSU.regular16(Colors.white),
          //                       ),
          //                     ],
          //                   ),
          //                 ],
          //               ),
          //             ),

          //             // ✅ bottom blurred overlay
          //             Positioned(
          //               bottom: 0,
          //               left: 0,
          //               right: 0,
          //               child: ClipRRect(
          //                 borderRadius: BorderRadius.only(
          //                   bottomLeft: Radius.circular(16.r),
          //                   bottomRight: Radius.circular(16.r),
          //                 ),
          //                 child: BackdropFilter(
          //                   filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          //                   child: Container(
          //                     height: 84.h,
          //                     color: AppColors.blackColor.withOpacity(0.7),
          //                     padding: EdgeInsets.symmetric(
          //                       horizontal: 16.w,
          //                       vertical: 12.h,
          //                     ),
          //                     child: Column(
          //                       crossAxisAlignment: CrossAxisAlignment.start,
          //                       children: [
          //                         Row(
          //                           children: [
          //                             SvgIcon(
          //                               assetPath: ImagePath.personCircleIcon,
          //                               height: 20.h,
          //                               width: 20.w,
          //                             ),
          //                             10.horizontalSpace,
          //                             Text(
          //                               "Single Occupant",
          //                               style: AppTextStyleSU.regular16(
          //                                 Colors.white,
          //                               ),
          //                             ),
          //                           ],
          //                         ),
          //                         12.verticalSpace,
          //                         Row(
          //                           crossAxisAlignment:
          //                               CrossAxisAlignment.center,
          //                           children: [
          //                             SvgIcon(
          //                               assetPath: ImagePath.home,
          //                               color: AppColors.textWhiteColor,
          //                               height: 20.h,
          //                               width: 20.w,
          //                             ),
          //                             10.horizontalSpace,
          //                             Padding(
          //                               padding: EdgeInsets.only(top: 5.h),
          //                               child: Text(
          //                                 "Move-in: 01 May 2025",
          //                                 style: AppTextStyleSU.regular16(
          //                                   Colors.white,
          //                                 ),
          //                               ),
          //                             ),
          //                           ],
          //                         ),
          //                       ],
          //                     ),
          //                   ),
          //                 ),
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),

          //       // Hero Image
          //       // Container(
          //       //   height: 621.h,

          //       //   width: double.infinity,
          //       //   decoration: BoxDecoration(
          //       //     borderRadius: BorderRadius.circular(16.r),
          //       //     color: AppColors.primaryColor,
          //       //     image: DecorationImage(
          //       //       image: AssetImage(ImagePath.dummyperson),
          //       //       fit: BoxFit.none, // changed from none for proper scaling
          //       //     ),
          //       //   ),
          //       //   child: Stack(
          //       //     children: [
          //       //       Positioned(
          //       //         bottom: 85.h,
          //       //         left: 16.w,
          //       //         right:
          //       //             16.w, // ✅ add right padding to give Row full width
          //       //         child: Column(
          //       //           crossAxisAlignment: CrossAxisAlignment.start,
          //       //           children: [
          //       //             Row(
          //       //               mainAxisAlignment:
          //       //                   MainAxisAlignment.spaceBetween, // ✅ now works
          //       //               crossAxisAlignment: CrossAxisAlignment.center,
          //       //               mainAxisSize: MainAxisSize.max, // ✅ important
          //       //               children: [
          //       //                 Row(
          //       //                   children: [
          //       //                     Text(
          //       //                       "John D.",
          //       //                       style: AppTextStyleSU.semiBold20(
          //       //                         Colors.white,
          //       //                       ),
          //       //                     ),
          //       //                     8.horizontalSpace,
          //       //                     SvgIcon(
          //       //                       assetPath: ImagePath.verifiedGreenIcon,
          //       //                     ),
          //       //                   ],
          //       //                 ),
          //       //                 Text(
          //       //                   "25",
          //       //                   style: AppTextStyleSU.semiBold20(
          //       //                     Colors.white,
          //       //                   ),
          //       //                 ),
          //       //               ],
          //       //             ),
          //       //             10.verticalSpace,
          //       //             Row(
          //       //               mainAxisAlignment:
          //       //                   MainAxisAlignment
          //       //                       .spaceBetween, // ✅ will now space properly
          //       //               crossAxisAlignment: CrossAxisAlignment.center,
          //       //               mainAxisSize: MainAxisSize.max,
          //       //               children: [
          //       //                 Row(
          //       //                   children: [
          //       //                     SvgIcon(assetPath: ImagePath.bag),
          //       //                     10.horizontalSpace,
          //       //                     Text(
          //       //                       "Software Engineer",
          //       //                       style: AppTextStyleSU.regular16(
          //       //                         Colors.white,
          //       //                       ),
          //       //                     ),
          //       //                   ],
          //       //                 ),

          //       //                 Text(
          //       //                   "Male",
          //       //                   style: AppTextStyleSU.regular16(Colors.white),
          //       //                 ),
          //       //               ],
          //       //             ),
          //       //             10.verticalSpace,
          //       //           ],
          //       //         ),
          //       //       ),
          //       //       Positioned(
          //       //         bottom: 0,
          //       //         left: 0,
          //       //         right: 0,
          //       //         child: Container(
          //       //           height: 84.h,
          //       //           child: ClipRRect(
          //       //             borderRadius: BorderRadius.only(
          //       //               bottomLeft: Radius.circular(16.r),
          //       //               bottomRight: Radius.circular(16.r),
          //       //             ),
          //       //             child: BackdropFilter(
          //       //               filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          //       //               child: Container(
          //       //                 width: MediaQuery.of(context).size.width,
          //       //                 decoration: BoxDecoration(
          //       //                   color: AppColors.blackColor.withOpacity(0.7),
          //       //                 ),
          //       //                 child: Padding(
          //       //                   padding: EdgeInsets.symmetric(
          //       //                     horizontal: 16.w,
          //       //                     vertical: 12.h,
          //       //                   ),
          //       //                   child: Column(
          //       //                     crossAxisAlignment:
          //       //                         CrossAxisAlignment.start,
          //       //                     children: [
          //       //                       Row(
          //       //                         children: [
          //       //                           SvgIcon(
          //       //                             assetPath:
          //       //                                 ImagePath.personCircleIcon,

          //       //                             height: 20.h,
          //       //                             width: 20.w,
          //       //                           ),
          //       //                           10.horizontalSpace,
          //       //                           Text(
          //       //                             "Single Occupant",
          //       //                             style: AppTextStyleSU.regular16(
          //       //                               Colors.white,
          //       //                             ),
          //       //                           ),
          //       //                         ],
          //       //                       ),

          //       //                       12.verticalSpace,
          //       //                       Row(
          //       //                         crossAxisAlignment:
          //       //                             CrossAxisAlignment.center,

          //       //                         children: [
          //       //                           SvgIcon(
          //       //                             assetPath: ImagePath.home,
          //       //                             color: AppColors.textWhiteColor,
          //       //                             height: 20.h,
          //       //                             width: 20.w,
          //       //                           ),
          //       //                           10.horizontalSpace,
          //       //                           Padding(
          //       //                             padding: EdgeInsets.only(top: 5.h),
          //       //                             child: Text(
          //       //                               "Move-in: 01 May 2025",
          //       //                               style: AppTextStyleSU.regular16(
          //       //                                 Colors.white,
          //       //                                 // textHeight: 20 / 16,
          //       //                               ),
          //       //                             ),
          //       //                           ),
          //       //                         ],
          //       //                       ),
          //       //                     ],
          //       //                   ),
          //       //                 ),
          //       //               ),
          //       //             ),
          //       //           ),
          //       //           // decoration: BoxDecoration(
          //       //           //   color: AppColors.primaryColor,
          //       //           //   borderRadius: BorderRadius.only(
          //       //           //     bottomLeft: Radius.circular(16.r),
          //       //           //     bottomRight: Radius.circular(16.r),
          //       //           //   ),
          //       //           // ),
          //       //           // padding: EdgeInsets.symmetric(
          //       //           //   horizontal: 16.w,
          //       //           //   vertical: 12.h,
          //       //           // ),
          //       //           // child: Column(
          //       //           //   crossAxisAlignment: CrossAxisAlignment.start,
          //       //           //   children: [
          //       //           //     Text(
          //       //           //       "Single Occupant",
          //       //           //       style: AppTextStyleSU.regular16(Colors.white),
          //       //           //     ),
          //       //           //     8.verticalSpace,
          //       //           //     Text(
          //       //           //       "Move-in: 01 May 2025",
          //       //           //       style: AppTextStyleSU.regular16(Colors.white),
          //       //           //     ),
          //       //           //   ],
          //       //           // ),
          //       //         ),
          //       //       ),
          //       //     ],
          //       //   ),
          //       // ),
          //     ],
          //   ),
          // ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                text: AppLocalizations.of(context).roommateEditButton,
                onPressed: () {
                  // Navigate to dashboard page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => RoommateEditProfilePage(
                            fetchedPreferences: widget.fetchedPreferences,
                          ),
                    ),
                  );
                },
                borderColor: AppColors.primaryColor,
                backgroundColor: AppColors.primaryColor,
              ),
            ),

            10.verticalSpace,
          ],
        ),
      ),
    );
  }

  String _getDisplayName(RoommatePreference? preferences) {
    if (preferences?.tenant?.firstName != null) {
      final firstName = preferences!.tenant!.firstName;
      final lastName = preferences.tenant!.lastName;
      if (lastName.isNotEmpty) {
        return "$firstName ${lastName[0]}.";
      }
      return firstName;
    }
    return "John D.";
  }

  String _calculateAge(RoommatePreference? preferences) {
    // First try to get age from personal information
    if (preferences?.tenant?.personalInformations?.age != null) {
      return preferences!.tenant!.personalInformations!.age.toString();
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

  String _getJobTitle(RoommatePreference? preferences) {
    if (preferences?.bestDescribeWorkSetup != null &&
        preferences!.bestDescribeWorkSetup.isNotEmpty) {
      return preferences.bestDescribeWorkSetup.first;
    }
    return "Software Engineer";
  }

  String _getGender(RoommatePreference? preferences) {
    if (preferences?.tenant?.personalInformations?.gender != null) {
      return preferences!.tenant!.personalInformations!.gender!;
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
