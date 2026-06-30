import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_state.dart';
import 'package:revun/app_pages/account_details/widgets/edit_picture_dialog.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/properties/properties_view.dart';
import 'package:revun/app_pages/roomates/screens/profile_camera.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/profile_photo_shimmer.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../routes/app_pages.dart';
import '../pets/cubit/pets_cubit.dart';

part 'widgets/account_details_row.dart';

class AccountDetailsViewWithBottomBar extends StatefulWidget {
  final int? initialIndex;
  final List<Widget>? pages;

  const AccountDetailsViewWithBottomBar({
    super.key,
    this.initialIndex,
    this.pages,
  });

  @override
  State<AccountDetailsViewWithBottomBar> createState() =>
      _AccountDetailsViewWithBottomBarState();
}

class _AccountDetailsViewWithBottomBarState
    extends State<AccountDetailsViewWithBottomBar> {
  final pagesList = [];

  @override
  void initState() {
    pagesList.addAll(
      widget.pages ??
          [
            PropertiesView(),
            Center(child: Text("Page in under build...")),
            Center(child: Text("Page in under build...")),
            Center(child: Text("Page in under build...")),
            AccountDetailsView(),
          ],
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            pagesList[4],
            // if (_currentPageIndex != 0)
            //   CustomBottomNavBar(
            //     currentIndex: _currentPageIndex,
            //     onTap: (index) {
            //       setState(() {
            //         _currentPageIndex = index;
            //       });
            //     },
            //   ),
          ],
        ),
      ),
    );
  }
}

class AccountDetailsView extends StatefulWidget {
  const AccountDetailsView({super.key});

  @override
  State<AccountDetailsView> createState() => _AccountDetailsViewState();
}

