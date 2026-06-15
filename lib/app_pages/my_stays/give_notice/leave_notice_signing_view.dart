import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/my_signature_status.dart';
import 'package:revun/models/my_stays/sign_document_request.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Document signing + progress screen for a leave (move-out) notice.
///
/// Reuses the existing my-stays document-signing endpoints — the backend
/// auto-creates a `LEAVE_NOTICE` signable document when the notice is created,
/// so this screen resolves that document, shows who still needs to sign, lets
/// the current user sign, and nudges the remaining signers.
class LeaveNoticeSigningView extends StatefulWidget {
  final Offer offer;

  /// e.g. `"N9 Form"` / `"N11 Form"` — shown in the header. Optional.
  final String? formLabel;

  /// Pre-resolved signing document id (e.g. `signing_document_id` returned when
  /// the notice was created). When null, it is resolved from the stay.
  final String? documentId;

  const LeaveNoticeSigningView({
    super.key,
    required this.offer,
    this.formLabel,
    this.documentId,
  });

  static const String documentType = 'LEAVE_NOTICE';

  @override
  State<LeaveNoticeSigningView> createState() => _LeaveNoticeSigningViewState();
}

class _LeaveNoticeSigningViewState extends State<LeaveNoticeSigningView> {
  bool _isLoading = true;
  bool _isSigning = false;
  bool _isNotifying = false;

  String? _documentId;
  DocumentSignatures? _signatures;
  MySignatureStatus? _myStatus;

  String? get _propertyId => widget.offer.propertyId;
  String? get _stayId => widget.offer.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Resolve the signing document id (if not passed in) and then load the
  /// signer progress + the current user's own status.
  Future<void> _load() async {
    setState(() => _isLoading = true);

    var documentId = widget.documentId ?? _documentId;

    // Resolve from the stay's documents (works regardless of whether the
    // current user has already signed), falling back to the for-signing list.
    if (documentId == null && _stayId != null && _stayId!.isNotEmpty) {
      final docs = await MyStaysService.getLeaseDocuments(
        _stayId!,
        documentType: LeaveNoticeSigningView.documentType,
      );
      if (docs.isNotEmpty) documentId = docs.first.id;
    }
    if (documentId == null) {
      final pending = await MyStaysService.getDocumentsForSigning(
        propertyId: _propertyId,
        documentType: LeaveNoticeSigningView.documentType,
      );
      if (pending.isNotEmpty) documentId = pending.first.id;
    }

    if (documentId == null) {
      if (!mounted) return;
      setState(() {
        _documentId = null;
        _isLoading = false;
      });
      return;
    }

    final results = await Future.wait([
      MyStaysService.getDocumentSignatures(documentId),
      MyStaysService.getMySignatureStatus(documentId),
    ]);

    if (!mounted) return;
    setState(() {
      _documentId = documentId;
      _signatures = results[0] as DocumentSignatures?;
      _myStatus = results[1] as MySignatureStatus?;
      _isLoading = false;
    });
  }

  Future<void> _refresh() async {
    final id = _documentId;
    if (id == null) return;
    final results = await Future.wait([
      MyStaysService.getDocumentSignatures(id),
      MyStaysService.getMySignatureStatus(id),
    ]);
    if (!mounted) return;
    setState(() {
      _signatures = results[0] as DocumentSignatures?;
      _myStatus = results[1] as MySignatureStatus?;
    });
  }

