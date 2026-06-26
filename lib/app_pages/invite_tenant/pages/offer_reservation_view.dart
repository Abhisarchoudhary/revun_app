import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:revun/app_pages/my_stays/services/tenant_services_screen.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/agent_services.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/occupant_respond_request.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/models/my_stays/occupant.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_access_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/lease_agreements_detail_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_information_view.dart';
import 'package:revun/app_pages/my_investments/services/services_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/invite_tenant_view.dart';
import 'package:revun/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/models/agent_search/agent_search_response.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart' as tt;
import 'package:revun/routes/app_pages.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class OfferReservationView extends StatefulWidget {
  final String tenantId;
  final String propertyId;

  const OfferReservationView({
    required this.tenantId,
    required this.propertyId,
    super.key,
  });

  static final String name = "OfferReservationView";

  static route(String tenantId, String propertyId) => MaterialPageRoute(
    builder: (context) => OfferReservationView(
      tenantId: tenantId,
      propertyId: propertyId,
    ),
    settings: RouteSettings(name: OfferReservationView.name),
  );

  @override
  State<OfferReservationView> createState() => _OfferReservationViewState();
}

class _OfferReservationViewState extends State<OfferReservationView> {
  bool isSigned = false;

  Reserve? _reserve;
  bool _isReservesLoading = false;

  Offer? get _offer => _reserve?.toOffer();

  Offer get _displayOffer => _offer ?? _kSkeletonOffer;

  static final _kSkeletonOffer = Offer(
    status: 'Pending',
    offerAmount: 2500,
    propertyId: '',
    expiresIn: '',
    property: tt.Property(
      name: '422 Cherry Street, Toronto, ON M5A 4T3',
      address: '422 Cherry Street, Toronto, ON M5A 4T3',
      bedrooms: '3',
      bathrooms: 2,
      isTaskScheduled: false,
    ),
  );

  List<Occupant> _occupants = [];
  bool _isOccupantsLoading = false;
  Occupant? _pendingInvite;
  bool _isResponding = false;

  DocumentSignatures? _signatures;
  bool _isSendingReminder = false;

  AgentItem? _agent;
  bool _isAgentLoading = false;

  String? get _resolvedAgentId => _agent?.id;

  @override
  void initState() {
    super.initState();
    _fetchReserve();
    _fetchSignatures();
  }

  Future<void> _fetchSignatures() async {
    final propertyId = widget.propertyId;
    if (propertyId.isEmpty) return;
    final docs = await MyStaysService.getDocumentsForSigning(
      propertyId: propertyId,
    );
    if (docs.isEmpty || docs.first.id == null) return;
    final sigs = await MyStaysService.getDocumentSignatures(docs.first.id!);
    if (!mounted) return;
    setState(() => _signatures = sigs);
  }

  /// Remind all parties to sign the lease agreement via
  /// `POST /my-stays/documents/{documentId}/notify-signature`.
  Future<void> _sendReminder() async {
    final documentId = _signatures?.documentId;
    if (_isSendingReminder) return;
    if (documentId == null || documentId.isEmpty) {
      ShowAppMessage.showToast(
        "No document is ready for reminders yet.",
        type: ToastType.error,
      );
      return;
    }

    setState(() => _isSendingReminder = true);
    final response = await MyStaysService.notifyPendingSigners(documentId);
    if (!mounted) return;
    setState(() => _isSendingReminder = false);

    final success = response != null &&
        (response['success'] == true || response['status'] == true);
    ShowAppMessage.showToast(
      response?['message']?.toString() ??
          (success
              ? "Reminder sent to all pending signers."
              : "Failed to send reminder."),
      type: success ? ToastType.success : ToastType.error,
    );
  }

  Future<void> _fetchReserve() async {
    final tenantId = widget.tenantId.isNotEmpty
        ? widget.tenantId
        : context.read<AuthCubit>().state.userData?.id ?? '';
    if (tenantId.isEmpty) {
      _fetchOccupants();
      return;
    }
    setState(() => _isReservesLoading = true);
    final reserves = await MyStaysService.getReserves(
      tenantId: tenantId,
      propertyId: widget.propertyId,
    );
    if (!mounted) return;
    setState(() {
      _reserve = reserves.isNotEmpty ? reserves.first : null;
      _isReservesLoading = false;
    });
    _fetchAgent();
    // Fetched after the reserve so the call can be scoped to this stay.
    _fetchOccupants();
  }

  Future<void> _fetchOccupants() async {
    setState(() => _isOccupantsLoading = true);
    final tenantId = widget.tenantId.isNotEmpty
        ? widget.tenantId
        : context.read<AuthCubit>().state.userData?.id ?? '';
    final occupants = await MyStaysService.getMyOccupants(
      tenantId: tenantId,
      tenantStayId: _reserve?.id,
      propertyId: widget.propertyId,
    );
    if (!mounted) return;

    // A pending invite is shown as Accept/Decline (and hides Send Reminder)
    // only when the LOGGED-IN user is the one with a PENDING status — not the
    // reserve's primary tenant (which is what widget.tenantId resolves to for
    // reserves the user merely occupies).
    final loggedInId = context.read<AuthCubit>().state.userData?.id ?? '';
    Occupant? pendingInvite;
    for (final o in occupants) {
      if (loggedInId.isNotEmpty &&
          o.id == loggedInId &&
          o.status == 'PENDING') {
        pendingInvite = o;
        break;
      }
    }

    setState(() {
      _occupants =
          occupants.where((o) => o.isPrimary || o.isTenant).toList();
      _pendingInvite = pendingInvite;
      _isOccupantsLoading = false;
    });
  }

  Future<void> _respondToInvite(String status) async {
    final invite = _pendingInvite;
    if (invite == null || invite.tenantStayId == null) return;
    setState(() => _isResponding = true);
    final result = await MyStaysService.respondToOccupantInvite(
      OccupantRespondRequest(
        status: status,
        tenantStayId: invite.tenantStayId!,
      ),
    );
    if (!mounted) return;
    setState(() => _isResponding = false);

    // On a successful accept, take the occupant to the invite tenant screen,
    // carrying the reserve (tenant_stay_id) and the logged-in tenant id.
    if (status == 'ACCEPTED' && result != null) {
      final tenantId =
          context.read<AuthCubit>().state.userData?.id ?? widget.tenantId;
      Navigator.push(
        context,
        InviteTenantView.route(
          reserveId: invite.tenantStayId,
          tenantId: tenantId,
          propertyId: widget.propertyId,
        ),
      );
      return;
    }
    _fetchOccupants();
  }

