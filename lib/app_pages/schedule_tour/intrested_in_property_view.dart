import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_details_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class InterestedInPropertyView extends StatefulWidget {
  final TourDetailsData tourDetails;
  final bool showFeedbackDialog;

  const InterestedInPropertyView({
    super.key,
    required this.tourDetails,
    this.showFeedbackDialog = false,
  });

  @override
  State<InterestedInPropertyView> createState() =>
      _InterestedInPropertyViewState();
}

class _InterestedInPropertyViewState extends State<InterestedInPropertyView> {
  bool _showDialog = false;

  @override
  void initState() {
    super.initState();
    print("propertyDetails ==>> ${widget.tourDetails.property?.thumbnailUrl}");
    if (widget.showFeedbackDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _showDialog = true);
      });
    }
  }

  String get _agentName => widget.tourDetails.agent?.name ?? 'Agent';

  String? get _agentPhoto => widget.tourDetails.agent?.profilePhoto;

  String? get _propertyImage => widget.tourDetails.property?.thumbnailUrl;

  String get _address => [
    widget.tourDetails.property?.address,
    widget.tourDetails.property?.city,
  ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildTitle(),
                  _buildPropertyImage(),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 32.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildReserveSection(),
                        22.5.verticalSpace,
                        _buildAgentInfo(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _buildActionButtons(),
            if (_showDialog) _buildFeedbackOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Center(
        child: Text(
          AppLocalizations.of(context).scheduleTourInterestedInThisProperty,
          style: AppTextStyleSU.bold16(AppColors.primaryText),
        ),
      ),
    );
  }

  Widget _buildPropertyImage() {
    return SizedBox(
      height: 393.h,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child:
                _propertyImage != null && _propertyImage?.isNotEmpty == true
                    ? AppCacheImage(url: _propertyImage!, fit: BoxFit.cover)
                    : Image.asset(
                      ImagePath.modernHouse,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => Container(
                            color: AppColors.selectedBGColor,
                            child: Icon(
                              Icons.home,
                              size: 48.sp,
                              color: AppColors.subTextColor,
                            ),
                          ),
                    ),
          ),
          Positioned(
            top: 16.h,
            left: 16.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.newSurfaceColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    AppLocalizations.of(context).scheduleTourTourCompleted,
                    style: AppTextStyleSU.bold16(Colors.white),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3.55, sigmaY: 3.55),
                child: Container(
                  height: 64.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  color: AppColors.primaryText.withValues(alpha: 0.3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.bold18(Colors.white),
                          children: [
                            const TextSpan(text: '\$1,650'),
                            TextSpan(
                              text: AppLocalizations.of(context).scheduleTourPerMonthSuffix,
                              style: AppTextStyleSU.regular14(Colors.white),
                            ),
                          ],
                        ),
                      ),
                      4.verticalSpace,
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16.sp,
                            color: Colors.white,
                          ),
                          4.horizontalSpace,
                          Expanded(
                            child: Text(
                              _address.isNotEmpty
                                  ? _address
                                  : AppLocalizations.of(context).scheduleTourDefaultAddress,
                              style: AppTextStyleSU.regular16(Colors.white),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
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
    );
  }

  Widget _buildReserveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.bold20(AppColors.primaryText),
            children: [
              TextSpan(text: AppLocalizations.of(context).scheduleTourReserveThisPrefix),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourPropertyWord,
                style: AppTextStyleSU.bold20(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        8.verticalSpace,
        Text(
          AppLocalizations.of(context).scheduleTourStartApplicationBeforeTaken,
          style: AppTextStyleSU.regular14(AppColors.subTextColor),
        ),
      ],
    );
  }

  Widget _buildAgentInfo() {
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 54.r,
              backgroundImage:
                  (_agentPhoto != null && _agentPhoto!.isNotEmpty)
                      ? NetworkImage(_agentPhoto!)
                      : AssetImage(ImagePath.profileImage1) as ImageProvider,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.9683 0.921857C11.5559 0.396818 12.4441 0.396818 13.0317 0.921857L15.2239 2.88069C15.4854 3.11437 15.8185 3.25234 16.1687 3.27203L19.1039 3.43706C19.8907 3.48129 20.5187 4.10933 20.5629 4.89608L20.728 7.83132C20.7477 8.18148 20.8856 8.51458 21.1193 8.77609L23.0781 10.9683C23.6032 11.5559 23.6032 12.4441 23.0781 13.0317L21.1193 15.2239C20.8856 15.4854 20.7477 15.8185 20.728 16.1687L20.5629 19.1039C20.5187 19.8907 19.8907 20.5187 19.1039 20.5629L16.1687 20.728C15.8185 20.7477 15.4854 20.8856 15.2239 21.1193L13.0317 23.0781C12.4441 23.6032 11.5559 23.6032 10.9683 23.0781L8.77609 21.1193C8.51458 20.8856 8.18148 20.7477 7.83132 20.728L4.89608 20.5629C4.10933 20.5187 3.48129 19.8907 3.43706 19.1039L3.27203 16.1687C3.25234 15.8185 3.11437 15.4854 2.88069 15.2239L0.921857 13.0317C0.396818 12.4441 0.396818 11.5559 0.921857 10.9683L2.88069 8.77609C3.11437 8.51458 3.25234 8.18148 3.27203 7.83132L3.43706 4.89608C3.48129 4.10933 4.10933 3.48129 4.89608 3.43706L7.83132 3.27203C8.18148 3.25234 8.51458 3.11437 8.77609 2.88069L10.9683 0.921857Z" fill="#0086FF"/>
<path d="M17.2665 8.10155C17.054 7.87053 16.7735 7.74219 16.4759 7.74219C16.1784 7.74219 15.8979 7.87053 15.6854 8.10155L10.4744 13.8171L8.8677 12.0545C8.65518 11.8235 8.37466 11.6952 8.07713 11.6952C7.7796 11.6952 7.49907 11.8235 7.28655 12.0545C6.86151 12.5166 6.86151 13.2695 7.28655 13.7316L9.68378 16.3669C9.8963 16.5979 10.1768 16.7262 10.4744 16.7262C10.7719 16.7262 11.0524 16.5979 11.2649 16.3669L17.2665 9.78713C17.6915 9.32509 17.6915 8.57214 17.2665 8.10155Z" fill="white"/>
</svg>
''',
              ),
            ),
          ],
        ),
        16.horizontalSpace,
        Text(_agentName, style: AppTextStyleSU.bold20(AppColors.primaryText)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          const Spacer(),
          22.5.verticalSpace,
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    NavigationService.navigateToAndRemoveAll(
                      AppRoutes.bottomNavigationBarView,
                    );
                  },
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F9FE),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      AppLocalizations.of(context).scheduleTourNotInterested,
                      style: AppTextStyleSU.regular18(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ),
                ),
              ),
              15.horizontalSpace,
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    ///user is already logged in and verified at this point
                    NavigationService.navigateTo(
                      AppRoutes.reserveRoleSelectionView,
                    );
                  },
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: AppColors.newPrimaryColor,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      AppLocalizations.of(context).scheduleTourReserve,
                      style: AppTextStyleSU.bold18(Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          8.verticalSpace,
          Center(
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
                children: [
                  TextSpan(text: AppLocalizations.of(context).scheduleTourNoCommitmentUntilOfferPrefix),
                  TextSpan(
                    text: AppLocalizations.of(context).scheduleTourAccepted,
                    style: AppTextStyleSU.regular14(AppColors.newPrimaryColor),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _showDialog = false),
        child: Container(
          color: AppColors.newSurfaceColor.withValues(alpha: 0.2),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Center(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: AppTextStyleSU.bold20(
                                AppColors.primaryText,
                              ).copyWith(height: 1.2),
                              children: [
                                TextSpan(
                                  text: AppLocalizations.of(context).scheduleTourThanksForSharingYourPrefix,
                                ),
                                TextSpan(
                                  text: AppLocalizations.of(context).scheduleTourFeedbackExclaim,
                                  style: AppTextStyleSU.bold20(
                                    AppColors.newPrimaryColor,
                                  ).copyWith(height: 1.2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _showDialog = false),
                          child: Icon(
                            Icons.close,
                            size: 24.sp,
                            color: AppColors.activeBorderColor,
                          ),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    Text(
                      AppLocalizations.of(context).scheduleTourRatingsHelpConnectTenants,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ).copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
