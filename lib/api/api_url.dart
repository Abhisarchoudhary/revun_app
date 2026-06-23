class ApiUrl {
  const ApiUrl._();
  static String domain = 'https://api.revun.com';
  // static String imageBaseUrl = 'https://tenantportal.royalyorkpropertymanagement.ca/';
  static String midUrl = '/api/v2';

  static String get baseUrl => domain + midUrl;

  /// Voice API uses a different base path (NOT /api/v2)
  static String get voiceBaseUrl => '$domain/api/voice';

  // static createAPIUrl(String endPoint) => baseUrl + endPoint;

  /// -------------------------  Property -------------------------
  static String get propertiesUrl => '/properties2';
  static String get propertyOccupancyUrl => '/properties2/occupancy';
  static String get similarPropertiesUrl => '/properties2/similar';
  static String get propertyAttachmentsUploadBulkUrl => '/property-attachments/upload-bulk';

  /// -------------------------  Reels -------------------------
  static String get reelsUrl => '/reels';

  /// -------------------------  Likes -------------------------
  static String get addToLikedUrl => '/liked';
  static String get removeFromLikedUrl => '/liked';
  static String get getAllLikedUrl => '/liked';

  /// --------------------------- Rental preferences
  static String get rentalPreferencesUrl => '/properties/rental-preferences';

  /// --------------------------- Roommate preferences
  static String get roommatePreferencesUrl => '/roommates/preferences';

  /// --------------------------- Occupants
  /// 'http://localhost:3000/api/v2/roommates/occupants'
  static String get occupantsUrl => '/roommates/occupants';

  /// -------------------------  Wishlist -------------------------
  static String get wishlistUrl => '/wishlist';
  static String get moveWishlistUrl => '/wishlist/move';
  static String get comparePropertyUrl => '/compare';

  /// -------------------------  Wishlist -------------------------
  static String get accountInformation => '/account-information';

  /// -------------------------  Authentication -------------------------
  static var turnOnNotificationUrl = "/auth/toggle-notifications";
  static var sendOtpUrl = "/auth/send-otp";
  static var verifyOtpUrl = "/auth/verify-otp";
  static var signUpUrl = "/auth/complete-onboarding";
  static var createUserUrl = "/auth/signup";
  static var socialLoginUrl = "/auth/social-login";
  static var createPasswordUrl = "/auth/create-password";
  static var emailPasswordLoginUrl = "/auth/login/email-password";
  static var me = "/auth/me";
  static var profilePhotoUrl = "/auth/profile-photo";
  static var jobseekerResumeUrl = "/auth/jobseeker/resume";
  static var updateProfileUrl = "/auth/update-profile";
  static var magicLinkRequestUrl = "/auth/magic-link/request";
  static var magicLinkVerifyUrl = "/auth/magic-link/verify";

  /// Forgot password
  static String get forgotPasswordSendOtpUrl =>
      '/tenant-account/forgot-password/send-otp';
  static String get forgotPasswordVerifyOtpUrl =>
      '/tenant-account/forgot-password/verify-otp';
  static String get forgotPasswordResetUrl =>
      '/tenant-account/forgot-password/reset';

  /// -------------------------  Authentication -------------------------

  static var getAccountDetails = "/account-information";

  static String createTourUrl = "/tour-scheduling/scheduled";

  /// -------------------------  Tour and Task -------------------------
  static String getTourSlotsUrl(String propertyId) =>
      '/tour-scheduling/$propertyId/available-slots';
  static String get tourScheduleAvailableDaysUrl => '/tour-scheduling/available-days';
  static String get signDocumentUrl => '/properties2/sign-document';

  static String getUserDetailsUrl = '/tour-scheduling';
  static String fetchTourAndTaskList = '/tour-scheduling/scheduled';

  static String updateTour(String propertyId) =>
      '/tour-scheduling/scheduled/$propertyId';
  static String tourInvitesUrl(String tourId) =>
      '/tour-scheduling/scheduled/$tourId/invites';
  static var getIntroductoryDetails = "/account-information/";

  static var introductoryVideo = "/account-information/introductory-video";
  static var uploadDocuments = "/account-information/documents";
  static var taskScheduling = "/task-scheduling";
  static var agentRatingsUrl = "/agent-ratings";
  static String agentRatingsByAgentUrl(String agentId) =>
      "/agent-ratings/agent/$agentId";
  static var agentReportsUrl = "/agent-reports";

  /// -------------------------  Notification Settings -------------------------
  static String get notificationSettingsUrl => '/notification-settings';

  /// -------------------------  Push Notifications -------------------------
  static String get deviceTokenUrl => '/notifications/device-token';

  /// -------------------------  Media Settings -------------------------
  static String get mediaSettingsUrl => '/media-settings';

  /// -------------------------  Privacy & Security Settings -------------------------
  static String get privacySecuritySettingsUrl => '/privacy-security-settings';

  /// -------------------------  Session / Login Activity -------------------------
  static String get authSessionsUrl => '/auth/sessions';
  static String authSessionByIdUrl(String sessionId) => '/auth/sessions/$sessionId';
  static String get authLogoutUrl => '/auth/logout';

  /// -------------------------  Support Ticket (User) -------------------------
  static String get supportTicketUrl => '/support-ticket';
  static String supportTicketByIdUrl(String id) => '/support-ticket/$id';
  static String supportTicketCancelUrl(String id) => '/support-ticket/$id/cancel';
  static String supportTicketResolveUrl(String id) => '/support-ticket/$id/resolve';
  /// -------------------------  Chat -------------------------
  static String get chatToken => '/chat/token';
  static String get chatChannels => '/chat/channels';
  static String get chatChannelsOneToOne => '/chat/channels/one-to-one';
  static String get chatMyAgents => '/chat/my-agents';

  /// -------------------------  Tenant Account -------------------------
  static String get validatePasswordUrl => '/tenant-account/validate-password';
  static String get changeEmailSendOtpUrl =>
      '/tenant-account/change-email/send-otp';
  static String get changeEmailVerifyOtpUrl =>
      '/tenant-account/change-email/verify-otp';
  static String get emailHistoryUrl => '/tenant-account/email-history';

  /// Change registered phone number
  static String get changePhoneSendOtpUrl =>
      '/tenant-account/change-phone/send-otp';
  static String get changePhoneVerifyOtpUrl =>
      '/tenant-account/change-phone/verify-otp';

  /// Recovery phone
  static String get recoveryPhoneToggleUrl =>
      '/tenant-account/recovery-phone/toggle';
  static String get recoveryPhoneStatusUrl =>
      '/tenant-account/recovery-phone/status';
  static String get changeRecoveryPhoneSendOtpUrl =>
      '/tenant-account/change-recovery-phone/send-otp';
  static String get changeRecoveryPhoneVerifyOtpUrl =>
      '/tenant-account/change-recovery-phone/verify-otp';

  /// History
  static String get phoneHistoryUrl => '/tenant-account/phone-history';
  static String get recoveryPhoneHistoryUrl =>
      '/tenant-account/recovery-phone-history';

  /// Change password
  static String get changePasswordUrl => '/tenant-account/change-password';

  /// Export my data (date range + include profile, documents, etc.)
  static String get myDataExportUrl => '/tenants/my-data/export';

  /// -------------------------  Dispute Cases -------------------------
  static String get disputeCasesUrl => '/dispute-cases';
  static String disputeCaseByIdUrl(String id) => '/dispute-cases/$id';

  /// -------------------------  Public Tenants (for dispute "disputed against") -------------------------
  static String get publicTenantsUrl => '/auth/public/tenants';

  /// -------------------------  Tenants (search) -------------------------
  static String get tenantsUrl => '/tenants';

  /// -------------------------  SingleKey Screening -------------------------
  static String get screeningStartUrl => '/singlekey/screening/start';
  static String get screeningsListUrl => '/singlekey/screenings';
  static String screeningReportUrl(String screeningId) =>
      '/singlekey/screening/$screeningId/report-url';

  /// -------------------------  Persona Identity Verification -------------------------
  /// Starts a Persona inquiry on the backend and returns the [inquiry_id] +
  /// [session_token] used to launch the native Persona SDK.
  static String get personaStartUrl =>
      '/account-information/identity-verification/persona/start';

  /// -------------------------  My Stays / Reserve -------------------------
  static String get reserveUrl => '/my-stays/reserve';
  static String get updateReserveUrl => '/my-stays/reserves';
  static String get addOccupantUrl => '/my-stays/add-occupant';
  static String get inviteOccupantUrl => '/my-stays/invite-occupant';
  static String get respondOccupantUrl => '/my-stays/occupants/respond';
  static String get myOccupantsUrl => '/my-stays/my-occupants';
  static String deleteOccupantUrl(String occupantId) =>
      '/my-stays/occupants/$occupantId';

  /// List the current tenant's reservations / offers (My Stays → Offers tab).
  static String get reservesUrl => '/my-stays/reserves';

  /// -------------------------  My Stays / Document signing -------------------------
  /// List the documents the current user still needs to sign (home/inbox).
  static String get documentsForSigningUrl => '/my-stays/documents/for-signing';

  /// All signers (and their status) for a single document.
  static String documentAllSignaturesUrl(String documentId) =>
      '/my-stays/documents/$documentId/all-signatures';

  /// Submit the current user's signature for a document.
  static String get signMyStaysDocumentUrl => '/my-stays/documents/sign';

  /// The current user's own signature status for a single document.
  static String documentSignatureStatusUrl(String documentId) =>
      '/my-stays/documents/$documentId/signature-status';

  /// Remind all pending signers of a document to sign.
  static String documentNotifySignatureUrl(String documentId) =>
      '/my-stays/documents/$documentId/notify-signature';

  /// -------------------------  Users (agents search / listing) -------------------------
  static String get usersUrl => '/users';
  static String userByIdUrl(String userId) => '/users/$userId';

  /// -------------------------  Maintenance -------------------------
  static String get maintenanceRequestUrl => '/maintenance/request';
  static String get maintenanceRequestsUrl => '/maintenance/request';
  static String maintenanceRequestByIdUrl(String id) => '/maintenance/request/$id';
  static String maintenanceRequestAnalyzeUrl(String id) =>
      '/maintenance/request/$id/analyze';
  static String maintenanceRequestApproveUrl(String id) =>
      '/maintenance/request/$id/approve';
  static String maintenanceRequestRejectUrl(String id) =>
      '/maintenance/request/$id/reject';
  static String get maintenanceScheduleUrl => '/maintenance/schedule';
  static String get maintenanceRequestUploadUrl => '/maintenance/request/upload';

  /// -------------------------  Payments -------------------------
  static String get paymentsProcessUrl => '/payments/process';

  /// -------------------------  Leases -------------------------
  static String leaseByPropertyUrl(String propertyId) =>
      '/leases/property/$propertyId';

  /// -------------------------  My Stays / Documents -------------------------
  static String get myStaysDocumentsUrl => '/my-stays/documents';
  static String get myStaysDocumentUploadUrl => '/my-stays/documents/upload';

  /// -------------------------  My Stays / Details -------------------------
  static String get myStaysDetailsUrl => '/my-stays/details';

  /// -------------------------  My Stays / Leave Notices -------------------------
  static String get leaveNoticesUrl => '/my-stays/leave-notices';

  /// -------------------------  My Stays / Owner reserves -------------------------
  /// Combined owner-side stays feed (key_access, early_access_requests,
  /// key_work_orders, leave_notices, documents nested per stay).
  static String get ownerReservesUrl => '/my-stays/owner-reserves';

  /// -------------------------  My Investment (owner) -------------------------
  /// Owner investment summary (counts, occupancy %, leads analytics).
  /// `GET /my-investment/summary?owner_id=<id>[&property_type=<type>]`
  static String get investmentSummaryUrl => '/my-investment/summary';

  /// -------------------------  Keys & Lockbox -------------------------
  /// Owner key/lockbox media upload (multipart): `file`, `property_id`,
  /// `key_type`, optional `media_type`.
  static String get keysUploadPhotoUrl => '/properties2/keys/upload-photo';

  /// Tenant key access read (`?tenant_stay_id=<id>`) + upsert (POST).
  static String get keyAccessUrl => '/my-stays/key-access';

  /// Tenant keys early-access request (POST).
  static String get earlyAccessUrl => '/my-stays/key-access/early-access';

  /// Owner approve/decline an early-access request.
  static String earlyAccessRespondUrl(String requestId) =>
      '/my-stays/key-access/early-access/$requestId/respond';

  /// Key work orders — order extra keys / report issue (POST).
  static String get keyWorkOrdersUrl => '/my-stays/key-work-orders';

  /// Update a single key work order (status timeline + rating) via PATCH.
  static String keyWorkOrderByIdUrl(String workOrderId) =>
      '/my-stays/key-work-orders/$workOrderId';
}
