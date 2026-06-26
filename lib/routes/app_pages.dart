import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/account_details/account_detail_flow.dart';
import 'package:revun/app_pages/account_details/account_details_view.dart';
import 'package:revun/app_pages/add_event/add_event_view.dart';
import 'package:revun/app_pages/calls/call_history_screen.dart';
import 'package:revun/app_pages/events/event_history_screen.dart';
import 'package:revun/app_pages/transactions/transactions_history_screen.dart';
import 'package:revun/app_pages/documents_media/documents_media_screen.dart';
import 'package:revun/app_pages/add_property/pages/add_more_details/add_more_details_page.dart';
import 'package:revun/app_pages/add_property/pages/add_property/pin_your_property_page.dart';
import 'package:revun/app_pages/add_property/pages/add_property/what_kind_of_property_page.dart';
import 'package:revun/app_pages/add_property/pages/add_property/what_part_of_house_page.dart';
import 'package:revun/app_pages/add_property/pages/add_property_page.dart';
import 'package:revun/app_pages/add_property/pages/bathroom/bathroom_furniture_page.dart';
import 'package:revun/app_pages/add_property/pages/bathroom/bathroom_page.dart';
import 'package:revun/app_pages/add_property/pages/bathroom/en_suite_bathroom_page.dart';
import 'package:revun/app_pages/add_property/pages/bedroom/bedroom_furniture_page.dart';
import 'package:revun/app_pages/add_property/pages/bedroom/bedroom_page.dart';
import 'package:revun/app_pages/add_property/pages/den/den_furniture_page.dart';
import 'package:revun/app_pages/add_property/pages/den/den_page.dart';
import 'package:revun/app_pages/add_property/pages/detailed_info/detailed_info_page.dart';
import 'package:revun/app_pages/add_property/pages/essential_info/essential_info_page.dart';
import 'package:revun/app_pages/add_property/pages/included_furniture/included_furniture_page.dart';
import 'package:revun/app_pages/add_property/pages/key_access/key_access_page.dart';
import 'package:revun/app_pages/add_property/pages/key_access/keys_provided_page.dart';
import 'package:revun/app_pages/add_property/pages/key_access/lockbox_photo_page.dart';
import 'package:revun/app_pages/add_property/pages/key_access/upload_image_for_keys_page.dart';
import 'package:revun/app_pages/add_property/pages/kitchen/kitchen_appliances_page.dart';
import 'package:revun/app_pages/add_property/pages/kitchen/kitchen_detailed_info_page.dart';
import 'package:revun/app_pages/add_property/pages/kitchen/kitchen_furniture_page.dart';
import 'package:revun/app_pages/add_property/pages/laundry/laundry_extra_appliances_page.dart';
import 'package:revun/app_pages/add_property/pages/laundry/laundry_page.dart';
import 'package:revun/app_pages/add_property/pages/listing_property/listing_property_page.dart';
import 'package:revun/app_pages/add_property/pages/outdoor_amenities/outdoor_amenities_page.dart';
import 'package:revun/app_pages/add_property/pages/parking/parking_page.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/add_photos_page.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/add_video_page.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/select_image_option_page.dart';
import 'package:revun/app_pages/add_property/pages/progress_preview/progress_preview_page.dart';
import 'package:revun/app_pages/add_property/pages/property_assessment/payment_page.dart';
import 'package:revun/app_pages/add_property/pages/property_assessment/property_assessment_just_check_page.dart';
import 'package:revun/app_pages/add_property/pages/property_assessment/property_assessment_owner_be_present_page.dart';
import 'package:revun/app_pages/add_property/pages/property_assessment/property_assessment_page.dart';
import 'package:revun/app_pages/add_property/pages/property_assessment/property_assessment_pick_a_date_page.dart';
import 'package:revun/app_pages/add_property/pages/property_status/property_status_details_page.dart';
import 'package:revun/app_pages/add_property/pages/property_status/property_status_page.dart';
import 'package:revun/app_pages/add_property/pages/recreational_amenities/recreational_amenities_page.dart';
import 'package:revun/app_pages/add_property/pages/set_pricing/set_pricing_page.dart';
import 'package:revun/app_pages/add_property/pages/terms_and_conditions/terms_and_conditions_page.dart';
import 'package:revun/app_pages/add_property/pages/tour_setting/pending_payment_page.dart';
import 'package:revun/app_pages/add_property/pages/tour_setting/select_tour_schedule_page.dart';
import 'package:revun/app_pages/add_property/pages/tour_setting/select_your_tour_setting_page.dart';
import 'package:revun/app_pages/add_property/pages/utilities_info/utilities_info_page.dart';
import 'package:revun/app_pages/add_property/pages/utility_info/utility_info_new_page.dart';
import 'package:revun/app_pages/agent_profile_view/report_user_view.dart';
import 'package:revun/app_pages/auth/check_your_email_view.dart';
import 'package:revun/app_pages/auth/choose_language_view.dart';
import 'package:revun/app_pages/auth/create_password_view.dart';
import 'package:revun/app_pages/auth/login_with_email_view.dart';
import 'package:revun/app_pages/auth/otp_view.dart';
import 'package:revun/app_pages/auth/sign_up_email_view.dart';
import 'package:revun/app_pages/auth/signup_view.dart';
import 'package:revun/app_pages/bank_details/bank_details_view.dart';
import 'package:revun/app_pages/bank_details/introductory_video_view.dart';
import 'package:revun/app_pages/bank_details/widgets/video_record_widget.dart';
import 'package:revun/app_pages/bottom_navigation_bar_view.dart';
import 'package:revun/app_pages/chat/cubit/twilio_voice/twilio_voice_cubit.dart';
import 'package:revun/app_pages/chat/widgets/contacts/create_contact_screen.dart';
import 'package:revun/app_pages/chat/widgets/twilio_voice/dialer_screen.dart';
import 'package:revun/app_pages/common_pages/error_page_view.dart';
import 'package:revun/app_pages/current_residence/add_location_view.dart';
import 'package:revun/app_pages/current_residence/current_residence_view1.dart';
import 'package:revun/app_pages/current_residence/current_residence_view2.dart';
import 'package:revun/app_pages/current_residence/current_residence_view3.dart';
import 'package:revun/app_pages/current_residence/current_residence_summary_view.dart';
import 'package:revun/app_pages/current_residence/property-type1.dart';
import 'package:revun/app_pages/current_residence/property-type2.dart';
import 'package:revun/app_pages/documents/documents_view.dart';
import 'package:revun/app_pages/documents/pages/bank_statements/bank_statements_preview_page_view.dart';
import 'package:revun/app_pages/documents/pages/credit_report/credit_report_detail_page.dart';
import 'package:revun/app_pages/documents/pages/immigration/immigration_page.dart';
import 'package:revun/app_pages/documents/pages/income_verification/income_verification_preview_page_view.dart';
import 'package:revun/app_pages/documents/pages/new_government/govt_id_verification.dart';
import 'package:revun/app_pages/documents/pages/pay_stubs/pay_stubs_preview_page_view.dart';
import 'package:revun/app_pages/documents/pages/vehicle/vehicle_preview_page_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/add_property/add_property_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/almost_done/almost_done_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/consultation/consultation_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/meet_your_way/meet_your_way_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/pick_date/pick_date_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/pick_location/pick_location_view.dart';
import 'package:revun/app_pages/event_scheduling/screens/where_should_we_meet/where_should_we_meet_view.dart';
import 'package:revun/app_pages/identity_verification/face_verification_view.dart';
import 'package:revun/app_pages/identity_verification/id_selection_view.dart';
import 'package:revun/app_pages/identity_verification/id_upload_view.dart';
import 'package:revun/app_pages/identity_verification/selfie_onboard_view.dart';
import 'package:revun/app_pages/identity_verification/verification_onboard_screen.dart';
import 'package:revun/app_pages/identity_verification/you_are_verified_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_occupants_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/add_existing_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/addtetants_sourceIncome.dart';
import 'package:revun/app_pages/invite_tenant/pages/contacts_list_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/invite_occupant_info_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/invite_option_page.dart';
import 'package:revun/app_pages/invite_tenant/pages/invite_tenant_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_information_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_to_lease_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/source_of_income_selection_page.dart';
import 'package:revun/app_pages/invite_tenant/pages/terms_and_condition_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/token_amount_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/user_information_view.dart';
import 'package:revun/app_pages/invite_to_tour/invite_guest_view.dart';
import 'package:revun/app_pages/invite_to_tour/scan_qr_view.dart';
import 'package:revun/app_pages/my_investments/my_investments_view.dart';
import 'package:revun/app_pages/my_investments/properties_listing/my_properties_map_view.dart';
import 'package:revun/app_pages/my_stays/view/my_stays_details_view.dart';
import 'package:revun/app_pages/my_stays/view/my_stays_view.dart';
import 'package:revun/app_pages/my_stays/view/tenants_details_view.dart';
import 'package:revun/app_pages/offer_to_lease/view/agent_details_view.dart';
import 'package:revun/app_pages/offer_to_lease/view/find_your_agent_view.dart';
import 'package:revun/app_pages/offer_to_lease/view/offer_move_in_selection.dart';
import 'package:revun/app_pages/offer_to_lease/view/offer_rent_selection.dart';
import 'package:revun/app_pages/offer_to_lease/view/property_not_supported_view.dart';
import 'package:revun/app_pages/offer_to_lease/view/representation_status_view.dart';
import 'package:revun/app_pages/offer_to_lease/view/reserve_role_selection_view.dart';
import 'package:revun/app_pages/onboarding/choose_user_type.dart';
import 'package:revun/app_pages/onboarding/onboarding_screen.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart'
    show PersonalInformationView, PersonalInformationView2;
