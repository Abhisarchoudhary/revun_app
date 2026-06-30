import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/common_widget/countdown_text.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:revun/app_pages/invite_to_tour/invite_guest_view.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/properties/widgets/auth_verification.dart';
import 'package:revun/app_pages/properties/widgets/location_permission_widget.dart';
import 'package:revun/app_pages/property_details/owner_properties_page.dart';
import 'package:revun/app_pages/property_details/property_action_helper.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_state.dart';
import 'package:revun/app_pages/schedule_tour/join_meeting_chat.dart';
import 'package:revun/app_pages/schedule_tour/meeting_preparation_screen.dart';
import 'package:revun/app_pages/schedule_tour/rate_the_tour.dart';
import 'package:revun/app_pages/schedule_tour/widgets/credit_generating_dialog.dart';
import 'package:revun/app_pages/schedule_tour/widgets/expanded_map_widget.dart';
import 'package:revun/app_pages/schedule_tour/widgets/schedule_source_of_income.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/app_pages/your_tour/widgets/donnot_miss_tour_widget.dart';
import 'package:revun/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/cancel_showing_dialog.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/models/tour_and_task/tour_slots.dart';
import 'package:revun/models/tour_details_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

import '../../common_widget/common_overlay_icon.dart';

part 'task_details_view.dart';
part 'tour_details_view.dart';
part 'widgets/calendar_widget.dart';
part 'widgets/just_check_widget.dart';
part 'widgets/preferred_move_in_date.dart';
part 'widgets/radio_image_tile.dart';
part 'widgets/schedule_tour_title_widgets.dart';
part 'widgets/scheduled_tour_widget.dart';
part 'widgets/select_tour_type_widget.dart';

class ScheduleTourArguments {
  final bool useThreeStep;
  final String propertyId;
  final String? tourId;

  ScheduleTourArguments({
    this.useThreeStep = false,
    required this.propertyId,
    this.tourId,
  }) : assert(
         !useThreeStep || (useThreeStep && tourId != null),
         'tourId must be provided if useThreeStep is true',
       );

  @override
  String toString() {
    return 'ScheduleTourArguments{useThreeStep: $useThreeStep, propertyId: $propertyId, tourId: $tourId}';
  }
}

class ScheduleTourView extends StatefulWidget {
  final ScheduleTourArguments arguments;

  const ScheduleTourView({super.key, required this.arguments});

  @override
  State<ScheduleTourView> createState() => _ScheduleTourViewState();
}

class _ScheduleTourViewState extends State<ScheduleTourView> {
  @override
  void initState() {
    context.read<ScheduleTourCubit>().init(widget.arguments.propertyId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.scheduleTourOnboardingSeen,
      pages: _scheduleTourOnboardingPages(),
      child: BlocListener<ScheduleTourCubit, ScheduleTourState>(
        listenWhen: (previous, current) {
          return previous.isLoading != current.isLoading;
        },
        listener: (context, state) {
          if (state.isLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) {
                return SizedBox.expand(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withAlpha(25),
                      ),
                      child: Center(
                        child: Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            color: AppColors.textWhiteColor,
                            borderRadius: BorderRadius.circular(16.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x4D20364D),
                                blurRadius: 20.r,
                                offset: Offset.zero,
                              ),
                            ],
                          ),
                          margin: EdgeInsets.all(16.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(ImagePath.loadingGif, height: 232),
                              Padding(
                                padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).scheduleTourMatchingLoadingMessage,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ).copyWith(height: 1.6),
                                ),
                              ),
                              16.verticalSpace,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          } else {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBarCommon(
            assetPath: ImagePath.backThemeIcon,
            titleText: AppLocalizations.of(context).scheduleTourScheduleTitle,
            iconHeight: 40,
            onBack: () {
              context.read<ScheduleTourCubit>().state.stepOfBooking == 1
                  ? Navigator.of(context).pop()
                  : context.read<ScheduleTourCubit>().previousStep();
            },
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: ScheduleTourTitleWidget(),
              ),
              if (context.watch<ScheduleTourCubit>().state.stepOfBooking == 1)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SelectTourTypeWidget(),
                  ),
                ),
              if (context.watch<ScheduleTourCubit>().state.stepOfBooking == 2)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: CalendarWidget(
                      useThreeStep: widget.arguments.useThreeStep,
                    ),
                  ),
                ),
              if (context.watch<ScheduleTourCubit>().state.stepOfBooking == 3)
                Expanded(child: YourDetailsWidget()),
              if (context.watch<ScheduleTourCubit>().state.stepOfBooking == 4)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: JustCheckWidget(
                      useThreeStep: widget.arguments.useThreeStep,
                      tourId: widget.arguments.tourId,
                    ),
                  ),
                ),
              10.verticalSpace,
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: StepIndicator(
                  index: context.watch<ScheduleTourCubit>().state.stepOfBooking,
                  totalSteps: widget.arguments.useThreeStep ? 3 : 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<OnboardingPageData> _scheduleTourOnboardingPages() {
    const assetPath = 'assets/tutorial/schedule_tour';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingPersonalizeTourPrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingModeHighlight,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).scheduleTourOnboardingPersonalizeTourDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingWellPrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingMatchHighlight,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingYouSuffix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).scheduleTourOnboardingMatchDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingPickAPrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingDateHighlight,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).scheduleTourOnboardingPickDateDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingReviewHighlight,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingYourTourSuffix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).scheduleTourOnboardingReviewDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingNavigatePrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingBestRouteHighlight,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).scheduleTourOnboardingNavigateDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingYourPrefix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingScheduledHighlight,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).scheduleTourOnboardingToursSuffix,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).scheduleTourOnboardingScheduledToursDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
