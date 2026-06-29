import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/lease_service.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/api/api_service/property_services.dart';
import 'package:revun/app_pages/invite_tenant/pages/lease_agreements_detail_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/pet_info_detail_view.dart';
import 'package:revun/app_pages/my_investments/offers/counter_offer/counter_offer_view.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_action_bottom_sheet.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_decline_confirmation_dialog.dart';
import 'package:revun/app_pages/my_stays/give_notice/legal_notices_view.dart';
import 'package:revun/app_pages/my_stays/services/utility_document_upload_screen.dart';
import 'package:revun/app_pages/my_stays/view/tenant_insurance_overview_screen.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/lease/lease_document.dart';
import 'package:revun/models/lease/lease_model.dart';
import 'package:revun/models/lease/pet_info.dart';
import 'package:revun/models/my_stays/occupant.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/property_details_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';

import '../../../utils/image_path.dart';
import '../../../utils/svg_icon.dart';

class OfferInformationView extends StatefulWidget {
  final bool? buttonshow;
  final String? status;
  final int index;
  final String? propertyId;
  final String? tenantStayId;

  const OfferInformationView({
    this.index = 0,
    super.key,
    this.buttonshow,
    this.status,
    this.propertyId,
    this.tenantStayId,
  });

  static MaterialPageRoute route({
    bool? buttonShow,
    String? status,
    int index = 0,
    String? propertyId,
    String? tenantStayId,
  }) {
    return MaterialPageRoute(
      builder: (context) => OfferInformationView(
        buttonshow: buttonShow,
        status: status,
        index: index,
        propertyId: propertyId,
        tenantStayId: tenantStayId,
      ),
      settings: RouteSettings(name: AppRoutes.offerInformationView),
    );
  }

  @override
  State<OfferInformationView> createState() => _OfferInformationViewState();
}

