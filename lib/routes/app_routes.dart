part of './app_pages.dart';

abstract class AppRoutes {
  static const initialRoute = splash;

  // static const initialRoute = bottomNavigationBarView;

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const chooseUserType = '/choose_user_type';
  static const loginView = '/login_view';
  static const chooseLanguageView = '/choose_language_view';
  static const signUpEmail = '/sign_up_email';
  static const loginWithEmailView = '/login_with_email_view';
  static const createPasswardView = '/create_password_view';
  static const turnOnNotifications = '/turn_on_notifications';
  static const otpView = '/otp_view';
  static const checkYourEmail = '/check_your_email_view';
  static const forgotPasswordEmailView = '/forgot_password_email_view';
  static const forgotPasswordOtpView = '/forgot_password_otp_view';
  static const forgotPasswordNewPasswordView =
      '/forgot_password_new_password_view';
  static const signUpView = '/signup_view';
  static const signUpWithResume = '/sign_up_with_resume';
  static const propertiesView = '/properties_view';
  static const propertiesMapView = '/properties_map_view';
  static const bottomNavigationBarView = '/bottom_navigation_bar_view';
  static const propertyDetailsView = '/property_details_view';
  static const callHistoryView = '/call_history_view';
  static const eventHistoryView = '/event_history_view';
  static const transactionsHistoryView = '/transactions_history_view';
  static const documentsMediaView = '/documents_media_view';
  static const rentalPreferencesView = '/rental_preferences_view';
  static const photosAndVideosView = '/photos_and_videos_view';
  static const propertyGoogleMapView = '/property_google_map_view';
  static const myPropertyMapView = '/my_property_map_view';
  static const photoDetailsView = '/photos_details_view';
  static const wishlistView = '/wishlist_view';
  static const wishlistListView = '/wishlist_list_view';
  static const propertyComparisonPage = '/property_comparison_page';
  static const scheduleTourView = '/schedule_tour_view';
  static const tenants = '/tenants';
  static const addEventView = '/add_event_view';
  static const personalInformationView = '/personal_information_view';
  static const personalInformationView2 = '/personal_information_view2';
  static const accountDetailsView = '/account_details_view';
  static const documentsView = '/documents_view';
  static const cameraView = '/camera_view';
  static const currentResidenceView1 = '/current_residence_view1';
  static const currentResidenceView2 = '/current_residence_view2';
  static const currentResidenceView3 = '/current_residence_view3';
  static const currentResidenceSummary = '/current_residence_summary';
  static const vehiclesView = '/vehicles_view';
  static const vehiclesViewList = '/vehicles_view_list';
  static const petsView = '/pets_view';
  static const petsViewList = '/pets_view_list';
  static const petsPhotoView = '/pets_photo_view';
  static const scheduledTourWidgetView = '/scheduled_tour_widget_view';
  static const yourTourView = '/your_tour_view';
  static const addPropertyView = '/add_property_view';
  static const runningLateView = '/running_late_view';

  // static const yourTourDetailsView = '/your_tour_details_view';
  static const verificationOnboardView = '/verification_onboard_view';
  static const idSelectionView = '/id_selection_view';
  static const idUploadView = '/id_upload_view';
  static const selfieOnboardView = '/selfie_onboard_view';

  // static const iDVerificationView = '/id_verification_view';
  static const faceVerificationView = '/face_verification_view';
  static const youAreVerifiedView = '/you_are_verified_view';
  static const profileView = '/profile_view';
  static const myQrCodeView = '/my_qr_code_view';
  static const reportUserView = '/report_user_view';
  static const sourceOfIncomeView = '/source_of_income_view';

  static const sourceOfIncomeView2 = '/source_of_income_view2';
  static const sourceOfIncomeView3 = '/source_of_income_view3';
  static const AddtetantssourceOfIncomeView =
      '/Addtetants_source_of_income_view';
  static const AddtetantssourceOfIncomeView2 =
      '/Addtetants_source_of_income_view2';
  static const AddtetantssourceOfIncomeView3 =
      '/Addtetants_source_of_income_view3';
  static const sourceOfIncomeListView = '/source_of_income_Listview';
  static const referencesView = '/references_view';
  static const emergencyContactView = '/emergency_contact_view';
  static const bankDetailsView = '/bank_details_view';
  static const introductoryVideoView = '/introductory_video_view';
  static const videoRecordWidget = '/video_record_widget';
  static const errorPageView = '/error_page_view';
  static const myStaysView = '/my_stays_view';
  static const myInvestmentsView = '/my_investments_view';
  static const transactionView = '/transaction';