  Future<void> _fetchAgent() async {
    setState(() => _isAgentLoading = true);
    AgentItem? agent;

    final agentId = _offer?.agentId ?? '';
    debugPrint("Agent fetch ===> agentId: $agentId");
    if (agentId.isNotEmpty) {
      agent = await AgentServices.getAgentByIdDirect(agentId);
    }

    debugPrint("Agent fetch result ===> ${agent?.displayName ?? "not found"}");
    if (!mounted) return;
    setState(() {
      _agent = agent;
      _isAgentLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    print("offer status ===> ${_offer?.status}");
    return Scaffold(
      appBar: CommonAppbar(title: "Offer to Lease"),
      extendBody: true,
      // Keep the skeleton up until BOTH the reserve and the occupants
      // (`my-occupants`) responses are in, so the Send Reminder bar never
      // flashes before we know whether the logged-in user is a pending invitee
      // (Accept/Decline) instead.
      bottomNavigationBar: (_isReservesLoading || _isOccupantsLoading)
          ? _skeletonBottomBar()
          : _bottomNavigationBar(),
      body: Skeletonizer(
        enabled: _isReservesLoading,
        child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            16.verticalSpace,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: GestureDetector(
                onTap: () {
                  _openPropertyPage();
                },
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(0.r),
                      child:
                          _displayOffer.property?.thumbnailImage == null
                              ? Image.asset(
                                ImagePath.propertyTempImage2,
                                height: 288.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              )
                              : AppCacheImage(
                                url: _displayOffer.property!.thumbnailImage!,
                                height: 288.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                    ),
                    Positioned(
                      top: 16.h,
                      left: 16.w,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: Container(
                            height: 32,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: labelBGColor(_displayOffer.status ?? ""),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: RichText(
                              text: TextSpan(
                                text: _displayOffer.status ?? "",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.textWhiteColor,
                                ),
                                children: [
                                  if (_displayOffer.offerDeadline != null &&
                                      _displayOffer.status ==
                                          OfferStatus.pending
                                              .getFormattedStatus())
                                    TextSpan(
                                      text:
                                          " · Expires in ${_formatTimeRemaining(_displayOffer.offerDeadline!)}",
                                      style: AppTextStyleSU.regular16(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: ClipRRect(
                        // borderRadius: BorderRadius.vertical(
                        //   bottom: Radius.circular(16.r),
                        // ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 10.h,
                            ),
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              color: AppColors.iconOverlayColor,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        text:
                                            "\$${NumberFormat('#,###').format(_displayOffer.offerAmount ?? 0)}",
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.textWhiteColor,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: "/month",
                                            style: AppTextStyleSU.regular12(
                                              AppColors.textWhiteColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          ImagePath.propertyBadIcon,
                                          height: 32.h,
                                          width: 32.w,
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          removeTrailingZeros(
                                            _displayOffer.property?.bedrooms ?? 1,
                                          ),
                                          style: AppTextStyleSU.regular18(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                        8.horizontalSpace,
                                        SvgPicture.asset(
                                          ImagePath.propertyBathIcon,
                                          height: 32.h,
                                          width: 32.w,
                                        ),
                                        16.horizontalSpace,
                                        Text(
                                          removeTrailingZeros(
                                            _displayOffer.property?.bathrooms ?? 1,
                                          ),
                                          style: AppTextStyleSU.regular18(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      ImagePath.mapPinIcon,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                      width: 16.w,
                                      height: 16.h,
                                    ),
                                    4.horizontalSpace,
                                    Expanded(
                                      child: Text(
                                        _displayOffer.property?.name ??
                                            _displayOffer.property?.address ??
                                            "",
                                        style: AppTextStyleSU.regular16(
                                          AppColors.textWhiteColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            32.verticalSpace,
            Padding(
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
                                buttonShow:
                                    _offer?.status ==
                                    OfferStatus.counterOffer
                                        .getFormattedStatus(),
                                status: _offer?.status,
                                propertyId: widget.propertyId,
                                tenantStayId: _reserve?.id,
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              Container(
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
<path d="M34.5 24.0015V18.0015C34.5 13.7595 34.5 11.637 33.1815 10.32C31.8645 9 29.742 9 25.5 9H19.5C15.258 9 13.1355 9 11.8185 10.32C10.5 11.637 10.5 13.7595 10.5 18V30C10.5 34.245 10.5 36.366 11.8185 37.683C13.1355 39.0015 15.258 39.0015 19.5 39.0015H22.5" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M16.5039 28.5H22.5039M16.5039 22.5H28.5039M27.7539 9H17.2539C17.2539 11.121 17.2539 12.1815 17.9139 12.84C18.5709 13.5 19.6314 13.5 21.7539 13.5H23.2539C25.3749 13.5 26.4354 13.5 27.0939 12.84C27.7539 12.1815 27.7539 11.121 27.7539 9ZM29.6094 38.4795L27.0039 39L27.5244 36.3945C27.6294 35.865 27.8904 35.3805 28.2729 34.9995L34.3704 28.9005C34.4972 28.7735 34.6478 28.6728 34.8135 28.604C34.9793 28.5353 35.157 28.4999 35.3364 28.4999C35.5158 28.4999 35.6935 28.5353 35.8593 28.604C36.025 28.6728 36.1756 28.7735 36.3024 28.9005L37.1034 29.7015C37.2304 29.8283 37.3311 29.9789 37.3999 30.1446C37.4686 30.3104 37.504 30.4881 37.504 30.6675C37.504 30.8469 37.4686 31.0246 37.3999 31.1904C37.3311 31.3561 37.2304 31.5067 37.1034 31.6335L31.0059 37.731C30.6257 38.1145 30.1393 38.3753 29.6094 38.4795Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    ),
                                    8.verticalSpace,
                                    Text(
                                      "Lease Info",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: 12,
                                right: 22,
                                child: SvgPicture.string(
                                  '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_25504_43465)">
<path d="M9.9974 6.66406V9.9974M9.9974 13.3307H10.0057M18.3307 9.9974C18.3307 14.5998 14.5998 18.3307 9.9974 18.3307C5.39502 18.3307 1.66406 14.5998 1.66406 9.9974C1.66406 5.39502 5.39502 1.66406 9.9974 1.66406C14.5998 1.66406 18.3307 5.39502 18.3307 9.9974Z" stroke="#E7000B" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_25504_43465">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                                ),
                              ),
                            ],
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
                              borderRadius: BorderRadiusGeometry.circular(16),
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
                                  "Transactions",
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
                               Navigator.push(context, TenantServicesScreen.route());
                            // Navigator.of(context).push(ServicesView.route());
                          },
                          child: Container(
                            height: 112.h,
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusGeometry.circular(16),
                              border: Border.all(
                                width: 1.5,
                                color: AppColors.fieldBorderColor,
                              ),
                            ),
                            child: Column(
                              children: [
                                SvgPicture.string(
                                  '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32.8889 32.8889L40 40M36.4444 22.2222C36.4444 18.4503 34.946 14.8328 32.2789 12.1656C29.6117 9.49841 25.9942 8 22.2222 8C18.4503 8 14.8328 9.49841 12.1656 12.1656C9.49841 14.8328 8 18.4503 8 22.2222C8 25.9942 9.49841 29.6117 12.1656 32.2789C14.8328 34.946 18.4503 36.4444 22.2222 36.4444C25.9942 36.4444 29.6117 34.946 32.2789 32.2789C34.946 29.6117 36.4444 25.9942 36.4444 22.2222Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.889 21.1105C22.889 20.1674 22.5144 19.263 21.8475 18.5962C21.1807 17.9293 20.2762 17.5547 19.3332 17.5547C18.3901 17.5547 17.4857 17.9293 16.8188 18.5962C16.152 19.263 15.7773 20.1674 15.7773 21.1105C15.7773 22.0536 16.152 22.958 16.8188 23.6249C17.4857 24.2917 18.3901 24.6663 19.3332 24.6663C20.2762 24.6663 21.1807 24.2917 21.8475 23.6249C22.5144 22.958 22.889 22.0536 22.889 21.1105Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21.1463 18.0508C21.0341 17.253 21.1963 16.4407 21.6061 15.747C22.016 15.0533 22.6493 14.5194 23.4023 14.2327C24.1552 13.946 24.9833 13.9236 25.7507 14.169C26.5181 14.4144 27.1794 14.9132 27.6263 15.5836C28.0732 16.2541 28.2791 17.0564 28.2104 17.8592C28.1416 18.6619 27.8023 19.4176 27.248 20.0023C26.6936 20.587 25.9571 20.9661 25.1592 21.0775C24.3612 21.1889 23.5491 21.026 22.8558 20.6155M24.6675 30.0002C24.6675 28.5856 24.1055 27.2289 23.1052 26.2287C22.105 25.2284 20.7483 24.6664 19.3337 24.6664C17.9191 24.6664 16.5625 25.2284 15.5622 26.2287C14.5619 27.2289 14 28.5856 14 30.0002" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M30.0017 26.4431C30.0017 25.0285 29.4398 23.6719 28.4395 22.6716C27.4392 21.6713 26.0826 21.1094 24.668 21.1094" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                ),
                                8.verticalSpace,
                                Text(
                                  "Services",
                                  style: AppTextStyleSU.regular14(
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
                  // 32.verticalSpace,
                  // _buildReservationDetailsSection(),
                  32.verticalSpace,
                  _buildStatusSection(),
                  24.verticalSpace,
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        OfferInformationView.route(
                          buttonShow: _offer?.status ==
                              OfferStatus.counterOffer.getFormattedStatus(),
                          status: _offer?.status,
                          index: 2,
                          propertyId: widget.propertyId,
                          tenantStayId: _reserve?.id,
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Tenants ",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryText,
                                ),
                              ),
                              TextSpan(
                                text: _isOccupantsLoading
                                    ? "Loading..."
                                    : "${_occupants.length} ${_occupants.length == 1 ? 'Tenant' : 'Tenants'}",
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ).copyWith(fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        SvgPicture.asset(
                          ImagePath.arrowRightIcon,
                          height: 12.h,
                          width: 12.w,
                        ),
                      ],
                    ),
                  ),
                  32.verticalSpace,
                  if (_isOccupantsLoading)
                    SizedBox(
                      height: 136.h,
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  else
                  SizedBox(
                    height: 136.h,
                    child: ListView.separated(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: _occupants.length,
                      separatorBuilder: (context, index) => 8.horizontalSpace,
                      itemBuilder: (context, index) {
                        final occupant = _occupants[index];
                        return GestureDetector(
                          onTap: () {
                            if (occupant.isPrimary) {
                              NavigationService.navigateTo(
                                AppRoutes.accountDetailsView,
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TenantProfileScreen(
                                    profileName: occupant.displayName,
                                    image: occupant.profilePhoto,
                                    documentId: _signatures?.documentId,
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
                                  if (occupant.profilePhoto != null &&
                                      occupant.profilePhoto!.isNotEmpty)
                                    Container(
                                      height: 108.h,
                                      width: 108.w,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(100.r),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(100.r),
                                        child: AppCacheImage(
                                          url: occupant.profilePhoto!,
                                          height: 108.h,
                                          width: 108.w,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                  else
                                    SvgPicture.string(
                                      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="#F6F7F8"/>
<path d="M31 21C31 20.0807 30.8189 19.1705 30.4672 18.3212C30.1154 17.4719 29.5998 16.7003 28.9497 16.0503C28.2997 15.4002 27.5281 14.8846 26.6788 14.5328C25.8295 14.1811 24.9193 14 24 14C23.0807 14 22.1705 14.1811 21.3212 14.5328C20.4719 14.8846 19.7003 15.4002 19.0503 16.0503C18.4002 16.7003 17.8846 17.4719 17.5328 18.3212C17.1811 19.1705 17 20.0807 17 21C17 22.8565 17.7375 24.637 19.0503 25.9497C20.363 27.2625 22.1435 28 24 28C25.8565 28 27.637 27.2625 28.9497 25.9497C30.2625 24.637 31 22.8565 31 21Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M44 24C44 12.954 35.046 4 24 4C12.954 4 4 12.954 4 24C4 35.046 12.954 44 24 44C35.046 44 44 35.046 44 24Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M36 40C36 36.8174 34.7357 33.7652 32.4853 31.5147C30.2348 29.2643 27.1826 28 24 28C20.8174 28 17.7652 29.2643 15.5147 31.5147C13.2643 33.7652 12 36.8174 12 40" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                                      height: 108.h,
                                      width: 108.w,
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
                  Text(
                    "Tenant's Agent",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          final agentId = _resolvedAgentId;
                          if (agentId == null || agentId.isEmpty) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ProfileScreen(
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
                              child:
                                  _agent?.hasPhoto == true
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          22.verticalSpace,
                          Text(
                            _isAgentLoading && _agent == null
                                ? "Loading..."
                                : (_agent?.displayNameShort ?? "Monica S"),
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryColor,
                            ),
                          ),
                          8.verticalSpace,
                          GestureDetector(
                            onTap: () {
                              _openChatWithAgent();
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 11.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.backButtonBGColor,
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    ImagePath.chatBottomIcon,
                                    height: 21.h,
                                    width: 21.w,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.primaryColor,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  11.horizontalSpace,
                                  Text(
                                    "Chat",
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  32.verticalSpace,
                  IntrinsicHeight(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              final agentId = _resolvedAgentId;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => ProfileScreen(
                                        isReviews: true,
                                        userId: agentId,
                                        userName: _agent?.displayName,
                                      ),
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                Text(
                                  _agent?.rating != null
                                      ? removeTrailingZeros(_agent!.rating)
                                      : "--",
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                                8.verticalSpace,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  textBaseline: TextBaseline.ideographic,
                                  children: [
                                    SvgPicture.string(
                                      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
                                    ),
                                    4.horizontalSpace,
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3.0),
                                      child: Text(
                                        "Rating",
                                        style: AppTextStyleSU.regular16(
                                          AppColors.lightText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 12),
                          width: 1,
                          color: AppColors.lightGrayBorderColor,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                _agent?.toursCount != null
                                    ? '${_agent!.toursCount}'
                                    : '--',
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.75 16.5V6C3.75 3.879 3.75 2.81775 4.40925 2.15925C5.06775 1.5 6.129 1.5 8.25 1.5H9.75C11.871 1.5 12.9323 1.5 13.5908 2.15925C14.25 2.81775 14.25 3.879 14.25 6V16.5H3.75Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.25 16.5H15.75M9 3.75V9.75M12 6.75H6M6 8.25V5.25C6 4.00875 6.25875 3.75 7.5 3.75H10.5C11.7412 3.75 12 4.00875 12 5.25V8.25C12 9.49125 11.7412 9.75 10.5 9.75H7.5C6.25875 9.75 6 9.49125 6 8.25Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.006 12.75H6" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                    height: 16,
                                    width: 16,
                                  ),
                                  4.horizontalSpace,
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3.0),
                                    child: Text(
                                      "Tours",
                                      style: AppTextStyleSU.regular16(
                                        AppColors.lightText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 12),
                          width: 1,
                          color: AppColors.lightGrayBorderColor,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                _agent?.listingsCount != null
                                    ? '${_agent!.listingsCount}'
                                    : '--',
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                ),
                              ),
                              8.verticalSpace,
                              Row(
                                children: [
                                  12.horizontalSpace,
                                  SvgPicture.string(
                                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_31953_48113)">
<path d="M8.62432 1.56821L14.6407 6.3171C14.7947 6.43842 14.907 6.60473 14.9621 6.79287C15.0171 6.98101 15.0121 7.18163 14.9479 7.36682C14.8836 7.552 14.7631 7.71254 14.6033 7.82609C14.4436 7.93965 14.2523 8.00057 14.0563 8.00038H13.5993V10.4501C13.5993 12.4294 13.5993 13.4198 12.9841 14.0343C12.3695 14.6495 11.3792 14.6495 9.39982 14.6495H6.60019C4.62084 14.6495 3.63047 14.6495 3.01595 14.0343C2.40073 13.4198 2.40073 12.4294 2.40073 10.4501V8.00038H1.94369C1.74766 8.00057 1.55645 7.93965 1.39666 7.82609C1.23687 7.71254 1.11645 7.552 1.05215 7.36682C0.987858 7.18163 0.982886 6.98101 1.03793 6.79287C1.09298 6.60473 1.2053 6.43842 1.35927 6.3171L7.37568 1.56821C7.55353 1.42788 7.77346 1.35156 8 1.35156C8.22654 1.35156 8.44648 1.42788 8.62432 1.56821Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.74954 14.6494V11.4998C9.74954 10.8454 9.74954 10.5185 9.60886 10.2749C9.51672 10.1153 9.3842 9.98282 9.22461 9.89068C8.98104 9.75 8.65419 9.75 7.99977 9.75C7.34536 9.75 7.0185 9.75 6.77493 9.89068C6.61535 9.98282 6.48282 10.1153 6.39068 10.2749C6.25 10.5185 6.25 10.8454 6.25 11.4998V14.6494" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_31953_48113">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                                  ),
                                  4.horizontalSpace,
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3.0),
                                    child: Text(
                                      "Listings",
                                      style: AppTextStyleSU.regular16(
                                        AppColors.lightText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  68.verticalSpace,
                  if (_offer?.status == "Declined")
                    SizedBox(height: 100.h),
                ],
              ),
            ),
            // Reserve room for the bottom bar only when one is actually shown.
            // For a Pending offer whose reminder bar is hidden (everyone has
            // signed), there is no bar — so keep the trailing gap small.
            (_isReminderBarVisible ||
                    _pendingInvite != null ||
                    _offer?.status == "Declined" ||
                    _offer?.status == "Counter-Offer Received")
                ? 110.verticalSpace
                : 20.verticalSpace,
          ],
        ),
      ),
    ),   // Skeletonizer
    );
  }

  Widget _skeletonBottomBar() {
    return Skeletonizer(
      enabled: true,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
          boxShadow: [
            BoxShadow(
              color: AppColors.lightGrayBorderColor,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 16.h,
                width: 220.w,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              26.verticalSpace,
              Container(
                height: 50.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              32.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  _openPropertyPage() {
    NavigationService.navigateTo(
      AppRoutes.propertyDetailsView,
      arguments: {"id": widget.propertyId, "showBottomBar": false},
    );
  }

  Future<void> _openChatWithAgent() async {
    final agentId = _resolvedAgentId;
    if (agentId == null || agentId.isEmpty) {
      ShowAppMessage.showToast('Agent unavailable', type: ToastType.error);
      return;
    }

    final chatState = context.read<ChatCubit>().state;
    if (!chatState.isConnected || chatState.client == null) {
      ShowAppMessage.showToast('Chat is not connected', type: ToastType.error);
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const AppLoader(),
    );

    try {
      final channelResponse = await ChatService.getOrCreateOneToOneChannel(
        otherUserId: agentId,
        otherUserType: 'user',
      );

      if (channelResponse == null || channelResponse.data == null) {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
        ShowAppMessage.showToast('Failed to open chat', type: ToastType.error);
        return;
      }

      final channelData = channelResponse.data!;
      final client = chatState.client!;
      final channel = client.channel(
        channelData.streamChannelType,
        id: channelData.channelId,
      );
      await channel.watch();

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => StreamChat(
                client: client,
                child: StreamChannel(
                  channel: channel,
                  child: const ChannelPage(),
                ),
              ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to open chat: $e');
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      ShowAppMessage.showToast('Failed to open chat', type: ToastType.error);
    }
  }

  /// Whether the "Send Reminder" bar should be shown: the offer is still
  /// Pending and at least one tenant/occupant (not the owner) hasn't signed.
  bool get _isReminderBarVisible {
    final tenantOccupantSigners = _signatures?.signatures.where((s) {
      final type = s.signerType?.toUpperCase();
      return type == 'TENANT' || type == 'OCCUPANT';
    }).toList() ?? const <DocumentSigner>[];
    final bool allSigned = tenantOccupantSigners.isNotEmpty &&
        tenantOccupantSigners.every((s) => s.isSigned);
    final bool singleTenant = _occupants.length <= 1;
    return _offer?.status == "Pending" && !allSigned && !singleTenant;
  }

  Widget? _bottomNavigationBar() {
    if (_pendingInvite != null) {
      return _buildAcceptDeclineBar();
    }
    // Keep the "Send Reminder" bar up until BOTH the tenant and every occupant
    // have signed. The owner's signature is not part of this gate — once all
    // tenant/occupant parties have signed there is nobody left to remind.
    if (_isReminderBarVisible) {
      return Container(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
          boxShadow: [
            BoxShadow(
              color: AppColors.lightGrayBorderColor,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Wrap(
            children: [
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                  children: [
                    TextSpan(text: "Click "),
                    TextSpan(
                      text: "Send Reminder",
                      style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    ),
                    TextSpan(text: " to remind all parties to sign."),
                  ],
                ),
              ),
              26.verticalSpace,
              AppCommonOutlineButton(
                text: "Send reminder",
                width: double.infinity,
                height: 50.h,
                borderRadius: BorderRadius.circular(16.r),
                borderWidth: 1.5,
                borderColor: AppColors.newPrimaryColor,
                textColor: AppColors.newPrimaryColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.string(
                      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      height: 20.h,
                      width: 20.w,
                    ),
                    12.horizontalSpace,
                    Text(
                      _isSendingReminder ? "Sending..." : "Send reminder",
                      style: AppTextStyleSU.semiBold18(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
                onPressed: () {
                  if (!_isSendingReminder) _sendReminder();
                },
              ),
              32.verticalSpace,
            ],
          ),
        ),
      );
    }
    return _offer?.status == "Declined" ||
            _offer?.status == "Counter-Offer Received"
        ? ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              decoration: BoxDecoration(
                color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
              ),
              child: SafeArea(
                child: AppCommonButton(
                  text:
                      _offer?.status ==
                              OfferStatus.counterOffer.getFormattedStatus()
                          ? "View Offer"
                          : "Reserve",
                  height: 50.h,
                  width: double.infinity,
                  backgroundColor: AppColors.newPrimaryColor,
                  borderColor: AppColors.newPrimaryColor,
                  onPressed: () {
                    if (_offer?.status ==
                        OfferStatus.counterOffer.getFormattedStatus()) {
                      Navigator.push(
                        context,
                        OfferInformationView.route(
                          buttonShow: true,
                          status: _offer?.status,
                          propertyId: widget.propertyId,
                          tenantStayId: _reserve?.id,
                        ),
                      );
                    } else {
                      // Start the reservation flow again, carrying the reserve
                      // (tenant_stay_id) so the eventual PUT /my-stays/reserve
                      // updates this stay instead of creating a new one.
                      NavigationService.navigateTo(
                        AppRoutes.reserveRoleSelectionView,
                        arguments: {'reserveId': _reserve?.id},
                      );
                    }
                  },
                ),
              ),
            ),
          ),
        )
        : null;
  }

  Widget _buildStatusSection() {
    final status = _offer?.status;
    if (status == OfferStatus.counterOffer.getFormattedStatus()) {
      return Container(
        padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadiusGeometry.circular(24),
          color: AppColors.dividerColor,
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Counter-Offer Received",
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                12.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Owner/agent's counter amount — the live negotiation
                      // number. Falls back to the offer amount when, for any
                      // reason, the counter amount is missing.
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  "\$${NumberFormat('#,###').format(_displayOffer.counterOfferAmount ?? _displayOffer.offerAmount ?? 0)}",
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                            ),
                            TextSpan(
                              text: "/month",
                              style: AppTextStyleSU.regular12(
                                AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      4.verticalSpace,
                      Text(
                        "Owner's counter offer",
                        style: AppTextStyleSU.regular14(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                      // Tenant's original offer, shown struck-through so both
                      // amounts are visible side by side.
                      if (_displayOffer.counterOfferAmount != null) ...[
                        12.verticalSpace,
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    "\$${NumberFormat('#,###').format(_displayOffer.offerAmount ?? 0)}",
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor,
                                ).copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              TextSpan(
                                text: "/month",
                                style: AppTextStyleSU.regular12(
                                  AppColors.subTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        4.verticalSpace,
                        Text(
                          "Your offer",
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Center(
              child: SvgPicture.string(
                '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 40C10 28.9433 18.9433 20 30 20L26.6667 26.6667M70 40C70 51.0567 61.0567 60 50 60L53.3333 53.3333M60 30H50C45.2867 30 42.93 30 41.4667 28.5333C40 27.0733 40 24.7167 40 20C40 15.2833 40 12.93 41.4667 11.4667C42.9267 10 45.2833 10 50 10H60C64.7133 10 67.07 10 68.5333 11.4667C70 12.9267 70 15.2833 70 20C70 24.7167 70 27.07 68.5333 28.5333C67.0733 30 64.7167 30 60 30ZM30 70H20C15.2867 70 12.93 70 11.4667 68.5333C10 67.0733 10 64.7167 10 60C10 55.2833 10 52.93 11.4667 51.4667C12.9267 50 15.2833 50 20 50H30C34.7133 50 37.07 50 38.5333 51.4667C40 52.93 40 55.2867 40 60C40 64.7133 40 67.07 38.5333 68.5333C37.0733 70 34.7167 70 30 70Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M55 20H55.03M25 60H25.03" stroke="#001D3D" stroke-opacity="0.3" stroke-width="6.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                height: 80.h,
                width: 80.w,
              ),
            ),
          ],
        ),
      );
    } else if (status == OfferStatus.declined.getFormattedStatus()) {
      return const SizedBox.shrink();
    } else if (status == OfferStatus.approved.getFormattedStatus()) {
      return _buildApprovedSection();
    } else {
      return GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LeaseAgreementsDetailView(
                status: _offer?.status,
                propertyId: widget.propertyId,
              ),
            ),
          );
          // Refresh the signing-progress indicator: a signature may have been
          // submitted on the detail screen while we were away.
          if (mounted) _fetchSignatures();
        },
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadiusGeometry.circular(24),
            color: AppColors.dividerColor,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Lease Signing Progress",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  Row(
                    children: [
                      SizedBox(
                        height: 40.h,
                        width: 40.w,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 40.h,
                              width: 40.w,
                              child: CircularProgressIndicator(
                                value: _signatures != null && _signatures!.totalSigners > 0
                                    ? _signatures!.signedCount / _signatures!.totalSigners
                                    : 0.0,
                                strokeWidth: 3.5,
                                backgroundColor: AppColors.fieldBorderColor,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryText,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Text(
                              _signatures != null && _signatures!.totalSigners > 0
                                  ? "${((_signatures!.signedCount / _signatures!.totalSigners) * 100).round()}%"
                                  : "0%",
                              style: AppTextStyleSU.semiBold10(
                                AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      18.horizontalSpace,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Signatures Pending",
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                          8.verticalSpace,
                          Text(
                            "Lease Documents",
                            style: AppTextStyleSU.regular14(
                              AppColors.blueSegment,
                            ),
                          ),
                        ],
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
</svg>
''',
            ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildApprovedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildActionItemRow(
          icon:
              '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.33341 4H4.00008C3.64646 4 3.30732 4.14048 3.05727 4.39052C2.80722 4.64057 2.66675 4.97971 2.66675 5.33333V24L4.66675 28L6.66675 24V5.33333C6.66675 4.97971 6.52627 4.64057 6.27622 4.39052C6.02618 4.14048 5.68704 4 5.33341 4Z" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M28.0001 16.0013V10.668C28.0001 7.524 28.0001 5.95333 27.0241 4.976C26.0467 4 24.4761 4 21.3334 4H17.3334C14.1907 4 12.6187 4 11.6427 4.976C10.6667 5.95333 10.6667 7.524 10.6667 10.668V21.3347C10.6667 24.4787 10.6667 26.0507 11.6427 27.028C12.4694 27.8547 13.7241 27.98 16.0001 28M16.0001 9.33333H22.6667M16.0001 14.6667H22.6667" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.6667 25.3333C18.6667 25.3333 20.6667 25.9999 22.0001 27.9999C22.0001 27.9999 24.0001 22.6666 29.3334 19.9999M2.66675 9.33325H6.66675" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          title: "Inspection Report",
        ),
        8.verticalSpace,
        GestureDetector(
          onTap: () {
            Navigator.push(context, KeysAccessView.route(reserve: _reserve));
          },
          child: _buildActionItemRow(
            icon:
                '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.33324 2.66675C7.8653 2.6663 6.43826 3.15037 5.27355 4.04383C4.10883 4.93728 3.27157 6.19018 2.89167 7.60811C2.51178 9.02603 2.61049 10.5297 3.1725 11.8858C3.73451 13.2419 4.72838 14.3746 5.9999 15.1081V23.7907C5.9999 24.8814 5.9999 25.4254 6.20257 25.9161C6.40524 26.4054 6.7919 26.7907 7.56257 27.5627L9.33324 29.3334L12.1439 26.5227C12.2732 26.3934 12.3386 26.3281 12.3919 26.2574C12.5332 26.0728 12.6237 25.8545 12.6546 25.6241C12.6666 25.5361 12.6666 25.4441 12.6666 25.2614C12.6666 25.1134 12.6666 25.0387 12.6586 24.9667C12.6378 24.7778 12.5769 24.5955 12.4799 24.4321C12.4275 24.349 12.3705 24.2689 12.3092 24.1921L10.6666 22.0001L11.5999 20.7561C12.1279 20.0507 12.3932 19.6987 12.5292 19.2881C12.6666 18.8774 12.6666 18.4374 12.6666 17.5547V15.1081C13.9381 14.3746 14.932 13.2419 15.494 11.8858C16.056 10.5297 16.1547 9.02603 15.7748 7.60811C15.3949 6.19018 14.5576 4.93728 13.3929 4.04383C12.2282 3.15037 10.8012 2.6663 9.33324 2.66675Z" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M9.33325 9.3335H9.34525" stroke="#001D3D" stroke-width="2.66667" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.3333 18.6667H25.3333C26.5759 18.6667 27.1973 18.6667 27.6866 18.8694C28.0103 19.0034 28.3045 19.1999 28.5523 19.4477C28.8001 19.6955 28.9966 19.9897 29.1306 20.3134C29.3333 20.8027 29.3333 21.4241 29.3333 22.6667C29.3333 23.9094 29.3333 24.5307 29.1306 25.0201C28.9966 25.3438 28.8001 25.638 28.5523 25.8858C28.3045 26.1336 28.0103 26.3301 27.6866 26.4641C27.1973 26.6667 26.5759 26.6667 25.3333 26.6667H17.3333M19.9999 6.66675H25.3333C26.5759 6.66675 27.1973 6.66675 27.6866 6.86941C28.0103 7.00343 28.3045 7.19994 28.5523 7.44771C28.8001 7.69548 28.9966 7.98966 29.1306 8.31341C29.3333 8.80275 29.3333 9.42408 29.3333 10.6667C29.3333 11.9094 29.3333 12.5307 29.1306 13.0201C28.9966 13.3438 28.8001 13.638 28.5523 13.8858C28.3045 14.1336 28.0103 14.3301 27.6866 14.4641C27.1973 14.6667 26.5759 14.6667 25.3333 14.6667H19.9999" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</svg>''',
            title: AppLocalizations.of(context).currentStayMenuKeysAccess,
          ),
        ),
        8.verticalSpace,
        _buildActionItemRow(
          icon:
              '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M26 23.3333C26 24.2174 25.6488 25.0652 25.0237 25.6904C24.3986 26.3155 23.5507 26.6667 22.6667 26.6667C21.7826 26.6667 20.9348 26.3155 20.3096 25.6904C19.6845 25.0652 19.3333 24.2174 19.3333 23.3333C19.3333 22.4493 19.6845 21.6014 20.3096 20.9763C20.9348 20.3512 21.7826 20 22.6667 20C23.5507 20 24.3986 20.3512 25.0237 20.9763C25.6488 21.6014 26 22.4493 26 23.3333ZM12.6667 23.3333C12.6667 24.2174 12.3155 25.0652 11.6904 25.6904C11.0652 26.3155 10.2174 26.6667 9.33333 26.6667C8.44928 26.6667 7.60143 26.3155 6.97631 25.6904C6.35119 25.0652 6 24.2174 6 23.3333C6 22.4493 6.35119 21.6014 6.97631 20.9763C7.60143 20.3512 8.44928 20 9.33333 20C10.2174 20 11.0652 20.3512 11.6904 20.9763C12.3155 21.6014 12.6667 22.4493 12.6667 23.3333Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M19.3334 23.3333H12.6667M20.0001 20.6666V9.33325C20.0001 7.44792 20.0001 6.50525 19.4134 5.91992C18.8294 5.33325 17.8867 5.33325 16.0001 5.33325H6.66675C4.78141 5.33325 3.83875 5.33325 3.25341 5.91992C2.66675 6.50392 2.66675 7.44659 2.66675 9.33325V19.9999C2.66675 21.2466 2.66675 21.8693 2.93475 22.3333C3.11028 22.6373 3.36273 22.8897 3.66675 23.0653C4.13075 23.3333 4.75341 23.3333 6.00008 23.3333M20.6667 8.66659H23.0681C24.1747 8.66659 24.7281 8.66659 25.1867 8.92659C25.6454 9.18525 25.9294 9.65992 26.4987 10.6093L28.7641 14.3826C29.0467 14.8546 29.1881 15.0919 29.2614 15.3533C29.3334 15.6159 29.3334 15.8906 29.3334 16.4413V19.9999C29.3334 21.2466 29.3334 21.8693 29.0654 22.3333C28.8899 22.6373 28.6374 22.8897 28.3334 23.0653C27.8694 23.3333 27.2467 23.3333 26.0001 23.3333M8.66675 9.33325V14.6666M14.0001 9.33325V14.6666" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          title: AppLocalizations.of(context).offerReservationMoveInServices,
        ),
        16.verticalSpace,
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              OfferInformationView.route(
                buttonShow:
                    _offer?.status ==
                    OfferStatus.counterOffer.getFormattedStatus(),
                status: _offer?.status,
                index: 1,
                propertyId: widget.propertyId,
                tenantStayId: _reserve?.id,
              ),
            );
          },
          child: _buildDocumentUploadProgress(),
        ),
      ],
    );
  }

  Widget _buildActionItemRow({required String icon, required String title}) {
    return Row(
      children: [
        SizedBox(
          width: 50.w,
          height: 50.h,
          child: Center(
            child: SvgPicture.string(icon, width: 32.w, height: 32.h),
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: Text(
            title,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
        ),
        SvgIcon(assetPath: ImagePath.arrowRightIcon, height: 10, width: 5),
      ],
    );
  }

  Widget _buildDocumentUploadProgress() {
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
                  AppLocalizations.of(context).offerReservationDocumentUploadProgress,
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
                              value: 0.10,
                              strokeWidth: 4,
                              backgroundColor: const Color(0xFFE5E7EB),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primaryText,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Text(
                            "10%",
                            style: AppTextStyleSU.semiBold10(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    18.horizontalSpace,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).myStaysPending,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor,
                          ),
                        ),
                        8.verticalSpace,
                        Text(
                          AppLocalizations.of(context).offerReservationUtilitiesDocuments,
                          style: AppTextStyleSU.regular14(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          SvgPicture.string(
            '''<svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M70.0019 50.0546C69.8486 46.748 67.5919 46.668 64.5253 46.668C59.8053 46.668 59.0219 47.7946 59.0219 52.2246V57.778C59.0219 62.208 59.8053 63.3346 64.5253 63.3346C67.5919 63.3346 69.8486 63.2546 70.0019 59.948M34.3186 55.0013C34.3186 59.6013 30.6319 63.3346 26.0853 63.3346C25.0553 63.3346 24.5419 63.3346 24.1619 63.1113C23.2453 62.578 23.3386 61.4946 23.3386 60.558V49.4446C23.3386 48.508 23.2453 47.4246 24.1619 46.8913C24.5419 46.668 25.0553 46.668 26.0819 46.668C30.6319 46.668 34.3153 50.4013 34.3153 55.0013H34.3186ZM46.6686 63.3346C44.0819 63.3346 42.7853 63.3346 41.9819 62.5213C41.1786 61.708 41.1786 60.398 41.1786 57.778V52.2246C41.1786 49.6046 41.1786 48.2946 41.9819 47.4813C42.7853 46.668 44.0819 46.668 46.6686 46.668C49.2553 46.668 50.5519 46.668 51.3553 47.4813C52.1586 48.2946 52.1586 49.6046 52.1586 52.2246V57.778C52.1586 60.398 52.1586 61.708 51.3553 62.5213C50.5519 63.3346 49.2553 63.3346 46.6686 63.3346Z" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round"/>
<path d="M63.3333 36.668C63.3333 33.3346 63.3333 31.4346 62.8267 30.2113C62.32 28.988 61.3567 28.0213 59.4267 26.0946L43.64 10.308C41.9767 8.64464 41.1467 7.81464 40.1133 7.3213C39.8995 7.21857 39.6803 7.12733 39.4567 7.04797C38.38 6.66797 37.2033 6.66797 34.8533 6.66797C24.0367 6.66797 18.6267 6.66797 14.9633 9.6213C14.2236 10.2178 13.5498 10.8916 12.9533 11.6313C10 15.3013 10 20.7046 10 31.5213V46.668C10 59.238 10 65.5246 13.9067 69.428C17.8133 73.3313 24.0967 73.3346 36.6667 73.3346H63.3333M40 8.33464V10.0013C40 19.428 40 24.1446 42.93 27.0713C45.8567 30.0013 50.5733 30.0013 60 30.0013H61.6667" stroke="#001D3D" stroke-opacity="0.3" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            width: 80.w,
            height: 80.h,
          ),
        ],
      ),
    );
  }

  // Widget _buildReservationDetailsSection() {
  //   final offer = widget.offer;
  //   final prop = offer.property;
  //   final fmt = NumberFormat('#,###');

  //   final items = <_DetailItem>[
  //     if (offer.moveInDate != null)
  //       _DetailItem('Move-in Date', DateFormat('MMM d, yyyy').format(offer.moveInDate!)),
  //     if (offer.depositAmount != null)
  //       _DetailItem('Deposit', '\$${fmt.format(offer.depositAmount)}'),
  //     if (offer.additionalMonthlyRent != null && offer.additionalMonthlyRent != 0)
  //       _DetailItem('Additional Rent', '\$${fmt.format(offer.additionalMonthlyRent)}/mo'),
  //     if (offer.noOfOccupants != null)
  //       _DetailItem('Occupants', '${offer.noOfOccupants}'),
  //     if (offer.offerDeadline != null)
  //       _DetailItem('Offer Deadline', DateFormat('MMM d, yyyy').format(offer.offerDeadline!)),
  //     if (offer.contingencies != null && offer.contingencies!.isNotEmpty && offer.contingencies != 'None')
  //       _DetailItem('Contingencies', offer.contingencies!),
  //     if (offer.additionalNotes != null && offer.additionalNotes!.isNotEmpty)
  //       _DetailItem('Notes', offer.additionalNotes!),
  //     if (prop?.propertyType != null)
  //       _DetailItem('Property Type', prop!.propertyType!),
  //     if (prop?.squareFeet != null)
  //       _DetailItem('Area', '${prop!.squareFeet} sq ft'),
  //     if (prop?.parkingGarage != null)
  //       _DetailItem('Parking', '${prop!.parkingGarage}'),
  //     if (prop?.lockerStorage != null)
  //       _DetailItem('Locker/Storage', '${prop!.lockerStorage}'),
  //     if (prop?.kitchen != null)
  //       _DetailItem('Kitchen', '${prop!.kitchen}'),
  //     if (prop?.availableDate != null)
  //       _DetailItem('Available From', DateFormat('MMM d, yyyy').format(prop!.availableDate!)),
  //     if (prop?.community != null && prop!.community!.isNotEmpty)
  //       _DetailItem('Community', prop.community!),
  //     if (prop?.description != null && prop!.description!.isNotEmpty)
  //       _DetailItem('Description', prop.description!),
  //   ];

  //   if (items.isEmpty) return const SizedBox.shrink();

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text('Reservation Details', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
  //       12.verticalSpace,
  //       Container(
  //         padding: EdgeInsets.all(16.w),
  //         decoration: BoxDecoration(
  //           color: AppColors.dividerColor,
  //           borderRadius: BorderRadius.circular(16.r),
  //         ),
  //         child: Column(
  //           children: List.generate(items.length, (i) {
  //             final item = items[i];
  //             final isLast = i == items.length - 1;
  //             return Column(
  //               children: [
  //                 Row(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Expanded(
  //                       flex: 4,
  //                       child: Text(item.label, style: AppTextStyleSU.regular14(AppColors.subTextColor)),
  //                     ),
  //                     Expanded(
  //                       flex: 6,
  //                       child: Text(item.value, style: AppTextStyleSU.semiBold14(AppColors.primaryText), textAlign: TextAlign.end),
  //                     ),
  //                   ],
  //                 ),
  //                 if (!isLast) ...[
  //                   8.verticalSpace,
  //                   Divider(height: 1, color: AppColors.lightGrayBorderColor),
  //                   8.verticalSpace,
  //                 ],
  //               ],
  //             );
  //           }),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildAcceptDeclineBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.textWhiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
        boxShadow: [
          BoxShadow(
            color: AppColors.lightGrayBorderColor,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: AppCommonOutlineButton(
                text: AppLocalizations.of(context).offerInfoDecline,
                height: 50.h,
                borderRadius: BorderRadius.circular(16.r),
                borderWidth: 1.5,
                borderColor: AppColors.fieldBorderColor,
                textColor: AppColors.primaryText,
                isDisabled: _isResponding,
                onPressed: () => _respondToInvite('DECLINED'),
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: AppCommonButton(
                text: AppLocalizations.of(context).offerReservationSignNow,
                height: 50.h,
                width: double.infinity,
                backgroundColor: AppColors.newPrimaryColor,
                borderColor: AppColors.newPrimaryColor,
                isLoading: _isResponding,
                onPressed: () => _respondToInvite('ACCEPTED'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeRemaining(DateTime deadline) {
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) return 'Expired';
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  Color labelBGColor(String status) {
    switch (status) {
      case "Pending":
      case "Counter-Offer Received":
        return AppColors.newSurfaceColor.withValues(alpha: 0.3);
      case "Approved":
      case "Accepted":
        return AppColors.verifyColor.withValues(alpha: 0.5);
      default:
        return AppColors.errorTextColor.withValues(alpha: 0.64);
    }
  }
}

class _DetailItem {
  final String label;
  final String value;
  const _DetailItem(this.label, this.value);
}
