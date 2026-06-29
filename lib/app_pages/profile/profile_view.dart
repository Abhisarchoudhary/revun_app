import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/add_property/pages/list_property/list_property_page.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_state.dart';
import 'package:revun/common_widget/profile_photo_shimmer.dart';
import 'package:revun/app_pages/profile/cubit/profile_cubit.dart';
import 'package:revun/app_pages/profile/login_first.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_dashboard_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/roommate_loading_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String? _selectedCard;

  @override
  void initState() {
    super.initState();
    // Load the latest account info so the verification tick (is_verified)
    // and other API-backed data are available when the profile opens.
    if (token != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AccountDetailsCubit>().fetchAccountInformation();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).profileTitle,
        leading: Container(),
        actions: [
          IconButton(
            onPressed: () {
              // Handle notification
            },
            icon: SvgIcon(
              assetPath: ImagePath.notifications,
              height: 20.h,
              width: 17.48.w,
            ),
          ),
          IconButton(
            onPressed: () {
              _showProfileMenu(context);
            },
            icon: SvgIcon(
              assetPath: ImagePath.more,
              height: 18.h,
              width: 4.w,
              color: AppColors.primaryText,
            ),
          ),
          12.horizontalSpace,
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,

              // Profile section
              _buildProfileSection(context),

              40.verticalSpace,

              // Five cards grid
              _buildFiveCardsGrid(context),

              29.verticalSpace,

              // Personal Info section
              _buildPersonalInfoSection(context),

              22.verticalSpace,
              // Text(
              //   "Services",
              //   style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              // ),
              // 16.verticalSpace,
              // Services section
              _buildHorizontalServiceList(context),

              165.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    return InkWell(
      onTap: () {
        if (token == null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => LoginToContinue(
                    title: AppLocalizations.of(context).profileMyDetails,
                  ),
            ),
          );
        } else {
          context.read<ProfileCubit>().clickedMyAccount();
        }
      },
      child: Row(
        children: [
          // Profile picture with verification badge
          token == null
              ? Container(
                width: 120.w,
                height: 120.h,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: SizedBox(
                  height: 108.h,
                  width: 108.w,
                  child: SvgIcon(assetPath: ImagePath.addDetails),
                ),
              )
              : Stack(
                children: [
                  Container(
                    width: 120.w,
                    height: 120.h,
                    clipBehavior: Clip.antiAlias,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: BlocBuilder<AuthCubit, AuthState>(
                      buildWhen:
                          (a, b) =>
                              a.userData?.profilePhoto !=
                              b.userData?.profilePhoto,
                      builder: (context, state) {
                        final url = state.userData?.profilePhoto;
                        if (url != null && url.isNotEmpty) {
                          return CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const ProfilePhotoShimmer(),
                            errorWidget:
                                (_, __, ___) => Image.asset(
                                  ImagePath.profileImage2,
                                  fit: BoxFit.cover,
                                ),
                          );
                        }
                        return Image.asset(
                          ImagePath.profileImage2,
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),
                  // Show the verification tick only when the account is
                  // verified (API `data.is_verified == true`). Positioned must
                  // stay a direct child of the Stack, so the condition lives
                  // inside it.
                  Positioned(
                    bottom: 10,
                    right: 5,
                    child: BlocBuilder<AccountDetailsCubit, AccountDetailsState>(
                      buildWhen:
                          (a, b) =>
                              a.accountData?.isVerified !=
                              b.accountData?.isVerified,
                      builder: (context, state) {
                        if (state.accountData?.isVerified != true) {
                          return const SizedBox.shrink();
                        }
                        return SvgIcon(
                          assetPath: ImagePath.blueVerifyTickIcon,
                          height: 24.h,
                          width: 24.w,
                        );
                      },
                    ),
                  ),
                ],
              ),

          16.horizontalSpace,

          // Name, rating, and edit button
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<AuthCubit, AuthState>(
                  buildWhen:
                      (a, b) =>
                          a.userData?.firstName != b.userData?.firstName ||
                          a.userData?.lastName != b.userData?.lastName,
                  builder: (context, state) {
                    final fullName =
                        [state.userData?.firstName, state.userData?.lastName]
                            .where((e) => e != null && e.trim().isNotEmpty)
                            .join(' ')
                            .trim();
                    // Show the first name plus the first letter of the
                    // middle name if a middle name exists, otherwise the
                    // first letter of the last name.
                    // "John Smith" -> "John S", "John Robert Smith" -> "John R".
                    final words =
                        fullName
                            .split(RegExp(r'\s+'))
                            .where((e) => e.isNotEmpty)
                            .toList();
                    final name =
                        words.isEmpty
                            ? ''
                            : words.length == 1
                            ? words.first
                            : '${words[0]} ${words[1][0]}';
                    return Text(
                      (token == null || name.isEmpty)
                          ? AppLocalizations.of(context).profileYourName
                          : name,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                    );
                  },
                ),
                8.verticalSpace,
                Center(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(
                          token == null ? "0" : "4.7",
                          style: AppTextStyleSU.regular18(
                            AppColors.subTextColor,
                          ).copyWith(letterSpacing: -0.03 * 18),
                        ),
                      ),
                      8.horizontalSpace,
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
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                12.verticalSpace,

                // InkWell(
                //   onTap: () {
                //     // Handle edit profile
                //   },
                //   child: Container(
                //     height: 40.h,
                //     width: 137.w,
                //     alignment: Alignment.center,
                //     // padding: EdgeInsets.symmetric(
                //     //   horizontal: 16.w,
                //     //   vertical: 8.h,
                //     // ),
                //     decoration: BoxDecoration(
                //       color: AppColors.backButtonBGColor,
                //       borderRadius: BorderRadius.circular(50.r),
                //       // border: Border.all(color: Colors.grey.shade300, width: 1),
                //     ),
                //     child: Row(
                //       mainAxisSize: MainAxisSize.min,
                //       children: [
                //         Icon(
                //           Icons.edit_outlined,
                //           color: Colors.black,
                //           size: 16.sp,
                //         ),
                //         8.horizontalSpace,
                //         Text(
                //           "Edit Profile",
                //           style: AppTextStyleSU.regular16(AppColors.primaryText),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiveCardsGrid(BuildContext context) {
    double firstRowCardWidth = (getScreenWidth() - 74) / 3;
    double secondRowCardWidth = getScreenWidth() / 2 - 32;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildCard(
              context,
              icon: ImagePath.myStays,
              width: firstRowCardWidth,
              title: "My Stays",
              onTap: () {
                if (token == null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => LoginToContinue(
                            title: AppLocalizations.of(context).profileMyStays,
                          ),
                    ),
                  );
                } else {
                  NavigationService.navigateTo(AppRoutes.myStaysView);
                }
              },
            ),

            _buildCard(
              context,
              icon: ImagePath.myEvents,
              width: firstRowCardWidth,
              title: "My Events",
              isSelected: _selectedCard == "My Events",
              onTap: () {
                NavigationService.navigateTo(AppRoutes.yourTourView);
              },
            ),

            // _buildCard(
            //   context,
            //   icon: ImagePath.roommates,
            //   width: firstRowCardWidth,
            //   title: "Roommates",
            //   onTap: () async {
            //     if (token == null) {
            //       Navigator.push(
            //         context,
            //         MaterialPageRoute(
            //           builder: (context) => LoginToContinue(title: "Roommates"),
            //         ),
            //       );
            //     } else {
            //       RoommateLoadingDialogHelper.show(context);
            //       final cubit = context.read<RoommateProfileCubit>();
            //       await cubit.fetchRoommatePreferences();
            //       RoommateLoadingDialogHelper.hide(context);

            //       if (cubit.state.fetchedPreferences?.isCompleted == true) {
            //         Navigator.push(
            //           context,
            //           MaterialPageRoute(
            //             builder: (context) => const RoommateDashboardPage(),
            //           ),
            //         );
            //       } else {
            //         NavigationService.navigateTo(AppRoutes.findARoommateView);
            //       }
            //     }
            //   },
            // ),
            _buildCard(
              context,
              icon: ImagePath.wallet,
              width: firstRowCardWidth,
              title: "Wallet",
              onTap: () async {
                if (token == null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => LoginToContinue(
                            title: AppLocalizations.of(context).profileWallet,
                          ),
                    ),
                  );
                } else {
                  NavigationService.navigateTo(AppRoutes.walletPage);
                }
              },
            ),
          ],
        ),
        16.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildCard(
              context,
              icon: ImagePath.myInvestments,
              width: secondRowCardWidth,
              title: "My Investments",
              onTap: () {
                NavigationService.navigateTo(AppRoutes.myInvestmentsView);
              },
            ),
            13.horizontalSpace,

            _buildCard(
              context,
              icon: ImagePath.listAProperty,
              width: secondRowCardWidth,
              title: "List a property",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ListPropertyPage(),
                  ),
                );
              },
            ),
            // Expanded(
            //   flex: 2,
            //   child: _buildCard(
            //     context,
            //     icon: ImagePath.listAPropertyIcon,
            //     title: "List a property",
            //     isHighlighted: true,
            //     onTap:
            //         () =>
            //             NavigationService.navigateTo(AppRoutes.addPropertyPage),
            //   ),
            // ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String icon,
    required String title,
    required double width,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final Map<String, String> cardTitleLabels = {
      "My Stays": l10n.profileMyStays,
      "My Events": l10n.profileMyEvents,
      "Wallet": l10n.profileWallet,
      "My Investments": l10n.profileMyInvestments,
      "List a property": l10n.profileListAProperty,
    };
    final String displayTitle = cardTitleLabels[title] ?? title;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                title == "List a property"
                    ? AppColors.primaryColor
                    : AppColors.fieldBorderColor,
            width: 1.5.w,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: SizedBox(
            width: width.w,
            height: 104.h,
            child: Stack(
              children: [
                // Background with blur

                // Center content
                Positioned.fill(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (title == "My Events")
                          GestureDetector(
                            onTap: () {
                              NavigationService.navigateTo(
                                AppRoutes.yourTourView,
                              );
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                _iconButton(ImagePath.calenderOutlineIcon, () {
                                  NavigationService.navigateTo(
                                    AppRoutes.yourTourView,
                                  );
                                }),
                                Padding(
                                  padding: EdgeInsets.only(top: 6.h),
                                  child: Text(
                                    DateTime.now().day.toString(),
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (title != "My Events")
                          SvgIcon(
                            width: title == "My Investments" ? 40.w : 30.w,
                            height: title == "My Investments" ? 40.h : 30.h,
                            assetPath: icon,
                          ),

                        title == "My Investments"
                            ? 10.verticalSpace
                            : 20.verticalSpace,
                        Text(
                          displayTitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                        15.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 20.verticalSpace,
        _buildPersonalInfoItem(
          context,
          icon: ImagePath.myDetails,
          title: AppLocalizations.of(context).profileMyDetails,
          onTap: () {
            if (token == null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => LoginToContinue(
                        title: AppLocalizations.of(context).profileMyDetails,
                      ),
                ),
              );
            } else {
              context.read<ProfileCubit>().clickedMyAccount();
            }
          },
        ),

        _buildPersonalInfoItem(
          context,
          icon: ImagePath.documentsVault,
          title: AppLocalizations.of(context).profileDocumentsVault,
          onTap: () {
            if (token == null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => LoginToContinue(
                        title:
                            AppLocalizations.of(context).profileDocumentsVault,
                      ),
                ),
              );
            } else {
              NavigationService.navigateTo(AppRoutes.documentsView);
            }
            // Handle Documents Vault
          },
        ),
        _buildPersonalInfoItem(
          context,
          icon: ImagePath.getPreApproved,
          title: AppLocalizations.of(context).profileGetPreApproved,
          onTap: () {
            isGetPreApprovedTileTapped = true;
            // Get Pre Approved runs the Persona identity-verification flow.
            // youAreVerifiedView reads isGetPreApprovedTileTapped to return here.
            NavigationService.navigateTo(AppRoutes.verificationOnboardView);
            // Handle Get Pre Approved
          },
        ),
        _buildPersonalInfoItem(
          context,
          icon: ImagePath.marketTrends,
          title: AppLocalizations.of(context).profileMarketTrends,
          onTap: () {
            // Handle Market Trends
          },
        ),
        _buildPersonalInfoItem(
          context,
          icon: ImagePath.roommates,
          title: AppLocalizations.of(context).profileRoommates,
          onTap: () async {
            if (token == null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => LoginToContinue(
                        title: AppLocalizations.of(context).profileRoommates,
                      ),
                ),
              );
            } else {
              RoommateLoadingDialogHelper.show(context);
              final cubit = context.read<RoommateProfileCubit>();
              await cubit.fetchRoommatePreferences();
              RoommateLoadingDialogHelper.hide(context);

              if (cubit.state.fetchedPreferences?.isCompleted == true) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RoommateDashboardPage(),
                  ),
                );
              } else {
                NavigationService.navigateTo(AppRoutes.findARoommateView);
              }
            }
          },
        ),
        _buildPersonalInfoItem(
          context,
          icon: ImagePath.referralsAndRewards,
          title: AppLocalizations.of(context).profileReferralsAndRewards,
          onTap: () {
            // Handle Referrals & Rewards
          },
        ),
      ],
    );
  }

  Widget _buildPersonalInfoItem(
    BuildContext context, {
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            SvgIcon(width: 30.w, height: 30.h, assetPath: icon),
            16.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalServiceList(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<Map<String, String>> services = [
      {
        "img": ImagePath.tenantPlacement,
        "title": l10n.profileServiceTenantPlacement,
      },
      {
        "img": ImagePath.propertyManagement,
        "title": l10n.profileServicePropertyManagement,
      },
      {"img": ImagePath.maintenance, "title": l10n.profileServiceMaintenance},
      {
        "img": ImagePath.rentalGuarantee,
        "title": l10n.profileServiceRentalGuarantee,
      },
      {"img": ImagePath.financing, "title": l10n.profileServiceFinancing},
      {"img": ImagePath.insurance, "title": l10n.profileServiceInsurance},
      {"img": ImagePath.legal, "title": l10n.profileServiceLegal},
      {"img": ImagePath.movers, "title": l10n.profileServiceMovers},
      {
        "img": ImagePath.phoneInternetCable,
        "title": l10n.profileServicePhoneInternetCable,
      },
      {
        "img": ImagePath.profileFurniture,
        "title": l10n.profileServiceFurniture,
      },
    ];

    return SizedBox(
      height: 235.h, // height of each card to match Figma
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: services.length,
        // padding: EdgeInsets.symmetric(horizontal: 16.w),
        separatorBuilder: (_, __) => 8.horizontalSpace,
        itemBuilder: (context, index) {
          return _buildFigmaServiceCard(
            image: services[index]["img"]!,
            title: services[index]["title"]!,
            onTap: () {},
          );
        },
      ),
    );
  }

  Widget _buildFigmaServiceCard({
    required String image,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: SizedBox(
          width: 337.w, // Figma width
          height: 235.h, // Figma height
          child: Stack(
            children: [
              // Background image with left: -4px shift
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: SizedBox(
                  width: 337.w,
                  height: 235.h,
                  child: Image.asset(image, fit: BoxFit.cover),
                ),
              ),

              // Bottom blur bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(8.r),
                    bottomRight: Radius.circular(8.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      height: 48.h,
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      alignment: Alignment.centerLeft,

                      // background: #001D3D4D
                      color: const Color(0x4D001D3D),

                      child: Center(
                        child: Text(
                          title,
                          style: AppTextStyleSU.regular20(
                            AppColors.textWhiteColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: AppLocalizations.of(context).profileMenuBarrierLabel,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: 120, right: 8),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      AppLocalizations.of(context).qrCodeMyQrCodeTitle,
                      ImagePath.myQrCodeIcon,
                      onTap: () {
                        if (token == null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => LoginToContinue(
                                    title:
                                        AppLocalizations.of(
                                          context,
                                        ).qrCodeMyQrCodeTitle,
                                  ),
                            ),
                          );
                        } else {
                          NavigationService.navigateTo(AppRoutes.myQrCodeView);
                        }
                      },
                    ),
                    _divider(),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuSettings,
                      ImagePath.settingsIcon2,
                      onTap: () {
                        NavigationService.navigateTo(AppRoutes.settingsPage);
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuSecurity,
                      ImagePath.securityIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuPrivacy,
                      ImagePath.privacyIcon,
                    ),
                    _divider(),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuServices,
                      ImagePath.servicesIcon2,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuCareers,
                      ImagePath.careersIcon2,
                    ),
                    _divider(),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuSupport,
                      ImagePath.supportIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuAboutRevun,
                      ImagePath.logoIcon,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  Widget _menuItem(String title, String iconPath, {VoidCallback? onTap}) {
    return InkWell(
      onTap: () {
        onTap?.call();
        print("Tapped → $title");
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SvgPicture.asset(
              iconPath,
              width: 20.sp,
              height: 20.sp,
              fit: BoxFit.fitWidth,
              // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
            ),
            SizedBox(width: 16),
            Text(title, style: AppTextStyleSU.regular16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 3.h,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6), // background: #F3F4F6
        boxShadow: const [
          BoxShadow(
            offset: Offset(3, 6),
            blurRadius: 14,
            spreadRadius: 0,
            color: Color(0x1A505050), // #5050501A
          ),
          BoxShadow(
            offset: Offset(11, 23),
            blurRadius: 25,
            spreadRadius: 0,
            color: Color(0x17505050), // #50505017
          ),
          BoxShadow(
            offset: Offset(25, 51),
            blurRadius: 34,
            spreadRadius: 0,
            color: Color(0x0D505050), // #5050500D
          ),
          BoxShadow(
            offset: Offset(45, 91),
            blurRadius: 41,
            spreadRadius: 0,
            color: Color(0x03505050), // #50505003
          ),
          BoxShadow(
            offset: Offset(71, 142),
            blurRadius: 45,
            spreadRadius: 0,
            color: Color(0x00505050), // #50505000 (transparent)
          ),
        ],
      ),
    );
  }

  Widget _iconButton(
    String iconPath,
    final GestureTapCallback? onTap, {
    final GestureLongPressCallback? onLongPress,
  }) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        // width: 48.h,
        // height: 48.w,
        alignment: Alignment.center,
        // padding: const EdgeInsets.all(12),
        // decoration: BoxDecoration(
        //   shape: BoxShape.circle,
        //   color: AppColors.backButtonBGColor,
        //   // border: Border.all(color: AppColors.lightGrayBorderColor, width: 1.5),
        // ),
        child: SvgPicture.asset(
          iconPath,
          height: 28.h,
          width: 28.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
