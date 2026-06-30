import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/profile_photo_shimmer.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/account_details/account_information_model.dart';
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

  // Current user's account information (fetched from the account-info API; the
  // bearer token identifies the user).
  AccountData? _account;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAccount();
  }

  Future<void> _fetchAccount() async {
    final response = await AccountDetailsService.getAccountInformation();
    if (!mounted) return;
    setState(() {
      _account = response?.data;
      _isLoading = false;
    });
  }

  PersonalInformation? get _personal => _account?.personalInformation;

  /// First name + last-name initial, e.g. "John D". Falls back to the email or
  /// a generic label when no name is set.
  String get _displayName {
    final first = _personal?.firstName?.trim() ?? '';
    final last = _personal?.surName?.trim() ?? '';
    if (first.isEmpty && last.isEmpty) {
      return _personal?.email?.split('@').first ?? 'User';
    }
    final initial = last.isNotEmpty ? ' ${last[0]}' : '';
    return '$first$initial'.trim();
  }

  /// Age in whole years from a `YYYY-MM-DD` (or ISO) date-of-birth string, or
  /// null when it can't be parsed.
  int? _ageFromDob(String? dob) {
    if (dob == null || dob.isEmpty) return null;
    final birth = DateTime.tryParse(dob);
    if (birth == null) return null;
    final now = DateTime.now();
    var age = now.year - birth.year;
    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      age--;
    }
    return age < 0 ? null : age;
  }

  /// Build a short intro from the user's name, job position and age only.
  /// Falls back to the localized sample when none of those are available.
  String _composeBio(BuildContext context) {
    final pi = _personal;
    final income =
        (_account?.sourceOfIncome != null &&
                _account!.sourceOfIncome!.isNotEmpty)
            ? _account!.sourceOfIncome!.first
            : null;

    final name = pi?.firstName?.trim();
    final age = _ageFromDob(pi?.dateOfBirth);
    final position =
        income?.positionTitle ?? income?.occupation ?? income?.sourceOfIncome;
    final hasPosition = position != null && position.trim().isNotEmpty;

    final sentences = <String>[];
    if (name != null && name.isNotEmpty) {
      sentences.add('Hi, I\'m $name.');
    }
    if (age != null && hasPosition) {
      sentences.add('I\'m $age years old and work as ${position.trim()}.');
    } else if (age != null) {
      sentences.add('I\'m $age years old.');
    } else if (hasPosition) {
      sentences.add('I work as ${position.trim()}.');
    }

    if (sentences.isEmpty) {
      // Nothing structured to describe yet — keep the sample copy.
      return AppLocalizations.of(context).viewProfileBio;
    }
    return sentences.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).profileTitle),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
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

  /// Clean default avatar (person silhouette, no "Edit" baked in) shown when
  /// the user has no photo. This is a display page, so no edit affordance.
  Widget _placeholderAvatar() {
    return SvgPicture.asset(ImagePath.profileDefaultIcon, fit: BoxFit.cover);
  }

  /// Profile photo from the saved user data (AuthCubit) — falls back to the
  /// clean placeholder avatar when none is set.
  Widget _buildProfilePhoto() {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (a, b) => a.userData?.profilePhoto != b.userData?.profilePhoto,
      builder: (context, authState) {
        final url = authState.userData?.profilePhoto;
        if (url != null && url.isNotEmpty) {
          return CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            fadeInDuration: const Duration(milliseconds: 150),
            placeholder: (context, _) => const ProfilePhotoShimmer(),
            errorWidget: (context, _, __) => _placeholderAvatar(),
          );
        }
        return _placeholderAvatar();
      },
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
              child: _buildProfilePhoto(),
            ),
            if (_account?.isVerified == true)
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
        Expanded(
          child: Text(
            _displayName,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
        ),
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
                      AppLocalizations.of(context).profileRating,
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
                    AppLocalizations.of(context).viewProfilePoints,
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
          AppLocalizations.of(context).viewProfileIntroduction,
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
        // Bio text — composed from the account data (falls back to sample copy).
        Text(
          _composeBio(context),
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
            _isExpanded
                ? AppLocalizations.of(context).viewProfileReadLess
                : AppLocalizations.of(context).viewProfileReadMore,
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
              AppLocalizations.of(context).viewProfileReviews,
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
                  role: AppLocalizations.of(context).viewProfileRoleLandlord,
                  timeAgo: "3 days ago",
                  review: AppLocalizations.of(context).viewProfileReviewSample1,
                  imageAsset: ImagePath.tenantFrame,
                ),
              ),
              12.horizontalSpace,
              SizedBox(
                width: 300.w,
                height: 190.h,
                child: _buildReviewCard(
                  name: "Sarah M",
                  role: AppLocalizations.of(context).viewProfileRoleLandlord,
                  timeAgo: "2 weeks ago",
                  review: AppLocalizations.of(context).viewProfileReviewSample2,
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
