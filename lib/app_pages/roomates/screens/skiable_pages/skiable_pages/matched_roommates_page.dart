import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class MatchedRoommatesPage extends StatefulWidget {
  const MatchedRoommatesPage({super.key});

  @override
  State<MatchedRoommatesPage> createState() => _MatchedRoommatesPageState();
}

class _MatchedRoommatesPageState extends State<MatchedRoommatesPage> {
  // List of matched profiles
  final List<Map<String, dynamic>> _matchedProfiles = [
    {
      'id': '1',
      'name': 'Amina S.',
      'occupation': 'Teacher',
      'imagePath': ImagePath.person10,
      'isVerified': true,
      'hasJoinButton': true,
    },
    {
      'id': '2',
      'name': 'Ravi K.',
      'occupation': 'Software Engineer',
      'imagePath': ImagePath.person7,
      'isVerified': true,
      'hasJoinButton': false,
    },
    {
      'id': '3',
      'name': 'Maya T.',
      'occupation': 'Chef',
      'imagePath': ImagePath.person6,
      'isVerified': true,
      'hasJoinButton': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).matchedRoommatesTitle,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.fieldBorderColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              "03",
              style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
            ),
          ),
        ],
      ),
      body: _matchedProfiles.isEmpty ? _buildEmptyState() : _buildMatchedList(),
    );
  }

  Widget _buildMatchedList() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: Column(
        children: [
          // First profile as large card
          if (_matchedProfiles.isNotEmpty)
            _buildFirstProfileCard(_matchedProfiles[0]),

          // Rest as simple rows
          if (_matchedProfiles.length > 1) ...[
            16.verticalSpace,
            ...List.generate(_matchedProfiles.length - 1, (index) {
              final profile = _matchedProfiles[index + 1];
              return Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: _buildSimpleProfileRow(profile, index + 1),
              );
            }),
          ],
        ],
      ),
    );
  }

  // First profile as large card (like in Figma)
  Widget _buildFirstProfileCard(Map<String, dynamic> profile) {
    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.lightGrayBorderColor),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.all(8.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.asset(
                profile['imagePath'],
                height: 108.h,
                width: 108.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
          10.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile['name'],
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                          8.verticalSpace,
                          Text(
                            profile['occupation'],
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(
                                context,
                              ).matchedRoommatesFeatureUnderDevelopment,
                            ),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        // Invite action
                      },
                      child: SvgPicture.asset(
                        ImagePath.message,
                        height: 32.h,
                        width: 32.w,
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This feature is under development.",
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // Invite action
                        },
                        child: Container(
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: AppColors.lightGrayBorderColor,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Text(
                              "Join",
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This feature is under development.",
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // Invite action
                        },
                        child: Container(
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Text(
                              "Invite",
                              style: AppTextStyleSU.semiBold14(Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          10.horizontalSpace,
        ],
      ),
    );
  }

  // Simple profile rows for the rest
  Widget _buildSimpleProfileRow(Map<String, dynamic> profile, int index) {
    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.lightGrayBorderColor),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.all(8.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.asset(
                profile['imagePath'],
                height: 108.h,
                width: 108.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
          10.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile['name'],
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                          8.verticalSpace,
                          Text(
                            profile['occupation'],
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SvgPicture.asset(
                      ImagePath.message,
                      height: 32.h,
                      width: 32.w,
                    ),
                  ],
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "This feature is under development.",
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // Invite action
                        },
                        child: Container(
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Text(
                              "Invite",
                              style: AppTextStyleSU.semiBold14(Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          10.horizontalSpace,
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64.w, color: AppColors.lightText),
          16.verticalSpace,
          Text(
            "No matched roommates yet",
            style: AppTextStyleSU.regular16(AppColors.lightText),
          ),
        ],
      ),
    );
  }
}