import 'package:revun/app_pages/pets/pets_view.dart';
import 'package:revun/app_pages/photos_and_videos/photo_details_view.dart';
import 'package:revun/app_pages/photos_and_videos/photos_and_videos_view.dart';
import 'package:revun/app_pages/profile/my_qr_code_view.dart';
import 'package:revun/app_pages/profile/profile_view.dart';
import 'package:revun/app_pages/profile/view_profile_view.dart';
import 'package:revun/app_pages/properties/properties_view.dart';
import 'package:revun/app_pages/properties/rental_preferences_view.dart';
import 'package:revun/app_pages/properties/widgets/google_map_widget.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/app_pages/property_details/property_details_view.dart';
import 'package:revun/app_pages/property_details/widgets/properties_google_map_widget.dart';
import 'package:revun/app_pages/roomates/screens/occupants_details_page.dart';
import 'package:revun/app_pages/roomates/screens/occupants_information_page.dart';
import 'package:revun/app_pages/roomates/screens/property_preferences_step1.dart';
import 'package:revun/app_pages/roomates/screens/roommate_page.dart';
import 'package:revun/app_pages/roomates/screens/roommate_profile_page.dart';
import 'package:revun/app_pages/roomates/screens/roommate_profile_success_page.dart';
import 'package:revun/app_pages/roomates/screens/roommate_source_of_income_page.dart';
import 'package:revun/app_pages/roomates/screens/roommates_edit_profile.dart';
import 'package:revun/app_pages/roomates/screens/upload_picture_page.dart';
import 'package:revun/app_pages/safety/report_safety_issue_view.dart';
import 'package:revun/app_pages/safety/safety_tools_view.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart'
    show
        ScheduleTourView,
        ScheduleTourArguments,
        ScheduledTourArguments,
        ScheduledTourWidget,
        TourDetailsView;
import 'package:revun/app_pages/schedule_tour/widgets/credit_report_widget.dart';
import 'package:revun/app_pages/schedule_tour/widgets/payment_success_widget.dart';
import 'package:revun/app_pages/schedule_tour/widgets/payment_widget.dart';
import 'package:revun/app_pages/settings/about/about_page.dart';
import 'package:revun/app_pages/settings/about/privacy_detail_page.dart';
import 'package:revun/app_pages/settings/about/terms_detail_page.dart';
import 'package:revun/app_pages/settings/accessibility/accessibility_list_page.dart';
import 'package:revun/app_pages/settings/accessibility/text_size_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/account_detail_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/account_phone_details_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/feedback/feedback_list_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/feedback/user_feedback_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_category_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_center_detail_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_feedback_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/help_section_home_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/raise_ticket_home_page.dart';
import 'package:revun/app_pages/settings/media/media_setting_page.dart';
import 'package:revun/app_pages/settings/notification/notification_page.dart';
import 'package:revun/app_pages/settings/privacy_and_security/2factor_authenticator.dart';
import 'package:revun/app_pages/settings/privacy_and_security/app_lock_page.dart';
import 'package:revun/app_pages/settings/privacy_and_security/export_data_page.dart';
import 'package:revun/app_pages/settings/privacy_and_security/login_activity.dart';
import 'package:revun/app_pages/settings/privacy_and_security/privacy_and_security_page.dart';
import 'package:revun/app_pages/settings/settings_page.dart';
import 'package:revun/app_pages/signup_with_resume/manual_email_signup.dart';
import 'package:revun/app_pages/signup_with_resume/manual_personal_details.dart';
import 'package:revun/app_pages/signup_with_resume/resume_create_password.dart';
import 'package:revun/app_pages/signup_with_resume/resume_current_residence.dart';
import 'package:revun/app_pages/signup_with_resume/resume_education_history.dart';
import 'package:revun/app_pages/signup_with_resume/resume_email_otp.dart';
import 'package:revun/app_pages/signup_with_resume/resume_email_verification.dart';
import 'package:revun/app_pages/signup_with_resume/resume_employer_details.dart';
import 'package:revun/app_pages/signup_with_resume/resume_employment_history.dart';
import 'package:revun/app_pages/signup_with_resume/resume_job_board.dart';
import 'package:revun/app_pages/signup_with_resume/resume_personal_details.dart';
import 'package:revun/app_pages/signup_with_resume/resume_personal_info.dart';
import 'package:revun/app_pages/signup_with_resume/resume_phone_otp.dart';
import 'package:revun/app_pages/signup_with_resume/resume_phone_verification.dart';
import 'package:revun/app_pages/signup_with_resume/resume_references.dart';
import 'package:revun/app_pages/signup_with_resume/resume_vehicles.dart';
import 'package:revun/app_pages/signup_with_resume/signup_with_resume.dart';
import 'package:revun/app_pages/splash/splash_view.dart';
import 'package:revun/app_pages/vehicles/vehicles_view.dart';
import 'package:revun/app_pages/wallet/wallet_page.dart';
import 'package:revun/app_pages/wishlist/property_comparison_page.dart';
import 'package:revun/app_pages/wishlist/wishlist_list_page.dart';
import 'package:revun/app_pages/wishlist/wishlist_view.dart';
import 'package:revun/app_pages/your_tour/explore_map_view.dart';
import 'package:revun/app_pages/your_tour/running_late_view.dart';
import 'package:revun/app_pages/your_tour/task_view.dart';
import 'package:revun/app_pages/your_tour/your_tour_view.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/constants.dart';

