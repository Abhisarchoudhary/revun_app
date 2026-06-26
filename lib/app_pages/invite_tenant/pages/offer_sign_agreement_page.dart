import 'dart:typed_data';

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
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/lease_signature_overlay.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class OfferSignAgreementPage extends StatefulWidget {
  final String documentId;
  final String propertyId;
  final String documentType;

  const OfferSignAgreementPage({
    super.key,
    required this.documentId,
    required this.propertyId,
    required this.documentType,
  });

  @override
  State<OfferSignAgreementPage> createState() => _OfferSignAgreementPageState();
}

class _OfferSignAgreementPageState extends State<OfferSignAgreementPage> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  Uint8List? _pdfBytes;
  bool _isLoading = true;
  bool _isSigning = false;

  /// Whether the current tenant has already signed this document. Once true,
  /// the "Click to sign" button is hidden.
  bool _hasSigned = false;

  @override
  void initState() {
    super.initState();
    _loadPdfWithSignatures();
  }

  Future<void> _loadPdfWithSignatures() async {
    final results = await Future.wait([
      MyStaysService.getDocumentSignatures(widget.documentId),
      MyStaysService.getMySignatureStatus(widget.documentId),
    ]);
    final signatures = results[0] as DocumentSignatures?;
    final myStatus = results[1] as MySignatureStatus?;

    // Hide the sign button when the current user has already signed — either
    // reported by the signature-status endpoint or shown as SIGNED for the
    // tenant in the all-signatures list.
    final hasSigned = (myStatus?.isSigned ?? false) ||
        (signatures?.signatures.any(
              (s) => s.signerType?.toUpperCase() == 'TENANT' && s.isSigned,
            ) ??
            false);

    final bytes = await LeaseSignatureOverlay.loadSignedPdf(
      signatures?.signatures ?? const [],
    );

    if (!mounted) return;
    setState(() {
      _pdfBytes = bytes;
      _hasSigned = hasSigned;
      _isLoading = false;
    });
  }

  Future<void> _submitSignature(
    String signatureData,
    String signatureType,
  ) async {
    setState(() => _isSigning = true);

    final request = SignDocumentRequest(
      documentId: widget.documentId,
      documentType: widget.documentType,
      propertyId: widget.propertyId,
      signatureType: signatureType,
      signatureData: signatureData,
      isLegallyConfirmed: true,
    );

    final response = await MyStaysService.signDocument(request);
    final success =
        response != null &&
        (response['success'] == true || response['status'] == true);

    if (!mounted) return;
    setState(() => _isSigning = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ShowAppMessage.showToast(
        response?['message']?.toString() ?? 'Failed to submit signature.',
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: (_isLoading || _hasSigned)
          ? SafeArea(child: SizedBox(height: 42.h))
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: AppCommonButton(
                    width: double.infinity,
                    text: "Click to sign",
                    backgroundColor: AppColors.newPrimaryColor,
                    isLoading: _isSigning,
                    isDisabled: _isSigning,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => SignatureScreen(
                                submitText: "Submit",
                                onSubmit: _submitSignature,
                              ),
                        ),
                      );
                    },
                  ),
                ),
                42.verticalSpace,
              ],
            ),
      appBar: CommonAppbar(title: "Lease Agreement", actions: []),
      body:
          _isLoading || _pdfBytes == null
              ? Center(
                child: CircularProgressIndicator(
                  color: AppColors.newPrimaryColor,
                ),
              )
              : SfPdfViewer.memory(
                _pdfBytes!,
                key: _pdfViewerKey,
                canShowPageLoadingIndicator: true,
              ),
    );
  }
}