  static const myStaysDetailsView = '/my_stays_details_view';
  static const inviteTenantView = '/invite_tenant_view';
  static const offerMoveInSelectionView = '/offer_movein_selection';
  static const offerRentSelectionView = '/offer_rent_selection';
  static const payStubsPreviewPageView = '/pay_stubs_preview_page_view';
  static const vehiclePreviewPageView = '/vehicle_preview_page_view';
  static const incomeVerificationPreviewPageView =
      '/income_verification_preview_page_view';
  static const offerToLeaseView = '/offer_to_lease_view';
  static const offerInformationView = '/offer_information_view';
  static const termsAndConditionView = '/terms_and_condition_view';
  static const tokenAmountView = '/token_amount_view';
  static const addOccupantsView = '/add_occupants_view';
  static const inviteOptionPage = '/invite_option_page';
  static const addExistingView = '/add_existing_view';
  static const inviteOccupantInfoView = '/invite_occupant_info_view';
  static const userInformationView = '/user_information_view';
  static const contactsListView = '/contacts_list_view';
  static const occupantScanQrView = '/occupant_scan_qr_view';
  static const sourceOfIncomeSelectionPage = '/source_of_income_selection_page';
  static const findARoommateView = '/find_a_roommate_view';
  static const roommateProfileView = '/roommate_profile_view';
  static const RoommateEditProfilePage = '/roommate_edit_profile_page';
  static const roommateProfileSuccessView = '/roommate_profile_success_view';
  static const roommateSourceOfIncomeView = '/roommate_source_of_income_view';
  static const occupantsDetailsView = '/occupants_details_view';
  static const occupantsInformationView = '/occupants_information_view';
  static const uploadPictureView = '/upload_picture_view';
  static const propertyPreferencesView = '/property_preferences_view';
  static const bankStatementsPreviewPageView =
      '/bank_statements_preview_page_view';
  static const consultationView = '/consultation_view';
  static const meetYourWayView = '/meet_your_way_view';
  static const whereShouldWeMeetView = '/where_should_we_meet_view';
  static const pickLocationView = '/pick_location_view';
  static const pickDateView = '/pick_date_view';
  static const almostDoneView = '/almost_done_view';
  static const tourView = '/tour_view';
  static const addPropertyPage = '/add_property_page';
  static const whatKindOfPropertyPage = '/what_kind_of_property_page';
  static const whatPartOfHousePage = '/what_part_of_house_page';
  static const pinYourPropertyPage = '/pin_your_property_page';
  static const essentialInfoPage = '/essential_info_page';
  static const propertyAssessmentPage = '/property_assessment_page';
  static const propertyAssessmentPickADatePage =
      '/property_assessment_pick_a_date_page';
  static const propertyAssessmentJustCheckPage =
      '/property_assessment_just_check_page';
  static const propertyAssessmentOwnerBePresentPage =
      '/property_assessment_owner_be_present_page';
  static const paymentPage = '/payment_page';
  static const propertyStatusPage = '/property_status_page';
  static const propertyStatusDetailsPage = '/property_status_details_page';
  static const utilitiesInfoPage = '/utilities_info_page';
  static const addMoreDetailsPage = '/add_more_details_page';
  static const detailedInfoPage = '/detailed_info_page';
  static const includedFurniturePage = '/included_furniture_page';
  static const kitchenDetailedInfoPage = '/kitchen_detailed_info_page';
  static const kitchenAppliancesPage = '/kitchen_appliances_page';
  static const kitchenFurniturePage = '/kitchen_furniture_page';
  static const bedroomPage = '/bedroom_page';
  static const bedroomFurniturePage = '/bedroom_furniture_page';
  static const bathroomPage = '/bathroom_page';
  static const enSuiteBathroomPage = '/en_suite_bathroom_page';
  static const bathroomFurniturePage = '/bathroom_furniture_page';
  static const denPage = '/den_page';
  static const denFurniturePage = '/den_furniture_page';
  static const laundryPage = '/laundry_page';
  static const laundryExtraAppliancesPage = '/laundry_extra_appliances_page';
  static const parkingPage = '/parking_page';
  static const outdoorAmenitiesPage = '/outdoor_amenities_page';
  static const recreationalAmenitiesPage = '/recreational_amenities_page';
  static const selectYourTourSettingPage = '/select_your_tour_setting_page';
  static const selectTourSchedulePage = '/select_tour_schedule_page';
  static const keyAccessPage = '/key_access_page';
  static const keysProvidedPage = '/keys_provided_page';
  static const uploadImageForKeysPage = '/upload_image_for_keys_page';
  static const lockboxPhotoPage = '/lockbox_photo_page';
  static const setPricingPage = '/set_pricing_page';
  static const taskView = '/task_view';
  static const creditReportWidget = '/credit_report_widget';
  static const creditReportDetailPage = '/credit_report_detail_page';
  static const paymentWidget = '/payment_widget';
  static const paymentSuccessWidget = '/payment_success_widget';
  static const progressPreviewPage = '/progress_preview_page';
  static const selectImageOptionPage = '/select_image_option_page';
  static const addPhotosPage = '/add_photos_page';
  static const pendingPaymentPage = '/pending_payment_page';
  static const addVideoPage = '/add_video_page';
  static const allPhotosPage = '/all_photos_page';
  static const exploreMapView = '/explore_map_view';
  static const propertyStepOne = '/property_step_one';
  static const propertyStepTwo = '/property_step_two';
  static const addLocationView = '/add_location_view';