import '../app_pages/auth/login_view.dart';
import '../app_pages/auth/turnon_notification_view.dart';
import '../app_pages/emergency_contact/emergency_contact_view.dart';
import '../app_pages/my_stays/transaction.dart';
import '../app_pages/pets/pets_list_view.dart';
import '../app_pages/pets/pets_photo_view.dart';
import '../app_pages/references/references_view.dart';
import '../app_pages/source_of_income/source_of_income_view.dart';
import '../app_pages/source_of_income/widgets/source_of_income_list.dart';
import '../app_pages/vehicles/vehicle_view_List.dart';

part './app_routes.dart';

abstract class AppPages {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => SplashView(),
          settings: settings,
        );
      case AppRoutes.loginView:
        return MaterialPageRoute(
          builder:
              (_) =>
                  LoginView(args: settings.arguments as Map<String, dynamic>?),
          settings: settings,
        );
      case AppRoutes.chooseLanguageView:
        return MaterialPageRoute(
          builder: (_) => ChooseLanguageView(),
          settings: settings,
        );
      case AppRoutes.signUpEmail:
        return MaterialPageRoute(
          builder: (_) => SignUpEmailView(),
          settings: settings,
        );
      case AppRoutes.loginWithEmailView:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => LoginWithEmailView(comingFrom: args['comingFrom']),
          settings: settings,
        );
      case AppRoutes.exploreMapView:
        return MaterialPageRoute(
          builder: (_) => ExploreMapView(),
          settings: settings,
        );
      case AppRoutes.otpView:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => OTPView(
                phoneNumber: args['phoneNumber'],
                email: args['email'],
                countryCode: args['countryCode'],
                comingFrom: args['comingFrom'],
              ),
          settings: settings,
        );
      case AppRoutes.checkYourEmail:
        return MaterialPageRoute(
          builder: (_) => CheckYourEmailView(),
          settings: settings,
        );
      case AppRoutes.createPasswardView:
        return MaterialPageRoute(
          builder: (_) => CreatePasswordView(),
          settings: settings,
        );
      case AppRoutes.turnOnNotifications:
        return MaterialPageRoute(
          builder: (_) => TurnOnNotificationView(),
          settings: settings,
        );
      case AppRoutes.signUpView:
        return MaterialPageRoute(
          builder:
              (_) => SignUpView(
                arguments: settings.arguments as Map<String, dynamic>?,
              ),
          settings: settings,
        );
      case AppRoutes.signUpWithResume:
        return MaterialPageRoute(
          builder: (_) => SignupWithResume(),
          settings: settings,
        );
      case AppRoutes.resumeEmailVerification:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => ResumeEmailVerification(
                email: args['email'] as String? ?? '',
              ),
          settings: settings,
        );
      case AppRoutes.resumeEmailOtp:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => ResumeEmailOtp(
                email: args['email'] as String? ?? '',
                flow: args['flow'] as String? ?? 'resume',
              ),
          settings: settings,
        );
      case AppRoutes.resumePhoneVerification:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => ResumePhoneVerification(
                phone: args['phone'] as String? ?? '',
                countryCode: args['countryCode'] as String? ?? '+1',
              ),
          settings: settings,
        );
      case AppRoutes.resumePhoneOtp:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => ResumePhoneOtp(
                phone: args['phone'] as String? ?? '',
                countryCode: args['countryCode'] as String? ?? '+1',
              ),
          settings: settings,
        );
      case AppRoutes.resumeCreatePassword:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => ResumeCreatePassword(
                flow: args['flow'] as String? ?? 'resume',
                email: args['email'] as String? ?? '',
              ),
          settings: settings,
        );
      case AppRoutes.resumePersonalDetails:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => ResumePersonalDetails(
                firstName: args['firstName'] as String? ?? '',
                lastName: args['lastName'] as String? ?? '',
                email: args['email'] as String? ?? '',
                phone: args['phone'] as String? ?? '',
              ),
          settings: settings,
        );
      case AppRoutes.resumePersonalInfo:
        return MaterialPageRoute(
          builder: (_) => const ResumePersonalInfo(),
          settings: settings,
        );
      case AppRoutes.resumeCurrentResidence:
        return MaterialPageRoute(
          builder: (_) => const ResumeCurrentResidence(),
          settings: settings,
        );
      case AppRoutes.resumeEmploymentHistory:
        return MaterialPageRoute(
          builder: (_) => const ResumeEmploymentHistory(),
          settings: settings,
        );
      case AppRoutes.resumeEmployerDetails:
        return MaterialPageRoute(
          builder: (_) => const ResumeEmployerDetails(),
          settings: settings,
        );
      case AppRoutes.resumeEducationHistory:
        return MaterialPageRoute(
          builder: (_) => const ResumeEducationHistory(),
          settings: settings,
        );
      case AppRoutes.resumeReferences:
        return MaterialPageRoute(
          builder: (_) => const ResumeReferences(),
          settings: settings,
        );
      case AppRoutes.resumeVehicles:
        return MaterialPageRoute(
          builder: (_) => const ResumeVehicles(),
          settings: settings,
        );
      case AppRoutes.resumeJobBoard:
        return MaterialPageRoute(
          builder: (_) => const ResumeJobBoard(),
          settings: settings,
        );
      case AppRoutes.manualEmailSignup:
        return MaterialPageRoute(
          builder: (_) => const ManualEmailSignup(),
          settings: settings,
        );
      case AppRoutes.manualPersonalDetails:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) =>
                  ManualPersonalDetails(email: args['email'] as String? ?? ''),
          settings: settings,
        );
      case AppRoutes.propertiesView:
        return MaterialPageRoute(
          builder: (_) => PropertiesView(),
          settings: settings,
        );
      case AppRoutes.propertiesMapView:
        final args = settings.arguments;
        Tour? tour;
        MapInitialAction? action;
        if (args is Tour) {
          tour = args;
        } else if (args is Map) {
          tour = args['tour'] as Tour?;
          action = args['action'] as MapInitialAction?;
        }
        return MaterialPageRoute(
          builder: (_) => GoogleMapWidget(tour: tour, initialAction: action),
          settings: settings,
        );
      case AppRoutes.bottomNavigationBarView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder:
              (_) => BottomNavigationBarView(
                initialIndex: args?['initialIndex'],
                pages: args?['pages'],
              ),
          settings: settings,
        );
      case AppRoutes.consultationView:
        return MaterialPageRoute(
          builder: (_) => ConsultationView(),
          settings: settings,
        );
      case AppRoutes.onboarding:
        return MaterialPageRoute(
          builder: (_) => OnboardingScreen(),
          settings: settings,
        );
      case AppRoutes.chooseUserType:
        return MaterialPageRoute(
          builder: (_) => ChooseUserType(),
          settings: settings,
        );
      case AppRoutes.meetYourWayView:
        return MaterialPageRoute(
          builder: (_) => MeetYourWayView(),
          settings: settings,
        );
      case AppRoutes.whereShouldWeMeetView:
        return MaterialPageRoute(
          builder: (_) => WhereShouldWeMeetView(),
          settings: settings,
        );
      case AppRoutes.pickLocationView:
        return MaterialPageRoute(
          builder: (_) => PickLocationView(),
          settings: settings,
        );
      case AppRoutes.pickDateView:
        return MaterialPageRoute(
          builder: (_) => PickDateView(),
          settings: settings,
        );
      case AppRoutes.almostDoneView:
        return MaterialPageRoute(
          builder: (_) => AlmostDoneView(),
          settings: settings,
        );
      case AppRoutes.taskView:
        final appointment = settings.arguments as TaskData;
        return MaterialPageRoute(
          builder: (_) => TaskView(taskDetails: appointment),
          settings: settings,
        );
      case AppRoutes.callHistoryView:
        return MaterialPageRoute(
          builder: (_) => const CallHistoryScreen(),
          settings: settings,
        );
      case AppRoutes.eventHistoryView:
        return MaterialPageRoute(
          builder: (_) => const EventHistoryScreen(),
          settings: settings,
        );
      case AppRoutes.transactionsHistoryView:
        return MaterialPageRoute(
          builder: (_) => const TransactionsHistoryScreen(),
          settings: settings,
        );
      case AppRoutes.documentsMediaView:
        return MaterialPageRoute(
          builder: (_) => const DocumentsMediaScreen(),
          settings: settings,
        );
      case AppRoutes.propertyDetailsView:
        final args = settings.arguments as Map<String, dynamic>?;
        String? id = staticPropertyID;
        bool showBottomBar = true;
        if (args?.containsKey("id") == true) {
          id = args?['id'];
        }
        if (args?.containsKey("showBottomBar") == true) {
          showBottomBar = args?['showBottomBar'] ?? true;
        }
        // if (args?.containsKey("scheduled") == true) {
        final scheduled = args?['scheduled'];
        // }
        return MaterialPageRoute(
          builder:
              (_) => PropertyDetailsView(
                isShowReserveDetails: scheduled as Tour?,
                propertyId: id ?? '',
                showBottomBar: showBottomBar,
              ),
          settings: settings,
        );
      case AppRoutes.rentalPreferencesView:
        return MaterialPageRoute(
          builder: (_) => RentalPreferencesView(),
          settings: settings,
        );
      case AppRoutes.photosAndVideosView:
        final args = settings.arguments as Map<String, dynamic>?;
        final urls =
            (args?['imageUrls'] as List?)?.whereType<String>().toList() ??
            const <String>[];
        return MaterialPageRoute(
          builder: (_) => PhotosAndVideosView(imageUrls: urls),
          settings: settings,
        );
      case AppRoutes.photoDetailsView:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => PhotoDetailsView(
                photoUrl: args['photo'],
                title: args['title'],
                initialImagePath: args['initialImagePath'],
              ),
          settings: settings,
        );
      case AppRoutes.wishlistView:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => WishlistView(
                type: args['type'] as WishlistType? ?? WishlistType.PROPERTY,
              ),
          settings: settings,
        );
      case AppRoutes.wishlistListView:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => WishlistListPage(
                id: args['id'],
                title: args['title'],
                wishListIndex: args['wishListIndex'],
                type: args['type'] as WishlistType? ?? WishlistType.PROPERTY,
              ),
          settings: settings,
        );
      case AppRoutes.propertyGoogleMapView:
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => PropertyDetailCubit(),
                child: PropertiesGoogleMapWidget(),
              ),
          settings: settings,
        );
      case AppRoutes.myPropertyMapView:
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => PropertyDetailCubit(),
                child: MyPropertiesMapView(),
              ),
          settings: settings,
        );
      case AppRoutes.propertyComparisonPage:
        final args = settings.arguments as List<String>;
        return MaterialPageRoute(
          builder: (_) => PropertyComparisonPage(comparePropertyIds: args),
          settings: settings,
        );
      case AppRoutes.scheduleTourView:
        final args = settings.arguments as ScheduleTourArguments;
        print("settings.arguments ==> ${settings.arguments}");
        return MaterialPageRoute(
          builder: (_) => ScheduleTourView(arguments: args),
          settings: settings,
        );
      case AppRoutes.addEventView:
        return MaterialPageRoute(
          builder: (_) => AddEventView(),
          settings: settings,
        );
      case AppRoutes.personalInformationView:
        return MaterialPageRoute(
          builder: (_) => PersonalInformationView(),
          settings: settings,
        );
      case AppRoutes.personalInformationView2:
        final args = settings.arguments as bool?;
        return MaterialPageRoute(
          builder: (_) => PersonalInformationView2(showStepIndicator: args),
          settings: settings,
        );
      case AppRoutes.currentResidenceView1:
        return MaterialPageRoute(
          builder: (_) => CurrentResidenceView1(),
          settings: settings,
        );
      case AppRoutes.currentResidenceView2:
        return MaterialPageRoute(
          builder: (_) => CurrentResidenceView2(),
          settings: settings,
        );
      case AppRoutes.currentResidenceView3:
        return MaterialPageRoute(
          builder: (_) => CurrentResidenceView3(),
          settings: settings,
        );
      case AppRoutes.currentResidenceSummary:
        return MaterialPageRoute(
          builder: (_) => CurrentResidenceSummaryView(),
          settings: settings,
        );
      case AppRoutes.vehiclesView:
        return MaterialPageRoute(
          builder: (_) => VehiclesView(),
          settings: settings,
        );
      case AppRoutes.vehiclesViewList:
        return MaterialPageRoute(
          builder: (_) => VehicleListView(),
          settings: settings,
        );
      case AppRoutes.petsView:
        return MaterialPageRoute(
          builder: (_) => PetsView(),
          settings: settings,
        );
      case AppRoutes.petsViewList:
        return MaterialPageRoute(
          builder: (_) => PetListView(),
          settings: settings,
        );
      case AppRoutes.petsPhotoView:
        return MaterialPageRoute(
          builder: (_) => PetsPhotoView(),
          settings: settings,
        );
      case AppRoutes.accountDetailsView:
        final args = settings.arguments as Map<String, dynamic>?;
        int initialIndex = 4;
        if (args != null) {
          if (args.containsKey("initialIndex")) {
            initialIndex = args['initialIndex'];
          }
        }
        return MaterialPageRoute(
          builder:
              (_) =>
                  AccountDetailsViewWithBottomBar(initialIndex: initialIndex),
          settings: settings,
        );
      case AppRoutes.accountDetailFlow:
        return MaterialPageRoute(
          builder: (_) => const AccountDetailFlowView(),
          settings: settings,
        );
      case AppRoutes.documentsView:
        return MaterialPageRoute(
          builder: (_) => DocumentsView(),
          settings: settings,
        );
      case AppRoutes.payStubsPreviewPageView:
        return MaterialPageRoute(
          builder: (_) => PayStubsPreviewPageView(),
          settings: settings,
        );
      case AppRoutes.vehiclePreviewPageView:
        return MaterialPageRoute(
          builder: (_) => VehiclePreviewPageView(),
          settings: settings,
        );
      case AppRoutes.incomeVerificationPreviewPageView:
        return MaterialPageRoute(
          builder: (_) => IncomeVerificationPreviewPageView(),
          settings: settings,
        );
      case AppRoutes.bankStatementsPreviewPageView:
        return MaterialPageRoute(
          builder: (_) => BankStatementsPreviewPageView(),
          settings: settings,
        );
      case AppRoutes.scheduledTourWidgetView:
        final args = settings.arguments as ScheduledTourArguments?;
        return MaterialPageRoute(
          builder: (_) => ScheduledTourWidget(args: args),
          settings: settings,
        );
      case AppRoutes.yourTourView:
        return MaterialPageRoute(
          builder: (_) => YourTourView(),
          settings: settings,
        );
      case AppRoutes.addPropertyView:
        return MaterialPageRoute(
          builder: (_) => AddPropertyView(),
          settings: settings,
        );
      case AppRoutes.runningLateView:
        final args = settings.arguments as Tour;
        return MaterialPageRoute(
          builder: (_) => RunningLateView(tour: args),
          settings: settings,
        );
      // case AppRoutes.yourTourDetailsView:
      //   final args = settings.arguments as Appointment;
      //   return MaterialPageRoute(
      //     builder: (_) => YourTourDetailsView(appointment: args),
      //     settings: settings,
      //   );
      case AppRoutes.verificationOnboardView:
        return MaterialPageRoute(
          builder: (_) => VerificationOnboardView(),
          settings: settings,
        );
      case AppRoutes.idSelectionView:
        // return MaterialPageRoute(builder: (_) => BlocProvider(create: (context) => IdentityCubit(),child: IdSelectionView(),));
        return MaterialPageRoute(
          builder: (_) => IdSelectionView(),
          settings: settings,
        );
      case AppRoutes.idUploadView:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => IdUploadView(
                isMultipleUpload: args['isMultiple'],
                idName: args['idName'],
              ),
          settings: settings,
        );
      case AppRoutes.selfieOnboardView:
        return MaterialPageRoute(
          builder: (_) => SelfieOnboardView(),
          settings: settings,
        );
      // case AppRoutes.iDVerificationView:
      //   return MaterialPageRoute(
      //     builder: (_) => IDVerificationView(),
      //     settings: settings,
      //   );
      case AppRoutes.faceVerificationView:
        return MaterialPageRoute(
          builder: (_) => FaceVerificationView(),
          settings: settings,
        );
      case AppRoutes.youAreVerifiedView:
        return MaterialPageRoute(
          builder: (_) => YouAreVerifiedView(),
          settings: settings,
        );
      case AppRoutes.profileView:
        return MaterialPageRoute(
          builder: (_) => ProfileView(),
          settings: settings,
        );
      case AppRoutes.sourceOfIncomeView:
        final args = settings.arguments;
        final showStepIndicator = args is bool ? args : (args is Map ? args['showStepIndicator'] as bool? : null);
        final hideContinueButton = args is Map ? (args['hideContinueButton'] as bool? ?? false) : false;
        final startInForm = args is Map ? (args['startInForm'] as bool? ?? false) : false;
        return MaterialPageRoute(
          builder: (_) => SourceOfIncomeView(showStepIndicator: showStepIndicator, hideContinueButton: hideContinueButton, startInForm: startInForm),
          settings: settings,
        );
      case AppRoutes.AddtetantssourceOfIncomeView:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder:
              (_) => AddTetantSourceOfIncomeView(
                showStepIndicator: args is bool ? args : true,
                passedArgument: args is String ? args : null,
              ),
          settings: settings,
        );
      case AppRoutes.AddtetantssourceOfIncomeView2:
        final args = settings.arguments as bool?;
        return MaterialPageRoute(
          builder: (_) => AddTetantSourceOfIncomeView2(showStepIndicator: args),
          settings: settings,
        );
      case AppRoutes.AddtetantssourceOfIncomeView3:
        final args = settings.arguments;

        return MaterialPageRoute(
          builder:
              (_) => AddTetantSourceOfIncomeView3(
                passedArgument: args is String ? args : null,
                showStepIndicator: args is bool ? args : true,
              ),
          settings: settings,
        );
      case AppRoutes.sourceOfIncomeListView:
        return MaterialPageRoute(
          builder: (_) => SourceOfIncomeListView(),
          settings: settings,
        );
      case AppRoutes.referencesView:
        return MaterialPageRoute(
          builder: (_) => ReferencesView(),
          settings: settings,
        );
      case AppRoutes.sourceOfIncomeView2:
        final args = settings.arguments as bool?;
        return MaterialPageRoute(
          builder: (_) => SourceOfIncomeView2(showStepIndicator: args),
          settings: settings,
        );
      case AppRoutes.sourceOfIncomeView3:
        final args = settings.arguments as bool?;
        return MaterialPageRoute(
          builder: (_) => SourceOfIncomeView3(showStepIndicator: args),
          settings: settings,
        );
      case AppRoutes.emergencyContactView:
        return MaterialPageRoute(
          builder: (_) => EmergencyContactView(),
          settings: settings,
        );
      case AppRoutes.errorPageView:
        final args = settings.arguments as FlutterErrorDetails?;
        return MaterialPageRoute(
          builder: (_) => ErrorPageView(errorDetails: args),
          settings: settings,
        );
      case AppRoutes.bankDetailsView:
        return MaterialPageRoute(
          builder: (_) => BankDetailsView(),
          settings: settings,
        );
      case AppRoutes.introductoryVideoView:
        return MaterialPageRoute(
          builder: (_) => IntroductoryVideoView(),
          settings: settings,
        );
      case AppRoutes.videoRecordWidget:
        return MaterialPageRoute(
          builder: (_) => VideoRecordWidget(),
          settings: settings,
        );
      case AppRoutes.myStaysView:
        return MaterialPageRoute(
          builder: (_) => MyStaysView(),
          settings: settings,
        );
      case AppRoutes.myInvestmentsView:
        return MaterialPageRoute(
          builder: (_) => MyInvestmentsView(),
          settings: settings,
        );
      case AppRoutes.transactionView:
        return MaterialPageRoute(
          builder: (_) => TransactionView(),
          settings: settings,
        );
      case AppRoutes.myStaysDetailsView:
        return MaterialPageRoute(
          builder: (_) => MyStaysDetailsView(),
          settings: settings,
        );
      case AppRoutes.inviteTenantView:
        final shouldShow =
            settings.arguments as bool? ?? false; // default false
        return MaterialPageRoute(
          builder: (_) => InviteTenantView(shouldShowBottomSheet: shouldShow),
          settings: settings,
        );
      case AppRoutes.offerToLeaseView:
        final args = settings.arguments as Map<String, dynamic>? ?? {};

        return MaterialPageRoute(
          builder:
              (_) => OfferToLeaseView(
                directlyOpenOfferDetail:
                    args['directlyOpenOfferDetail'] as bool? ?? false,
                offerStatus:
                    args['offerStatus'] as String? ??
                    OfferStatus.counterOffer.getFormattedStatus(),
                documentId: args['documentId'] as String?,
                propertyId: args['propertyId'] as String?,
                documentType:
                    args['documentType'] as String? ?? "LEASE_AGREEMENT",
              ),
          settings: settings,
        );
      case AppRoutes.reserveRoleSelectionView:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => ReserveRoleSelectionView(
            reserveId: args['reserveId'] as String?,
          ),
          settings: settings,
        );
      case AppRoutes.agentDetailsView:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => AgentDetailsView(
                userRole: args['userRole'] as String? ?? 'tenant',
              ),
          settings: settings,
        );
      case AppRoutes.findYourAgentView:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => FindYourAgentView(
                userRole: args['userRole'] as String? ?? 'tenant',
              ),
          settings: settings,
        );
      case AppRoutes.representationStatusView:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder:
              (_) => RepresentationStatusView(
                userRole: args['userRole'] as String? ?? 'tenant',
                agentName: args['agentName'] as String? ?? '',
                agentCompany: args['agentCompany'] as String? ?? '',
                agentPhone: args['agentPhone'] as String?,
                agentImage: args['agentImage'] as String?,
              ),
          settings: settings,
        );
      case AppRoutes.propertyNotSupportedView:
        return MaterialPageRoute(
          builder: (_) => const PropertyNotSupportedView(),
          settings: settings,
        );
      case AppRoutes.offerMoveInSelectionView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder:
              (_) =>
                  OfferMoveInSelection(userRole: args?['userRole'] as String?),
          settings: settings,
        );
      case AppRoutes.offerRentSelectionView:
        return MaterialPageRoute(
          builder: (_) => const OfferRentSelection(),
          settings: settings,
        );
      case AppRoutes.offerInformationView:
        return OfferInformationView.route(buttonShow: false);
      case AppRoutes.termsAndConditionView:
        final args = settings.arguments as TermAndConditionArgs?;
        return MaterialPageRoute(
          builder: (_) => TermsAndConditionView(args: args),
          settings: settings,
        );
      case AppRoutes.tokenAmountView:
        return MaterialPageRoute(
          builder: (_) => TokenAmountView(),
          settings: settings,
        );
      case AppRoutes.addOccupantsView:
        return MaterialPageRoute(
          builder: (_) => AddOccupantsView(),
          settings: settings,
        );
      case AppRoutes.inviteOptionPage:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => InviteOptionPage(
            tenantStayId: args?['tenantStayId'] as String?,
          ),
          settings: settings,
        );
      case AppRoutes.addExistingView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddExistingView(
            tenantStayId: args?['tenantStayId'] as String?,
          ),
          settings: settings,
        );
      case AppRoutes.inviteOccupantInfoView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => InviteOccupantInfoView(
            tenantStayId: args?['tenantStayId'] as String?,
          ),
          settings: settings,
        );
      case AppRoutes.userInformationView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder:
              (_) => UserInformationView(
                userName: args?['userName'] ?? 'User',
                userImage: args?['userImage'],
                tenantId: args?['tenantId'],
              ),
          settings: settings,
        );
      case AppRoutes.contactsListView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ContactsListView(
            tenantStayId: args?['tenantStayId'] as String?,
          ),
          settings: settings,
        );
      case AppRoutes.occupantScanQrView:
        return MaterialPageRoute(
          builder: (_) => ScanQrView(),
          settings: settings,
        );
      case AppRoutes.sourceOfIncomeSelectionPage:
        return MaterialPageRoute(
          builder: (_) => SourceOfIncomeSelectionPage(sourceOfIncomeList: []),
          settings: settings,
        );
      case AppRoutes.findARoommateView:
        return MaterialPageRoute(
          builder: (_) => FindARoomate(),
          settings: settings,
        );
      case AppRoutes.roommateProfileView:
        return MaterialPageRoute(
          builder: (_) => RoommateProfilePage(),
          settings: settings,
        );
      case AppRoutes.RoommateEditProfilePage:
        return MaterialPageRoute(
          builder: (_) => RoommateEditProfilePage(),
          settings: settings,
        );
      case AppRoutes.roommateProfileSuccessView:
        return MaterialPageRoute(
          builder: (_) => RoommateProfile(),
          settings: settings,
        );
      case AppRoutes.roommateSourceOfIncomeView:
        return MaterialPageRoute(
          builder:
              (_) =>
                  RoommateSourceOfIncomePage(isEdit: false, showPopUp: false),
          settings: settings,
        );
      case AppRoutes.occupantsInformationView:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => OccupantsInformationPage(arguments: args),
          settings: settings,
        );
      case AppRoutes.occupantsDetailsView:
        return MaterialPageRoute(
          builder: (_) => OccupantsDetailsPage(),
          settings: settings,
        );
      case AppRoutes.uploadPictureView:
        return MaterialPageRoute(
          builder: (_) => UploadPicturePage(),
          settings: settings,
        );
      case AppRoutes.propertyPreferencesView:
        return MaterialPageRoute(
          builder: (context) => PropertyPreferencesPage(isEdit: false),
          settings: settings,
        );
      case AppRoutes.addPropertyPage:
        return MaterialPageRoute(
          builder: (_) => AddPropertyPage(),
          settings: settings,
        );
      case AppRoutes.whatKindOfPropertyPage:
        return MaterialPageRoute(
          builder: (_) => WhatKindOfPropertyPage(),
          settings: settings,
        );
      case AppRoutes.whatPartOfHousePage:
        return MaterialPageRoute(
          builder: (_) => WhatPartOfHousePage(),
          settings: settings,
        );
      case AppRoutes.pinYourPropertyPage:
        return MaterialPageRoute(
          builder: (_) => PinYourPropertyPage(),
          settings: settings,
        );
      case AppRoutes.essentialInfoPage:
        return MaterialPageRoute(
          builder: (_) => EssentialInfoPage(),
          settings: settings,
        );
      case AppRoutes.propertyAssessmentPage:
        return MaterialPageRoute(
          builder: (_) => PropertyAssessmentPage(),
          settings: settings,
        );
      case AppRoutes.propertyAssessmentPickADatePage:
        return MaterialPageRoute(
          builder: (_) => PropertyAssessmentPickADatePage(),
          settings: settings,
        );
      case AppRoutes.propertyAssessmentJustCheckPage:
        return MaterialPageRoute(
          builder: (_) => PropertyAssessmentJustCheckPage(),
          settings: settings,
        );
      case AppRoutes.propertyAssessmentOwnerBePresentPage:
        return MaterialPageRoute(
          builder: (_) => PropertyAssessmentOwnerBePresentPage(),
          settings: settings,
        );
      case AppRoutes.paymentPage:
        return MaterialPageRoute(
          builder: (_) => PaymentPage(),
          settings: settings,
        );
      case AppRoutes.termsAndConditionsPage:
        return MaterialPageRoute(
          builder: (_) => TermsAndConditionsPage(),
          settings: settings,
        );
      case AppRoutes.propertyStatusPage:
        return MaterialPageRoute(
          builder: (_) => PropertyStatusPage(),
          settings: settings,
        );
      case AppRoutes.propertyStatusDetailsPage:
        return MaterialPageRoute(
          builder: (_) => PropertyStatusDetailsPage(),
          settings: settings,
        );
      case AppRoutes.utilitiesInfoPage:
        return MaterialPageRoute(
          builder: (_) => UtilitiesInfoPage(),
          settings: settings,
        );
      case AppRoutes.utilityInfoNewPage:
        return MaterialPageRoute(
          builder: (_) => const UtilityInfoNewPage(),
          settings: settings,
        );
      case AppRoutes.addMoreDetailsPage:
        return MaterialPageRoute(
          builder: (_) => AddMoreDetailsPage(),
          settings: settings,
        );
      case AppRoutes.detailedInfoPage:
        final args = settings.arguments as Map<String, dynamic>?;
        final isEditMode = args?['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => DetailedInfoPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.includedFurniturePage:
        return MaterialPageRoute(
          builder: (_) => IncludedFurniturePage(),
          settings: settings,
        );
      case AppRoutes.kitchenDetailedInfoPage:
        final args = settings.arguments as Map<String, dynamic>?;
        final isEditMode = args?['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => KitchenDetailedInfoPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.kitchenAppliancesPage:
        return MaterialPageRoute(
          builder: (_) => KitchenAppliancesPage(),
          settings: settings,
        );
      case AppRoutes.kitchenFurniturePage:
        return MaterialPageRoute(
          builder: (_) => KitchenFurniturePage(),
          settings: settings,
        );
      case AppRoutes.bedroomPage:
        final args = settings.arguments as Map<String, dynamic>?;
        final isEditMode = args?['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => BedroomPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.bedroomFurniturePage:
        return MaterialPageRoute(
          builder: (_) => BedroomFurniturePage(),
          settings: settings,
        );
      case AppRoutes.bathroomPage:
        final args = settings.arguments as Map<String, dynamic>?;
        final isFromDenPage = args?['isFromDenPage'] as bool?;
        final isEditMode = args?['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder:
              (_) => BathroomPage(
                isFromDenPage: isFromDenPage,
                isEditMode: isEditMode,
              ),
          settings: settings,
        );
      case AppRoutes.enSuiteBathroomPage:
        final args = settings.arguments as Map<String, dynamic>?;
        final isEditMode = args?['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => EnSuiteBathroomPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.bathroomFurniturePage:
        return MaterialPageRoute(
          builder: (_) => BathroomFurniturePage(),
          settings: settings,
        );
      case AppRoutes.denPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => DenPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.denFurniturePage:
        return MaterialPageRoute(
          builder: (_) => DenFurniturePage(),
          settings: settings,
        );
      case AppRoutes.laundryPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => LaundryPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.laundryExtraAppliancesPage:
        return MaterialPageRoute(
          builder: (_) => LaundryExtraAppliancesPage(),
          settings: settings,
        );
      case AppRoutes.parkingPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => ParkingPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.outdoorAmenitiesPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => OutdoorAmenitiesPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.recreationalAmenitiesPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => RecreationalAmenitiesPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.selectYourTourSettingPage:
        return MaterialPageRoute(
          builder: (_) => SelectYourTourSettingPage(),
          settings: settings,
        );
      case AppRoutes.selectTourSchedulePage:
        return MaterialPageRoute(
          builder: (_) => SelectTourSchedulePage(),
          settings: settings,
        );
      case AppRoutes.keyAccessPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => KeyAccessPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.keysProvidedPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => KeysProvidedPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.uploadImageForKeysPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => UploadImageForKeysPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.lockboxPhotoPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => LockboxPhotoPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.setPricingPage:
        final bool isEditMode =
            (settings.arguments as Map<String, dynamic>?)?['isEditMode'] ??
            false;
        return MaterialPageRoute(
          builder: (_) => SetPricingPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.creditReportDetailPage:
        final args = settings.arguments;
        final argsMap = args is Map<String, dynamic> ? args : null;
        return MaterialPageRoute(
          builder: (_) => CreditReportDetailPage(
            htmlReportUrl: argsMap?['htmlReportUrl']?.toString(),
            reportUrl: argsMap?['reportUrl']?.toString(),
          ),
          settings: settings,
        );
      case AppRoutes.creditReportWidget:
        return MaterialPageRoute(
          builder:
              (_) => CreditReportWidget(
                arguments: settings.arguments as Map<String, dynamic>?,
              ),
          settings: settings,
        );
      case AppRoutes.paymentWidget:
        return MaterialPageRoute(
          builder:
              (_) => PaymentWidget(
                arguments: settings.arguments as Map<String, dynamic>?,
              ),
          settings: settings,
        );
      case AppRoutes.paymentSuccessWidget:
        return MaterialPageRoute(
          builder:
              (_) => PaymentSuccessWidget(
                arguments: settings.arguments as Map<String, dynamic>?,
              ),
          settings: settings,
        );
      case AppRoutes.progressPreviewPage:
        return MaterialPageRoute(
          builder: (_) => ProgressPreviewPage(),
          settings: settings,
        );
      case AppRoutes.selectImageOptionPage:
        return MaterialPageRoute(
          builder: (_) => SelectImageOptionPage(),
          settings: settings,
        );
      case AppRoutes.addPhotosPage:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final isEditMode = args['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => AddPhotosPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.addVideoPage:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final isEditMode = args['isEditMode'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => AddVideoPage(isEditMode: isEditMode),
          settings: settings,
        );
      case AppRoutes.propertyStepOne:
        return MaterialPageRoute(
          builder: (_) => PropertyStepOne(),
          settings: settings,
        );
      case AppRoutes.propertyStepTwo:
        return MaterialPageRoute(
          builder:
              (_) => PropertyStepTwo(
                arguments: settings.arguments as Map<String, dynamic>?,
              ),
        );
      case AppRoutes.addLocationView:
        final addLocationArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder:
              (_) => AddLocationView(
                isEditMode: addLocationArgs?['isEditMode'] == true,
              ),
          settings: settings,
        );
      case AppRoutes.tourDetailsView:
        final args = settings.arguments as Map<String, dynamic>;
        // Navigator.push(context, MaterialPageRoute(builder: (context) => TourDetailsView(tourId: tourData.id!,tourStatus: tourData.status,propertyId: tourData.propertyId,),));
        return MaterialPageRoute(
          builder:
              (_) => TourDetailsView(
                // latitude: args['latitude'] as double,
                // longitude: args['longitude'] as double,
                imagePath: args['imagePath'] as String?,
                propertyId: args['propertyId'] as String?,
                tourStatus: args['tourStatus'] as String?,
                tourId: args['id'] as String,
              ),
          settings: settings,
        );
      case AppRoutes.immigrationPage:
        return MaterialPageRoute(
          builder: (_) => ImmigrationPage(),
          settings: settings,
        );
      case AppRoutes.tenantsDetailsView:
        return MaterialPageRoute(
          builder: (_) => TenantsDetailsView(),
          settings: settings,
        );
      case AppRoutes.pendingPaymentPage:
        return MaterialPageRoute(
          builder: (_) => PendingPaymentPage(),
          settings: settings,
        );
      case AppRoutes.govtIdSelectionView:
        return MaterialPageRoute(
          builder: (_) => GovtIdSelectionView(),
          settings: settings,
        );
      case AppRoutes.utilityInfoNewPage:
        return MaterialPageRoute(
          builder: (_) => UtilityInfoNewPage(),
          settings: settings,
        );
      case AppRoutes.listingPropertyPage:
        return MaterialPageRoute(
          builder: (_) => ListingPropertyPage(),
          settings: settings,
        );
      case AppRoutes.settingsPage:
        return MaterialPageRoute(
          builder: (_) => SettingsPage(),
          settings: settings,
        );
      case AppRoutes.myQrCodeView:
        return MaterialPageRoute(
          builder: (_) => const MyQrCodeView(),
          settings: settings,
        );
      case AppRoutes.reportUserView:
        final args = settings.arguments as ReportUserArgs?;
        return MaterialPageRoute(
          builder:
              (_) => ReportUserView(
                userName: args?.userName ?? 'Andres H',
                agentId: args?.agentId,
              ),
          settings: settings,
        );
      case AppRoutes.notificationPage:
        return MaterialPageRoute(
          builder: (_) => NotificationPage(),
          settings: settings,
        );
      case AppRoutes.accountDetailPage:
        return MaterialPageRoute(
          builder: (_) => AccountDetailPage(),
          settings: settings,
        );
      case AppRoutes.accountDetailPage:
        return MaterialPageRoute(
          builder: (_) => NotificationPage(),
          settings: settings,
        );
      case AppRoutes.privacyPage:
        return MaterialPageRoute(
          builder: (_) => PrivacySecurityScreen(),
          settings: settings,
        );
      case AppRoutes.helpAndFeedbackPage:
        return MaterialPageRoute(
          builder: (_) => HelpFeedbackPage(),
          settings: settings,
        );
      case AppRoutes.mediaSettingsPage:
        return MaterialPageRoute(
          builder: (_) => MediaSettingPage(),
          settings: settings,
        );
      case AppRoutes.exportDataPage:
        return MaterialPageRoute(
          builder: (_) => ExportDataScreen(),
          settings: settings,
        );
      case AppRoutes.loginActivityPage:
        return MaterialPageRoute(
          builder: (_) => LoginActivityScreen(),
          settings: settings,
        );
      case AppRoutes.twoFAPage:
        return MaterialPageRoute(
          builder: (_) => TwoFAScreen(),
          settings: settings,
        );
      case AppRoutes.appLockDetailPage:
        return MaterialPageRoute(
          builder: (_) => AppLockSetupPage(),
          settings: settings,
        );
      case AppRoutes.userFeedbackPage:
        return MaterialPageRoute(
          builder: (_) => FeedbackWizardScreen(),
          settings: settings,
        );
      case AppRoutes.helpSectionHomePage:
        return MaterialPageRoute(
          builder: (_) => HelpSectionHomePage(),
          settings: settings,
        );
      case AppRoutes.phoneDetailPage:
        return MaterialPageRoute(
          builder: (_) => PhoneNumberScreen(),
          settings: settings,
        );
      // case AppRoutes.aboutRYPMPage:
      //   return MaterialPageRoute(
      //     builder: (_) => AboutRYPMPage(),
      //     settings: settings,
      //   );
      case AppRoutes.assessibilityPage:
        return MaterialPageRoute(
          builder: (_) => AccessibilityScreen(),
          settings: settings,
        );
      case AppRoutes.textSizePage:
        return MaterialPageRoute(
          builder: (_) => const TextSizeScreen(),
          settings: settings,
        );
      case AppRoutes.aboutPage:
        return MaterialPageRoute(
          builder: (_) => AboutScreen(),
          settings: settings,
        );
      case AppRoutes.privacyDetailPage:
        return MaterialPageRoute(
          builder:
              (_) => PrivacyCookiesScreen(
                sectionTitle: settings.arguments as String?,
              ),
          settings: settings,
        );
      case AppRoutes.termsDetailPage:
        return MaterialPageRoute(
          builder: (_) => TermsOfUseScreen(),
          settings: settings,
        );
      case AppRoutes.feedbackListPage:
        return MaterialPageRoute(
          builder: (_) => FeedbackListPage(),
          settings: settings,
        );
      case AppRoutes.helpCenterCategoryPage:
        return MaterialPageRoute(
          builder: (_) => HelpCenterCategoryPage(),
          settings: settings,
        );
      case AppRoutes.helpCenterDetailPage:
        return MaterialPageRoute(
          builder: (_) => HelpCenterDetailPage(),
          settings: settings,
        );
      case AppRoutes.supportRequestsPage:
        return MaterialPageRoute(
          builder: (_) => SupportRequestsScreen(),
          settings: settings,
        );
      case AppRoutes.walletPage:
        return MaterialPageRoute(
          builder: (_) => WalletPage(),
          settings: settings,
        );
      case AppRoutes.createContactScreen:
        return MaterialPageRoute(
          builder: (_) => CreateContactScreen(),
          settings: settings,
        );
      case AppRoutes.dialerScreen:
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => TwilioVoiceCubit()..initialize(),
                child: const DialerScreen(),
              ),
          settings: settings,
        );
      case AppRoutes.safetyToolsView:
        final safetyArgs =
            settings.arguments is Map ? settings.arguments as Map : const {};
        return MaterialPageRoute(
          builder:
              (_) => SafetyToolsView(
                tourId: safetyArgs['tourId'] as String?,
                agentId: safetyArgs['agentId'] as String?,
              ),
          settings: settings,
        );
      case AppRoutes.reportSafetyIssueView:
        final reportArgs =
            settings.arguments is Map ? settings.arguments as Map : const {};
        return MaterialPageRoute(
          builder:
              (_) => ReportSafetyIssueView(
                tourId: reportArgs['tourId'] as String?,
                agentId: reportArgs['agentId'] as String?,
              ),
          settings: settings,
        );
      case AppRoutes.inviteGuestView:
        final args = settings.arguments;
        final tourId =
            args is Map<String, dynamic> ? args['tourId'] as String? : null;
        return MaterialPageRoute(
          builder: (_) => InviteGuestView(tourId: tourId),
          settings: settings,
        );
      case AppRoutes.viewProfileAsUserView:
        return MaterialPageRoute(
          builder: (_) => const ViewProfileView(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(
                  child: Text(
                    'This screen is under development: ${settings.name}',
                  ),
                ),
              ),
          settings: settings,
        );
    }
  }
}