class _AccountDetailsViewState extends State<AccountDetailsView> {
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fetch account information from API when dependencies change (after BlocProvider is available)
    if (!_hasInitialized) {
      _hasInitialized = true;
      context.read<AccountDetailsCubit>().fetchAccountInformation();
      // Refresh the shared user data so the saved profile photo is available.
      context.read<AuthCubit>().getMeData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await context.read<AccountDetailsCubit>().fetchAccountInformation();
      },

      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).accountDetailsMyDetailsTitle,
          actions: [
            IconButton(
              onPressed: () {
                _showProfileMenu(context);
              },
              icon: SvgIcon(
                assetPath: ImagePath.more,
                height: 16.h,
                width: 4.w,
              ),
            ),
            12.horizontalSpace,
          ],
        ),
        body: BlocBuilder<AccountDetailsCubit, AccountDetailsState>(
          builder: (context, state) {
            print('Current state - isLoading: ${state.isLoading}');
            print(
              'Current state - personalInfoProgress: ${state.personalInfoProgress}',
            );

            if (state.isLoading) {
              return Center(child: AppLoader());
            }
            // Show content when loading is complete
            print('Showing account details content...');
            return ListView(
              padding: EdgeInsets.all(16.w) + EdgeInsets.only(bottom: 80.h),
              children: [
                10.verticalSpace,
                _buildProfileSection(context, state),
                24.verticalSpace,
                AccountDetailsRow(
                  iconPath: ImagePath.myDetails,
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsPersonalInformationTitleCase,
                  value: state.personalInfoProgress,
                  onTap: () {
                    context
                        .read<AccountDetailsCubit>()
                        .onPersonalInformationTap();
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  iconPath: ImagePath.currentResidence,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsCurrentResidenceTitleCase,
                  value: state.currentResidenceProgress,
                  onTap: () {
                    context.read<AccountDetailsCubit>().onCurrentResidenceTap();
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsSourceOfIncomeTitleCase,
                  value: state.sourceOfIncomeProgress,
                  iconPath: ImagePath.sourceOfIncome,
                  onTap: () {
                    print("---${state.sourceOfIncomeProgress}");
                    if (state.sourceOfIncomeProgress > 0) {
                      print("-2--${state.sourceOfIncomeProgress}");
                      NavigationService.navigateTo(
                        AppRoutes.sourceOfIncomeListView,
                      );
                      // context.read<AccountDetailsCubit>().onSourceOfIncomeTap();
                    } else {
                      print("-3--${state.sourceOfIncomeProgress}");
                      // NavigationService.navigateTo(AppRoutes.sourceOfIncomeListView);
                      context.read<AccountDetailsCubit>().onSourceOfIncomeTap();
                    }
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsReferencesTitleCase,
                  value: state.referencesProgress,
                  iconPath: ImagePath.references,
                  onTap: () {
                    context.read<AccountDetailsCubit>().onReferencesTap();
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsEmergencyContactTitleCase,
                  value: state.emergencyContactProgress,
                  iconPath: ImagePath.emergencyContact,
                  onTap: () {
                    context.read<AccountDetailsCubit>().onEmergencyContactTap();
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsVehiclesTitleCase,
                  value: state.vehiclesProgress,
                  iconPath: ImagePath.vehicles,
                  onTap: () {
                    if (state.vehiclesProgress > 0) {
                      NavigationService.navigateTo(AppRoutes.vehiclesViewList);
                      print("-2--${state.petsProgress}");
                    } else {
                      BlocProvider<PetsCubit>(create: (_) => PetsCubit());
                      context.read<AccountDetailsCubit>().onVehiclesTap();
                    }

                    //
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(context).accountDetailsPetsTitleCase,
                  value: state.petsProgress,
                  iconPath: ImagePath.pets,
                  onTap: () {
                    print("---${state.petsProgress}");
                    if (state.petsProgress > 0.0) {
                      NavigationService.navigateTo(AppRoutes.petsViewList);
                      print("-2--${state.petsProgress}");
                    } else {
                      context.read<AccountDetailsCubit>().onPetsTap();
                    }
                    //
                    //
                  },
                ),
                18.verticalSpace,
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  iconPath: ImagePath.bankDetails,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsBankDetailsTitleCase,
                  value: state.bankDetailsProgress,
                  onTap: () {
                    context.read<AccountDetailsCubit>().onBankDetailsTap();
                  },
                ),
                18.verticalSpace,

                // AccountDetailsRow(
                //   title: "Documents",
                //   value: state.documentsProgress,
                //   onTap: () {
                //     context.read<AccountDetailsCubit>().onDocumentsTap();
                //   },
                // ),
                AccountDetailsRow(
                  iconWidth: 32.w,
                  iconHeight: 32.h,
                  title:
                      AppLocalizations.of(
                        context,
                      ).accountDetailsIntroductoryVideoTitleCase,
                  iconPath: ImagePath.introductoryVideo,
                  value: state.introVideoProgress,
                  onTap: () {
                    context
                        .read<AccountDetailsCubit>()
                        .onIntroductoryVideoTap();
                  },
                ),
                24.verticalSpace,
                _buildGuarantorBanner(),
                80.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGuarantorBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: 16.h,
        bottom: 16.h,
        left: 24.w,
        right: 24.w,
      ),
      decoration: BoxDecoration(
        color: AppColors.guarantorBannerBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.guarantorBannerBorder, width: 1.w),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left — text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).accountDetailsLetUsBeYour,
                        style: AppTextStyleSU.regular18(
                          AppColors.primaryText,
                          textHeight: 20 / 18,
                        ),
                      ),

                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).accountDetailsGuarantor,
                        style: AppTextStyleSU.bold18(
                          AppColors.primaryText,
                          textHeight: 20 / 18,
                        ),
                      ),
                    ],
                  ),
                ),
                8.verticalSpace,
                GestureDetector(
                  onTap: () {
                    // Handle Learn more
                  },
                  child: Text(
                    AppLocalizations.of(context).accountDetailsLearnMore,
                    style: AppTextStyleSU.bold16(
                      AppColors.newPrimaryColor,
                      textHeight: 24 / 16,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Right — Powered by overlaid on SingleKey logo
          Stack(
            alignment: Alignment.topRight,
            children: [
              Image.asset(
                ImagePath.guarantorBanner,
                height: 72.h,
                width: 110.w,
                fit: BoxFit.contain,
              ),
              Positioned(
                top: 8.h,
                right: 0,
                child: Text(
                  AppLocalizations.of(context).accountDetailsPoweredBy,
                  style: AppTextStyleSU.regular10(AppColors.subTextColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, AccountDetailsState state) {
    final personalInfo = state.accountData?.personalInformation;

    // Show the first name plus the first letter of the middle name if a
    // middle name exists, otherwise the first letter of the surname.
    // "John Smith" -> "John S", "John Robert Smith" -> "John R".
    final first = personalInfo?.firstName?.trim() ?? '';
    final middle = personalInfo?.middleName?.trim() ?? '';
    final surname = personalInfo?.surName?.trim() ?? '';
    final second = middle.isNotEmpty ? middle : surname;
    final fullName =
        [
          first,
          if (second.isNotEmpty) second[0],
        ].where((e) => e.isNotEmpty).join(' ').trim();

    final userId = personalInfo?.uniqueId ?? '982343242';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 8.horizontalSpace,
        // SizedBox = photo height(100) + edit button overlap(16)
        SizedBox(
          width: 120.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _onProfileTap(context, state),
                // Clip everything to the circle so the "Edit" pill stays inside
                // the photo — its lower corners follow the circle's curve.
                child: ClipOval(
                  child: SizedBox(
                    width: 120.w,
                    height: 120.h,
                    child: Stack(
                      children: [
                        Positioned.fill(child: _buildProfileImage(state)),
                        // "Edit" pill at the bottom, clipped to the circle.
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Center(child: _editPill()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        16.horizontalSpace,

        // Name + User ID
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fullName.isNotEmpty ? fullName : '-',
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              14.verticalSpace,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "User ID : ",
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                  Expanded(
                    child: Text(
                      userId,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Custom "Edit" pill shown over the bottom of the profile photo. Built in
  /// UI (not an image) so it scales cleanly and never overflows.
  Widget _editPill() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 34.h,
          width: 82.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // #FFFFFFA3 → white at 0xA3 (≈64%) alpha.
            color: const Color(0xA3FFFFFF),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgIcon(
                assetPath: ImagePath.editIcon,
                height: 14.h,
                width: 14.w,
                color: AppColors.primaryText,
              ),
              5.horizontalSpace,
              Text(
                "Edit",
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Local cropped file (instant preview) > shared network URL (AuthCubit) >
  /// static placeholder.
  Widget _buildProfileImage(AccountDetailsState state) {
    final localPath = state.localProfilePhotoPath;
    if (localPath != null &&
        localPath.isNotEmpty &&
        File(localPath).existsSync()) {
      return Image.file(File(localPath), fit: BoxFit.cover);
    }

    // Single source of truth for the saved photo: AuthCubit.userData.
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
            errorWidget:
                (context, _, __) => Image.asset(
                  ImagePath.profilePlaceholder,
                  fit: BoxFit.cover,
                ),
          );
        }
        return Image.asset(ImagePath.profilePlaceholder, fit: BoxFit.cover);
      },
    );
  }

  /// Primes the image cache with the just-uploaded local bytes under the new
  /// network URL, then publishes the URL to shared state — so every avatar
  /// (bottom tab, profile page, account details) shows the new photo instantly
  /// without waiting for a network download.
  Future<void> _propagateNewPhoto(
    AuthCubit authCubit,
    File file,
    String url,
  ) async {
    try {
      await DefaultCacheManager().putFile(
        url,
        await file.readAsBytes(),
        fileExtension: 'png',
      );
    } catch (_) {
      // Cache priming is best-effort; the URL still loads over the network.
    }
    // AuthCubit is global — update it regardless of whether this widget is
    // still mounted (the user may have navigated back during the upload).
    authCubit.setProfilePhoto(url);
  }

  /// Tapping the avatar: if a photo already exists, open the edit flow
  /// (preview current photo, Save disabled until a new image is picked);
  /// otherwise run the add flow (camera -> crop -> upload).
  void _onProfileTap(BuildContext context, AccountDetailsState state) {
    final url = context.read<AuthCubit>().state.userData?.profilePhoto;
    final localPath = state.localProfilePhotoPath;
    final hasLocal =
        localPath != null &&
        localPath.isNotEmpty &&
        File(localPath).existsSync();
    final hasUrl = url != null && url.isNotEmpty;

    if (hasLocal || hasUrl) {
      _onEditExistingPhoto(
        context,
        url: hasUrl ? url : null,
        localPath: hasLocal ? localPath : null,
      );
    } else {
      _onEditProfilePhoto(context);
    }
  }

  /// Edit flow: show the current photo first. The user can adjust (pan/zoom) and
  /// Save the existing photo directly, or tap the swap icon to pick a new image.
  Future<void> _onEditExistingPhoto(
    BuildContext context, {
    String? url,
    String? localPath,
  }) async {
    final cubit = context.read<AccountDetailsCubit>();
    final authCubit = context.read<AuthCubit>();

    EditPictureResult? result = await showDialog<EditPictureResult>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) =>
              localPath != null
                  ? EditPictureDialog(
                    imagePath: localPath,
                    canSave: true,
                    requireAdjustment: true,
                  )
                  : EditPictureDialog(
                    imageUrl: url,
                    canSave: true,
                    requireAdjustment: true,
                  ),
    );

    while (result != null) {
      if (!mounted) return;

      // Swap -> pick a new image, then re-open with Save enabled.
      if (result.replace) {
        final newPath = await Navigator.of(context).push<String>(
          MaterialPageRoute(builder: (_) => const ProfilePictureCameraView()),
        );
        if (newPath == null || newPath.isEmpty || !mounted) return;
        result = await showDialog<EditPictureResult>(
          context: context,
          barrierDismissible: false,
          builder: (_) => EditPictureDialog(imagePath: newPath, canSave: true),
        );
        continue;
      }

      // Saved a new cropped image.
      if (result.file != null) {
        final file = result.file!;
        final newUrl = await cubit.uploadProfilePhoto(file);
        if (newUrl != null) {
          await _propagateNewPhoto(authCubit, file, newUrl);
        }
      }
      return;
    }
  }

  /// Camera/gallery -> "Edit picture" crop dialog -> upload.
  Future<void> _onEditProfilePhoto(BuildContext context) async {
    final cubit = context.read<AccountDetailsCubit>();
    final authCubit = context.read<AuthCubit>();

    String? imagePath = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ProfilePictureCameraView()),
    );

    while (imagePath != null && imagePath.isNotEmpty) {
      if (!mounted) return;

      final result = await showDialog<EditPictureResult>(
        context: context,
        barrierDismissible: false,
        builder: (_) => EditPictureDialog(imagePath: imagePath!),
      );

      // Cancelled.
      if (result == null) return;

      // User tapped swap -> re-pick a new image and loop again.
      if (result.replace) {
        imagePath = await Navigator.of(context).push<String>(
          MaterialPageRoute(builder: (_) => const ProfilePictureCameraView()),
        );
        continue;
      }

      if (result.file != null) {
        final file = result.file!;
        final newUrl = await cubit.uploadProfilePhoto(file);
        if (newUrl != null) {
          await _propagateNewPhoto(authCubit, file, newUrl);
        }
      }
      return;
    }
  }

  void _showProfileMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: AppLocalizations.of(context).accountDetailsMenuBarrierLabel,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: 120, right: 16),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 230,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      AppLocalizations.of(context).accountDetailsDocumentsVault,
                      ImagePath.documentVault2,
                      14.17.w,
                      16.67.h,
                      () {
                        Navigator.pop(context);
                        NavigationService.navigateTo(AppRoutes.documentsView);
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(
                        context,
                      ).accountDetailsViewProfileAsUser,
                      ImagePath.eyeIcon2,
                      16.41.w,
                      11.67.h,
                      () {
                        Navigator.pop(context);
                        NavigationService.navigateTo(
                          AppRoutes.viewProfileAsUserView,
                        );
                      },
                    ),

                    _divider(),
                    _menuItem(
                      AppLocalizations.of(context).accountDetailsMyQrCode,
                      ImagePath.myQRCode2,
                      15.01.w,
                      15.83.h,
                      () {
                        Navigator.pop(context);
                        NavigationService.navigateTo(AppRoutes.myQrCodeView);
                      },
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

  Widget _menuItem(
    String title,
    String iconPath,
    double iconWidth,
    double iconHeight,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SvgPicture.asset(
              iconPath,
              width: iconWidth,
              height: iconHeight,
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
}
