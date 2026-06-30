import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show googleApiKey;
import 'package:revun/utils/navigation.dart';

/// Shown when the user already has saved residences. Renders one card per
/// residence (map + Edit overlay + Current/Set-as-Current pill + address +
/// status), plus an "Add Residence" action to start a fresh entry.
class CurrentResidenceSummaryView extends StatefulWidget {
  const CurrentResidenceSummaryView({super.key});

  @override
  State<CurrentResidenceSummaryView> createState() =>
      _CurrentResidenceSummaryViewState();
}

class _CurrentResidenceSummaryViewState
    extends State<CurrentResidenceSummaryView> {
  /// Id of the residence currently marked as "Current". Kept locally for now;
  /// seeded from the backend `is_current` flag.
  /// TODO: persist the change via API when the set-current endpoint is ready.
  final ValueNotifier<String?> _currentId = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    final residences = context.read<AccountDetailsCubit>().getCurrentResidences();
    if (residences.isNotEmpty) {
      // Seed from the backend `is_current`, falling back to the first residence.
      _currentId.value =
          residences
              .firstWhere(
                (r) => r.isCurrent == true,
                orElse: () => residences.first,
              )
              .id;
    }
  }

  @override
  void dispose() {
    _currentId.dispose();
    super.dispose();
  }

  /// Build a single comma-separated address line from the saved data.
  String _formatAddress(CurrentResidence? r) {
    final parts = <String>[
      if (r?.addressLine1?.isNotEmpty == true) r!.addressLine1!,
      if (r?.addressLine2?.isNotEmpty == true) r!.addressLine2!,
      if (r?.city?.isNotEmpty == true) r!.city!,
      if (r?.province?.isNotEmpty == true) r!.province!,
      if (r?.postalCode?.isNotEmpty == true) r!.postalCode!,
      if (r?.country?.isNotEmpty == true) r!.country!,
    ];
    return parts.join(', ');
  }

  /// Google Static Maps image URL centred on the saved address.
  String _staticMapUrl(String address) {
    final encoded = Uri.encodeComponent(address);
    return 'https://maps.googleapis.com/maps/api/staticmap'
        '?center=$encoded'
        '&zoom=15'
        '&size=640x360'
        '&scale=2'
        '&markers=color:red%7C$encoded'
        '&key=$googleApiKey';
  }

  /// Mark [residence] as the current one. Local-only for now.
  /// TODO: call the backend to persist `is_current` for this residence.
  void _onSetAsCurrent(CurrentResidence residence) {
    _currentId.value = residence.id;
  }

  /// Edit the existing residence: pre-fill the cubit with the saved data, then
  /// open the FULL residence flow (property type → house type → location →
  /// details) so every step is editable — each screen pre-selects from the
  /// filled state. Saving at the end returns to this summary.
  void _onEditAddress(BuildContext context, CurrentResidence residence) {
    context.read<CurrentResidenceCubit>().startEditResidence(residence);
    NavigationService.navigateTo(AppRoutes.propertyStepOne);
  }

  /// Start a fresh residence entry: wipe the form to a blank slate, then open
  /// the full flow (no prefill from the existing saved residence).
  void _onAddResidence(BuildContext context) {
    context.read<CurrentResidenceCubit>().startNewResidence();
    NavigationService.navigateTo(AppRoutes.propertyStepOne);
  }

  /// Back from this summary always unwinds straight to the launching account
  /// details screen, skipping any residence-flow screens still on the stack.
  /// Matches either account-details entry point; `isFirst` is a safety net so
  /// popUntil can never empty the whole stack.
  void _popToAccountDetails(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) =>
          route.isFirst ||
          route.settings.name == AppRoutes.accountDetailsView ||
          route.settings.name == AppRoutes.accountDetailFlow,
    );
  }

  @override
  Widget build(BuildContext context) {
    // The API returns a list of residences — render one card per entry.
    final residences = context.read<AccountDetailsCubit>().getCurrentResidences();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _popToAccountDetails(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.textWhiteColor,
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).currentResidenceTitle,
          onBackPressed: () => _popToAccountDetails(context),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ValueListenableBuilder<String?>(
                  valueListenable: _currentId,
                  builder: (context, currentId, _) {
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
                      itemCount: residences.length,
                      separatorBuilder: (_, __) => 16.verticalSpace,
                      itemBuilder: (context, index) {
                        final residence = residences[index];
                        return _buildResidenceCard(
                          context,
                          residence,
                          _formatAddress(residence),
                          isCurrent: residence.id == currentId,
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                child: AppCommonButton(
                  width: double.infinity,
                  text:
                      AppLocalizations.of(context).currentResidenceAddResidence,
                  onPressed: () => _onAddResidence(context),
                  height: 50.h,
                  backgroundColor: AppColors.textWhiteColor,
                  borderColor: AppColors.newPrimaryColor,
                  borderWidth: 1.5,
                  borderRadius: BorderRadius.circular(16.r),
                  textColor: AppColors.newPrimaryColor,
                  fontStyle: AppTextStyleSU.semiBold18(
                    AppColors.newPrimaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Rounded card: map (Edit overlay + Current/Set-as-Current pill) → address +
  /// Maps logo → status row.
  Widget _buildResidenceCard(
    BuildContext context,
    CurrentResidence? residence,
    String address, {
    required bool isCurrent,
  }) {
    final hasAddress = address.isNotEmpty;
    final status = residence?.housingStatus ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.dividerColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _buildMap(address, hasAddress),
              if (residence != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: _buildEditPill(context, residence),
                ),
              if (residence != null)
                Positioned(
                  left: 8.w,
                  bottom: 12.h,
                  child: _buildCurrentPill(context, residence, isCurrent),
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasAddress
                        ? address
                        : AppLocalizations.of(
                          context,
                        ).currentResidenceNoAddressSaved,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ),
                12.horizontalSpace,
                SvgPicture.asset(
                  'assets/images/google_maps_logo.svg',
                  width: 17.w,
                  height: 24.h,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context).currentResidenceStatusLabel,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
                Text(
                  status.isNotEmpty ? status : '—',
                  style: AppTextStyleSU.regular16(AppColors.newPrimaryColor),
                ),
              ],
            ),
          ),
          12.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildMap(String address, bool hasAddress) {
    if (!hasAddress) {
      return Container(
        height: 172.h,
        width: double.infinity,
        alignment: Alignment.center,
        color: AppColors.dividerColor,
        child: Icon(
          Icons.map_outlined,
          size: 48.sp,
          color: AppColors.lightText,
        ),
      );
    }
    return Image.network(
      _staticMapUrl(address),
      width: double.infinity,
      height: 172.h,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: 172.h,
          alignment: Alignment.center,
          color: AppColors.dividerColor,
          child: const CircularProgressIndicator(),
        );
      },
      errorBuilder: (context, error, stack) {
        return Container(
          height: 172.h,
          alignment: Alignment.center,
          color: AppColors.dividerColor,
          child: Icon(
            Icons.map_outlined,
            size: 48.sp,
            color: AppColors.lightText,
          ),
        );
      },
    );
  }

  /// Blurred navy pill anchored to the map's top-right corner. Opens the saved
  /// residence in edit mode.
  Widget _buildEditPill(BuildContext context, CurrentResidence residence) {
    return GestureDetector(
      onTap: () => _onEditAddress(context, residence),
      child: ClipRRect(
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16.r)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Container(
            height: 40.h,
            width: 72.w,
            alignment: Alignment.center,
            color: AppColors.newSurfaceColor.withValues(alpha: 0.3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.edit_outlined,
                  size: 16.sp,
                  color: AppColors.textWhiteColor,
                ),
                6.horizontalSpace,
                Text(
                  AppLocalizations.of(context).accountDetailsEdit,
                  style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bottom-left pill on the map. The current residence shows a static
  /// "Current" badge; the others show a tappable "Set as Current" outline.
  Widget _buildCurrentPill(
    BuildContext context,
    CurrentResidence residence,
    bool isCurrent,
  ) {
    if (isCurrent) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            color: AppColors.newSurfaceColor.withValues(alpha: 0.3),
            child: Text(
              AppLocalizations.of(context).currentResidenceCurrentBadge,
              style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
            ),
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: () => _onSetAsCurrent(residence),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.newPrimaryColor, width: 1.5),
        ),
        child: Text(
          AppLocalizations.of(context).currentResidenceSetAsCurrent,
          style: AppTextStyleSU.regular14(AppColors.newPrimaryColor),
        ),
      ),
    );
  }
}
