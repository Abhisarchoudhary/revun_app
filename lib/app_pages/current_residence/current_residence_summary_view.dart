import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show googleApiKey;
import 'package:revun/utils/navigation.dart';

/// Shown when the user already has a saved current residence address.
/// Displays the saved address, a map image of that location, and an
/// "Update address" action that opens the address form pre-filled so the
/// user can edit the existing info instead of redoing the whole flow.
class CurrentResidenceSummaryView extends StatelessWidget {
  const CurrentResidenceSummaryView({super.key});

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

  void _onUpdateAddress(BuildContext context, CurrentResidence residence) {
    // Pre-fill the cubit state with the saved data so the edit screen opens
    // populated rather than blank, then open the address form in edit mode.
    context.read<CurrentResidenceCubit>().autoFillCurrentResidence(residence);
    NavigationService.navigateTo(
      AppRoutes.currentResidenceView1,
      arguments: {'isEditMode': true},
    );
  }

  @override
  Widget build(BuildContext context) {
    final residence =
        context.read<AccountDetailsCubit>().getCurrentResidence();
    final address = _formatAddress(residence);

    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).currentResidenceTitle,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                children: [
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).currentResidenceYourCurrentAddress,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                  8.verticalSpace,
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on,
                          color: AppColors.primaryColor,
                          size: 24.sp,
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: Text(
                            address.isNotEmpty
                                ? address
                                : AppLocalizations.of(
                                  context,
                                ).currentResidenceNoAddressSaved,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  if (address.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.network(
                        _staticMapUrl(address),
                        width: double.infinity,
                        height: 360.h,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            height: 360.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.dividerColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: const CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stack) {
                          return Container(
                            height: 360.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.dividerColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Icon(
                              Icons.map_outlined,
                              size: 48.sp,
                              color: AppColors.lightText,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              child: AppCommonButtonContainer(
                height: 50.h,
                borderRadius: BorderRadius.circular(16.r),
                backgroundColor: AppColors.newPrimaryColor,
                onPressed: () {
                  if (residence != null) {
                    _onUpdateAddress(context, residence);
                  } else {
                    // No saved data — fall back to the full flow.
                    NavigationService.navigateTo(AppRoutes.propertyStepOne);
                  }
                },
                text: AppLocalizations.of(context).currentResidenceUpdateAddress,
                fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
