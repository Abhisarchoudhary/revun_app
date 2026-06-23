import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_access_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_information_view.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_action_bottom_sheet.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_decline_confirmation_dialog.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/counter_notice_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/leave_notice_signing_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/move_outnote_screen.dart';
import 'package:revun/app_pages/my_stays/give_notice/notice_submitted_dialog.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_current_stay_screen.dart';
import 'package:revun/app_pages/my_stays/services/tenant_services_screen.dart';
import 'package:revun/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:revun/api/api_service/agent_services.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/leave_notice.dart';
import 'package:revun/models/my_stays/occupant.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/models/agent_search/agent_search_response.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:skeletonizer/skeletonizer.dart';

///Created by Lovepreet Singh on 29/04/26

class CurrentStayView extends StatefulWidget {
  final Offer offer;

  /// When true, the notice-submitted confirmation dialog is shown once this
  /// screen first appears (used when arriving from the give-notice flow).
  final bool showNoticeSubmittedDialog;
  final NoticeType? noticeType;
  final DateTime? terminationDate;

  const CurrentStayView(
    this.offer, {
    super.key,
    this.showNoticeSubmittedDialog = false,
    this.noticeType,
    this.terminationDate,
  });

  @override
  State<CurrentStayView> createState() => _CurrentStayViewState();

  static String name = "current_stay_view";

  static MaterialPageRoute route(
    offer, {
    bool showNoticeSubmittedDialog = false,
    NoticeType? noticeType,
    DateTime? terminationDate,
  }) {
    return MaterialPageRoute(
      builder: (context) => CurrentStayView(
        offer,
        showNoticeSubmittedDialog: showNoticeSubmittedDialog,
        noticeType: noticeType,
        terminationDate: terminationDate,
      ),
      settings: RouteSettings(name: CurrentStayView.name),
    );
  }
}

class _CurrentStayViewState extends State<CurrentStayView> {
  AgentItem? _agent;
  bool _isAgentLoading = false;

  List<Occupant> _occupants = [];
  bool _isOccupantsLoading = false;

  LeaveNotice? _leaveNotice;
  bool _isLeaveNoticeLoading = false;
  bool _isRespondingNotice = false;

  /// Live signer progress for the leave-notice document, fetched from
  /// `GET /my-stays/documents/{id}/all-signatures`. The reserve's embedded
  /// notice doesn't carry up-to-date signed counts, so the card's percentage
  /// is read from here instead.
  DocumentSignatures? _noticeSignatures;
  bool _isNoticeSignaturesLoading = false;
  bool _isSendingReminder = false;

  static const String _kNoticeDocumentType = 'LEAVE_NOTICE';

  /// Placeholder occupants shown (as shimmering bones) while the real data
  /// loads, so the tenants row keeps its shape under [Skeletonizer].
  static final List<Occupant> _kSkeletonOccupants = List.generate(
    4,
    (_) => const Occupant(firstName: 'Tenant', lastName: 'Name'),
  );

  /// Whether any of the screen's initial data is still loading. Drives the
  /// shimmer (skeleton) over the content below the property image.
  bool get _isLoading =>
      _isLeaveNoticeLoading || _isOccupantsLoading || _isAgentLoading;

  @override
  void initState() {
    super.initState();
    _fetchAgent();
    _fetchOccupants();
    _fetchReserve();
    _maybeShowNoticeSubmittedDialog();
  }

