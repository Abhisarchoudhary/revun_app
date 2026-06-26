import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_dialog_loader.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/models/my_stays/occupant.dart';
import 'package:revun/app_pages/invite_tenant/pages/invite_tenant_info.dart';
import 'package:revun/app_pages/schedule_tour/widgets/credit_generating_dialog.dart';
import 'package:revun/app_pages/schedule_tour/widgets/credit_report_widget.dart';
import 'package:revun/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/svg_icon.dart';

class InviteTenantView extends StatefulWidget {
  final bool shouldShowBottomSheet;

  /// The reserve (tenant_stay_id) to scope this screen to — passed in when the
  /// user lands here after accepting an occupant invite. Seeds [_tenantStayId]
  /// so occupants load for the right stay without relying on [ReserveCubit].
  final String? reserveId;

  /// The tenant whose occupants are shown — the logged-in user who accepted.
  final String? tenantId;

  /// The property this stay belongs to. Forwarded from the "Sign Now" flow so
  /// the Offer to Lease document can be resolved without the [ReserveCubit]
  /// (which isn't seeded when arriving here directly from an invite accept).
  final String? propertyId;

  const InviteTenantView({
    super.key,
    required this.shouldShowBottomSheet,
    this.reserveId,
    this.tenantId,
    this.propertyId,
  });

  static Route<dynamic> route({
    bool shouldShowBottomSheet = false,
    String? reserveId,
    String? tenantId,
    String? propertyId,
  }) => MaterialPageRoute(
    builder: (_) => InviteTenantView(
      shouldShowBottomSheet: shouldShowBottomSheet,
      reserveId: reserveId,
      tenantId: tenantId,
      propertyId: propertyId,
    ),
  );

  @override
  State<InviteTenantView> createState() => _InviteTenantViewState();
}

class _InviteTenantViewState extends State<InviteTenantView> {
  bool isAddedDetails = false;

  /// The reserve (tenant_stay_id) the occupants on this screen belong to.
  /// Captured from the fetched occupants and forwarded to every add flow.
  String? _tenantStayId;

  // Holds the logged-in user's account information fetched on page load so we
  // can validate that the required sections are filled before navigating to
  // the account detail flow.
  AccountData? _accountData;

  // The logged-in user's `is_verified` flag taken from the my-occupants API
  // (data.tenant). Drives whether the identity-verify step is required before
  // continuing, in place of the local face-verification flag.
  // ignore: non_constant_identifier_names
  bool is_verified = false;

  // True only when every required account section is present. `source_of_income`
  // is a list (defaults to empty), so we treat an empty list as "not filled".
  bool get _hasAllAccountDetails {
    final data = _accountData;
    if (data == null) return false;
    return data.personalInformation != null &&
        data.currentResidence != null &&
        (data.sourceOfIncome != null && data.sourceOfIncome!.isNotEmpty) &&
        data.references != null;
  }

