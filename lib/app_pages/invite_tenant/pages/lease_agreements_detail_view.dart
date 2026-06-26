import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_sign_agreement_page.dart';
import 'package:revun/app_pages/invite_tenant/pages/signed_document_viewer.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/signing_document.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class LeaseAgreementsDetailView extends StatefulWidget {
  final String? status;

  /// Scopes the for-signing lookup to a single property.
  final String? propertyId;

  const LeaseAgreementsDetailView({super.key, this.status, this.propertyId});

  @override
  State<LeaseAgreementsDetailView> createState() =>
      _LeaseAgreementsDetailViewState();
}

class _LeaseAgreementsDetailViewState extends State<LeaseAgreementsDetailView> {
  SigningDocument? _document;
  DocumentSignatures? _signaturesData;
  bool _isLoading = true;
  bool _isSendingReminder = false;

  /// True once a signature was submitted from this screen, so the previous
  /// screen can refresh its signing-progress indicator when this one pops.
  bool _didSign = false;

  final Map<int, bool> _expandedSigners = {};

  static final _dateFmt = DateFormat('MMM d, yyyy h:mm a');

  bool get _isApproved =>
      widget.status == OfferStatus.approved.getFormattedStatus();

  /// The reminder bar belongs to the document initiator (owner/realtor), who
  /// nudges the parties still waiting to sign — not to the signers themselves.
  bool get _isOwner {
    final role = AuthCubit.getSelectedRole();
    return role == 'OWNER' || role == 'REALTOR';
  }

  bool get _hasPendingSigners =>
      _signaturesData?.signatures.any((s) => !s.isSigned) ?? false;

