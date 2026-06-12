import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/custom_dialogs.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class LikedListPage extends StatefulWidget {
  const LikedListPage({super.key});

  @override
  State<LikedListPage> createState() => _LikedListPageState();
}

class _LikedListPageState extends State<LikedListPage> {
  // List of liked profiles
  final List<Map<String, dynamic>> _likedProfiles = [
    {
      'id': '1',
      'name': 'Anisha S.',
      'occupation': 'Teacher',
      'imagePath': ImagePath.person3,
    },
    {
      'id': '2',
      'name': 'Ravi K.',
      'occupation': 'Software Engineer',
      'imagePath': ImagePath.person1,
    },
    {
      'id': '3',
      'name': 'Maya T.',
      'occupation': 'Chef',
      'imagePath': ImagePath.person6,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).likedListTitle),
      body: _likedProfiles.isEmpty ? _buildEmptyState() : _buildLikedList(),
    );
  }

  Widget _buildLikedList() {
    return ListView.builder(
      // padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      itemCount: _likedProfiles.length,
      itemBuilder: (context, index) {
        final profile = _likedProfiles[index];
        return _buildProfileCard(profile, index);
      },
    );
  }

  Widget _buildProfileCard(Map<String, dynamic> profile, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(profile['imagePath'], height: 56.h, width: 56.w),
              10.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile['name'],
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Text(
                    profile['occupation'],
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),
            ],
          ),
          GestureDetector(
            onTap:
                () => showDialog(
                  context: context,
                  builder:
                      (context) => ShowLikedDialog(
                        onConfirm: () => _removeFromLikedList(index),
                        onCancel: () => _removeFromLikedList(index),
                      ),
                ),
            // onTap: () => _showDislikeDialog(profile, index),
            child: Container(
              height: 48.h,
              width: 112.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.lightGrayBorderColor),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.clear, color: AppColors.primaryColor, size: 24.w),
                  10.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).likedListDislike,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeFromLikedList(int index) {
    NavigationService.goBack;
    setState(() {
      _likedProfiles.removeAt(index);
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).likedListRemovedFromList),
        backgroundColor: AppColors.primaryColor,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).likedListEmpty,
            style: AppTextStyleSU.regular14(AppColors.lightWhiteTextColor),
          ),
        ],
      ),
    );
  }
}