  @override
  void initState() {
    super.initState();
    // Seed the stay from the route arg (set when arriving from an invite accept)
    // so occupants load for the correct reserve immediately.
    _tenantStayId = widget.reserveId;
    _loadAddedDetailsStatus();
    // Fetch the logged-in user's account information on page load.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAccountInformation();
      _fetchOccupants();
    });
  }

  Future<void> _fetchAccountInformation() async {
    final tenantId = context.read<AuthCubit>().state.userData?.id;
    AppDialogLoader.show();
    final response =
        await AccountDetailsService.getAccountInformation(tenantId: tenantId);
    await AppDialogLoader.hide();

    // Keep the fetched account data so we can later check whether the required
    // sections are filled before navigating to the account detail flow.
    _accountData = response?.data;

    // Only ever upgrade the face-verification flag to `true` from the API.
    // Once the user is verified locally we keep that local `true` value and
    // never let an API `false` downgrade it back.
    if (response?.isUserFaceVerified == true && !isUserFaceVerified) {
      isUserFaceVerified = true;
      await PreferencesManager.setBool(
        PreferencesKeys.isUserFaceVerified,
        true,
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _fetchOccupants() async {
    final apiOccupants = await MyStaysService.getMyOccupants(
      tenantId:
          widget.tenantId ?? context.read<AuthCubit>().state.userData?.id,
      tenantStayId:
          _tenantStayId ?? context.read<ReserveCubit>().state.tenantStayId,
      propertyId: context.read<ReserveCubit>().state.propertyId,
    );
    if (!mounted) return;

    // Capture the logged-in user's verification status from the occupants
    // payload — the user appears as data.tenant (prepended first), matched by id.
    final userId =
        widget.tenantId ?? context.read<AuthCubit>().state.userData?.id;
    final self = apiOccupants.firstWhere(
      (o) => o.id == userId,
      orElse: () =>
          apiOccupants.isNotEmpty ? apiOccupants.first : const Occupant(),
    );

    setState(() {
      is_verified = self.isVerified;
      _tenantStayId = apiOccupants
          .map((o) => o.tenantStayId)
          .firstWhere(
            (id) => id != null && id.isNotEmpty,
            orElse: () =>
                _tenantStayId ??
                context.read<ReserveCubit>().state.tenantStayId,
          );
      occupants = [
        {"name": "Add details"},
        ...apiOccupants.map(
          (o) => {
            'id': o.id,
            'name': o.displayNameShort,
            'imageUrl': o.profilePhoto,
            'is_verified': o.isVerified,
            'isPrimary': o.isPrimary,
            'canDelete': o.canDelete,
            'tenantStayId': o.tenantStayId,
            'status': o.status,
          },
        ),
      ];
    });
  }

  // Load the isAddedDetails status from SharedPreferences
  Future<void> _loadAddedDetailsStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final status = prefs.getBool("isAddedDetails") ?? false;
    setState(() {
      isAddedDetails = status;
    });
  }

  Future<void> openBottomSheet() async {
    // Use the parameter instead of SharedPreferences
    if (widget.shouldShowBottomSheet) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder:
              (context) => BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: const InviteTenantInfo(),
                ),
              ),
        ),
      );
    }
  }

  List<Map<String, dynamic>> occupants = [
    {"name": "Add details"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantOccupantsDetailsTitle,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: InkWell(
            onTap: () async {
              NavigationService.goBack;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool("isAddedDetails", false);
              setState(() {
                isAddedDetails = false;
              });
            },
            borderRadius: BorderRadius.circular(50),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.backThemeIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,

                  // Number of occupants section
                  _buildNumberOfOccupantsSection(),

                  24.verticalSpace,

                  // Occupants section
                  _buildOccupantsSection(),

                  32.verticalSpace,

                  // Add Matched roommates section
                ],
              ),
            ),
          ),

          // Bottom section with button and progress indicator
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildNumberOfOccupantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: AppLocalizations.of(context).inviteTenantNumberOfPrefix,
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            children: [
              TextSpan(
                text: AppLocalizations.of(context).inviteTenantOccupant,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        8.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantNumberOfOccupantsSubtitle,
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 20 / 16,
          ),
        ),
      ],
    );
  }

  //todo: if name contains Mark A A, I want to remove last A

  Widget _buildOccupantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantAddOccupantsHeading,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),

        16.verticalSpace,
        // Grid layout for occupant cards
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16.w,
            mainAxisSpacing: 16.h,
            childAspectRatio: 0.8,
          ),
          itemCount: occupants.length,
          itemBuilder: (context, index) {
            if (index == 0) {
              ///build add new occupant
              return GestureDetector(
                onTap: () async {
                  final result = await NavigationService.navigateTo(
                    AppRoutes.inviteOptionPage,
                    arguments: {'tenantStayId': _tenantStayId},
                  );
                  if (result is Map<String, dynamic>) {
                    // Re-fetch from the server so the newly added occupant
                    // carries its real `id` (and tenantStayId / isPrimary /
                    // canDelete). The add result maps don't include the
                    // occupant id, so without this re-fetch the delete API
                    // could never fire for a freshly added occupant.
                    await _fetchOccupants();
                  }
                },
                child: _buildAddNewOccupantCard(),
              );
            }
            final occupant = occupants[index];
            return _buildOccupantCard(occupant, index);
          },
        ),
      ],
    );
  }

  Widget _buildOccupantCard(Map<String, dynamic> occupant, int index) {
    return GestureDetector(
      onTap: () {
        if (occupant["is_verified"] == true) {
          // Already verified — no action for now
          return;
        }
        // Incomplete occupant — go to invite option
        NavigationService.navigateTo(
          AppRoutes.inviteOptionPage,
          arguments: {'tenantStayId': _tenantStayId},
        ).then((
          value,
        ) async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("isAddedDetails", true);
          setState(() {
            isAddedDetails = true;
          });
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Profile image
          Stack(
            children: [
              Container(
                height: 108.h,
                width: 108.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      occupant["imagePath"] != null
                          ? null
                          : AppColors.lightText.withOpacity(0.1),
                ),
                child:
                    occupant["imageUrl"] != null
                        ? ClipOval(
                          child: Image.network(
                            occupant["imageUrl"],
                            fit: BoxFit.cover,
                            width: 108.w,
                            height: 108.h,
                            // While the network image is downloading, show a
                            // loader in the image area instead of a blank/jumpy
                            // circle.
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: SizedBox(
                                  height: 24.h,
                                  width: 24.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.newPrimaryColor,
                                    value: loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) =>
                                SvgIcon(assetPath: ImagePath.addDetails),
                          ),
                        )
                        : occupant["imagePath"] != null
                        ? ClipOval(
                          child: Image.asset(
                            occupant["imagePath"],
                            fit: BoxFit.cover,
                          ),
                        )
                        : SvgIcon(assetPath: ImagePath.addDetails),
              ),

              // Status badge
              if (occupant["is_verified"] == true)
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedBlueIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              // Edit icon hidden per requirement — nothing is shown when the
              // occupant is not verified.
              // else
              //   Positioned(
              //     bottom: 5,
              //     right: 5,
              //     child: SizedBox(
              //       height: 24.h,
              //       width: 24.w,
              //       child: SvgIcon(
              //         assetPath: ImagePath.edit,
              //         height: 24.h,
              //         width: 24.w,
              //       ),
              //     ),
              //   ),
              // Show the delete button on every occupant except the primary
              // tenant (the logged-in user who is adding occupants).
              if (occupant["isPrimary"] != true)
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () async {
                      final occupantId = occupant['id'] as String?;
                      if (occupantId != null) {
                        AppDialogLoader.show();
                        final res = await MyStaysService.deleteOccupant(
                          occupantId,
                          tenantStayId: occupant['tenantStayId'] as String?,
                        );
                        await AppDialogLoader.hide();
                        if (res?['success'] != true) return;
                      }
                      setState(() {
                        occupants.removeAt(index);
                      });
                    },
                    child: SvgPicture.string(
                      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-12" y="-12" width="56" height="56"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(6px);clip-path:url(#bgblur_0_27754_108541_clip_path);height:100%;width:100%"></div></foreignObject><g data-figma-bg-blur-radius="12">
<rect width="32" height="32" rx="16" fill="#3D6195" fill-opacity="0.5"/>
<path d="M13 7H19M7 10H25M23 10L22.2987 20.5193C22.1935 22.0975 22.1409 22.8867 21.8 23.485C21.4999 24.0118 21.0472 24.4353 20.5017 24.6997C19.882 25 19.0911 25 17.5093 25H14.4907C12.9089 25 12.118 25 11.4983 24.6997C10.9528 24.4353 10.5001 24.0118 10.2 23.485C9.85911 22.8867 9.8065 22.0975 9.70129 20.5193L9 10M14 14.5V19.5M18 14.5V19.5" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="bgblur_0_27754_108541_clip_path" transform="translate(12 12)"><rect width="32" height="32" rx="16"/>
</clipPath></defs>
</svg>
''',
                    ),
                  ),
                ),
            ],
          ),

          8.verticalSpace,

          // Name
          Text(
            occupant["name"],
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAddNewOccupantCard() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          children: [
            SvgPicture.string(
              '''<svg width="108" height="108" viewBox="0 0 108 108" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="54" cy="54" r="52.65" fill="#F6F7F8" stroke="#F3F4F6" stroke-width="2.7"/>
<path d="M69.75 47.25C69.75 45.1817 69.3426 43.1336 68.5511 41.2227C67.7596 39.3119 66.5995 37.5756 65.1369 36.1131C63.6744 34.6505 61.9381 33.4904 60.0273 32.6989C58.1164 31.9074 56.0683 31.5 54 31.5C51.9317 31.5 49.8836 31.9074 47.9727 32.6989C46.0619 33.4904 44.3256 34.6505 42.8631 36.1131C41.4005 37.5756 40.2404 39.3119 39.4489 41.2227C38.6574 43.1336 38.25 45.1817 38.25 47.25C38.25 51.4272 39.9094 55.4332 42.8631 58.3869C45.8168 61.3406 49.8228 63 54 63C58.1772 63 62.1832 61.3406 65.1369 58.3869C68.0906 55.4332 69.75 51.4272 69.75 47.25Z" stroke="#99A1AF" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M99 54C99 29.1465 78.8535 9 54 9C29.1465 9 9 29.1465 9 54C9 78.8535 29.1465 99 54 99C78.8535 99 99 78.8535 99 54Z" stroke="#99A1AF" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M81 90C81 82.8392 78.1554 75.9716 73.0919 70.9081C68.0284 65.8446 61.1608 63 54 63C46.8392 63 39.9716 65.8446 34.9081 70.9081C29.8446 75.9716 27 82.8392 27 90" stroke="#99A1AF" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: SvgPicture.string(
                '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<foreignObject x="-12" y="-12" width="56" height="56"><div xmlns="http://www.w3.org/1999/xhtml" style="backdrop-filter:blur(6px);clip-path:url(#bgblur_0_27754_107962_clip_path);height:100%;width:100%"></div></foreignObject><g data-figma-bg-blur-radius="12">
<rect width="32" height="32" rx="16" fill="#3D6195" fill-opacity="0.5"/>
<path d="M16 9V23M9 16H23" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="bgblur_0_27754_107962_clip_path" transform="translate(12 12)"><rect width="32" height="32" rx="16"/>
</clipPath></defs>
</svg>
''',
              ),
            ),
          ],
        ),
        8.verticalSpace,
        Text(
          AppLocalizations.of(context).inviteTenantAddCardLabel,
          style: AppTextStyleSU.regular16(AppColors.subTextColor),
        ),
      ],
    );
  }

  Widget _buildAddMatchedRoommatesSection() {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).inviteTenantFeatureUnderDevelopment,
            ),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        // height: 72,
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFFF3F4F6)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 8.horizontalSpace,
            Image.asset(
              ImagePath.findRoommate,
              height: 70.h,
              width: 114.w,
              fit: BoxFit.cover,
            ),
            Expanded(
              child: Center(
                child: Text(
                  AppLocalizations.of(context).inviteTenantAddMatchedRoommates,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryText,
                    textHeight: 1.6,
                  ),
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16),
            8.horizontalSpace,
            // IconButton(
            //   onPressed: () {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(
            //         content: Text("This feature is under development."),
            //         duration: Duration(seconds: 2),
            //       ),
            //     );
            //   },
            //   icon: const Icon(Icons.arrow_forward_ios, size: 16),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          24.verticalSpace,
          // Confirm & Next button
          AppCommonButton(
            height: 50.h,
            width: double.infinity,
            // isDisabled: numberOfOccupants <= 1 || !isAddedDetails,
            text: AppLocalizations.of(context).continueButton,
            backgroundColor: AppColors.newPrimaryColor,
            borderColor: AppColors.newPrimaryColor,
            onPressed: () async {
                final addMethod = occupants.lastWhere(
                (o) => o["howYouAddOccupants"] != null,
                orElse: () => const {},
              )["howYouAddOccupants"] as String?;

              context.read<ReserveCubit>().setOccupants(
                    count: occupants.length - 1,
                    howYouAddOccupants: addMethod,
                  );

              // Captured before the awaits below so the document-signing
              // screen can resolve its document via the for-signing API.
              final reservePropertyId =
                  widget.propertyId ??
                  context.read<ReserveCubit>().state.propertyId;

              // "Sign Now" flow: the user accepted an invite and landed here
              // directly, so the ReserveCubit was never seeded. Update the
              // reserve (passing the stay id explicitly so the PUT isn't
              // rejected with "stay_id must be a string") and go straight to
              // the Offer to Lease document — skip identity verify + credit
              // report, which only belong to the full reserve flow.
              if (widget.reserveId != null) {
                final stayId = _tenantStayId ?? widget.reserveId;
                AppDialogLoader.show();
                await context.read<ReserveCubit>().submit(stayId: stayId);
                await AppDialogLoader.hide();
                if (!mounted) return;
                NavigationService.navigateTo(
                  AppRoutes.offerToLeaseView,
                  arguments: {
                    'directlyOpenOfferDetail': false,
                    'propertyId': reservePropertyId,
                    'documentType': 'LEASE_AGREEMENT',
                  },
                );
                return;
              }

              // Submit the accumulated reserve offer before continuing.
              AppDialogLoader.show();
              await context.read<ReserveCubit>().submit();
              await AppDialogLoader.hide();
              if (is_verified == false) {
                isFromInviteTenantFlow = true;
                await showDialog(
                  context: NavigationService.context,
                  builder: (context) => VerifyIdentityDialogWidget(),
                );
                // After verification pops back here, reflect the completed
                // flow locally. Only flip `is_verified` to true when the
                // verification actually completed (the global face-verified
                // flag is set on success in you_are_verified_view), so an
                // abandoned/cancelled flow leaves it false.
                if (isUserFaceVerified && mounted) {
                  setState(() {
                    is_verified = true;
                  });
                }
                // After verification pops back here, navigate to the account
                // detail flow only when every required section is present.
                // If personal_information, current_residence, source_of_income
                // or references is missing, do not navigate there.
                if (isUserFaceVerified && _hasAllAccountDetails) {
                  NavigationService.navigateTo(AppRoutes.accountDetailFlow);
                }
                return;
              }
              //NavigationService.navigateTo(AppRoutes.termsAndConditionView);

              // Push the selected occupant count and add-method into the
              // offer before submitting. Index 0 is the "Add new occupant"
              // card, so the real occupant count is occupants.length - 1.
              // Use the method of the most recently added occupant; falls
              // back to 'manual' when none was added via the invite flow.
              // final addMethod = occupants.lastWhere(
              //   (o) => o["howYouAddOccupants"] != null,
              //   orElse: () => const {},
              // )["howYouAddOccupants"] as String?;

              // context.read<ReserveCubit>().setOccupants(
              //       count: occupants.length - 1,
              //       howYouAddOccupants: addMethod,
              //     );

              // // Submit the accumulated reserve offer before continuing.
              // AppDialogLoader.show();
              // await context.read<ReserveCubit>().submit();
              // await AppDialogLoader.hide();

              bool? isShowSuccess = await NavigationService.navigateTo(
                AppRoutes.creditReportWidget,
                arguments: {
                  "isRoommate": false,
                  "creditReportFor": CreditReportFor.stays.name,
                },
              );
              if (isShowSuccess == true) {
                CreditGeneratingDialog.show(
                  context,
                  onDonePressed: () {
                    NavigationService.navigateTo(
                      AppRoutes.offerToLeaseView,
                      arguments: {
                        'directlyOpenOfferDetail': false,
                        'propertyId': reservePropertyId,
                        'documentType': 'LEASE_AGREEMENT',
                      },
                    );
                  },
                );
              } else {
                NavigationService.navigateTo(
                  AppRoutes.offerToLeaseView,
                  arguments: {
                    'directlyOpenOfferDetail': false,
                    'propertyId': reservePropertyId,
                    'documentType': 'LEASE_AGREEMENT',
                  },
                );
              }
            },
          ),

          16.verticalSpace,
        ],
      ),
    );
  }
}