class _OfferInformationViewState extends State<OfferInformationView>
    with TickerProviderStateMixin {
  late TabController _tabController;

  // --- Notify-to-sign (lease agreement) ---
  // The lease agreement document whose pending signers we remind, plus per-person
  // notify state (keyed by occupant id) so each row tracks its own progress.
  String? _leaseDocumentId;
  final Set<String> _notifyingKeys = {};
  final Set<String> _notifiedKeys = {};

  // --- loading states ---
  bool _infoLoading = true;
  bool _docsLoading = true;
  bool _peopleLoading = true;

  // --- Information tab data ---
  LeaseModel? _lease;
  PropertyDetailsData? _propertyDetails;

  // --- Documents tab data ---
  List<LeaseDocument> _leaseDocuments = [];
  bool _uploadingDoc = false;

  // --- People & Pets tab data ---
  // Tenants section  → data.tenant + reserves[].primary_tenant/tenants[] from my-occupants
  List<Occupant> _tenants = [];
  // Occupants section → reserves[].occupants[] from my-occupants
  List<Occupant> _occupants = [];
  List<PetInfo> _pets = [];

  static const _docTypes = [
    {'type': 'LEASE_AGREEMENT', 'label': 'Lease Agreements'},
    {'type': 'TENANT_INSURANCE', 'label': 'Tenant Insurance'},
    {'type': 'ELECTRICITY', 'label': 'Electricity'},
    {'type': 'WATER_TRANSFER', 'label': 'Water'},
    {'type': 'GAS_TRANSFER', 'label': 'Gas'},
    {'type': 'HOT_WATER_TANK', 'label': 'Hot Water Tank'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (widget.index != 0) _tabController.index = widget.index;
    _loadAll();
  }

  void _loadAll() {
    _loadInfo();
    _loadDocuments();
    _loadPeopleAndPets();
    _loadSigningDocument();
  }

  /// Resolve the lease agreement document id so the per-tenant "Notify" buttons
  /// can remind pending signers via `POST /my-stays/documents/{id}/notify-signature`.
  Future<void> _loadSigningDocument() async {
    final pid = widget.propertyId;
    if (pid == null || pid.isEmpty) return;
    try {
      final docs = await MyStaysService.getDocumentsForSigning(
        documentType: 'LEASE_AGREEMENT',
        propertyId: pid,
      );
      if (mounted && docs.isNotEmpty) {
        setState(() => _leaseDocumentId = docs.first.id);
      }
    } catch (_) {/* leave _leaseDocumentId null; notify guards against it */}
  }

  String _personKey(Occupant person) =>
      person.id?.isNotEmpty == true ? person.id! : person.displayName;

  /// Action label for a person's notify button: "notify", in-flight
  /// ("notifying"), or "notified" once the reminder has been sent.
  String _notifyActionFor(Occupant person) {
    final key = _personKey(person);
    if (_notifyingKeys.contains(key)) return "notifying";
    if (_notifiedKeys.contains(key)) return "notified";
    return "notify";
  }

  /// Remind the lease agreement's pending signers to sign.
  Future<void> _notifyToSign(Occupant person) async {
    final docId = _leaseDocumentId;
    final key = _personKey(person);
    if (_notifyingKeys.contains(key)) return;
    if (docId == null || docId.isEmpty) {
      ShowAppMessage.showToast(
        "No lease agreement is ready for reminders yet.",
        type: ToastType.error,
      );
      return;
    }

    setState(() => _notifyingKeys.add(key));
    final response = await MyStaysService.notifyPendingSigners(
      docId,
      tenantId: person.id,
    );
    if (!mounted) return;

    final success = response != null &&
        (response['success'] == true || response['status'] == true);
    setState(() {
      _notifyingKeys.remove(key);
      if (success) _notifiedKeys.add(key);
    });

    ShowAppMessage.showToast(
      response?['message']?.toString() ??
          (success
              ? "Reminder sent to ${person.displayName}."
              : "Failed to send reminder."),
      type: success ? ToastType.success : ToastType.error,
    );
  }

  Future<void> _loadInfo() async {
    setState(() => _infoLoading = true);
    try {
      final pid = widget.propertyId;
      if (pid == null || pid.isEmpty) {
        setState(() => _infoLoading = false);
        return;
      }
      final results = await Future.wait([
        LeaseService.getLeaseByProperty(pid),
        PropertyServices.getPropertyDetails(propertyId: pid),
      ]);
      if (mounted) {
        setState(() {
          _lease = results[0] as LeaseModel?;
          final model = results[1] as PropertyDetailsModel?;
          _propertyDetails = model?.data;
          _infoLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _infoLoading = false);
    }
  }

  Future<void> _loadDocuments() async {
    setState(() => _docsLoading = true);
    try {
      final stayId = widget.tenantStayId;
      if (stayId == null || stayId.isEmpty) {
        setState(() => _docsLoading = false);
        return;
      }
      final docs = await MyStaysService.getLeaseDocuments(stayId);
      if (mounted) {
        setState(() {
          _leaseDocuments = docs;
          _docsLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _docsLoading = false);
    }
  }

  Future<void> _loadPeopleAndPets() async {
    setState(() => _peopleLoading = true);
    try {
      final tenantId = context.read<AuthCubit>().state.userData?.id ?? '';
      final propertyId = widget.propertyId;

      final tenantStayId = widget.tenantStayId;

      final occupantsResponse = await BaseService().get(
        ApiUrl.myOccupantsUrl,
        queryParameters: {
          'tenant_id': tenantId,
          'type': 'MY_STAYS',
          if (tenantStayId != null && tenantStayId.isNotEmpty)
            'tenant_stay_id': tenantStayId,
          if (propertyId != null && propertyId.isNotEmpty)
            'property_id': propertyId,
        },
      );
      final pets = await MyStaysService.getMyPets();

      if (mounted) {
        final data = occupantsResponse?['data'];
        final tenantsList = <Occupant>[];
        final occupantsList = <Occupant>[];

        if (data is Map<String, dynamic>) {
          final seenTenantIds = <String>{};
          final seenOccupantIds = <String>{};

          void addTenant(Occupant occupant) {
            final id = occupant.id;
            if (id != null && id.isNotEmpty && !seenTenantIds.add(id)) return;
            tenantsList.add(occupant);
          }

          void addOccupant(Occupant occupant) {
            final id = occupant.id;
            if (id != null && id.isNotEmpty && !seenOccupantIds.add(id)) return;
            occupantsList.add(occupant);
          }

          // Tenants section: data.tenant (logged-in user) first.
          final tenantJson = data['tenant'];
          if (tenantJson is Map<String, dynamic>) {
            addTenant(Occupant.fromJson({...tenantJson, 'is_primary': true}));
          }

          // People live inside data.reserves[]: primary_tenant + tenants[]
          // go to the Tenants section, occupants[] to the Occupants section.
          final reserves = data['reserves'];
          if (reserves is List) {
            for (final reserve in reserves) {
              if (reserve is! Map<String, dynamic>) continue;

              final primaryTenant = reserve['primary_tenant'];
              if (primaryTenant is Map<String, dynamic>) {
                addTenant(
                  Occupant.fromJson({...primaryTenant, 'is_primary': true}),
                );
              }

              final tenantsArray = reserve['tenants'];
              if (tenantsArray is List) {
                tenantsArray
                    .whereType<Map<String, dynamic>>()
                    .map(Occupant.fromJson)
                    .forEach(addTenant);
              }

              final occupantsArray = reserve['occupants'];
              if (occupantsArray is List) {
                occupantsArray
                    .whereType<Map<String, dynamic>>()
                    .map(Occupant.fromJson)
                    .forEach(addOccupant);
              }
            }
          }
        }

        setState(() {
          _tenants = tenantsList;
          _occupants = occupantsList;
          _pets = pets;
          _peopleLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _peopleLoading = false);
    }
  }

  bool _isDocUploaded(String docType) {
    return _leaseDocuments.any(
      (d) => d.documentType == docType && d.isUploaded,
    );
  }

  Future<void> _uploadDocument(String docType) async {
    final stayId = widget.tenantStayId;
    if (stayId == null || stayId.isEmpty) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _uploadingDoc = true);
    try {
      await MyStaysService.uploadLeaseDocument(
        tenantStayId: stayId,
        documentType: docType,
        file: File(picked.path),
      );
      await _loadDocuments();
    } finally {
      if (mounted) setState(() => _uploadingDoc = false);
    }
  }

  /// Open the dedicated utility upload screen (electricity/water/gas/hot-water),
  /// seeding it with any already-uploaded file, then refresh the list when it
  /// pops so the tile's uploaded/required state stays in sync.
  Future<void> _openUtilityScreen(
    UtilityType type,
    String docType,
  ) async {
    String? existingUrl;
    for (final d in _leaseDocuments) {
      if (d.documentType == docType &&
          d.isUploaded &&
          d.imageUrl != null &&
          d.imageUrl!.isNotEmpty) {
        existingUrl = d.imageUrl;
        break;
      }
    }
    await Navigator.push(
      context,
      UtilityDocumentUploadScreen.route(
        type,
        tenantStayId: widget.tenantStayId,
        existingUrl: existingUrl,
      ),
    );
    await _loadDocuments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).offerInfoLeaseInformation,
      ),
      extendBody: widget.buttonshow == true,
      bottomNavigationBar: widget.buttonshow == true ? _buildActionBar() : null,
      body: Column(
        children: [
          SizedBox(
            height: 40.h,
            child: TabBar(
              onTap: (value) => setState(() {}),
              controller: _tabController,
              isScrollable: false,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(color: AppColors.primaryText, width: 2),
              ),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.label,
              labelPadding: EdgeInsets.zero,
              labelColor: AppColors.primaryText,
              unselectedLabelColor: AppColors.lightText,
              tabs: List.generate(
                3,
                (index) => SizedBox(
                  width: getScreenWidth() / 3,
                  child: Stack(
                    alignment: AlignmentGeometry.xy(1.3, -1),
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            [
                              AppLocalizations.of(context).offerInfoTabInformation,
                              AppLocalizations.of(context).offerInfoTabDocuments,
                              AppLocalizations.of(context).offerInfoTabPeoplePets,
                            ][index],
                            style: _tabController.index == index
                                ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                                : AppTextStyleSU.regular16(AppColors.primaryText),
                          ),
                        ),
                      ),
                      if (index == 1 &&
                          widget.status !=
                              OfferStatus.active.getFormattedStatus())
                        Positioned(
                          top: 5,
                          right: 10,
                          child: SvgPicture.string(
                            '''<svg width="11" height="11" viewBox="0 0 11 11" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.5 3.5V5.5M5.5 7.5H5.505M10.5 5.5C10.5 8.26142 8.26142 10.5 5.5 10.5C2.73858 10.5 0.5 8.26142 0.5 5.5C0.5 2.73858 2.73858 0.5 5.5 0.5C8.26142 0.5 10.5 2.73858 10.5 5.5Z" stroke="#E7000B" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              controller: _tabController,
              children: [
                _buildInfoTab(),
                _buildDocumentsTab(),
                _buildPeopleTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // INFORMATION TAB
  // ─────────────────────────────────────────────────────────────

  Widget _buildInfoTab() {
    if (_infoLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final lease = _lease;
    final prop = _propertyDetails;
    final pd2 = prop?.propertyDetails2;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          32.verticalSpace,
          Text("Lease Summary",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
          24.verticalSpace,
          _infoRow("Monthly rent",
              lease?.formatAmount(lease.monthlyRent) ?? '-'),
          28.verticalSpace,
          _infoRow("Additional prepaid rent",
              lease?.formatAmount(lease.firstMonthRent) ?? '-'),
          28.verticalSpace,
          _infoRow("Lease no.", lease?.leaseNumber ?? '-'),
          28.verticalSpace,
          _infoRow("Monthly rent due", lease?.rentDueDayLabel ?? '-'),
          28.verticalSpace,
          _infoRow(
              "Move-In-date", lease?.formatDate(lease.moveInDate) ?? '-'),
          28.verticalSpace,
          _infoRow(
              "Lease end date", lease?.formatDate(lease.endDate) ?? '-'),
          28.verticalSpace,
          _infoRow("Renewable terms", lease?.leaseTypeLabel ?? '-'),

          32.verticalSpace,
          Text("Deposits & Pre-payments",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
          24.verticalSpace,
          _infoRow("Last months rent",
              lease?.formatAmount(lease.lastMonthRent) ?? '-'),
          28.verticalSpace,
          _infoRow("Key Deposit",
              lease?.formatAmount(lease.keyDeposit) ?? '-'),
          28.verticalSpace,
          _infoRow("Pre-payment of rent",
              lease?.formatAmount(lease.firstMonthRent) ?? '-'),
          if (lease?.securityDeposit != null) ...[
            28.verticalSpace,
            _infoRow("Security Deposit",
                lease!.formatAmount(lease.securityDeposit)),
          ],
          if (lease?.petDeposit != null) ...[
            28.verticalSpace,
            _infoRow("Pet Deposit", lease!.formatAmount(lease.petDeposit)),
          ],

          32.verticalSpace,
          Text("Parking and Storage",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
          24.verticalSpace,
          Row(
            children: [
              SvgIcon(
                  assetPath: ImagePath.unitParkingIcon,
                  height: 30.h,
                  width: 30.w),
              16.horizontalSpace,
              Expanded(
                child: Text("Parking",
                    style: AppTextStyleSU.regular16(AppColors.primaryText)),
              ),
              Text(
                prop?.parkingGarage?.toInt().toString() ?? '-',
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
          28.verticalSpace,
          Row(
            children: [
              SvgIcon(
                  assetPath: ImagePath.unitLockerIcon,
                  height: 30.h,
                  width: 30.w),
              16.horizontalSpace,
              Expanded(
                child: Text("Storage/locker",
                    style: AppTextStyleSU.regular16(AppColors.primaryText)),
              ),
              Text(
                prop?.lockerStorage?.toInt().toString() ?? '-',
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),

          32.verticalSpace,
          Text("Included Utilities",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
          24.verticalSpace,
          _buildUtilityRow(
            "assets/my_stays/electricity.png",
            'Electricity',
            pd2?.electricityIncludedPercentage?.toInt() ?? 0,
            pd2?.electricityProvider ?? '',
          ),
          _buildUtilityRow(
            "assets/my_stays/water.png",
            'Water',
            pd2?.waterIncludedPercentage?.toInt() ?? 0,
            pd2?.waterProvider ?? '',
          ),
          _buildUtilityRow(
            "assets/my_stays/gas.png",
            'Gas',
            pd2?.gasIncludedPercentage?.toInt() ?? 0,
            pd2?.gasProvider ?? '',
          ),
          _buildUtilityRow(
            "assets/my_stays/hotwater.png",
            'Hot water tank',
            pd2?.hotWaterTankIncludedPercentage?.toInt() ?? 0,
            pd2?.hotWaterTankProvider ?? '',
          ),
          _buildUtilityRow(
            "assets/my_stays/wifi.png",
            'Internet',
            pd2?.internetIncludedPercentage?.toInt() ?? 0,
            pd2?.internetProvider ?? '',
          ),
          _buildUtilityRow(
            "assets/my_stays/tv.png",
            'Cable TV',
            pd2?.cableTvIncludedPercentage?.toInt() ?? 0,
            pd2?.cableTvProvider ?? '',
          ),

          if (lease?.specialConditions?.isNotEmpty == true) ...[
            32.verticalSpace,
            Text("Contingencies",
                style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
            24.verticalSpace,
            Text(
              lease!.specialConditions!,
              style: AppTextStyleSU.regular16(AppColors.subTextColor)
                  .copyWith(height: 1.3),
            ),
            24.verticalSpace,
          ],
          widget.buttonshow == true ? 100.verticalSpace : 0.verticalSpace,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTextStyleSU.regular16(AppColors.subTextColor)),
        Text(value,
            style: AppTextStyleSU.regular16(AppColors.primaryText)),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // DOCUMENTS TAB
  // ─────────────────────────────────────────────────────────────

  Widget _buildDocumentsTab() {
    if (widget.status == OfferStatus.approved.getFormattedStatus()) {
      return _approvedDocuments();
    }
    if (widget.status == OfferStatus.active.getFormattedStatus() ||
        widget.status == OfferStatus.noticeGiven.getFormattedStatus()) {
      return _activeDocuments();
    }
    return _defaultDocuments();
  }

  Widget _approvedDocuments() => _docsLoading
      ? const Center(child: CircularProgressIndicator())
      : SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Lease Documents",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              24.verticalSpace,
              ..._docTypes.map((doc) => _buildLiveDocRow(
                    docType: doc['type']!,
                    label: doc['label']!,
                    icon: _docIcon(doc['type']!),
                    onTap: () => _handleDocTap(doc['type']!, doc['label']!),
                  )),
            ],
          ),
        );

  Widget _activeDocuments() => _docsLoading
      ? const Center(child: CircularProgressIndicator())
      : SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Lease Documents",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              24.verticalSpace,
              _buildLeaseDocRow(
                icon: _docIcon('LEASE_AGREEMENT'),
                title: "Lease Agreements",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LeaseAgreementsDetailView(
                      status: widget.status,
                      propertyId: widget.propertyId,
                    ),
                  ),
                ),
              ),
              _buildLeaseDocRow(
                icon: _docIcon('LEGAL_NOTICE'),
                title: "Legal Notices",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          LegalNoticesView(propertyId: widget.propertyId)),
                ),
              ),
              _buildLeaseDocRow(
                icon: _docIcon('TENANT_INSURANCE'),
                title: "Tenant Insurance",
                showRequired: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const TenantInsuranceOverviewScreen()),
                ),
              ),
              ..._docTypes
                  .where((d) =>
                      d['type'] != 'LEASE_AGREEMENT' &&
                      d['type'] != 'TENANT_INSURANCE')
                  .map((doc) => _buildLiveDocRow(
                        docType: doc['type']!,
                        label: doc['label']!,
                        icon: _docIcon(doc['type']!),
                        onTap: () =>
                            _handleDocTap(doc['type']!, doc['label']!),
                      )),

              42.verticalSpace,
              Text("Tenant Documents",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              12.verticalSpace,
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular16(AppColors.subTextColor)
                      .copyWith(letterSpacing: 0.32, height: 22 / 16),
                  children: [
                    const TextSpan(
                        text:
                            "Each tenant must upload their required documents for review. "),
                    TextSpan(
                      text: "Tap Notify ",
                      style: AppTextStyleSU.semiBold16(AppColors.subTextColor)
                          .copyWith(letterSpacing: 0.32, height: 22 / 16),
                    ),
                    const TextSpan(text: "to send a reminder."),
                  ],
                ),
              ),
              16.verticalSpace,
              if (_peopleLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                // _tenants[0] = data.tenant (current user) → upload action
                // _tenants[1+] = data.tenants[] → notify action
                ..._tenants.asMap().entries.map((e) => Column(children: [
                      if (e.key > 0) 24.verticalSpace,
                      _buildTenantDocRow(
                        profileUrl: e.value.profilePhoto,
                        name: e.value.displayNameShort,
                        hasVerifyTick: e.value.isVerified,
                        actionType:
                            e.key == 0 ? "upload" : _notifyActionFor(e.value),
                        onAction: e.key == 0
                            ? () => NavigationService.navigateTo(
                                AppRoutes.documentsView)
                            : () => _notifyToSign(e.value),
                      ),
                    ])),
                ..._occupants.map((o) => Column(children: [
                      24.verticalSpace,
                      _buildTenantDocRow(
                        profileUrl: o.profilePhoto,
                        name: o.displayNameShort,
                        hasVerifyTick: o.isVerified,
                        actionType: _notifyActionFor(o),
                        onAction: () => _notifyToSign(o),
                      ),
                    ])),
              ],
              widget.buttonshow == true ? 100.verticalSpace : 0.verticalSpace,
            ],
          ),
        );

  Widget _defaultDocuments() => _docsLoading
      ? const Center(child: CircularProgressIndicator())
      : SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Lease documents",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              32.verticalSpace,
              _buildLeaseDocRow(
                icon: _docIcon('LEASE_AGREEMENT'),
                title: "Lease Agreements",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => LeaseAgreementsDetailView(
                          propertyId: widget.propertyId)),
                ),
              ),
              42.verticalSpace,
              Text("Tenant Documents",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              12.verticalSpace,
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular16(AppColors.subTextColor)
                      .copyWith(letterSpacing: 0.32, height: 22 / 16),
                  children: [
                    const TextSpan(
                        text:
                            "Each tenant must upload their required documents for review. "),
                    TextSpan(
                      text: "Tap Notify ",
                      style: AppTextStyleSU.semiBold16(AppColors.subTextColor)
                          .copyWith(letterSpacing: 0.32, height: 22 / 16),
                    ),
                    const TextSpan(text: "to send a reminder."),
                  ],
                ),
              ),
              16.verticalSpace,
              if (_peopleLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                // _tenants[0] = data.tenant (current user) → upload action
                // _tenants[1+] = data.tenants[] → notify action
                ..._tenants.asMap().entries.map((e) => Column(children: [
                      if (e.key > 0) 24.verticalSpace,
                      _buildTenantDocRow(
                        profileUrl: e.value.profilePhoto,
                        name: e.value.displayNameShort,
                        hasVerifyTick: e.value.isVerified,
                        actionType:
                            e.key == 0 ? "upload" : _notifyActionFor(e.value),
                        onAction: e.key == 0
                            ? () => NavigationService.navigateTo(
                                AppRoutes.documentsView)
                            : () => _notifyToSign(e.value),
                      ),
                    ])),
                ..._occupants.map((o) => Column(children: [
                      24.verticalSpace,
                      _buildTenantDocRow(
                        profileUrl: o.profilePhoto,
                        name: o.displayNameShort,
                        hasVerifyTick: o.isVerified,
                        actionType: _notifyActionFor(o),
                        onAction: () => _notifyToSign(o),
                      ),
                    ])),
              ],
              widget.buttonshow == true ? 100.verticalSpace : 0.verticalSpace,
            ],
          ),
        );

  Widget _buildLiveDocRow({
    required String docType,
    required String label,
    required Widget icon,
    required VoidCallback onTap,
  }) {
    final uploaded = _isDocUploaded(docType);
    return _buildLeaseDocRow(
      icon: icon,
      title: label,
      showRequired: !uploaded,
      onTap: uploaded ? onTap : () => _uploadDocument(docType),
    );
  }

  void _handleDocTap(String docType, String label) {
    switch (docType) {
      case 'LEASE_AGREEMENT':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => LeaseAgreementsDetailView(
                  status: widget.status, propertyId: widget.propertyId)),
        );
        break;
      case 'TENANT_INSURANCE':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TenantInsuranceOverviewScreen()),
        );
        break;
      case 'ELECTRICITY':
        _openUtilityScreen(UtilityType.electricity, docType);
        break;
      case 'WATER_TRANSFER':
        _openUtilityScreen(UtilityType.water, docType);
        break;
      case 'GAS_TRANSFER':
        _openUtilityScreen(UtilityType.gas, docType);
        break;
      case 'HOT_WATER_TANK':
        _openUtilityScreen(UtilityType.hotWaterTank, docType);
        break;
      default:
        _uploadDocument(docType);
    }
  }

  Widget _docIcon(String docType) {
    switch (docType) {
      case 'LEASE_AGREEMENT':
      case 'LEGAL_NOTICE':
        return SvgPicture.string('''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25.3333 15.9987V10.6654C25.3333 6.89473 25.3333 5.00806 24.1613 3.8374C22.9907 2.66406 21.104 2.66406 17.3333 2.66406H12C8.22933 2.66406 6.34267 2.66406 5.172 3.8374C4 5.00806 4 6.89473 4 10.6641V21.3307C4 25.1041 4 26.9894 5.172 28.1601C6.34267 29.3321 8.22933 29.3321 12 29.3321H14.6667" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33594 19.9974H14.6693M9.33594 14.6641H20.0026M19.3359 2.66406H10.0026C10.0026 4.5494 10.0026 5.49206 10.5893 6.0774C11.1733 6.66406 12.1159 6.66406 14.0026 6.66406H15.3359C17.2213 6.66406 18.1639 6.66406 18.7493 6.0774C19.3359 5.49206 19.3359 4.5494 19.3359 2.66406ZM20.9853 28.8681L18.6693 29.3307L19.1319 27.0147C19.2253 26.5441 19.4573 26.1134 19.7973 25.7747L25.2173 20.3534C25.33 20.2405 25.4638 20.151 25.6112 20.0899C25.7585 20.0288 25.9164 19.9973 26.0759 19.9973C26.2354 19.9973 26.3934 20.0288 26.5407 20.0899C26.6881 20.151 26.8219 20.2405 26.9346 20.3534L27.6466 21.0654C27.7595 21.1781 27.849 21.3119 27.9101 21.4593C27.9712 21.6066 28.0027 21.7646 28.0027 21.9241C28.0027 22.0836 27.9712 22.2415 27.9101 22.3889C27.849 22.5362 27.7595 22.67 27.6466 22.7827L22.2266 28.2027C21.8887 28.5437 21.4563 28.7754 20.9853 28.8681Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''');
      case 'TENANT_INSURANCE':
        return SvgPicture.string('''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.33203 24.6396L6.91832 29.2956C7.73983 29.9795 8.77506 30.354 9.84403 30.3539H24.5709C25.6223 30.3539 26.4749 29.5013 26.4749 28.4498C26.4749 26.347 24.7697 24.6396 22.6646 24.6396H12.4269M19.0052 2.35385C18.7021 2.35385 18.4114 2.47426 18.1971 2.68858C17.9827 2.90291 17.8623 3.1936 17.8623 3.49671V6.71271H14.6486C14.3455 6.71271 14.0548 6.83311 13.8405 7.04744C13.6262 7.26177 13.5057 7.55246 13.5057 7.85556V11.5698C13.5057 11.873 13.6262 12.1636 13.8405 12.378C14.0548 12.5923 14.3455 12.7127 14.6486 12.7127H17.8623V15.9264C17.8623 16.2295 17.9827 16.5202 18.1971 16.7345C18.4114 16.9489 18.7021 17.0693 19.0052 17.0693H22.7195C23.0226 17.0693 23.3133 16.9489 23.5276 16.7345C23.7419 16.5202 23.8623 16.2295 23.8623 15.9264V12.7127H27.076C27.3791 12.7127 27.6698 12.5923 27.8842 12.378C28.0985 12.1636 28.2189 11.873 28.2189 11.5698V7.85556C28.2189 7.55246 28.0985 7.26177 27.8842 7.04744C27.6698 6.83311 27.3791 6.71271 27.076 6.71271H23.8623V3.49442C23.8623 3.19132 23.7419 2.90062 23.5276 2.6863C23.3133 2.47197 23.0226 2.35156 22.7195 2.35156L19.0052 2.35385Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8.18917 22.3549L9.90346 24.0692C10.1286 24.2943 10.3958 24.4729 10.69 24.5947C10.9841 24.7166 11.2994 24.7793 11.6177 24.7793C11.9361 24.7793 12.2514 24.7166 12.5455 24.5947C12.8396 24.4729 13.1069 24.2943 13.332 24.0692C13.5572 23.8441 13.7357 23.5768 13.8576 23.2827C13.9794 22.9885 14.0421 22.6733 14.0421 22.3549C14.0421 22.0365 13.9794 21.7213 13.8576 21.4271C13.7357 21.133 13.5572 20.8657 13.332 20.6406L10.6715 17.9801C9.81435 17.1227 8.65178 16.6409 7.43946 16.6406H1.33203" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''');
      case 'ELECTRICITY':
        return SvgPicture.asset(ImagePath.electricityIcon);
      case 'WATER_TRANSFER':
        return SvgPicture.asset(ImagePath.unitWaterIcon);
      case 'GAS_TRANSFER':
        return SvgPicture.asset(ImagePath.unitGasIcon);
      case 'HOT_WATER_TANK':
        return SvgPicture.asset(ImagePath.unitHotWaterTankIcon);
      default:
        return SvgPicture.asset(ImagePath.electricityIcon);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // PEOPLE & PETS TAB
  // ─────────────────────────────────────────────────────────────

  Widget _buildPeopleTab() {
    if (_peopleLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // _tenants = data.tenant + reserves[].primary_tenant/tenants[] (tenant-account holders)
    // _occupants = reserves[].occupants[] from my-occupants (added occupants)

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            44.verticalSpace,
            if (_tenants.isNotEmpty) ...[
              Text("Tenants",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              32.verticalSpace,
              Column(
                children: _tenants
                    .map((t) => Padding(
                          padding: EdgeInsets.only(bottom: 24.h),
                          child: _buildTenantRow(
                            profileUrl: t.profilePhoto,
                            name: t.displayNameShort,
                            hasVerifyTick: t.isVerified,
                            onTap: () => NavigationService.navigateTo(
                              AppRoutes.accountDetailsView,
                              arguments: {"initialIndex": 0},
                            ),
                          ),
                        ))
                    .toList(),
              ),
              32.verticalSpace,
            ],

            if (_occupants.isNotEmpty) ...[
              Text("Occupants",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              16.verticalSpace,
              Column(
                children: _occupants
                    .map((o) => Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _buildTenantRow(
                            profileUrl: o.profilePhoto,
                            name: o.displayNameShort,
                            hasVerifyTick: o.isVerified,
                            onTap: () {},
                          ),
                        ))
                    .toList(),
              ),
              32.verticalSpace,
            ],

            if (_pets.isNotEmpty) ...[
              Text("Pets",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              16.verticalSpace,
              Column(
                children: _pets
                    .map((pet) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PetInfoDetailView(
                                  name: pet.petName ??
                                      pet.animalDescription ??
                                      '',
                                  type: pet.petType ?? '',
                                  breed: pet.breedType ?? '',
                                  weight: pet.weight ?? '',
                                  gender: pet.gender ?? '',
                                  neutered:
                                      pet.isNeutered == true ? 'Yes' : 'No',
                                  imageUrl: pet.profilePhoto,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                pet.profilePhoto != null &&
                                        pet.profilePhoto!.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(24.r),
                                        child: AppCacheImage(
                                          url: pet.profilePhoto!,
                                          height: 48.h,
                                          width: 48.w,
                                        ),
                                      )
                                    : _petAvatar(48.w),
                                10.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    pet.displayName,
                                    style: AppTextStyleSU.regular18(
                                        AppColors.primaryText),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios_outlined,
                                    size: 16,
                                    color: AppColors.primaryText),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              ),
              32.verticalSpace,
            ],

            widget.buttonshow == true ? 100.verticalSpace : 0.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildTenantRow({
    String? profileUrl,
    required String name,
    required bool hasVerifyTick,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Stack(
            alignment: AlignmentGeometry.xy(.8, .9),
            children: [
              profileUrl != null && profileUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(44.r),
                      child: AppCacheImage(
                          url: profileUrl, height: 88.h, width: 88.w),
                    )
                  : _defaultAvatar(88.h, 88.w),
              if (hasVerifyTick)
                SvgIcon(assetPath: ImagePath.blueVerifyTickIcon),
            ],
          ),
          SizedBox(width: 12),
          Text(name,
              style: AppTextStyleSU.regular18(AppColors.primaryText)),
          Spacer(),
          Icon(Icons.arrow_forward_ios_outlined, size: 16),
        ],
      ),
    );
  }

  // Generic circular pet placeholder (no per-type assets available).
  Widget _petAvatar(double size) {
    return Container(
      height: size,
      width: size,
      decoration: const BoxDecoration(
        color: Color(0xFFF6F7F8),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.24),
        child: SvgPicture.asset(ImagePath.pets, fit: BoxFit.contain),
      ),
    );
  }

  Widget _defaultAvatar(double h, double w) {
    return Container(
      height: h,
      width: w,
      decoration: const BoxDecoration(
        color: Color(0xFFF6F7F8),
        shape: BoxShape.circle,
      ),
      child: SvgPicture.string(
        '''<svg width="92" height="92" viewBox="0 0 92 92" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="2" y="2" width="88" height="88" rx="44" fill="#F6F7F8"/>
<path d="M58.8307 40.5052C58.8307 38.8199 58.4988 37.1511 57.8538 35.5941C57.2089 34.0371 56.2636 32.6224 55.0719 31.4307C53.8802 30.239 52.4655 29.2937 50.9085 28.6488C49.3515 28.0038 47.6827 27.6719 45.9974 27.6719C44.3121 27.6719 42.6433 28.0038 41.0863 28.6488C39.5293 29.2937 38.1145 30.239 36.9229 31.4307C35.7312 32.6224 34.7859 34.0371 34.1409 35.5941C33.496 37.1511 33.1641 38.8199 33.1641 40.5052C33.1641 43.9088 34.5161 47.173 36.9229 49.5797C39.3296 51.9865 42.5938 53.3385 45.9974 53.3385C49.401 53.3385 52.6652 51.9865 55.0719 49.5797C57.4786 47.173 58.8307 43.9088 58.8307 40.5052Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M82.6654 46.0026C82.6654 25.7516 66.2497 9.33594 45.9987 9.33594C25.7477 9.33594 9.33203 25.7516 9.33203 46.0026C9.33203 66.2536 25.7477 82.6693 45.9987 82.6693C66.2497 82.6693 82.6654 66.2536 82.6654 46.0026Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M68 75.3359C68 69.5012 65.6822 63.9054 61.5564 59.7796C57.4306 55.6538 51.8348 53.3359 46 53.3359C40.1652 53.3359 34.5695 55.6538 30.4437 59.7796C26.3179 63.9054 24 69.5012 24 75.3359" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
        fit: BoxFit.contain,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // SHARED WIDGETS
  // ─────────────────────────────────────────────────────────────

  Widget _buildLeaseDocRow({
    required Widget icon,
    required String title,
    bool showRequired = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: SizedBox(
          height: 48.h,
          child: Row(
            children: [
              SizedBox(width: 50.w, height: 50.h, child: Center(child: icon)),
              12.horizontalSpace,
              Expanded(
                child: Text(title,
                    style: AppTextStyleSU.regular18(AppColors.primaryText)),
              ),
              if (showRequired) ...[
                Text(
                  AppLocalizations.of(context).offerInfoRequired,
                  style: AppTextStyleSU.regular12(
                    AppColors.errorTextColor,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
                8.horizontalSpace,
              ],
              if (_uploadingDoc && showRequired)
                SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
              else
                Icon(Icons.arrow_forward_ios_outlined, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTenantDocRow({
    String? profileUrl,
    required String name,
    required bool hasVerifyTick,
    required String actionType,
    required VoidCallback onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Stack(
              alignment: AlignmentGeometry.xy(.8, .9),
              children: [
                profileUrl != null && profileUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(44.r),
                        child: AppCacheImage(
                            url: profileUrl, height: 88.h, width: 88.w),
                      )
                    : _defaultAvatar(92.h, 92.w),
                if (hasVerifyTick)
                  SvgIcon(assetPath: ImagePath.blueVerifyTickIcon),
              ],
            ),
            10.horizontalSpace,
            Text(name.capitalize(),
                textAlign: TextAlign.right,
                style: AppTextStyleSU.regular18(AppColors.primaryText)),
          ],
        ),
        GestureDetector(onTap: onAction, child: _buildDocAction(actionType)),
      ],
    );
  }

  Widget _buildDocAction(String actionType) {
    switch (actionType) {
      case "completed":
        return Padding(
          padding: EdgeInsets.all(8),
          child: SvgPicture.string(
            '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.5 12L10.5 15L16.5 9M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            height: 24.h,
            width: 24.w,
          ),
        );
      case "notify":
        return Row(
          children: [
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79642 17.4974C8.38403 18.016 9.15591 18.3307 10.0013 18.3307C10.8466 18.3307 11.6185 18.016 12.2061 17.4974M15.0013 6.66406C15.0013 5.33798 14.4745 4.06621 13.5368 3.12853C12.5991 2.19085 11.3274 1.66406 10.0013 1.66406C8.6752 1.66406 7.40343 2.19085 6.46574 3.12853C5.52806 4.06621 5.00128 5.33798 5.00128 6.66406C5.00128 9.23922 4.35167 11.0024 3.626 12.1686C3.01388 13.1523 2.70783 13.6442 2.71905 13.7814C2.73147 13.9333 2.76366 13.9912 2.88609 14.082C2.99666 14.1641 3.4951 14.1641 4.49199 14.1641H15.5106C16.5075 14.1641 17.0059 14.1641 17.1165 14.082C17.2389 13.9912 17.2711 13.9333 17.2835 13.7814C17.2947 13.6442 16.9887 13.1523 16.3766 12.1686C15.6509 11.0024 15.0013 9.23922 15.0013 6.66406Z" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              height: 20.h,
              width: 20.w,
            ),
            8.horizontalSpace,
            Text("Notify",
                style: AppTextStyleSU.regular16(AppColors.newPrimaryColor)),
          ],
        );
      case "notifying":
        return Row(
          children: [
            SizedBox(
              height: 20.h,
              width: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.newPrimaryColor,
              ),
            ),
            8.horizontalSpace,
            Text("Notify",
                style: AppTextStyleSU.regular16(AppColors.newPrimaryColor)),
          ],
        );
      case "notified":
        return Row(
          children: [
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79642 17.4974C8.38403 18.016 9.15591 18.3307 10.0013 18.3307C10.8466 18.3307 11.6185 18.016 12.2061 17.4974M15.0013 6.66406C15.0013 5.33798 14.4745 4.06621 13.5368 3.12853C12.5991 2.19085 11.3274 1.66406 10.0013 1.66406C8.6752 1.66406 7.40343 2.19085 6.46574 3.12853C5.52806 4.06621 5.00128 5.33798 5.00128 6.66406C5.00128 9.23922 4.35167 11.0024 3.626 12.1686C3.01388 13.1523 2.70783 13.6442 2.71905 13.7814C2.73147 13.9333 2.76366 13.9912 2.88609 14.082C2.99666 14.1641 3.4951 14.1641 4.49199 14.1641H15.5106C16.5075 14.1641 17.0059 14.1641 17.1165 14.082C17.2389 13.9912 17.2711 13.9333 17.2835 13.7814C17.2947 13.6442 16.9887 13.1523 16.3766 12.1686C15.6509 11.0024 15.0013 9.23922 15.0013 6.66406Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              height: 20.h,
              width: 20.w,
            ),
            8.horizontalSpace,
            Text("Notified",
                style: AppTextStyleSU.regular16(AppColors.subTextColor)),
          ],
        );
      default: // "upload"
        return Row(
          children: [
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.33464 13.5352C2.32965 12.8625 1.66797 11.7168 1.66797 10.4167C1.66797 8.46369 3.16089 6.85941 5.06775 6.68281C5.45781 4.31011 7.51817 2.5 10.0013 2.5C12.4844 2.5 14.5448 4.31011 14.9348 6.68281C16.8417 6.85941 18.3346 8.46369 18.3346 10.4167C18.3346 11.7168 17.673 12.8625 16.668 13.5352M6.66797 13.3333L10.0013 10M10.0013 10L13.3346 13.3333M10.0013 10V17.5" stroke="#176FEB" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
              height: 20.h,
              width: 20.w,
            ),
            8.horizontalSpace,
            Text("Upload",
                style: AppTextStyleSU.regular16(AppColors.newPrimaryColor)),
          ],
        );
    }
  }

  Widget _buildUtilityRow(
    String image,
    String name,
    int percentage,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image(image: AssetImage(image), height: 30.h, width: 30.w),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: AppTextStyleSU.regular16(AppColors.primaryText)),
                if (subtitle.isNotEmpty) ...[
                  4.verticalSpace,
                  Text(subtitle,
                      style: AppTextStyleSU.regular14(AppColors.lightText)),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: percentage == 0 ? 2 / 100 : percentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Color(0xFF001D3D)),
                  strokeWidth: 3,
                ),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: percentage == 0 ? "00" : '$percentage',
                      style: AppTextStyleSU.semiBold12(const Color(0xFF001D3D)),
                      children: [
                        TextSpan(
                          text: '%',
                          style: AppTextStyleSU.semiBold10(
                              const Color(0xFF001D3D)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // BOTTOM ACTION BAR
  // ─────────────────────────────────────────────────────────────

  Widget _buildActionBar() {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(8.r),
        topRight: Radius.circular(8.r),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: AppColors.newSurfaceColor.withValues(alpha: 0.5),
          child: SafeArea(
            top: false,
            child: Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        OfferActionBottomSheet.showSheet(
                          context,
                          onDecline: () async {
                            var result =
                                await OfferDeclineConfirmationDialog.show(
                              context,
                              declineOfferFrom: DeclineOfferFrom.owner,
                            );
                            if (result) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                OfferReservationView.route(
                                  '',
                                  'e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2',
                                ),
                                (route) =>
                                    route.settings.name ==
                                    AppRoutes.bottomNavigationBarView,
                              );
                            }
                          },
                          onCounter: () {
                            final lease = _lease;
                            Navigator.of(context).push(
                              CounterOfferView.route(
                                onNextPressed: () {
                                  NavigationService.navigateTo(
                                    AppRoutes.offerToLeaseView,
                                    arguments: {
                                      'directlyOpenOfferDetail': true,
                                      'offerStatus': OfferStatus.pending
                                          .getFormattedStatus(),
                                    },
                                  );
                                },
                                counterOfferType: CounterOfferType.owners,
                                currentRent: lease != null
                                    ? "  ${lease.formatAmount(lease.monthlyRent)} / month"
                                    : null,
                                currentMoveInDate: lease?.moveInDate != null
                                    ? "  ${lease!.formatDate(lease.moveInDate)}"
                                    : null,
                                currentLeaseTerm: lease != null
                                    ? "  ${lease.leaseTypeLabel}"
                                    : null,
                                currentRequest:
                                    lease?.specialConditions?.isNotEmpty == true
                                        ? "\n\n${lease!.specialConditions}"
                                        : null,
                              ),
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.textWhiteColor, width: 1.5),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppLocalizations.of(context).offerInfoDecline,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        NavigationService.navigateTo(
                          AppRoutes.offerToLeaseView,
                          arguments: {
                            'directlyOpenOfferDetail': true,
                            'offerStatus':
                                OfferStatus.approved.getFormattedStatus(),
                          },
                        );
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: AppColors.newPrimaryColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        alignment: Alignment.center,
                        child: Text("Accept",
                            style: AppTextStyleSU.semiBold18(
                                AppColors.textWhiteColor)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