  bool get _showReminderBar =>
      _isOwner && !_isApproved && !_isLoading && _hasPendingSigners;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final docs = await MyStaysService.getDocumentsForSigning(
        documentType: 'LEASE_AGREEMENT',
        propertyId: widget.propertyId,
      );
      if (docs.isNotEmpty && docs.first.id != null) {
        final doc = docs.first;
        final sigs = await MyStaysService.getDocumentSignatures(doc.id!);
        if (mounted) {
          setState(() {
            _document = doc;
            _signaturesData = sigs;
          });
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDate(DateTime? dt) =>
      dt != null ? _dateFmt.format(dt.toLocal()) : '-';

  Future<void> _sendReminder() async {
    final id = _document?.id;
    if (id == null || id.isEmpty || _isSendingReminder) return;

    setState(() => _isSendingReminder = true);
    final response = await MyStaysService.notifyPendingSigners(id);
    if (!mounted) return;
    setState(() => _isSendingReminder = false);

    final success = response != null &&
        (response['success'] == true || response['status'] == true);
    ShowAppMessage.showToast(
      response?['message']?.toString() ??
          (success
              ? 'Reminder sent to all pending signers.'
              : 'Failed to send reminder.'),
      type: success ? ToastType.success : ToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final signers = _signaturesData?.signatures ?? [];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _didSign);
      },
      child: Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantLeaseAgreementsTitle,
      ),
      bottomNavigationBar:
          !_showReminderBar
              ? null
              : Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).inviteTenantClickPrefix,
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).inviteTenantSendReminder,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryText,
                              ),
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).inviteTenantRemindAllPartiesSuffix,
                            ),
                          ],
                        ),
                      ),
                      16.verticalSpace,
                      GestureDetector(
                        onTap: _isSendingReminder ? null : _sendReminder,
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
                            children: _isSendingReminder
                                ? [
                                    SizedBox(
                                      height: 22.h,
                                      width: 22.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.newPrimaryColor,
                                      ),
                                    ),
                                  ]
                                : [
                                    SvgPicture.string(
                                      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                                      height: 20.h,
                                      width: 20.w,
                                    ),
                                    12.horizontalSpace,
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).inviteTenantSendReminderButton,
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
              ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isApproved)
                  _buildSignedDocuments()
                else
                  _buildPreviewDocument(),

                // Document Overview
                32.verticalSpace,
                Text(
                  AppLocalizations.of(context).inviteTenantDocumentOverview,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
                26.verticalSpace,
                _buildInfoRow(
                  AppLocalizations.of(context).inviteTenantDocumentName,
                  _signaturesData?.documentName ??
                      AppLocalizations.of(
                        context,
                      ).inviteTenantLeaseAgreementsTitle,
                ),
                26.verticalSpace,
                _buildInfoRow(
                  AppLocalizations.of(context).inviteTenantDocumentId,
                  _document?.id ?? '-',
                ),
                if (_signaturesData?.leaseNumber != null &&
                    _signaturesData!.leaseNumber!.isNotEmpty) ...[
                  26.verticalSpace,
                  _buildInfoRow("Lease No.", _signaturesData!.leaseNumber!),
                ],
                26.verticalSpace,
                _buildInfoRow(
                  AppLocalizations.of(context).inviteTenantNoOfSigners,
                  _signaturesData != null
                      ? _signaturesData!.totalSigners.toString()
                      : '-',
                ),
                26.verticalSpace,
                _buildInfoRow(
                  AppLocalizations.of(context).inviteTenantDocumentCreated,
                  _formatDate(
                    _signaturesData?.createdAt ?? _document?.createdAt,
                  ),
                ),
                if (_signaturesData?.isCompleted == true) ...[
                  26.verticalSpace,
                  _buildInfoRow(
                    AppLocalizations.of(context).inviteTenantDocumentCompleted,
                    _formatDate(_document?.updatedAt),
                  ),
                ],

                // Signers
                42.verticalSpace,
                Text(
                  AppLocalizations.of(context).inviteTenantSigners,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
                24.verticalSpace,
                ...List.generate(signers.length, (index) {
                  final signer = signers[index];
                  final isExpanded = _expandedSigners[index] ?? false;
                  final isSigned = signer.isSigned;
                  final hasPhoto =
                      signer.profilePhoto != null &&
                      signer.profilePhoto!.isNotEmpty;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 24.h),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(44.r),
                              child: hasPhoto
                                  ? Image.network(
                                    signer.profilePhoto!,
                                    height: 88.h,
                                    width: 88.w,
                                    fit: BoxFit.cover,
                                    // While the network image is downloading,
                                    // show a loader in the avatar area instead
                                    // of a blank space.
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return SizedBox(
                                        height: 88.h,
                                        width: 88.w,
                                        child: Center(
                                          child: SizedBox(
                                            height: 24.h,
                                            width: 24.w,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.newPrimaryColor,
                                              value: loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (_, __, ___) =>
                                        _buildPlaceholderAvatar(),
                                  )
                                  : _buildPlaceholderAvatar(),
                            ),
                            10.horizontalSpace,
                            Text(
                              signer.displayNameShort ?? '-',
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              signer.progressStatus,
                              style: AppTextStyleSU.regular16(
                                isSigned
                                    ? AppColors.newPrimaryColor
                                    : AppColors.subTextColor,
                              ),
                            ),
                            8.horizontalSpace,
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _expandedSigners[index] = !isExpanded;
                                });
                              },
                              child: Container(
                                height: 40.h,
                                width: 40.w,
                                decoration: BoxDecoration(
                                  color: isExpanded
                                      ? AppColors.dividerColor
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Center(
                                  child: Icon(
                                    isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: AppColors.primaryText,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isExpanded) ...[
                          26.verticalSpace,
                          ..._buildSignerAuditRows(signer),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
      ),
    );
  }

  Widget _buildPlaceholderAvatar() {
    return Container(
      height: 88.h,
      width: 88.w,
      color: AppColors.dividerColor,
      child: Center(
        child: SvgPicture.asset(
          ImagePath.userCircleIcon,
          height: 84.h,
          width: 84.w,
        ),
      ),
    );
  }

  Widget _buildPreviewDocument() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantPreviewDocument,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        16.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: GestureDetector(
            onTap: () async {
              final didSign = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => OfferSignAgreementPage(
                        documentId: _document?.id ?? '',
                        propertyId:
                            widget.propertyId ??
                            _document?.propertyId ??
                            '',
                        documentType:
                            _document?.documentType ?? 'LEASE_AGREEMENT',
                      ),
                ),
              );
              // Came back from signing: refresh the signer list so the person
              // who just signed flips to "Signed", and remember that signing
              // happened so the previous screen can refresh its progress too.
              if (didSign == true && mounted) {
                _didSign = true;
                await _loadData();
              }
            },
            child: Row(
              children: [
                SvgPicture.string(
                  '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.5469 28.181C14.5469 28.181 15.458 23.6344 16.3655 23.6344C17.273 23.6344 18.3115 28.181 19.0935 28.181C19.8755 28.181 20.0665 26.3624 20.9122 26.3624C21.7578 26.3624 21.9379 28.181 22.7308 28.181C23.5238 28.181 25.4588 26.3624 25.4588 26.3624M14.5469 10.9766H25.4588M14.5469 14.9958H25.4588M14.5469 19.0878H25.4588" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M27.2733 6.35938H12.7241C11.2175 6.35938 9.99609 7.58073 9.99609 9.08736V30.9112C9.99609 32.4178 11.2175 33.6392 12.7241 33.6392H27.2733C28.7799 33.6392 30.0013 32.4178 30.0013 30.9112V9.08736C30.0013 7.58073 28.7799 6.35938 27.2733 6.35938Z" stroke="#001D3D" stroke-width="1.75"/>
</svg>
''',
                  height: 40.h,
                  width: 40.w,
                ),
                12.horizontalSpace,
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).inviteTenantLeaseAgreementsTitle,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: SvgPicture.string(
                    '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.42012 12.7132C2.28394 12.4975 2.21584 12.3897 2.17772 12.2234C2.14909 12.0985 2.14909 11.9015 2.17772 11.7766C2.21584 11.6103 2.28394 11.5025 2.42012 11.2868C3.54553 9.50484 6.8954 5 12.0004 5C17.1054 5 20.4553 9.50484 21.5807 11.2868C21.7169 11.5025 21.785 11.6103 21.8231 11.7766C21.8517 11.9015 21.8517 12.0985 21.8231 12.2234C21.785 12.3897 21.7169 12.4975 21.5807 12.7132C20.4553 14.4952 17.1054 19 12.0004 19C6.8954 19 3.54553 14.4952 2.42012 12.7132Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.0004 15C13.6573 15 15.0004 13.6569 15.0004 12C15.0004 10.3431 13.6573 9 12.0004 9C10.3435 9 9.00041 10.3431 9.00041 12C9.00041 13.6569 10.3435 15 12.0004 15Z" stroke="#6A7282" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignedDocuments() {
    final documents = {
      "Form 400": "assets/legal/form_400.pdf",
      "Form 410": "assets/legal/form_410.pdf",
      "Form 300": "assets/legal/form_300.pdf",
      "Residential Tenancy Agreement": "assets/legal/form_of_lease.pdf",
      "RECO Information Guide": "assets/legal/information_guide.pdf",
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteTenantSignedDocuments,
          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
        ),
        16.verticalSpace,
        ...documents.entries.map(
          (entry) => GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => SignedDocumentViewer(
                        documentName:
                            entry.key == "Residential Tenancy Agreement"
                                ? "Standard Form of Lease"
                                : entry.key,
                        assetPath: entry.value,
                      ),
                ),
              );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 40.w,
                    height: 40.h,
                    child: Stack(
                      children: [
                        Container(width: 40.w, height: 40.h),
                        Center(
                          child: SvgPicture.string(
                            '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.5469 24.181C10.5469 24.181 11.458 19.6344 12.3655 19.6344C13.273 19.6344 14.3115 24.181 15.0935 24.181C15.8755 24.181 16.0665 22.3624 16.9122 22.3624C17.7578 22.3624 17.9379 24.181 18.7308 24.181C19.5238 24.181 21.4588 22.3624 21.4588 22.3624M10.5469 6.97656H21.4588M10.5469 10.9958H21.4588M10.5469 15.0878H21.4588" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M23.2733 2.35938H8.72408C7.21745 2.35938 5.99609 3.58073 5.99609 5.08736V26.9112C5.99609 28.4178 7.21745 29.6392 8.72408 29.6392H23.2733C24.7799 29.6392 26.0013 28.4178 26.0013 26.9112V5.08736C26.0013 3.58073 24.7799 2.35938 23.2733 2.35938Z" stroke="#001D3D" stroke-width="1.75"/>
</svg>''',
                          ),
                        ),
                      ],
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Text(
                      entry.key,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: SvgPicture.string(
                      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.42012 12.7132C2.28394 12.4975 2.21584 12.3897 2.17772 12.2234C2.14909 12.0985 2.14909 11.9015 2.17772 11.7766C2.21584 11.6103 2.28394 11.5025 2.42012 11.2868C3.54553 9.50484 6.8954 5 12.0004 5C17.1054 5 20.4553 9.50484 21.5807 11.2868C21.7169 11.5025 21.785 11.6103 21.8231 11.7766C21.8517 11.9015 21.8517 12.0985 21.8231 12.2234C21.785 12.3897 21.7169 12.4975 21.5807 12.7132C20.4553 14.4952 17.1054 19 12.0004 19C6.8954 19 3.54553 14.4952 2.42012 12.7132Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.0004 15C13.6573 15 15.0004 13.6569 15.0004 12C15.0004 10.3431 13.6573 9 12.0004 9C10.3435 9 9.0004 10.3431 9.0004 12C9.0004 13.6569 10.3435 15 12.0004 15Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The expanded audit trail for a single signer — each field rendered only
  /// when present, matching the design's per-signer card (Name, Lease No.,
  /// Device used, Device/IP Address, Received, Viewed, Signed).
  List<Widget> _buildSignerAuditRows(DocumentSigner signer) {
    final rows = <Widget>[_buildInfoRow("Name", signer.name ?? '-')];

    void addIfPresent(String label, String? value) {
      if (value != null && value.isNotEmpty) {
        rows.add(_buildInfoRow(label, value));
      }
    }

    addIfPresent("Lease No.", signer.leaseNumber);
    addIfPresent("Device used", signer.deviceUsed);
    addIfPresent("Device/IP Address", signer.ipAddress);
    addIfPresent("User Agent", signer.userAgent);
    if (signer.receivedAt != null) {
      rows.add(_buildInfoRow("Received", _formatDate(signer.receivedAt)));
    }
    if (signer.viewedAt != null) {
      rows.add(_buildInfoRow("Viewed", _formatDate(signer.viewedAt)));
    }
    if (signer.signedAt != null) {
      rows.add(_buildInfoRow("Signed", _formatDate(signer.signedAt)));
    }

    return rows
        .map(
          (row) =>
              Padding(padding: EdgeInsets.only(bottom: 26.h), child: row),
        )
        .toList();
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyleSU.regular18(AppColors.subTextColor)),
        SizedBox(
          width: 200.w,
          child: Text(
            value,
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
            ).copyWith(letterSpacing: 0.32),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
