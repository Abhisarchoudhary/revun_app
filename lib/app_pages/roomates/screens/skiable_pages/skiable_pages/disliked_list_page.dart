import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/custom_dialogs.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class DislikedListPage extends StatefulWidget {
  const DislikedListPage({super.key});

  @override
  State<DislikedListPage> createState() => _LikedListPageState();
}

class _LikedListPageState extends State<DislikedListPage> {
  // List of disliked profiles
  final List<Map<String, dynamic>> _dislikedProfiles = [
    {
      'id': '1',
      'name': 'Anisha S.',
      'occupation': 'Teacher',
      'imagePath': ImagePath.person3,
      'isVerified': true,
    },
    {
      'id': '2',
      'name': 'Ravi K.',
      'occupation': 'Software Engineer',
      'imagePath': ImagePath.person1,
      'isVerified': true,
    },
    {
      'id': '3',
      'name': 'Maya T.',
      'occupation': 'Chef',
      'imagePath': ImagePath.person6,
      'isVerified': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).roommateDislikedListTitle),
      body:
          _dislikedProfiles.isEmpty ? _buildEmptyState() : _buildDislikedList(),
    );
  }

  Widget _buildDislikedList() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: ListView.builder(
        itemCount: _dislikedProfiles.length,
        itemBuilder: (context, index) {
          final profile = _dislikedProfiles[index];
          return _buildProfileCard(profile, index);
        },
      ),
    );
  }

  Widget _buildProfileCard(Map<String, dynamic> profile, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Profile image with verification badge
              Stack(
                children: [
                  Container(
                    height: 56.h,
                    width: 56.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(profile['imagePath']),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (profile['isVerified'] == true)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        height: 16.h,
                        width: 16.w,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 10.w,
                        ),
                      ),
                    ),
                ],
              ),
              12.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile['name'],
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  4.verticalSpace,
                  Text(
                    profile['occupation'],
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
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
                      (context) => ShowDislikedDialog(
                        onConfirm: () => _moveToLikedList(index),
                        onCancel: () => _moveToLikedList(index),
                      ),
                ),
            child: Container(
              height: 48.h,
              width: 112.w,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgIcon(
                    assetPath: ImagePath.star,
                    height: 14.h,
                    width: 16.w,
                    color: AppColors.textWhiteColor,
                  ),
                  // Icon(Icons.star, color: Colors.white, size: 20.w),
                  8.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).roommateLikeButton,
                    style: AppTextStyleSU.semiBold16(Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLikeDialog(Map<String, dynamic> profile, int index) {
    CustomDialogs.showLikeDialog(
      context: context,
      title1: AppLocalizations.of(context).roommateSwipedRight,
      title2: AppLocalizations.of(context).roommateInterested,
      leftButtonText: AppLocalizations.of(context).roommateLikedListButton,
      rightButtonText: AppLocalizations.of(context).roommateLikeButton,
      onLeftButtonTap: () {
        // Navigate to liked list
        print("Navigate to liked list");
      },
      onRightButtonTap: () => _moveToLikedList(index),
      onCloseTap: () {},
    );
  }

  void _moveToLikedList(int index) {
    NavigationService.goBack;
    setState(() {
      _dislikedProfiles.removeAt(index);
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).roommateMovedToLikedList),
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
            AppLocalizations.of(context).roommateNoDislikedProfiles,
            style: AppTextStyleSU.regular14(AppColors.lightText),
          ),
        ],
      ),
    );
  }
}
