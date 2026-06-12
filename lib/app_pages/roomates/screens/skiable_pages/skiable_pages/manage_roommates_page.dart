import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/current_roommates_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/disliked_list_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/liked_list_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/matched_roommates_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_search_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ManageRoommatesPage extends StatefulWidget {
  const ManageRoommatesPage({super.key});

  @override
  State<ManageRoommatesPage> createState() => _ManageRoommatesPageState();
}

class _ManageRoommatesPageState extends State<ManageRoommatesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).manageRoommatesTitle,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Container(
              // height: 100.h,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              // decoration: BoxDecoration(color: Colors.red),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LikedListPage(),
                        ),
                      );
                    },
                    child: Container(
                      height: 112.h,
                      width: 109.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.lightGrayBorderColor,
                        ),

                        // color: Colors.blue,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.roommatesLiked,
                            height: 48.h,
                            width: 48.w,
                          ),
                          15.verticalSpace,
                          Text(
                            AppLocalizations.of(context).manageRoommatesLiked,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DislikedListPage(),
                        ),
                      );
                    },
                    child: Container(
                      height: 112.h,
                      width: 109.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.lightGrayBorderColor,
                        ),

                        // color: Colors.blue,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.roommatesDisliked,
                            height: 48.h,
                            width: 48.w,
                          ),
                          15.verticalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).manageRoommatesDisliked,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        barrierColor: Colors.transparent,
                        builder: (context) => const BlurSearchPage(),
                      );
                    },
                    child: Container(
                      height: 112.h,
                      width: 109.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.lightGrayBorderColor,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.roommatesSearch,
                            height: 48.h,
                            width: 48.w,
                          ),
                          15.verticalSpace,
                          Text(
                            AppLocalizations.of(context).search,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MatchedRoommatesPage(),
                  ),
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  height: 294.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.lightGrayBorderColor),

                    // color: Colors.blue,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      24.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: 10.h),
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).manageRoommatesMatchedTitle,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                "03",
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.lightText,
                                ),
                              ),
                              16.horizontalSpace,
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16.w,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                      24.verticalSpace,
                      Row(
                        children: [
                          Image.asset(
                            ImagePath.person3,
                            height: 56.h,
                            width: 56.w,
                          ),
                          // SvgIcon(
                          //   assetPath: ImagePath.person4,
                          //   height: 56.h,
                          //   width: 56.w,
                          // ),
                          10.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Anisha S.",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                "Teacher",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        children: [
                          Image.asset(
                            ImagePath.person1,
                            height: 56.h,
                            width: 56.w,
                          ),
                          10.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Ravi K.",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                "Software Engineer",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Row(
                        children: [
                          Image.asset(
                            ImagePath.person6,
                            height: 56.h,
                            width: 56.w,
                          ),
                          10.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "maya T..",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                "Teacher",
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // decoration: BoxDecoration(color: Colors.red),
              ),
            ),
            16.verticalSpace,
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CurrentRoommatesPage(),
                  ),
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  height: 236.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.lightGrayBorderColor),

                    // color: Colors.blue,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      24.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: 10.h),
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).manageRoommatesCurrentTitle,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                "03",
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.lightText,
                                ),
                              ),
                              16.horizontalSpace,
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16.w,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ProfileCard(
                              name: 'Sofia R.',
                              isVerified: true,
                              circleRadius: 70,
                              imageUrl: ImagePath.person8,
                              backgroundColor: const Color(0xFFE3F2FD),
                              verifiedBadgeColor: const Color(0xFF2196F3),
                            ),
                            16.horizontalSpace,
                            ProfileCard(
                              name: 'Liam M.',
                              isVerified: true,
                              circleRadius: 70,
                              imageUrl: ImagePath.person4,
                              backgroundColor: const Color(0xFFE3F2FD),
                              verifiedBadgeColor: const Color(0xFF2196F3),
                            ),

                            16.horizontalSpace,
                            ProfileCard(
                              name: 'Haruka T.',
                              isVerified: true,
                              circleRadius: 70,
                              imageUrl: ImagePath.person5,
                              backgroundColor: const Color(0xFFE3F2FD),
                              verifiedBadgeColor: const Color(0xFF2196F3),
                            ),
                          ],
                        ),
                      ),

                      // ProfileCard(
                      //   name: 'Sofia R.',
                      //   imagePath: ImagePath.person1,
                      //   isVerified: true,
                      // ),
                    ],
                  ),
                  // decoration: BoxDecoration(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileCard extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final bool isVerified;
  final double circleRadius;
  final Color backgroundColor;
  final Color verifiedBadgeColor;

  const ProfileCard({
    Key? key,
    required this.name,
    this.imageUrl,
    this.isVerified = true,
    this.circleRadius = 80,
    this.backgroundColor = const Color(0xFFF5F5F5),
    this.verifiedBadgeColor = const Color(0xFF66BB6A),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108.w,
      height: circleRadius * 2 + 40,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // White text container positioned at bottom
          Positioned(
            bottom: 0,
            child: Container(
              width: 100.w,
              height: 100.h,
              decoration: BoxDecoration(
                // color: AppColors.errorColor,
                color: AppColors.fieldBorderColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8.r),
                  bottomRight: Radius.circular(8.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                name,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
          ),
          // Circular avatar positioned to overlap container
          Positioned(
            top: 20,
            child: Stack(
              children: [
                // Avatar circle
                Container(
                  width: 108.w,
                  height: 110.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: backgroundColor,
                    image: DecorationImage(
                      image: AssetImage(imageUrl ?? ''),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                ),

                // Verified badge
              ],
            ),
          ),
          if (isVerified)
            Positioned(
              right: 5,
              bottom: 55,
              child: SvgIcon(
                assetPath: ImagePath.verifiedGreenIcon,
                height: 24.h,
                width: 24.w,
              ),
            ),
        ],
      ),
    );
  }
}
