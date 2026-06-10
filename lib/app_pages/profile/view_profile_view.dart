import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ViewProfileView extends StatefulWidget {
  const ViewProfileView({super.key});

  @override
  State<ViewProfileView> createState() => _ViewProfileViewState();
}

class _ViewProfileViewState extends State<ViewProfileView> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Profile"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            _buildProfileHeader(),
            24.verticalSpace,
            _buildStatsRow(),
            24.verticalSpace,

            24.verticalSpace,
            _buildIntroductionSection(),
            40.verticalSpace,
            _buildReviewsSection(),
            40.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Profile photo with verified badge
        Stack(
          children: [
            Container(
              width: 120.w,
              height: 120.h,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: Image.asset(ImagePath.profileImage2, fit: BoxFit.cover),
            ),
            Positioned(
              bottom: 10,
              right: 5,
              child: SvgIcon(
                assetPath: ImagePath.blueVerifyTickIcon,
                height: 24.h,
                width: 24.w,
              ),
            ),
          ],
        ),
        // SizedBox(
        //   width: 72.w,
        //   height: 78.h,
        //   child: Stack(
        //     children: [
        //       Stack(
        //         children: [
        //           Container(
        //             width: 120.w,
        //             height: 120.h,
        //             clipBehavior: Clip.antiAlias,
        //             decoration: const BoxDecoration(shape: BoxShape.circle),
        //             child: Image.asset(
        //               ImagePath.profileImage2,
        //               fit: BoxFit.cover,
        //             ),
        //           ),
        //           Positioned(
        //             bottom: 10,
        //             right: 5,
        //             child: SvgIcon(
        //               assetPath: ImagePath.blueVerifyTickIcon,
        //               height: 24.h,
        //               width: 24.w,
        //             ),
        //           ),
        //         ],
        //       ),
        //     ],
        //   ),
        // ),
        16.horizontalSpace,
        Text("John D", style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "4.7",
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ],
              ),
              6.verticalSpace,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgIcon(
                    assetPath: ImagePath.ratingIcon,
                    height: 16.h,
                    width: 16.w,
                  ),
                  4.horizontalSpace,
                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      "Rating",
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                  ),
                  // Icon(
                  //   Icons.star_outline_rounded,
                  //   size: 14.sp,
                  //   color: AppColors.subTextColor,
                  // ),
                  // 4.horizontalSpace,
                  // Text(
                  //   "Rating",
                  //   style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  // ),
                ],
              ),
            ],
          ),
        ),
        Container(
          width: 1.w,
          height: 40.h,
          color: AppColors.lightGrayBorderColor,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "1358",
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
              6.verticalSpace,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    ImagePath.pointIcon,
                    width: 16.w,
                    height: 16.h,
                  ),
                  4.horizontalSpace,
                  Text(
                    "Points",
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIntroductionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Introduction",
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        // Video thumbnail with play button
        Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.asset(
                ImagePath.tenantVideoThumbnail,
                width: double.infinity,
                height: 297.h,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              width: 52.w,
              height: 52.h,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 30.sp,
                color: AppColors.primaryColor,
              ),
            ),
          ],
        ),
        16.verticalSpace,
        // Bio text
        Text(
          "I'm 27 years old and work full-time as a bank teller with a steady 9-to-5 schedule. Since my weekdays are usually structured, I really appreciate coming home to a space that feels calm, clean, and welcoming. I'm looking for a long-term living arrangement (12+ months) with a roommate who values mutual respect and a comfortable home environment."
          "\n\n"
          "I'd describe myself as more on the introverted side, but I enjoy occasional conversations, shared meals, or movie nights. I also value personal space and quiet time, so I'm respectful of boundaries. On weekends, I usually like to relax, catch up on reading, or explore new cafés around the city.",
          style: AppTextStyleSU.regular16(
            AppColors.primaryText,
            textHeight: 24 / 16,
          ).copyWith(letterSpacing: 0.3),
          textAlign: TextAlign.justify,
          maxLines: _isExpanded ? null : 3,
          overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        8.verticalSpace,
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Text(
            _isExpanded ? "Read less" : "Read more",
            style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Reviews",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            _buildStarRating(4.5),
          ],
        ),
        24.verticalSpace,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 320.w,
                height: 190.h,
                child: _buildReviewCard(
                  name: "James C",
                  role: "Landlord",
                  timeAgo: "3 days ago",
                  review:
                      "John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.",
                  imageAsset: ImagePath.tenantFrame,
                ),
              ),
              12.horizontalSpace,
              SizedBox(
                width: 300.w,
                height: 190.h,
                child: _buildReviewCard(
                  name: "Sarah M",
                  role: "Landlord",
                  timeAgo: "2 weeks ago",
                  review:
                      "John was a great tenant. He was always communicative and professional throughout the tenancy.",
                  imageAsset: ImagePath.tenantFrame,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStarRating(double rating) {
    return Padding(
      padding: EdgeInsets.only(right: 2.w),
      child: SvgIcon(
        assetPath: ImagePath.tenantRatingIcon,
        height: 19.h,
        width: 136.w,
      ),
      // child: Image.asset(
      //   ImagePath.tenantRatingIcon,
      //   width: 140.w,
      //   height: 20.h,
      //   fit: BoxFit.contain,
      // ),
    );
  }

  Widget _buildReviewCard({
    required String name,
    required String role,
    required String timeAgo,
    required String review,
    required String imageAsset,
  }) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.lightGrayBorderColor, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"$review"',
            style: AppTextStyleSU.regular18(
              AppColors.primaryText,
              textHeight: 22 / 14,
            ),
          ),

          const Spacer(),

          Row(
            children: [
              SizedBox(
                width: 36.w,
                height: 36.h,
                child: Image.asset(imageAsset, fit: BoxFit.cover),
              ),
              12.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: name,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                        TextSpan(
                          text: "  ($role)",
                          style: AppTextStyleSU.regular12(
                            AppColors.subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  4.verticalSpace,
                  Text(
                    timeAgo,
                    style: AppTextStyleSU.regular12(AppColors.subTextColor),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget _buildReviewCard({
  //   required String name,
  //   required String role,
  //   required String timeAgo,
  //   required String review,
  //   required String imageAsset,
  // }) {
  //   return Container(
  //     padding: EdgeInsets.all(10.w),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16.r),
  //       border: Border.all(color: AppColors.lightGrayBorderColor, width: 1.w),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           '"$review"',
  //           style: AppTextStyleSU.regular18(
  //             AppColors.primaryText,
  //             textHeight: 22 / 14,
  //           ),
  //         ),
  //         27.verticalSpace,
  //         Row(
  //           children: [
  //             SizedBox(
  //               width: 36.w,
  //               height: 36.h,
  //               child: Image.asset(imageAsset, fit: BoxFit.cover),
  //             ),
  //             12.horizontalSpace,
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 RichText(
  //                   text: TextSpan(
  //                     children: [
  //                       TextSpan(
  //                         text: name,
  //                         style: AppTextStyleSU.regular16(
  //                           AppColors.primaryText,
  //                         ),
  //                       ),
  //                       TextSpan(
  //                         text: "  ($role)",
  //                         style: AppTextStyleSU.regular12(
  //                           AppColors.subTextColor,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 4.verticalSpace,
  //                 Text(
  //                   timeAgo,
  //                   style: AppTextStyleSU.regular12(AppColors.subTextColor),
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