  void _openSignaturePad() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignatureScreen(
          submitText: "Submit",
          onSubmit: _submitSignature,
        ),
      ),
    );
  }

  Future<void> _submitSignature(
    String signatureData,
    String signatureType,
  ) async {
    final documentId = _documentId;
    final propertyId = _propertyId;
    if (documentId == null || propertyId == null || propertyId.isEmpty) {
      ShowAppMessage.showToast(
        'Missing document details — cannot submit signature.',
        type: ToastType.error,
      );
      return;
    }

    setState(() => _isSigning = true);

    final response = await MyStaysService.signDocument(
      SignDocumentRequest(
        documentId: documentId,
        documentType: LeaveNoticeSigningView.documentType,
        propertyId: propertyId,
        signatureType: signatureType,
        signatureData: signatureData,
        isLegallyConfirmed: true,
      ),
    );

    final success = response != null &&
        (response['success'] == true ||
            response['status'] == true ||
            response['data'] != null ||
            (response['statusCode'] is int &&
                response['statusCode'] >= 200 &&
                response['statusCode'] < 300));

    if (!mounted) return;
    setState(() => _isSigning = false);

    if (success) {
      ShowAppMessage.showToast(
        'Signature submitted.',
        type: ToastType.success,
      );
      await _refresh();
    } else {
      ShowAppMessage.showToast(
        response?['message']?.toString() ?? 'Failed to submit signature.',
        type: ToastType.error,
      );
    }
  }

  Future<void> _sendReminder() async {
    final id = _documentId;
    if (id == null || _isNotifying) return;
    setState(() => _isNotifying = true);

    final response = await MyStaysService.notifyPendingSigners(id);
    final success = response != null &&
        (response['success'] == true ||
            response['status'] == true ||
            response['data'] != null ||
            (response['statusCode'] is int &&
                response['statusCode'] >= 200 &&
                response['statusCode'] < 300));

    if (!mounted) return;
    setState(() => _isNotifying = false);
    ShowAppMessage.showToast(
      success
          ? 'Reminder sent to pending signers.'
          : (response?['message']?.toString() ?? 'Failed to send reminder.'),
      type: success ? ToastType.success : ToastType.error,
    );
  }

  // --------------------------------------------------------------------------

  int get _totalSigners => _signatures?.totalSigners ?? 0;
  int get _signedCount => _signatures?.signedCount ?? 0;
  double get _ratio =>
      _totalSigners > 0 ? (_signedCount / _totalSigners).clamp(0.0, 1.0) : 0.0;
  int get _percent => (_ratio * 100).round();

  bool get _isCompleted => _signatures?.isCompleted ?? false;
  bool get _hasSigned => _myStatus?.isSigned ?? false;
  bool get _hasPendingOthers =>
      (_signatures?.signatures ?? const []).any((s) => !s.isSigned);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: widget.formLabel ?? 'Notice Signing'),
      bottomNavigationBar: _isLoading ? null : _buildBottomBar(),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.newPrimaryColor,
              ),
            )
          : _documentId == null
              ? _buildEmptyState()
              : RefreshIndicator(
                  color: AppColors.newPrimaryColor,
                  onRefresh: _refresh,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                    children: [
                      _buildProgressCard(),
                      24.verticalSpace,
                      Text(
                        'Signers',
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      12.verticalSpace,
                      ..._buildSignerRows(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: EdgeInsets.all(24.w),
      children: [
        80.verticalSpace,
        Icon(
          Icons.description_outlined,
          size: 56.sp,
          color: AppColors.subTextColor,
        ),
        16.verticalSpace,
        Text(
          'Document not ready yet',
          textAlign: TextAlign.center,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        8.verticalSpace,
        Text(
          'The signing document for this notice is still being prepared. '
          'Please check back shortly.',
          textAlign: TextAlign.center,
          style: AppTextStyleSU.regular14(AppColors.subTextColor),
        ),
        24.verticalSpace,
        Center(
          child: SizedBox(
            width: 160.w,
            child: AppCommonButton(
              text: 'Retry',
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: _load,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56.w,
            height: 56.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56.w,
                  height: 56.h,
                  child: CircularProgressIndicator(
                    value: _ratio,
                    strokeWidth: 4,
                    backgroundColor: AppColors.fieldBorderColor,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.newPrimaryColor,
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '$_percent%',
                  style: AppTextStyleSU.semiBold12(AppColors.primaryText),
                ),
              ],
            ),
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isCompleted
                      ? 'All signatures collected'
                      : 'Notice signing progress',
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                6.verticalSpace,
                Text(
                  '$_signedCount of $_totalSigners signed',
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSignerRows() {
    final signers = _signatures?.signatures ?? const [];
    if (signers.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Text(
            'No signers found for this document yet.',
            style: AppTextStyleSU.regular14(AppColors.subTextColor),
          ),
        ),
      ];
    }

    return signers.map((signer) {
      final name = (signer.name ?? '').trim();
      final initials = name.isNotEmpty
          ? name.trim().split(RegExp(r'\s+')).take(2).map((p) => p[0]).join()
          : '?';
      final signed = signer.isSigned;

      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.2),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: AppColors.newPrimaryColor.withValues(alpha: 0.1),
              backgroundImage:
                  (signer.profilePhoto != null && signer.profilePhoto!.isNotEmpty)
                      ? NetworkImage(signer.profilePhoto!)
                      : null,
              child: (signer.profilePhoto == null ||
                      signer.profilePhoto!.isEmpty)
                  ? Text(
                      initials.toUpperCase(),
                      style:
                          AppTextStyleSU.semiBold14(AppColors.newPrimaryColor),
                    )
                  : null,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isNotEmpty ? name : (signer.email ?? 'Signer'),
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  2.verticalSpace,
                  Text(
                    _signerTypeLabel(signer.signerType),
                    style: AppTextStyleSU.regular13(AppColors.subTextColor),
                  ),
                ],
              ),
            ),
            _statusChip(signed),
          ],
        ),
      );
    }).toList();
  }

  String _signerTypeLabel(String? type) {
    switch (type?.toUpperCase()) {
      case 'OWNER':
        return 'Owner';
      case 'OCCUPANT':
        return 'Occupant';
      case 'TENANT':
        return 'Tenant';
      default:
        return type == null || type.isEmpty ? 'Signer' : type;
    }
  }

  Widget _statusChip(bool signed) {
    final color =
        signed ? const Color(0xFF16A34A) : const Color(0xFFB45309);
    final bg = signed ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            signed ? Icons.check_circle : Icons.schedule,
            size: 14.sp,
            color: color,
          ),
          4.horizontalSpace,
          Text(
            signed ? 'Signed' : 'Pending',
            style: AppTextStyleSU.semiBold12(color),
          ),
        ],
      ),
    );
  }

  Widget? _buildBottomBar() {
    if (_documentId == null) return null;

    final children = <Widget>[];

    if (!_hasSigned) {
      children.add(
        AppCommonButton(
          width: double.infinity,
          text: 'Sign now',
          backgroundColor: AppColors.newPrimaryColor,
          isLoading: _isSigning,
          isDisabled: _isSigning,
          onPressed: _openSignaturePad,
        ),
      );
    }

    // Reminder makes sense whenever someone else still has to sign.
    if (_hasPendingOthers && !_isCompleted) {
      if (children.isNotEmpty) children.add(12.verticalSpace);
      children.add(
        AppCommonButton(
          width: double.infinity,
          text: 'Send reminder',
          backgroundColor: Colors.white,
          textColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          isLoading: _isNotifying,
          isDisabled: _isNotifying,
          onPressed: _sendReminder,
        ),
      );
    }

    if (_hasSigned && _isCompleted) {
      children.add(
        AppCommonButton(
          width: double.infinity,
          text: 'Done',
          backgroundColor: AppColors.newPrimaryColor,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      );
    } else if (_hasSigned && children.isEmpty) {
      // Signed, nothing else actionable.
      children.add(
        AppCommonButton(
          width: double.infinity,
          text: 'Done',
          backgroundColor: AppColors.newPrimaryColor,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      );
    }

    if (children.isEmpty) return null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}
