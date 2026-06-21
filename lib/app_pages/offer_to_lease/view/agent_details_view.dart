import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class AgentDetailsView extends StatefulWidget {
  final String userRole;

  const AgentDetailsView({super.key, required this.userRole});

  @override
  State<AgentDetailsView> createState() => _AgentDetailsViewState();
}

class _AgentDetailsViewState extends State<AgentDetailsView> {
  String? selectedOption; // 'yes' or 'no'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).offerToLeaseAgentDetailsTitle,
        iconHeight: 40,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(
                        context,
                      ).offerToLeaseAreYouWorkingWithAnPrefix,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.primaryText,
                      ).copyWith(height: 1.3),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).offerToLeaseAgentHighlight,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ).copyWith(height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).offerToLeaseAgentDetailsSubtitle,
                    style: AppTextStyleSU.regular16(
                      AppColors.textSecondary,
                    ).copyWith(height: 22 / 16, letterSpacing: -0.16),
                  ),
                  32.verticalSpace,
                  _OptionCard(
                    title: AppLocalizations.of(
                      context,
                    ).offerToLeaseWorkingWithAgentYesTitle,
                    description: AppLocalizations.of(
                      context,
                    ).offerToLeaseWorkingWithAgentYesDescription,
                    isSelected: selectedOption == 'yes',
                    onTap: () => setState(() => selectedOption = 'yes'),
                  ),
                  16.verticalSpace,
                  _OptionCard(
                    title: AppLocalizations.of(
                      context,
                    ).offerToLeaseWorkingWithAgentNoTitle,
                    description: AppLocalizations.of(
                      context,
                    ).offerToLeaseWorkingWithAgentNoDescription,
                    isSelected: selectedOption == 'no',
                    onTap: () => setState(() => selectedOption = 'no'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
            child: AppCommonButtonContainer(
              onPressed: () {
                context.read<ReserveCubit>().setWorkingWithAgent(
                      selectedOption == 'yes',
                    );
                if (selectedOption == 'yes') {
                  NavigationService.navigateTo(
                    AppRoutes.findYourAgentView,
                    arguments: {'userRole': widget.userRole},
                  );
                } else {
                  NavigationService.navigateTo(
                    AppRoutes.offerMoveInSelectionView,
                    arguments: {'userRole': widget.userRole},
                  );
                }
              },
              text: AppLocalizations.of(context).offerToLeaseContinue,
              isDisabled: selectedOption == null,
              borderRadius: BorderRadius.circular(16.r),
              height: 50.h,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.newPrimaryColor.withOpacity(0.04)
                  : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.newPrimaryColor
                    : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RadioIndicator(isSelected: isSelected),
            16.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Text(
                    description,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.2),
                  ),
                ],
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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.newPrimaryColor, width: 2),
        color: Colors.white,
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
    );
  }
}
