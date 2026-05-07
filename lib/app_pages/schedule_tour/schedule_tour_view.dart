import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/api/api_service/account_details.dart';
import 'package:rypm_app/api/api_service/chat_services.dart';
import 'package:rypm_app/api/api_service/tour_and_task_services.dart';
import 'package:rypm_app/app_pages/agent_profile_view/agent_profile_view.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:rypm_app/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:rypm_app/app_pages/invite_to_tour/invite_guest_view.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/app_pages/properties/widgets/auth_verification.dart';
import 'package:rypm_app/app_pages/properties/widgets/location_permission_widget.dart';
import 'package:rypm_app/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:rypm_app/app_pages/schedule_tour/cubit/schedule_tour_state.dart';
import 'package:rypm_app/app_pages/schedule_tour/join_meeting_chat.dart';
import 'package:rypm_app/app_pages/schedule_tour/meeting_preparation_screen.dart';
import 'package:rypm_app/app_pages/schedule_tour/rate_the_tour.dart';
import 'package:rypm_app/app_pages/schedule_tour/widgets/credit_generating_dialog.dart';
import 'package:rypm_app/app_pages/schedule_tour/widgets/expanded_map_widget.dart';
import 'package:rypm_app/app_pages/schedule_tour/widgets/schedule_source_of_income.dart';
import 'package:rypm_app/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:rypm_app/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/donnot_miss_tour_widget.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_cache_image.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/cancel_showing_dialog.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/config/static_function.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/models/account_details/account_information_model.dart';
import 'package:rypm_app/models/properties_list_model.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/models/tour_and_task/tour_slots.dart';
import 'package:rypm_app/models/tour_details_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';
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
                                  "Good homes deserve great intros. We're matching you with the best.",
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
            titleText: "Schedule",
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
                text: 'Personalize tour ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Mode',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Choose between an in-person tour or a virtual tour, based on what works best for you.',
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
                text: 'We\'ll ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Match',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' You',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'We\'ll match you with the right agent to make your tour smooth and easy.',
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
                text: 'Pick a ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Date',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Select a date and time that works best for your schedule.',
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
                text: 'Review',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Your Tour',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Review the location, time, and tour details before confirming your booking.',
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
                text: 'Navigate ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'the Best Route',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'View directions, share your location, and stay coordinated so everyone arrives on time.',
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
                text: 'Your ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Scheduled',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Tours',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'View all your scheduled tours and easily reschedule or cancel if needed.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
