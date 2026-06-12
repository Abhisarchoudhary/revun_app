import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/screens/roommate_detailed_profile_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_search_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class FindARoommatesPage extends StatefulWidget {
  final bool? isEdit;
  final bool? isPropertyPreferences;
  const FindARoommatesPage({
    super.key,
    required this.isEdit,
    this.isPropertyPreferences,
  });

  @override
  State<FindARoommatesPage> createState() => _RoommateProfilePreviewPageState();
}

class _RoommateProfilePreviewPageState extends State<FindARoommatesPage>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _animation;
  Offset _position = Offset.zero;
  double _angle = 0.0;
  List<int> _swipedProfiles = []; // Track swiped profiles
  bool _showLikeOverlay = false;
  bool _showDislikeOverlay = false;

  // Sample data for 5 profiles
  final List<Map<String, dynamic>> profiles = [
    {
      'name': 'Ravi K.',
      'age': '27',
      'occupation': 'Software Engineer',
      'gender': 'Male',
      'moveIn': '01 May 2025',
      'occupancy': 'Single Occupant',
      'image': ImagePath.roommatePreferencesImage19,
    },
    {
      'name': 'Liam M.',
      'age': '24',
      'occupation': 'Accountant',
      'gender': 'Male',
      'moveIn': '01 May 2025',
      'occupancy': '3 person Family',
      'image': ImagePath.roommatePreferencesImage21,
    },
    {
      'name': 'Haruka T.',
      'age': '27',
      'occupation': 'Lawyer',
      'gender': 'Female',
      'moveIn': '01 May 2025',
      'occupancy': '3 person Group',
      'image': ImagePath.roommatePreferencesImage20,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RoommateProfileCubit(),
      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).findRoommatesFindARoommate,
          actions: [
            InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => const BlurSearchPage(),
                );
              },
              child: Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: AppColors.backButtonBGColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.backButtonBGColor),
              ),
                child: Icon(Icons.search, color: AppColors.primaryColor),
              ),
            ),
            20.horizontalSpace,
          ],
        ),
        body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                15.verticalSpace,
              Expanded(child: _buildSwipeableCardStack()),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomActionBar(),
      ),
    );
  }

  Widget _buildSwipeableCardStack() {
    // No completion message - automatically restart the list

    return Stack(
      children: [
        // Background cards (stacked behind)
        for (
          int i = _currentIndex + 1;
          i < math.min(_currentIndex + 3, profiles.length);
          i++
        )
          Positioned(
            top: (i - _currentIndex) * 10.0,
            left: (i - _currentIndex) * 5.0,
            right: (i - _currentIndex) * 5.0,
            child: Transform.scale(
              scale: 1.0 - (i - _currentIndex) * 0.05,
              child: Opacity(
                opacity: 1.0 - (i - _currentIndex) * 0.3,
                child: _buildProfileCard(profiles[i], isBackground: true),
              ),
            ),
          ),
        // Current card (on top)
        if (_currentIndex < profiles.length)
          Positioned.fill(
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: _position,
                    child: Transform.rotate(
                      angle: _angle,
                      child: _buildProfileCard(profiles[_currentIndex]),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  void _onPanStart(DragStartDetails details) {
    _animationController.stop();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _position += details.delta;
      _angle = _position.dx * 0.001;

      // Don't show overlays during drag - only show after swipe completes
      _showLikeOverlay = false;
      _showDislikeOverlay = false;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;
    final threshold = screenWidth * 0.3;

    // Hide overlays when pan ends
    setState(() {
      _showLikeOverlay = false;
      _showDislikeOverlay = false;
    });

    if (_position.dx.abs() > threshold) {
      // Swipe away
      _swipeAway();
    } else {
      // Return to center
      _returnToCenter();
    }
  }

  void _swipeAway() {
    final screenWidth = MediaQuery.of(context).size.width;
    final direction = _position.dx > 0 ? 1.0 : -1.0;

    // Add current profile to swiped list
    if (!_swipedProfiles.contains(_currentIndex)) {
      _swipedProfiles.add(_currentIndex);
    }

    // Show overlay based on swipe direction
    setState(() {
      if (direction > 0) {
        _showLikeOverlay = true;
        _showDislikeOverlay = false;
      } else {
        _showLikeOverlay = false;
        _showDislikeOverlay = true;
      }
    });

    _animationController.forward().then((_) {
      setState(() {
        _currentIndex++;
        _position = Offset.zero;
        _angle = 0.0;

        // Hide overlays after animation
        _showLikeOverlay = false;
        _showDislikeOverlay = false;

        // Check if 1 profile has been swiped - show match page
        if (_swipedProfiles.length >= 3) {
          _showMatchPage();
        }
        // Check if all profiles are completed - restart automatically
        else if (_currentIndex >= profiles.length) {
          _currentIndex = 0; // Reset to first profile
          _swipedProfiles.clear(); // Clear swiped list
        }
      });
      _animationController.reset();
    });

    setState(() {
      _position = Offset(direction * screenWidth * 2, _position.dy);
      _angle = direction * 0.5;
    });
  }

  void _returnToCenter() {
    _animationController.forward().then((_) {
      _animationController.reset();
    });

    setState(() {
      _position = Offset.zero;
      _angle = 0.0;
    });
  }

  Widget _buildProfileCard(
    Map<String, dynamic> profile, {
    bool isBackground = false,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => RoommateDetailedProfilePage(name: profile['name']),
          ),
        );
      },
      child: Container(
        height: 622.h,
                  width: double.infinity,
        // same as Figma position
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0A001D3D), // #001D3D @ 4% opacity (0A hex)
              blurRadius: 24,
              offset: const Offset(0, 0),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
                  child: Stack(
            fit: StackFit.expand,
                    children: [
              Image.asset(profile['image'], fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.4),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Location bar on top left
                    if (profile['name'] == 'Haruka T.') ...[
                      Positioned(
                        top: 20,
                        left: 15,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0x4D001D3D), // #001D3D4D
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20.r),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.white,
                                    size: 16.w,
                                  ),
                                  4.horizontalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).findRoommatesLocationPortlandMississauga,
                                    style: AppTextStyleSU.regular14(
                                      Colors.white,
                                    ),
                                  ),
                                  4.horizontalSpace,
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.white,
                                    size: 12.w,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                      Positioned(
                        top: 15,
                        right: 15,
                        child: SvgIcon(
                          assetPath: ImagePath.percentage,
                          height: 40.h,
                          width: 40.w,
                        ),
                      ),
                      Positioned(
                        bottom: 85.h,
                        left: 16.w,
                      right: 16.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                    profile['name'],
                                      style: AppTextStyleSU.semiBold20(
                                      AppColors.textWhiteColor,
                                      ),
                                    ),
                                    8.horizontalSpace,
                                    SvgIcon(
                                      assetPath: ImagePath.verifiedGreenIcon,
                                    ),
                                  ],
                                ),
                                Text(
                                profile['age'],
                                  style: AppTextStyleSU.semiBold20(
                                  AppColors.textWhiteColor,
                                  ),
                                ),
                              ],
                            ),
                            10.verticalSpace,
                            Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Row(
                                  children: [
                                    SvgIcon(assetPath: ImagePath.bag),
                                    10.horizontalSpace,
                                    Text(
                                    profile['occupation'],
                                      style: AppTextStyleSU.regular16(
                                      AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                profile['gender'],
                                style: AppTextStyleSU.regular16(
                                  AppColors.textWhiteColor,
                                ),
                                ),
                              ],
                            ),
                            10.verticalSpace,
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 84.h,
                          child: ClipRRect(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16.r),
                              bottomRight: Radius.circular(16.r),
                            ),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(
                                  color: AppColors.blackColor.withOpacity(0.7),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 12.h,
                                  ),
                                  child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                        // Debug text to see occupancy value
                                        ...[
                                          if (profile['occupancy'] ==
                                              '3 person Family')
                                            SvgIcon(
                                              assetPath:
                                                  ImagePath.multipleOccupants,
                                              height: 20.h,
                                              width: 20.w,
                                              color: AppColors.textWhiteColor,
                                            )
                                          else if (profile['occupancy'] ==
                                              '3 person Group')
                                          SvgIcon(
                                            assetPath:
                                                ImagePath.personCircleIcon,
                                            height: 20.h,
                                            width: 20.w,
                                              color: AppColors.textWhiteColor,
                                            )
                                          else
                                            SvgIcon(
                                              assetPath:
                                                  ImagePath.personCircleIcon,
                                              height: 20.h,
                                              width: 20.w,
                                              color: AppColors.textWhiteColor,
                                            ),
                                        ],

                                        // if (profile['occupancy'] ==
                                        //     '3 person Family') ...[
                                        //   SvgIcon(
                                        //     assetPath:
                                        //         ImagePath.multipleOccupants,
                                        //     height: 20.h,
                                        //     width: 20.w,
                                        //     color: AppColors.textWhiteColor,
                                        //   ),
                                        // ] else if (profile['occupancy'] ==
                                        //     '3 person Group') ...[
                                        //   SvgIcon(
                                        //     assetPath:
                                        //         ImagePath.personCircleIcon,
                                        //     height: 20.h,
                                        //     width: 20.w,
                                        //     color: AppColors.textWhiteColor,
                                        //   ),
                                        // ],
                                        // // assets/svg_icons/roomates/RYPM App V2 Frame 1410089987.png
                                        // else ...[
                                        //   SvgIcon(
                                        //     assetPath:
                                        //         ImagePath.personCircleIcon,
                                        //     height: 20.h,
                                        //     width: 20.w,
                                        //     color: AppColors.textWhiteColor,
                                        //   ),
                                        // ],
                                          10.horizontalSpace,
                                          Text(
                                          profile['occupancy'],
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
                                            "Move-In: ${profile['moveIn']}",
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
                        ),
                      ),
                    ],
                  ),
                ),
              // Animated overlay containers for swipe feedback
              if (_showLikeOverlay) _buildLikeOverlay(_showLikeOverlay),
              if (_showDislikeOverlay)
                _buildDislikeOverlay(_showDislikeOverlay),
              ],
            ),
          ),
        ),
    );
    // return Container(
    //   height: 622.h,
    //   width: double.infinity,
    //   decoration: BoxDecoration(
    //     borderRadius: BorderRadius.circular(16.r),
    //     image: DecorationImage(
    //       image: AssetImage(profile['image']),
    //       fit: BoxFit.cover,
    //     ),
    //     gradient: LinearGradient(
    //       begin: Alignment.topCenter,
    //       end: Alignment.bottomCenter,
    //       colors: [
    //         Colors.black.withOpacity(0.0),
    //         Colors.black.withOpacity(0.0),
    //       ],
    //     ),
    //     boxShadow: [
    //       BoxShadow(
    //         color: const Color(0x0A001D3D),
    //         blurRadius: 24,
    //         offset: const Offset(0, 0),
    //         spreadRadius: 0,
    //       ),
    //     ],
    //   ),
    //   child: Stack(
    //     children: [
    //       Positioned(
    //         top: 15,
    //         right: 15,
    //         child: SvgIcon(
    //           assetPath: ImagePath.percentage,
    //           height: 40.h,
    //           width: 40.w,
    //         ),
    //       ),
    //       Positioned(
    //         bottom: 85.h,
    //         left: 16.w,
    //         right: 16.w,
    //         child: Column(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             Row(
    //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //               crossAxisAlignment: CrossAxisAlignment.center,
    //               mainAxisSize: MainAxisSize.max,
    //               children: [
    //                 Row(
    //                   children: [
    //                     Text(
    //                       profile['name'],
    //                       style: AppTextStyleSU.semiBold20(
    //                           AppColors.textWhiteColor),
    //                     ),
    //                     8.horizontalSpace,
    //                     SvgIcon(
    //                       assetPath: ImagePath.verifiedGreenIcon,
    //                     ),
    //                   ],
    //                 ),
    //                 Text(
    //                   profile['age'],
    //                   style:
    //                       AppTextStyleSU.semiBold20(AppColors.textWhiteColor),
    //                 ),
    //               ],
    //             ),
    //             10.verticalSpace,
    //             Row(
    //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //               crossAxisAlignment: CrossAxisAlignment.center,
    //               mainAxisSize: MainAxisSize.max,
    //               children: [
    //                 Row(
    //                   children: [
    //                     SvgIcon(assetPath: ImagePath.bag),
    //                     10.horizontalSpace,
    //                     Text(
    //                       profile['occupation'],
    //                       style: AppTextStyleSU.regular16(
    //                           AppColors.textWhiteColor),
    //                     ),
    //                   ],
    //                 ),
    //                 Text(
    //                   profile['gender'],
    //                   style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
    //                 ),
    //               ],
    //             ),
    //             10.verticalSpace,
    //           ],
    //         ),
    //       ),
    //       Positioned(
    //         bottom: 0,
    //         left: 0,
    //         right: 0,
    //         child: Container(
    //           height: 84.h,
    //           child: ClipRRect(
    //             borderRadius: BorderRadius.only(
    //               bottomLeft: Radius.circular(16.r),
    //               bottomRight: Radius.circular(16.r),
    //             ),
    //             child: BackdropFilter(
    //               filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
    //               child: Container(
    //                 width: MediaQuery.of(context).size.width,
    //                 decoration: BoxDecoration(
    //                   color: AppColors.blackColor.withOpacity(0.7),
    //                 ),
    //                 child: Padding(
    //                   padding: EdgeInsets.symmetric(
    //                     horizontal: 16.w,
    //                     vertical: 12.h,
    //                   ),
    //                   child: Column(
    //                     crossAxisAlignment: CrossAxisAlignment.start,
    //                     children: [
    //                       Row(
    //                         children: [
    //                           // Debug text to see occupancy value

    //                           if (profile['occupancy'] ==
    //                               '3 person Family') ...[
    //                             SvgIcon(
    //                               assetPath: ImagePath.multipleOccupants,
    //                               height: 20.h,
    //                               width: 20.w,
    //                               color: AppColors.textWhiteColor,
    //                             ),
    //                           ] else ...[
    //                             SvgIcon(
    //                               assetPath: ImagePath.personCircleIcon,
    //                               height: 20.h,
    //                               width: 20.w,
    //                               color: AppColors.textWhiteColor,
    //                             ),
    //                           ],
    //                           10.horizontalSpace,
    //                           Text(
    //                             profile['occupancy'],
    //                             style: AppTextStyleSU.regular16(Colors.white),
    //                           ),
    //                         ],
    //                       ),
    //                       12.verticalSpace,
    //                       Row(
    //                         crossAxisAlignment: CrossAxisAlignment.center,
    //                         children: [
    //                           SvgIcon(
    //                             assetPath: ImagePath.home,
    //                             color: AppColors.textWhiteColor,
    //                             height: 20.h,
    //                             width: 20.w,
    //                           ),
    //                           10.horizontalSpace,
    //                           Padding(
    //                             padding: EdgeInsets.only(top: 5.h),
    //                             child: Text(
    //                               "Move-in: ${profile['moveIn']}",
    //                               style: AppTextStyleSU.regular16(Colors.white),
    //                             ),
    //                           ),
    //                         ],
    //                       ),
    //                     ],
    //                   ),
    //                 ),
    //               ),
    //             ),
    //           ),
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }

  void _swipeLeftDislike() {
    // Set position for left swipe
    setState(() {
      _position = Offset(-MediaQuery.of(context).size.width * 0.5, 0);
      _angle = -0.2;
    });

    // Complete swipe after animation
    Future.delayed(Duration(milliseconds: 300), () {
      _swipeAway();
    });
  }

  void _swipeRight() {
    // Go back to previous profile
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _position = Offset.zero;
        _angle = 0.0;
        // Remove from swiped list if it was there
        _swipedProfiles.remove(_currentIndex);
      });
    } else {
      // If at first profile, go to last profile (wrap around)
      setState(() {
        _currentIndex = profiles.length - 1;
        _position = Offset.zero;
        _angle = 0.0;
        // Remove from swiped list if it was there
        _swipedProfiles.remove(_currentIndex);
      });
    }
  }

  void _swipeRightLike() {
    // Set position for right swipe
    setState(() {
      _position = Offset(MediaQuery.of(context).size.width * 0.5, 0);
      _angle = 0.2;
    });

    // Complete swipe after animation
    Future.delayed(Duration(milliseconds: 300), () {
      _swipeAway();
    });
  }

  void _showMatchPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => MatchFoundPage(
              onStartChat: () {
                Navigator.of(context).pop();
                // TODO: Navigate to chat page
              },
              onSendInvite: () {
                Navigator.of(context).pop();
                // TODO: Send roommate invite
              },
              onContinue: () {
                Navigator.of(context).pop();
                // Reset and continue swiping
                setState(() {
                  _currentIndex = 0;
                  _swipedProfiles.clear();
                });
              },
            ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 19.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: _swipeRight,
            child: Container(
            width: 50.w,
            height: 50.h,
            padding: EdgeInsets.all(8.h),
            decoration: BoxDecoration(
              color: AppColors.textWhiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.backButtonBorderColor),
            ),
            child: SvgIcon(
              assetPath:
                  "assets/svg_icons/roomates/Undo Rounded Icon from RYPM App V2.svg",
              height: 19.43.h,
              width: 20.77.w,
            ),
          ),
          ),
          6.horizontalSpace,
          _buildActionButton2(
            borderColor: AppColors.primaryColor,
            textColor: AppColors.primaryColor,
            icon: ImagePath.clear,
            label: AppLocalizations.of(context).findRoommatesDislike,
            width: 120.w,
            backgroundColor: AppColors.textWhiteColor,
            onTap: _swipeLeftDislike,
          ),
          6.horizontalSpace,
          _buildActionButton(
            textColor: AppColors.textWhiteColor,
            icon: ImagePath.star,
            // icon: Icons.star,
            width: 159.w,
            label: AppLocalizations.of(context).findRoommatesLike,
            backgroundColor: AppColors.primaryColor,
            onTap: _swipeRightLike,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    String? label,
    Color? backgroundColor,
    Color? borderColor,
    Color? textColor,
    double? width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.h,
        width: width,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.lightGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: borderColor ?? Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon(
              assetPath: icon,
              height: 20.w,
              width: 20.w,
              color: textColor ?? AppColors.backButtonBGColor,
            ),

            if (label != null) ...[
              8.horizontalSpace,
              Padding(
                padding: EdgeInsets.only(top: 5.h),
                child: Text(
                  label,
                  style: AppTextStyleSU.semiBold16(
                    textColor ?? AppColors.primaryColor,
                    // backgroundColor != null
                    //     ? Colors.white
                    //     : textColor ?? AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton2({
    required String icon,
    String? label,
    Color? backgroundColor,
    Color? borderColor,
    Color? textColor,
    double? width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.h,
        width: width,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.lightGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: borderColor ?? Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon(
              assetPath: icon,
              height: 13.w,
              width: 13.w,
              color: textColor ?? AppColors.backButtonBGColor,
            ),

            if (label != null) ...[
              8.horizontalSpace,
              Padding(
                padding: EdgeInsets.only(top: 5.h),
                child: Text(
                  label,
                  style: AppTextStyleSU.semiBold16(
                    textColor ?? AppColors.primaryColor,
                    // backgroundColor != null
                    //     ? Colors.white
                    //     : textColor ?? AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLikeOverlay(bool showLikeOverlay) {
    return AnimatedOpacity(
      opacity: showLikeOverlay ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(60.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6.18, sigmaY: 6.18),
            child: Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                color: const Color(0x80001D3D), // #001D3D80
                borderRadius: BorderRadius.circular(60.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.star, // Replace with your SVG asset path
                  height: 44.h,
                  width: 48.w,
                  color: AppColors.textWhiteColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDislikeOverlay(bool showDislikeOverlay) {
    return AnimatedOpacity(
      opacity: showDislikeOverlay ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(60.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6.18, sigmaY: 6.18),
            child: Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                color: const Color(0x80FFFFFF), // #FFFFFF80
                borderRadius: BorderRadius.circular(60.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: SvgIcon(
                  assetPath:
                      ImagePath.closeIcon, // Replace with your dislike SVG
                  height: 60.h,
                  width: 60.w,
                  color: AppColors.blackColor, // icon color inside blur
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MatchFoundPage extends StatelessWidget {
  final VoidCallback onStartChat;
  final VoidCallback onSendInvite;
  final VoidCallback onContinue;

  const MatchFoundPage({
    super.key,
    required this.onStartChat,
    required this.onSendInvite,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Container(),
        title: Text(
          AppLocalizations.of(context).findRoommatesYouHaveFoundA,
          style: AppTextStyleSU.semiBold16(AppColors.lightText),
        ),
        actions: [
          InkWell(
            onTap: onContinue,
            child: Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: AppColors.backButtonBGColor,
                borderRadius: BorderRadius.circular(53.r),
              ),
              child: Icon(
                Icons.close,
                color: AppColors.primaryText,
                size: 25.w,
              ),
            ),
          ),
          20.horizontalSpace,
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.cent
            children: [
              Text(
                AppLocalizations.of(context).findRoommatesMatch,
                style: AppTextStyleSU.semiBold40(AppColors.primaryColor),
              ),
              40.verticalSpace,

              Image.asset(
                ImagePath.roommatePreferencesImage22,
                fit: BoxFit.cover,
                height: 248.h,
                width: double.infinity,
              ),

              30.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.6,
                    ),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).findRoommatesMatchLooksLike,
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context).findRoommatesMatchYou,
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context).findRoommatesMatchAnd,
                      ),
                      TextSpan(
                        text: " Ravi K.",
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                      const TextSpan(text: " "),
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).findRoommatesMatchGreatFit,
                      ),
                    ],
                  ),
                ),
              ),
              // Match description
              // Text(
              //   "Looks like You and Ravi K. are a great fit as potential roommates.",
              //   style: AppTextStyleSU.regular16(AppColors.primaryText),
              //   textAlign: TextAlign.center,
              // ),
              60.verticalSpace,

              // Action buttons
              // Row(
              //   children: [
              //     Expanded(
              //       child: GestureDetector(
              //         onTap: onStartChat,
              //         child: Container(
              //           height: 50.h,
              //           decoration: BoxDecoration(
              //             border: Border.all(color: AppColors.primaryColor),
              //             borderRadius: BorderRadius.circular(16.r),
              //           ),
              //           child: Row(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: [
              //               Icon(
              //                 Icons.chat_bubble_outline,
              //                 color: AppColors.primaryColor,
              //                 size: 20.w,
              //               ),
              //               8.horizontalSpace,
              //               Text(
              //                 "Start Chat",
              //                 style: AppTextStyleSU.semiBold16(
              //                   AppColors.primaryColor,
              //                 ),
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //     ),
              //     16.horizontalSpace,
              //     Expanded(
              //       child: GestureDetector(
              //         onTap: onSendInvite,
              //         child: Container(
              //           height: 50.h,
              //           decoration: BoxDecoration(
              //             color: AppColors.primaryColor,
              //             borderRadius: BorderRadius.circular(16.r),
              //           ),
              //           child: Row(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: [
              //               Icon(Icons.home, color: Colors.white, size: 20.w),
              //               8.horizontalSpace,
              //               Text(
              //                 "Send Roommate Invite",
              //                 style: AppTextStyleSU.semiBold16(Colors.white),
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              Column(
                children: [
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            ).findRoommatesFeatureUnderDevelopment,
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      height: 48.h,
                      width: 145.w,
                      decoration: BoxDecoration(
                        color: AppColors.textWhiteColor,
                        border: Border.all(color: AppColors.lightText),
                        borderRadius: BorderRadius.circular(
                          16.r,
                        ), // match your button's radius
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.message,
                            height: 24.h,
                            width: 24.w,
                          ),
                          8.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).findRoommatesStartChat,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  24.verticalSpace,

                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            ).findRoommatesFeatureUnderDevelopment,
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      height: 48.h,
                      width: 235.w,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        border: Border.all(color: AppColors.lightText),
                        borderRadius: BorderRadius.circular(
                          16.r,
                        ), // match your button's radius
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.sendInvite,
                            height: 24.h,
                            width: 24.w,
                          ),
                          8.horizontalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).findRoommatesSendRoommateInvite,
                            style: AppTextStyleSU.regular16(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              30.verticalSpace,

              // Footer text
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Text(
                  AppLocalizations.of(context).findRoommatesPerfectMatchFooter,
                  style: AppTextStyleSU.regular16(
                    AppColors.lightText,
                    textHeight: 24 / 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              20.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
