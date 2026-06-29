import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class OfferMoveInSelection extends StatefulWidget {
  final String? userRole;

  const OfferMoveInSelection({super.key, this.userRole});

  @override
  State<OfferMoveInSelection> createState() => _OfferMoveInSelectionState();
}

class _OfferMoveInSelectionState extends State<OfferMoveInSelection> {
  DateTime? preferredMoveInDate;

  @override
  void initState() {
    super.initState();
    // Auto-fill: reuse a previously chosen move-in date if the user is
    // returning, otherwise default to the 1st of next month (same default the
    // date picker opens on). User can still tap to change it.
    final existing = context.read<ReserveCubit>().state.moveInDate;
    preferredMoveInDate =
        existing ??
        DateTime(DateTime.now().year, DateTime.now().month + 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.reserveOnboardingSeen,
      pages: _reserveOnboardingPages(),
      child: Scaffold(
        appBar: AppBarCommon(
          assetPath: ImagePath.backThemeIcon,
          titleText: AppLocalizations.of(context).offerToLeaseTitle,
          iconHeight: 40,
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: RichText(
                  text: TextSpan(
                    text: AppLocalizations.of(context).offerToLeaseReserveYourNew,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).offerToLeaseHomeSuffix,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              8.verticalSpace,
              Image.asset(
                ImagePath.moveInDateImage,
                height: 280.h,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: MyAccountTextField(
                  labelTextSize: 16,
                  labelWidget: Text(
                    AppLocalizations.of(context).offerToLeaseChooseMoveInDate,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  labelText:
                      AppLocalizations.of(context).offerToLeaseChooseMoveInDate,
                  labelSpace: 16.verticalSpace,
                  readOnly: true,
                  hintText: AppLocalizations.of(context).offerToLeaseChooseDate,
                  suffixIcon: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    child: SvgPicture.asset(
                      "assets/svg_icons/rented_calender.svg",
                      fit: BoxFit.contain,
                      height: 24,
                      width: 24,
                    ),
                  ),
                  onTap: () {
                    showCustomDatePicker(
                      context: context,
                      initialDate: DateTime(
                        DateTime.now().year,
                        DateTime.now().month + 1,
                        1,
                      ),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days: 999)),
                    ).then((value) {
                      if (value != null) {
                        setState(() {
                          preferredMoveInDate = value;
                        });
                      }
                    });
                  },
                  controller: TextEditingController(
                    text:
                        preferredMoveInDate != null
                            ? DateFormat(
                              'EEE, MMM, d yyyy',
                            ).format(preferredMoveInDate!)
                            : '',
                  ),
                ),
              ),
              Spacer(),
              12.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: AppCommonButtonContainer(
                  onPressed: () async {
                    if (preferredMoveInDate != null) {
                      final reserveCubit = context.read<ReserveCubit>();
                      reserveCubit.setMoveInDate(preferredMoveInDate!);
                      // Persist the move-in date via PUT /my-stays/reserves.
                      reserveCubit.submit();
                    }
                    NavigationService.navigateTo(
                      AppRoutes.offerRentSelectionView,
                    );
                  },
                  text: AppLocalizations.of(context).offerToLeaseContinue,
                  isDisabled: preferredMoveInDate == null,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              10.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  List<OnboardingPageData> _reserveOnboardingPages() {
    const assetPath = 'assets/tutorial/reserve';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Make Your ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Offer',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Choose the monthly rent you\'d like to offer for this home.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Add Your ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Income',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Share your income details so the owner can review your offer confidently.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Manage',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Occupants',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Add everyone who will be living in the home and manage their details.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Add ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Occupants',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' You Like',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Include roommates or occupants you\'ve already matched with.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Offer Details',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' in One Place',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Review your offer details, occupants, and key information before submitting.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Sign',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Your Offer',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Sign digitally to confirm and submit your offer securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Lease Details',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' in One Place',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'View lease terms, deposits, and next steps once your offer is accepted.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'You\'re in ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Control',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Place an offer with confidence. You can cancel or change your offer before it\'s accepted.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