  void _maybeShowNoticeSubmittedDialog() {
    if (!widget.showNoticeSubmittedDialog ||
        widget.noticeType == null ||
        widget.terminationDate == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NoticeSubmittedDialog.show(
        context,
        noticeType: widget.noticeType!,
        terminationDate: widget.terminationDate!,
      );
    });
  }

  Future<void> _fetchAgent() async {
    final agentId = widget.offer.agentId;
    if (agentId == null || agentId.isEmpty) return;
    setState(() => _isAgentLoading = true);
    final agent = await AgentServices.getAgentByIdDirect(agentId);
    if (!mounted) return;
    setState(() {
      _agent = agent;
      _isAgentLoading = false;
    });
  }

  Future<void> _fetchOccupants() async {
    setState(() => _isOccupantsLoading = true);
    final occupants = await MyStaysService.getMyOccupants(
      tenantId: widget.offer.tenantId,
      tenantStayId: widget.offer.id,
      propertyId: widget.offer.propertyId,
    );
    if (!mounted) return;
    setState(() {
      _occupants = occupants;
      _isOccupantsLoading = false;
    });
  }

  /// Loads this stay's reservation from `GET /my-stays/reserves`. That single
  /// response embeds everything the screen needs — including the
  /// `leave_notices` list (with each notice's counter history) — so the leave
  /// notice is read from here rather than via a separate
  /// `GET /my-stays/leave-notices` call.
  Future<void> _fetchReserve() async {
    final tenantId = widget.offer.tenantId;
    final propertyId = widget.offer.propertyId;
    if (tenantId == null || tenantId.isEmpty) return;
    if (propertyId == null || propertyId.isEmpty) return;
    setState(() => _isLeaveNoticeLoading = true);
    final reserves = await MyStaysService.getReserves(
      tenantId: tenantId,
      propertyId: propertyId,
    );
    if (!mounted) return;
    final reserve = reserves.isNotEmpty ? reserves.first : null;
    // The embedded `leave_notices` list carries no status filter: the active
    // notice may be PENDING or COUNTERED, and we need the latter so the tenant
    // can respond to an owner's counter-notice.
    final notices = reserve?.leaveNotices ?? const [];
    setState(() {
      _leaveNotice = notices.isNotEmpty ? notices.first : null;
      _isLeaveNoticeLoading = false;
    });
    if (_hasActiveNotice) _fetchNoticeSignatures();
  }

  /// Resolve the leave-notice document and load its signer progress so the
  /// notice card shows the real signed percentage. Mirrors the resolution used
  /// by [LeaveNoticeSigningView]: prefer the stay's documents, fall back to the
  /// for-signing list.
  Future<void> _fetchNoticeSignatures() async {
    final stayId = widget.offer.id;
    final propertyId = widget.offer.propertyId;
    setState(() => _isNoticeSignaturesLoading = true);

    String? documentId;
    if (stayId != null && stayId.isNotEmpty) {
      final docs = await MyStaysService.getLeaseDocuments(
        stayId,
        documentType: _kNoticeDocumentType,
      );
      if (docs.isNotEmpty) documentId = docs.first.id;
    }
    if (documentId == null) {
      final pending = await MyStaysService.getDocumentsForSigning(
        propertyId: propertyId,
        documentType: _kNoticeDocumentType,
      );
      if (pending.isNotEmpty) documentId = pending.first.id;
    }

    final signatures = documentId == null
        ? null
        : await MyStaysService.getDocumentSignatures(documentId);

    if (!mounted) return;
    setState(() {
      _noticeSignatures = signatures;
      _isNoticeSignaturesLoading = false;
    });
  }

  /// Remind all parties to sign the leave notice via
  /// `POST /my-stays/documents/{documentId}/notify-signature`.
  Future<void> _sendNoticeReminder() async {
    final documentId = _noticeSignatures?.documentId;
    if (_isSendingReminder) return;
    if (documentId == null || documentId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No document is ready for reminders yet.')),
      );
      return;
    }

    setState(() => _isSendingReminder = true);
    final response = await MyStaysService.notifyPendingSigners(documentId);
    if (!mounted) return;
    setState(() => _isSendingReminder = false);

    final success = response != null &&
        (response['success'] == true || response['status'] == true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          response?['message']?.toString() ??
              (success
                  ? 'Reminder sent to all pending signers.'
                  : 'Failed to send reminder.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomBar = _bottomNavigationBar();
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: bottomBar == null ? 0 : 120.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Stack(
                      children: [
                        GestureDetector(
                          onTap: () {
                            _openPropertyPage();
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(0.r),
                            child:
                                widget.offer.property?.thumbnailImage == null
                                    ? Image.asset(
                                      ImagePath.propertyTempImage2,
                                      height: 320.h,
                                      width: double.infinity,
                                      fit: BoxFit.fill,
                                    )
                                    : AppCacheImage(
                                      url:
                                          widget
                                              .offer
                                              .property!
                                              .thumbnailImage!,
                                      height: 320.h,
                                      width: double.infinity,
                                      fit: BoxFit.fill,
                                    ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () {
                              _openPropertyPage();
                            },
                            child: ClipRRect(
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 7.1,
                                  sigmaY: 7.1,
                                ),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 10.h,
                                  ),
                                  width: getScreenWidth(),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3 11.99V14.5C3 17.8 3 19.45 4.025 20.475C5.05 21.5 6.7 21.5 10 21.5H14C17.3 21.5 18.95 21.5 19.975 20.475C21 19.45 21 17.8 21 14.5V11.99C21 10.308 21 9.468 20.644 8.74C20.288 8.012 19.624 7.496 18.298 6.464L16.298 4.909C14.233 3.303 13.2 2.5 12 2.5C10.8 2.5 9.767 3.303 7.702 4.909L5.702 6.464C4.375 7.496 3.712 8.012 3.356 8.74C3 9.468 3 10.308 3 11.99Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M14 15C14 14.4696 13.7893 13.9609 13.4142 13.5858C13.0391 13.2107 12.5304 13 12 13C11.4696 13 10.9609 13.2107 10.5858 13.5858C10.2107 13.9609 10 14.4696 10 15C10 15.5304 10.2107 16.0391 10.5858 16.4142C10.9609 16.7893 11.4696 17 12 17C12.5304 17 13.0391 16.7893 13.4142 16.4142C13.7893 16.0391 14 15.5304 14 15Z" stroke="white" stroke-width="1.5" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      4.horizontalSpace,
                                      Expanded(
                                        child: Text(
                                          widget.offer.property?.name ?? "",
                                          style: AppTextStyleSU.regular18(
                                            AppColors.textWhiteColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      8.verticalSpace,
                                      _statusBadge(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 16,
                          child: SafeArea(
                            child: GestureDetector(
                              onTap: () {
                                NavigationService.goBack;
                              },
                              child: ClipOval(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 6,
                                    sigmaY: 6,
                                  ),
                                  child: Container(
                                    height: 48,
                                    width: 48,
                                    alignment: Alignment.center,
                                    color: AppColors.primaryColor.withValues(
                                      alpha: 0.3,
                                    ),
                                    child: SvgPicture.string(
                                      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M24.6667 17.3333L18 23.9999L24.6667 30.6666" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 16,
                          child: SafeArea(
                            child: GestureDetector(
                              onTap: () => _showMenu(context),
                              child: ClipOval(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 6,
                                    sigmaY: 6,
                                  ),
                                  child: Container(
                                    height: 48,
                                    width: 48,
                                    alignment: Alignment.center,
                                    color: AppColors.primaryColor.withValues(
                                      alpha: 0.3,
                                    ),
                                    child: SvgPicture.string(
                                      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M24 25C24.5523 25 25 24.5523 25 24C25 23.4477 24.5523 23 24 23C23.4477 23 23 23.4477 23 24C23 24.5523 23.4477 25 24 25Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 18C24.5523 18 25 17.5523 25 17C25 16.4477 24.5523 16 24 16C23.4477 16 23 16.4477 23 17C23 17.5523 23.4477 18 24 18Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 32C24.5523 32 25 31.5523 25 31C25 30.4477 24.5523 30 24 30C23.4477 30 23 30.4477 23 31C23 31.5523 23.4477 32 24 32Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  32.verticalSpace,
                  Skeletonizer(
                    enabled: _isLoading,
                    child: Padding(
                    padding: EdgeInsets.only(left: 16.w, right: 16.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkResponse(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    OfferInformationView.route(
                                      buttonShow: false,
                                      status: widget.offer.status,
                                      propertyId: widget.offer.propertyId,
                                      tenantStayId: widget.offer.id,
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 112.h,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      16,
                                    ),
                                    border: Border.all(
                                      width: 1.5,
                                      color: AppColors.fieldBorderColor,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M34.5 24.0008V18.0008C34.5 13.7588 34.5 11.6363 33.1815 10.3193C31.8645 8.99927 29.742 8.99927 25.5 8.99927H19.5C15.258 8.99927 13.1355 8.99927 11.8185 10.3193C10.5 11.6363 10.5 13.7588 10.5 17.9993V29.9993C10.5 34.2443 10.5 36.3653 11.8185 37.6823C13.1355 39.0008 15.258 39.0008 19.5 39.0008H22.5" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M16.5029 28.5015H22.5029M16.5029 22.5015H28.5029M27.7529 9.00146H17.2529C17.2529 11.1225 17.2529 12.183 17.9129 12.8415C18.5699 13.5015 19.6304 13.5015 21.7529 13.5015H23.2529C25.3739 13.5015 26.4344 13.5015 27.0929 12.8415C27.7529 12.183 27.7529 11.1225 27.7529 9.00146ZM29.6084 38.481L27.0029 39.0015L27.5234 36.396C27.6284 35.8665 27.8894 35.382 28.2719 35.001L34.3694 28.902C34.4962 28.775 34.6468 28.6742 34.8125 28.6055C34.9783 28.5367 35.156 28.5014 35.3354 28.5014C35.5149 28.5014 35.6926 28.5367 35.8583 28.6055C36.0241 28.6742 36.1746 28.775 36.3014 28.902L37.1024 29.703C37.2294 29.8297 37.3302 29.9803 37.3989 30.1461C37.4676 30.3118 37.503 30.4895 37.503 30.669C37.503 30.8484 37.4676 31.0261 37.3989 31.1919C37.3302 31.3576 37.2294 31.5082 37.1024 31.635L31.0049 37.7325C30.6248 38.116 30.1383 38.3767 29.6084 38.481Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).currentStayLeaseInfo,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: InkResponse(
                                onTap:
                                    () => NavigationService.navigateTo(
                                      AppRoutes.transactionView,
                                    ),
                                child: Container(
                                  height: 112.h,
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      16,
                                    ),
                                    border: Border.all(
                                      width: 1.5,
                                      color: AppColors.fieldBorderColor,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32.25 37.7565C31.8018 37.9592 31.3193 38.0752 30.828 38.0985C29.2215 38.1795 26.9715 38.25 24 38.25C21.0285 38.25 18.7785 38.1788 17.172 38.0978C16.6807 38.0747 16.1982 37.9589 15.75 37.7565M35.625 33.6593C35.0511 34.0277 34.3907 34.2392 33.7095 34.2727C31.6185 34.3867 28.4332 34.4993 24 34.4993C19.5668 34.4993 16.3815 34.3867 14.2905 34.2727C13.6093 34.2392 12.9489 34.0277 12.375 33.6593M8.5485 27.1575C8.733 29.0287 10.242 30.3735 12.1208 30.4762C14.5365 30.609 18.4215 30.75 24 30.75C29.5785 30.75 33.4635 30.609 35.88 30.4762C37.758 30.3735 39.267 29.0287 39.4515 27.1575C39.6105 25.5457 39.75 23.2702 39.75 20.25C39.75 17.2298 39.6105 14.9542 39.4515 13.3425C39.267 11.4705 37.758 10.1265 35.8793 10.0237C33.4635 9.891 29.5785 9.75 24 9.75C18.4215 9.75 14.5365 9.891 12.12 10.0237C10.242 10.1265 8.733 11.4713 8.5485 13.3425C8.3895 14.955 8.25 17.2298 8.25 20.25C8.25 23.2702 8.3895 25.5457 8.5485 27.1575Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M27 16.8825C27 16.8825 25.8 15.9637 24 15.9637C22.5 15.9637 21 16.8825 21 18.1065C21 21.168 27 19.3313 27 22.3928C27 23.6168 25.5 24.5355 24 24.5355M24 24.5355C22.2 24.5355 21 23.6168 21 23.6168M24 24.5355V26.25M24 15.9645V14.25M33.75 20.25H33M15 20.25H14.25" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).currentStayTransactions,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: InkResponse(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaintenanceCurrentStayScreen.route(
                                      tenantId: widget.offer.tenantId,
                                      propertyId: widget.offer.propertyId,
                                      ownerId: widget.offer.ownerId,
                                      buildingId: widget.offer.buildingId,
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 112.h,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      16,
                                    ),
                                    border: Border.all(
                                      width: 1.5,
                                      color: AppColors.fieldBorderColor,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 15L21.75 21.75M15 15H10.5L9 10.5L10.5 9L15 10.5V15ZM34.8885 10.1115L30.9471 14.0529C30.353 14.647 30.056 14.944 29.9447 15.2865C29.8468 15.5877 29.8468 15.9123 29.9447 16.2135C30.056 16.556 30.353 16.853 30.9471 17.4471L31.3029 17.8029C31.897 18.397 32.194 18.694 32.5365 18.8053C32.8377 18.9032 33.1623 18.9032 33.4635 18.8053C33.806 18.694 34.103 18.397 34.6971 17.8029L38.3839 14.1161C38.781 15.0823 39 16.1406 39 17.25C39 21.8063 35.3063 25.5 30.75 25.5C30.2007 25.5 29.6639 25.4463 29.1446 25.3439C28.4154 25.2001 28.0508 25.1282 27.8298 25.1502C27.5948 25.1736 27.479 25.2089 27.2708 25.3203C27.0749 25.4251 26.8785 25.6215 26.4855 26.0145L15.75 36.75C14.5074 37.9926 12.4926 37.9926 11.25 36.75C10.0074 35.5073 10.0074 33.4926 11.25 32.25L21.9855 21.5145C22.3785 21.1215 22.5749 20.9251 22.6797 20.7292C22.7911 20.521 22.8264 20.4052 22.8498 20.1702C22.8718 19.9492 22.7999 19.5846 22.6561 18.8554C22.5537 18.3361 22.5 17.7993 22.5 17.25C22.5 12.6937 26.1937 9 30.75 9C32.2583 9 33.672 9.40473 34.8885 10.1115ZM24.0001 28.4999L32.25 36.7498C33.4926 37.9925 35.5073 37.9925 36.75 36.7498C37.9926 35.5072 37.9926 33.4925 36.75 32.2498L29.963 25.4629C29.4825 25.4175 29.0141 25.3308 28.5612 25.2065C27.9776 25.0463 27.3374 25.1626 26.9095 25.5905L24.0001 28.4999Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).currentStayMaintenance,
                                        style: AppTextStyleSU.regular13(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        32.verticalSpace,
                        _noticeCard(),
                        34.verticalSpace,
                        Row(
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        AppLocalizations.of(
                                          context,
                                        ).currentStayTenantsLabel,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  TextSpan(
                                    text: _isLoading
                                        ? " 3 Tenants"
                                        : "${_occupants.length} ${_occupants.length == 1 ? 'Tenant' : 'Tenants'}",
                                    style: AppTextStyleSU.regular16(
                                      AppColors.subTextColor,
                                    ).copyWith(fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).currentStayApiIntegrationPending,
                                    ),
                                  ),
                                );
                              },
                              child: SvgPicture.asset(
                                ImagePath.arrowRightIcon,
                                height: 12.h,
                                width: 12.w,
                              ),
                            ),
                          ],
                        ),
                        16.verticalSpace,
                        SizedBox(
                            height: 136.h,
                            child: ListView.separated(
                              shrinkWrap: true,
                              scrollDirection: Axis.horizontal,
                              itemCount: _isLoading
                                  ? _kSkeletonOccupants.length
                                  : _occupants.length,
                              separatorBuilder:
                                  (context, index) => 8.horizontalSpace,
                              itemBuilder: (context, index) {
                                final occupant = _isLoading
                                    ? _kSkeletonOccupants[index]
                                    : _occupants[index];
                                return InkWell(
                                  onTap: () {
                                    if (occupant.isPrimary) {
                                      NavigationService.navigateTo(
                                        AppRoutes.accountDetailsView,
                                        arguments: {"initialIndex": 0},
                                      );
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => TenantProfileScreen(
                                                profileName: occupant.displayName,
                                                documentId:
                                                    _noticeSignatures?.documentId,
                                                tenantId: occupant.id,
                                              ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Column(
                                    children: [
                                      Stack(
                                        alignment: AlignmentGeometry.xy(.8, .9),
                                        children: [
                                          Container(
                                            height: 108.h,
                                            width: 108.w,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(100.r),
                                              color: AppColors.fieldBorderColor,
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(100.r),
                                              child: occupant.profilePhoto != null &&
                                                      occupant.profilePhoto!.isNotEmpty
                                                  ? AppCacheImage(
                                                      url: occupant.profilePhoto!,
                                                      height: 108.h,
                                                      width: 108.w,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : Center(
                                                      child: Text(
                                                        (occupant.firstName?.isNotEmpty == true
                                                                ? occupant.firstName![0]
                                                                : '?')
                                                            .toUpperCase(),
                                                        style: AppTextStyleSU.semiBold24(
                                                          AppColors.subTextColor,
                                                        ),
                                                      ),
                                                    ),
                                            ),
                                          ),
                                          if (occupant.isVerified)
                                            SvgIcon(
                                              assetPath: ImagePath.blueVerifyTickIcon,
                                            ),
                                        ],
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        occupant.displayNameShort,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        32.verticalSpace,
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).currentStayPropertyManager,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                final agentId = _agent?.id;
                                if (agentId == null || agentId.isEmpty) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProfileScreen(
                                      userId: agentId,
                                      userName: _agent?.displayName,
                                    ),
                                  ),
                                );
                              },
                              child: Stack(
                                children: [
                                  Container(
                                    height: 120.h,
                                    width: 120.w,
                                    clipBehavior: Clip.antiAlias,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                    ),
                                    child: _agent?.hasPhoto == true
                                        ? AppCacheImage(
                                            url: _agent!.avatar!,
                                            height: 120.h,
                                            width: 120.w,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.asset(
                                            ImagePath.profileImage1,
                                            height: 120.h,
                                            width: 120.w,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                  if (_agent?.isVerified ?? false)
                                    Positioned(
                                      bottom: 10,
                                      right: 4,
                                      child: SvgIcon(
                                        assetPath: ImagePath.verifiedBlueIcon,
                                        height: 24.h,
                                        width: 24.w,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            16.horizontalSpace,
                            Text(
                              _isLoading
                                  ? "Monica Smith"
                                  : (_agent?.displayNameShort ?? "Monica S"),
                              style: AppTextStyleSU.semiBold20(
                                AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        32.verticalSpace,
                      ],
                    ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (bottomBar != null)
            Positioned(left: 0, right: 0, bottom: 0, child: bottomBar),
        ],
      ),
    );
  }

  _openPropertyPage() {
    NavigationService.navigateTo(
      AppRoutes.propertyDetailsView,
      arguments: {"id": widget.offer.propertyId, "showBottomBar": false},
    );
  }

  /// Whether an active leave notice exists for this stay. The whole notice UI
  /// (card, bottom bar, status badge) keys off the leave-notices API — the
  /// definitive signal that a notice was created — rather than the reserve
  /// status, which doesn't reliably flip on creation. Terminal notices
  /// (ACCEPTED / DECLINED) count as "no active notice".
  bool get _hasActiveNotice {
    final notice = _leaveNotice;
    if (notice == null) return false;
    final status = notice.status?.toUpperCase();
    return status != 'ACCEPTED' && status != 'DECLINED';
  }

  /// The owner has sent a counter-notice the tenant must respond to.
  bool get _hasOwnerCounter =>
      _hasActiveNotice && _leaveNotice?.latestOwnerCounter != null;

  /// A notice has been given and is awaiting signatures (no owner counter yet).
  bool get _isNoticeGiven => _hasActiveNotice && !_hasOwnerCounter;

  Widget? _bottomNavigationBar() {
    if (_hasOwnerCounter) {
      return _buildCounterResponseBar();
    } else if (_isNoticeGiven) {
      return _buildSendReminderBar();
    } else {
      return null;
    }
  }

  /// Bottom bar shown when the owner has sent a counter-notice. Lets the tenant
  /// accept the owner's date, or open the decline / counter-back sheet.
  Widget _buildCounterResponseBar() {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(8.r),
        topRight: Radius.circular(8.r),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 42.h),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _isRespondingNotice ? null : _onDeclineCounter,
                    child: Container(
                      height: 50.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.newPrimaryColor,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context).n11Decline,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: GestureDetector(
                    onTap: _isRespondingNotice ? null : _onAcceptCounter,
                    child: Container(
                      height: 50.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.newPrimaryColor,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: _isRespondingNotice
                          ? SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                            )
                          : Text(
                              AppLocalizations.of(context).n11Accept,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.textWhiteColor,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The stay id is the upsert key the leave-notice endpoint keys off.
  String? get _noticeStayId {
    final id = _leaveNotice?.tenantStayId ?? widget.offer.id;
    return (id == null || id.isEmpty) ? null : id;
  }

  /// Returns to the My Stays list so the reserve (and its status) is reloaded.
  /// The accept/decline/counter cards on this screen key off the reserve status,
  /// which only the backend changes — so the cleanest refresh is to pop back.
  void _popToStays() {
    Navigator.of(context).popUntil(
      (route) =>
          route.settings.name == AppRoutes.myStaysView || route.isFirst,
    );
  }

  Future<void> _onAcceptCounter() async {
    final stayId = _noticeStayId;
    if (stayId == null) return;
    setState(() => _isRespondingNotice = true);
    try {
      await MyStaysService.respondToLeaveNotice(
        tenantStayId: stayId,
        status: 'ACCEPTED',
      );
      if (mounted) _popToStays();
    } finally {
      if (mounted) setState(() => _isRespondingNotice = false);
    }
  }

  void _onDeclineCounter() {
    final stayId = _noticeStayId;
    if (stayId == null) return;
    OfferActionBottomSheet.showSheet(
      context,
      title: AppLocalizations.of(context).n11DeclineOrCounterTitle,
      subtitle: AppLocalizations.of(context).n11DeclineOrCounterSubtitle,
      declineTitle: AppLocalizations.of(context).n11DeclineNotice,
      declineSubtitle: AppLocalizations.of(context).n11DeclineNoticeSubtitle,
      counterTitle: AppLocalizations.of(context).n11CounterNotice,
      counterSubtitle: AppLocalizations.of(context).n11CounterNoticeSubtitle,
      declineTitleColor: AppColors.errorTextColor,
      onDecline: () async {
        final confirmed = await OfferDeclineConfirmationDialog.show(
          context,
          declineOfferFrom: DeclineOfferFrom.owner,
          title: AppLocalizations.of(context).n11DeclineNotice,
          description: AppLocalizations.of(context).n11DeclineNoticeDescription,
          positiveBtn: AppLocalizations.of(context).n11DeclineNotice,
        );
        if (confirmed != true) return;
        await MyStaysService.respondToLeaveNotice(
          tenantStayId: stayId,
          status: 'DECLINED',
        );
        if (mounted) _popToStays();
      },
      onCounter: () {
        final ownerDate = DateTime.tryParse(
              _leaveNotice?.latestOwnerCounter?.moveOutDate ?? '',
            ) ??
            DateTime.now().add(const Duration(days: 60));
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CounterNoticeView(
              tenantStayId: stayId,
              ownerTerminationDate: ownerDate,
              onComplete: (ctx) {
                Navigator.of(ctx).popUntil(
                  (route) =>
                      route.settings.name == AppRoutes.myStaysView ||
                      route.isFirst,
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSendReminderBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).currentStayClickPrefix,
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).currentStaySendReminder,
                    style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).currentStayRemindAllPartiesSuffix,
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            GestureDetector(
              onTap: _isSendingReminder ? null : _sendNoticeReminder,
              child: Container(
                height: 50.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.newPrimaryColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.string(
                      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                      height: 20.h,
                      width: 20.w,
                    ),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).currentStaySendReminderButton,
                      style: AppTextStyleSU.semiBold18(
                        AppColors.newPrimaryColor,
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

  Widget _statusBadge() {
    final isNoticeGiven = _hasActiveNotice;
    final borderColor =
        isNoticeGiven ? const Color(0xFFF59E0B) : const Color(0xFF176FEB);
    final textColor = Colors.white;
    final label =
        isNoticeGiven
            ? AppLocalizations.of(context).currentStayStatusNoticeGiven
            : AppLocalizations.of(context).currentStayStatusActive;

    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: 80),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: ShapeDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 1.50, color: borderColor),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.w700,
            height: 1.33,
            letterSpacing: 0.42,
          ),
        ),
      ),
    );
  }

  /// Open the leave-notice document signing / progress screen, then refresh
  /// the card's progress when it returns.
  Future<void> _openNoticeSigning() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LeaveNoticeSigningView(
          offer: widget.offer,
          formLabel: _leaveNotice?.noticeTypeLabel,
        ),
      ),
    );
    _fetchReserve();
  }

  Widget _noticeCard() {
    if (_isNoticeGiven) {
      return GestureDetector(
        onTap: _openNoticeSigning,
        child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).currentStayNoticeSigningProgress,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  Row(
                    children: [
                      SizedBox(
                        width: 40.w,
                        height: 40.h,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 40.w,
                              height: 40.h,
                              child: CircularProgressIndicator(
                                value: _isNoticeSignaturesLoading
                                    ? null
                                    : (_noticeSignatures?.signedRatio ??
                                        _leaveNotice?.signedRatio ??
                                        0),
                                strokeWidth: 3.5,
                                backgroundColor: AppColors.fieldBorderColor,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryText,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            if (!_isNoticeSignaturesLoading)
                              Text(
                                "${_noticeSignatures?.signedPercent ?? _leaveNotice?.signedPercent ?? 0}%",
                                style: AppTextStyleSU.semiBold10(
                                  AppColors.primaryText,
                                ),
                              ),
                          ],
                        ),
                      ),
                      10.horizontalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).currentStaySignaturesPending,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ),
                            ),
                            10.verticalSpace,
                            Text(
                              _leaveNotice?.noticeTypeLabel ?? 'Form',
                              style: AppTextStyleSU.regular14(
                                AppColors.newPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SvgPicture.string(
              '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M26.3672 60.4487C26.3672 60.4487 28.6451 49.0821 30.9138 49.0821C33.1826 49.0821 35.7787 60.4487 37.7338 60.4487C39.6888 60.4487 40.1662 55.9021 42.2804 55.9021C44.3946 55.9021 44.8447 60.4487 46.8271 60.4487C48.8094 60.4487 53.647 55.9021 53.647 55.9021M26.3672 17.4375H53.647M26.3672 27.4856H53.647M26.3672 37.7155H53.647" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M58.1852 5.89844H21.8121C18.0456 5.89844 14.9922 8.95184 14.9922 12.7184V67.278C14.9922 71.0446 18.0456 74.098 21.8121 74.098H58.1852C61.9518 74.098 65.0052 71.0446 65.0052 67.278V12.7184C65.0052 8.95184 61.9518 5.89844 58.1852 5.89844Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4"/>
</svg>''',
              width: 80.w,
              height: 80.h,
            ),
          ],
        ),
        ),
      );
    } else if (_hasOwnerCounter) {
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).currentStayCounterNoticeReceived,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  Row(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).currentStayNewTerminationDateByOwner,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ),
                            ),
                            10.verticalSpace,
                            Text(
                              _leaveNotice?.counterNoticeDateFormatted ?? '—',
                              style: AppTextStyleSU.regular14(
                                AppColors.newPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SvgPicture.string(
              '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 40C10 28.9433 18.9433 20 30 20L26.6667 26.6667M70 40C70 51.0567 61.0567 60 50 60L53.3333 53.3333M60 30H50C45.2867 30 42.93 30 41.4667 28.5333C40 27.0733 40 24.7167 40 20C40 15.2833 40 12.93 41.4667 11.4667C42.9267 10 45.2833 10 50 10H60C64.7133 10 67.07 10 68.5333 11.4667C70 12.9267 70 15.2833 70 20C70 24.7167 70 27.07 68.5333 28.5333C67.0733 30 64.7167 30 60 30ZM30 70H20C15.2867 70 12.93 70 11.4667 68.5333C10 67.0733 10 64.7167 10 60C10 55.2833 10 52.93 11.4667 51.4667C12.9267 50 15.2833 50 20 50H30C34.7133 50 37.07 50 38.5333 51.4667C40 52.93 40 55.2867 40 60C40 64.7133 40 67.07 38.5333 68.5333C37.0733 70 34.7167 70 30 70Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M55 20H55.03M25 60H25.03" stroke="#001D3D" stroke-opacity="0.3" stroke-width="6.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              width: 80.w,
              height: 80.h,
            ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  void _showMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: AppLocalizations.of(context).currentStayMenuBarrierLabel,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.2),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: 100, right: 16),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 230,
                padding: EdgeInsets.only(top: 6, bottom: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      title: AppLocalizations.of(context).currentStayMenuServices,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30654_138337)">
<path d="M14.9385 14.9382L18.8891 18.8889M16.9138 9.01232C16.9138 6.91678 16.0813 4.90707 14.5996 3.4253C13.1178 1.94353 11.1081 1.11108 9.01256 1.11108C6.91703 1.11108 4.90732 1.94353 3.42555 3.4253C1.94378 4.90707 1.11133 6.91678 1.11133 9.01232C1.11133 11.1079 1.94378 13.1176 3.42555 14.5993C4.90732 16.0811 6.91703 16.9136 9.01256 16.9136C11.1081 16.9136 13.1178 16.0811 14.5996 14.5993C16.0813 13.1176 16.9138 11.1079 16.9138 9.01232Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.38255 8.39464C9.38255 7.87072 9.17442 7.36826 8.80395 6.99779C8.43348 6.62732 7.93102 6.41919 7.4071 6.41919C6.88317 6.41919 6.38071 6.62732 6.01024 6.99779C5.63977 7.36826 5.43164 7.87072 5.43164 8.39464C5.43164 8.91857 5.63977 9.42103 6.01024 9.7915C6.38071 10.162 6.88317 10.3701 7.4071 10.3701C7.93102 10.3701 8.43348 10.162 8.80395 9.7915C9.17442 9.42103 9.38255 8.91857 9.38255 8.39464Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8.41451 6.6948C8.35219 6.25154 8.44226 5.80026 8.66996 5.41489C8.89766 5.02951 9.24949 4.7329 9.66781 4.57362C10.0861 4.41435 10.5461 4.40187 10.9725 4.53822C11.3988 4.67457 11.7662 4.95168 12.0145 5.32414C12.2628 5.6966 12.3772 6.14233 12.339 6.58831C12.3008 7.0343 12.1123 7.45409 11.8043 7.77893C11.4963 8.10376 11.0872 8.31438 10.6439 8.37627C10.2006 8.43816 9.74937 8.34766 9.36421 8.1196M10.3707 13.3333C10.3707 12.5474 10.0585 11.7937 9.50281 11.238C8.9471 10.6823 8.1934 10.3701 7.40752 10.3701C6.62163 10.3701 5.86794 10.6823 5.31223 11.238C4.75653 11.7937 4.44434 12.5474 4.44434 13.3333" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.3333 11.3577C13.3333 10.5718 13.0211 9.81813 12.4654 9.26243C11.9097 8.70672 11.156 8.39453 10.3701 8.39453" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30654_138337">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(context, TenantServicesScreen.route());
                      },
                    ),
                    _menuItem(
                      title:
                          AppLocalizations.of(context).currentStayMenuKeysAccess,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.83297 1.66675C4.91551 1.66647 4.02361 1.96901 3.29566 2.52742C2.56772 3.08583 2.04443 3.86889 1.80699 4.7551C1.56956 5.6413 1.63125 6.58109 1.98251 7.42865C2.33376 8.2762 2.95493 8.98413 3.74963 9.44258V14.8692C3.74963 15.5509 3.74963 15.8909 3.8763 16.1976C4.00297 16.5034 4.24463 16.7442 4.7263 17.2267L5.83297 18.3334L7.58963 16.5767C7.67047 16.4959 7.7113 16.4551 7.74463 16.4109C7.83293 16.2955 7.88952 16.1591 7.9088 16.0151C7.9163 15.9601 7.9163 15.9026 7.9163 15.7884C7.9163 15.6959 7.9163 15.6492 7.9113 15.6042C7.89832 15.4862 7.86025 15.3722 7.79963 15.2701C7.76687 15.2182 7.73126 15.1681 7.69297 15.1201L6.6663 13.7501L7.24963 12.9726C7.57963 12.5317 7.74547 12.3117 7.83047 12.0551C7.9163 11.7984 7.9163 11.5234 7.9163 10.9717V9.44258C8.711 8.98413 9.33218 8.2762 9.68343 7.42865C10.0347 6.58109 10.0964 5.6413 9.85894 4.7551C9.62151 3.86889 9.09822 3.08583 8.37027 2.52742C7.64233 1.96901 6.75043 1.66647 5.83297 1.66675Z" stroke="#001D3D" stroke-width="1.25" stroke-linejoin="round"/>
<path d="M5.83301 5.8335H5.84051" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10.833 11.6667H15.833C16.6097 11.6667 16.998 11.6667 17.3038 11.7934C17.5062 11.8772 17.69 12 17.8449 12.1549C17.9998 12.3097 18.1226 12.4936 18.2063 12.6959C18.333 13.0017 18.333 13.3901 18.333 14.1667C18.333 14.9434 18.333 15.3317 18.2063 15.6376C18.1226 15.8399 17.9998 16.0238 17.8449 16.1786C17.69 16.3335 17.5062 16.4563 17.3038 16.5401C16.998 16.6667 16.6097 16.6667 15.833 16.6667H10.833M12.4997 4.16675H15.833C16.6097 4.16675 16.998 4.16675 17.3038 4.29341C17.5062 4.37718 17.69 4.49999 17.8449 4.65485C17.9998 4.80971 18.1226 4.99357 18.2063 5.19591C18.333 5.50175 18.333 5.89008 18.333 6.66675C18.333 7.44341 18.333 7.83175 18.2063 8.13758C18.1226 8.33993 17.9998 8.52379 17.8449 8.67864C17.69 8.8335 17.5062 8.95632 17.3038 9.04008C16.998 9.16675 16.6097 9.16675 15.833 9.16675H12.4997" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
</svg>
''',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          KeysAccessView.route(
                            initialState: KeysAccessState.retrieved,
                          ),
                        );
                      },
                    ),
                    _menuItem(
                      title:
                          AppLocalizations.of(context).currentStayMenuLegalNotice,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.5 11.6667V8.33342C2.5 5.19091 2.5 3.61925 3.47667 2.64341C4.45333 1.66758 6.02417 1.66675 9.16667 1.66675H10.8333C13.9758 1.66675 15.5475 1.66675 16.5233 2.64341C17.4992 3.62008 17.5 5.19091 17.5 8.33342V11.6667C17.5 14.8092 17.5 16.3809 16.5233 17.3567C15.5467 18.3326 13.9758 18.3334 10.8333 18.3334H9.16667C6.02417 18.3334 4.4525 18.3334 3.47667 17.3567C2.50083 16.3801 2.5 14.8092 2.5 11.6667Z" stroke="#001D3D" stroke-width="1.25"/>
<path d="M9.44449 8.88917C10.3237 9.76833 11.482 10.6617 11.482 10.6617L13.0687 9.07417C13.0687 9.07417 12.1753 7.91583 11.297 7.03667C10.417 6.15833 9.25866 5.26417 9.25866 5.26417L7.67199 6.85167C7.67199 6.85167 8.56533 8.01 9.44449 8.88917ZM9.44449 8.88917L6.66699 11.6667M13.3337 8.80917L11.217 10.9258M9.52533 5L7.40866 7.11667" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.66699 15H13.3337" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
</svg>
''',
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    _menuItem(
                      title:
                          AppLocalizations.of(context).currentStayMenuGiveNotice,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.5 17.5016V12.5016C7.5 12.0596 7.6756 11.6357 7.98816 11.3231C8.30072 11.0106 8.72464 10.835 9.16667 10.835H10.8333C11.2754 10.835 11.6993 11.0106 12.0118 11.3231C12.3244 11.6357 12.5 12.0596 12.5 12.5016" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.8333 10H17.5L10 2.5L2.5 10H4.16667V15.8333C4.16667 16.2754 4.34226 16.6993 4.65482 17.0118C4.96738 17.3244 5.39131 17.5 5.83333 17.5H10.4167M13.3333 15.8333H18.3333M18.3333 15.8333L15.8333 13.3333M18.3333 15.8333L15.8333 18.3333" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MoveOutNoteScreen(offer: widget.offer),
                          ),
                        );
                      },
                    ),
                    _menuDivider(),
                    _menuItem(
                      title:
                          AppLocalizations.of(
                            context,
                          ).currentStayMenuHelpFeedback,
                      icon:
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.33366 9.58333L2.92949 9.68417C2.56893 9.77429 2.24883 9.98235 2.02008 10.2753C1.79133 10.5682 1.66705 10.9292 1.66699 11.3008V12.865C1.66705 13.2367 1.79133 13.5976 2.02008 13.8906C2.24883 14.1835 2.56893 14.3915 2.92949 14.4817L4.37949 14.8442C4.45317 14.8625 4.53006 14.8638 4.60433 14.848C4.6786 14.8323 4.7483 14.7998 4.80814 14.753C4.86797 14.7063 4.91638 14.6465 4.94968 14.5783C4.98298 14.51 5.0003 14.4351 5.00033 14.3592V9.80667C5.00033 9.73065 4.983 9.65562 4.94965 9.58731C4.9163 9.51899 4.86782 9.45918 4.80788 9.41242C4.74794 9.36566 4.67813 9.33318 4.60375 9.31745C4.52938 9.30173 4.45239 9.30317 4.37866 9.32167L3.33366 9.58333ZM3.33366 9.58333V9.16667C3.33366 7.39856 4.03604 5.70286 5.28628 4.45262C6.53652 3.20238 8.23222 2.5 10.0003 2.5C11.7684 2.5 13.4641 3.20238 14.7144 4.45262C15.9646 5.70286 16.667 7.39856 16.667 9.16667V9.58333M16.667 9.58333L17.0712 9.68417C17.4317 9.77429 17.7518 9.98235 17.9806 10.2753C18.2093 10.5682 18.3336 10.9292 18.3337 11.3008V12.865C18.3336 13.2367 18.2093 13.5976 17.9806 13.8906C17.7518 14.1835 17.4317 14.3915 17.0712 14.4817L16.667 14.5833M16.667 9.58333L15.6212 9.32167C15.5475 9.30332 15.4706 9.30199 15.3963 9.31778C15.322 9.33358 15.2523 9.36608 15.1925 9.41283C15.1327 9.45957 15.0843 9.51933 15.051 9.58757C15.0177 9.65581 15.0004 9.73074 15.0003 9.80667V14.3592C15.0004 14.4351 15.0177 14.51 15.051 14.5783C15.0843 14.6465 15.1327 14.7063 15.1925 14.753C15.2523 14.7998 15.322 14.8323 15.3963 14.848C15.4706 14.8638 15.5475 14.8625 15.6212 14.8442L16.667 14.5833M16.667 14.5833V15.4167C16.667 15.8587 16.4914 16.2826 16.1788 16.5952C15.8663 16.9077 15.4424 17.0833 15.0003 17.0833H12.5003M12.5003 17.0833C12.5003 16.7518 12.3686 16.4339 12.1342 16.1995C11.8998 15.965 11.5818 15.8333 11.2503 15.8333H8.75033C8.4188 15.8333 8.10086 15.965 7.86644 16.1995C7.63202 16.4339 7.50033 16.7518 7.50033 17.0833C7.50033 17.4149 7.63202 17.7328 7.86644 17.9672C8.10086 18.2016 8.4188 18.3333 8.75033 18.3333H11.2503C11.5818 18.3333 11.8998 18.2016 12.1342 17.9672C12.3686 17.7328 12.5003 17.4149 12.5003 17.0833Z" stroke="#001D3D" stroke-width="1.25"/>
</svg>
''',
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  Widget _menuItem({
    required String title,
    required String icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SvgPicture.string(icon, width: 20.w, height: 20.h),
            SizedBox(width: 8),
            Text(title, style: AppTextStyleSU.regular16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _menuDivider() {
    return Container(
      height: 3.h,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6)),
    );
  }
}
