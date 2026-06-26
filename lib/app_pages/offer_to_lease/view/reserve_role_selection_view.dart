import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ReserveRoleSelectionView extends StatefulWidget {
  /// Existing reserve (tenant_stay_id) to update, when re-entering the flow
  /// from an offer screen. Null for a brand-new reservation.
  final String? reserveId;

  const ReserveRoleSelectionView({super.key, this.reserveId});

  @override
  State<ReserveRoleSelectionView> createState() =>
      _ReserveRoleSelectionViewState();
}

class _ReserveRoleSelectionViewState extends State<ReserveRoleSelectionView> {
  String? selectedRole;

  @override
  void initState() {
    super.initState();
    // Entry point of the reserve flow — start a fresh reservation and seed it
    // with the identifiers required by the /my-stays/reserve payload.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final property =
          context.read<PropertyDetailCubit>().state.propertyDetailsModel?.data;
      final existingTenantStayId =
          widget.reserveId ?? context.read<ReserveCubit>().state.tenantStayId;
      context.read<ReserveCubit>().start(
        tenantId: context.read<AuthCubit>().state.userData?.id,
        propertyId: property?.id,
        ownerId: property?.ownerId,
        tenantStayId: existingTenantStayId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).reserveRoleAppBarTitle,
        iconHeight: 40,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                RichText(
                  text: TextSpan(
                    text: AppLocalizations.of(context).reserveRoleTitlePrefix,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).reserveRoleTitleProperty,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).reserveRoleSubtitle,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                  ).copyWith(height: 1.2),
                ),
              ],
            ),
          ),
          24.verticalSpace,
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  _RoleCard(
                    title: AppLocalizations.of(context).reserveRoleTenantTitle,
                    image: "assets/images/im_tenant.png",
                    description:
                        AppLocalizations.of(
                          context,
                        ).reserveRoleTenantDescription,
                    isSelected: selectedRole == 'tenant',
                    onTap: () {
                      setState(() => selectedRole = 'tenant');
                      context.read<ReserveCubit>().setRole('tenant');
                    },
                  ),
                  16.verticalSpace,
                  _RoleCard(
                    title: AppLocalizations.of(context).reserveRoleAgentTitle,
                    image: "assets/images/im_agent.png",
                    description:
                        AppLocalizations.of(
                          context,
                        ).reserveRoleAgentDescription,
                    isSelected: selectedRole == 'agent',
                    onTap: () {
                      setState(() => selectedRole = 'agent');
                      context.read<ReserveCubit>().setRole('agent');
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
            child: AppCommonButtonContainer(
              onPressed: () {
                NavigationService.navigateTo(
                  selectedRole == "agent"
                      ? AppRoutes.propertyNotSupportedView
                      : AppRoutes.agentDetailsView,
                  arguments: {'userRole': selectedRole},
                );
              },
              text: AppLocalizations.of(context).reserveRoleContinueButton,
              isDisabled: selectedRole == null,
              borderRadius: BorderRadius.circular(16.r),
              height: 50.h,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String image;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.image,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 236.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
        ),
        // Paint the selection border on top of the inner gradient overlay so
        // the dark bottom gradient doesn't cover the bottom edge of the border.
        foregroundDecoration:
            isSelected
                ? BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: AppColors.newPrimaryColor,
                    width: 3,
                  ),
                )
                : null,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.black.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16.h,
              left: 16.w,
              child: _RadioIndicator(isSelected: isSelected),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTextStyleSU.semiBold20(Colors.white)),
                    4.verticalSpace,
                    Text(
                      description,
                      style: AppTextStyleSU.regular14(
                        Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  final bool isSelected;

  const _RadioIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: Container(
        width: 21.w,
        height: 21.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.newPrimaryColor, width: 2),
        ),
        child:
            isSelected
                ? Center(
                  child: Container(
                    width: 12.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.newPrimaryColor,
                    ),
                  ),
                )
                : null,
      ),
    );
  }
}