  static const govtIdSelectionView = '/govt_id_selection_view';
  static const tourDetailsView = '/tour_details_view';
  static const immigrationPage = '/immigration_page';
  static const tenantsDetailsView = '/tenants_details_view';
  static const termsAndConditionsPage = '/terms_and_conditions_page';
  static const utilityInfoNewPage = '/utility_info_new_page';
  static const listingPropertyPage = '/listing_property_page';
  static const settingsPage = '/settings_page';
  static const notificationPage = '/notification_page';
  static const accountDetailPage = '/accountDetail_page';
  static const privacyPage = '/privacy_page';
  static const helpAndFeedbackPage = '/helpAndFeedbackPage';
  static const mediaSettingsPage = '/mediaSettingsPage';
  static const exportDataPage = '/exportDataPage';
  static const loginActivityPage = '/loginActivityPage';
  static const twoFAPage = '/twoFAScreen';
  static const appLockDetailPage = '/appLockDetailPage';
  static const userFeedbackPage = '/userFeedbackPage';
  static const helpSectionHomePage = '/helpSectionHomePage';
  static const phoneDetailPage = '/phoneDetailPage';
  static const aboutRYPMPage = '/aboutRYPMPage';
  static const assessibilityPage = '/assessibilityPage';
  static const textSizePage = '/textSizePage';
  static const aboutPage = '/aboutPage';
  static const privacyDetailPage = '/privacyDetailPage';
  static const termsDetailPage = '/termsDetailPage';
  static const feedbackListPage = '/feedbackListPage';
  static const helpCenterCategoryPage = '/helpCenterCategoryPage';
  static const helpFeedbackPage = '/helpFeedbackPage';
  static const helpCenterDetailPage = '/helpCenterDetailPage';
  static const supportRequestsPage = '/supportRequestsPage';
  static const walletPage = '/wallet_page';
  static const createContactScreen = '/createContactScreen';
  static const dialerScreen = '/dialerScreen';

  // Invite to Tour
  static const inviteGuestView = '/invite_guest_view';

  // Safety
  static const safetyToolsView = '/safety_tools_view';
  static const reportSafetyIssueView = '/report_safety_issue_view';

  static const viewProfileAsUserView = '/view_profile_as_user_view';
  static const accountDetailFlow = '/account_detail_flow';

  // Sign up with Resume flow
  static const resumeEmailVerification = '/resume_email_verification';
  static const resumeEmailOtp = '/resume_email_otp';
  static const resumePhoneVerification = '/resume_phone_verification';
  static const resumePhoneOtp = '/resume_phone_otp';
  static const resumeCreatePassword = '/resume_create_password';
  static const resumePersonalDetails = '/resume_personal_details';
  static const resumePersonalInfo = '/resume_personal_info';
  static const resumeCurrentResidence = '/resume_current_residence';
  static const resumeEmploymentHistory = '/resume_employment_history';
  static const resumeEmployerDetails = '/resume_employer_details';
  static const resumeEducationHistory = '/resume_education_history';
  static const resumeReferences = '/resume_references';
  static const resumeVehicles = '/resume_vehicles';
  static const resumeJobBoard = '/resume_job_board';
  static const manualEmailSignup = '/manual_email_signup';
  static const manualPersonalDetails = '/manual_personal_details';

  // Offer flow - Reserve
  static const reserveRoleSelectionView = '/reserve_role_selection_view';
  static const agentDetailsView = '/agent_details_view';
  static const findYourAgentView = '/find_your_agent_view';
  static const representationStatusView = '/representation_status_view';
  static const propertyNotSupportedView = '/property_not_supported_view';
}
