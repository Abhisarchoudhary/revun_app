import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:revun/app_pages/invite_tenant/pages/lease_agreement_details.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/document_sign_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/document_sign_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/lease_signature_overlay.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../utils/svg_icon.dart';

class OfferToLeaseView extends StatefulWidget {
  final bool directlyOpenOfferDetail;
  final String offerStatus;

  /// Document-signing context. When [documentId] or [propertyId] is provided,
  /// the screen talks to the real `/my-stays/documents/*` APIs (loads signers,
  /// submits the signature). When both are null it keeps the legacy demo flow.
  final String? documentId;
  final String? propertyId;
  final String documentType; // OFFER_TO_LEASE | LEASE_AGREEMENT

  const OfferToLeaseView({
    this.directlyOpenOfferDetail = false,
    this.offerStatus = "Pending",
    this.documentId,
    this.propertyId,
    this.documentType = "LEASE_AGREEMENT",
    super.key,
  });

  bool get _useApi => documentId != null || propertyId != null;

  @override
  State<OfferToLeaseView> createState() => _OfferToLeaseViewState();
}

class _OfferToLeaseViewState extends State<OfferToLeaseView> {
  final ValueNotifier<bool> _isExpanded = ValueNotifier<bool>(false);
  late final DocumentSignCubit _cubit;

  /// Lease PDF bytes shown in the viewer, with any submitted signatures drawn
  /// in. Null while the initial bytes are still loading.
  Uint8List? _pdfBytes;

  @override
  void initState() {
    super.initState();
    _cubit = DocumentSignCubit();
    // Show the unsigned lease immediately; signatures are overlaid once the
    // all-signatures response arrives (see the BlocListener in build()).
    _loadPdf(null);
    if (widget._useApi) {
      _cubit.load(
        documentId: widget.documentId,
        propertyId: widget.propertyId,
        documentType: widget.documentType,
      );
    }
  }

  /// (Re)builds the PDF shown in the viewer, overlaying the signatures of
  /// [signatures] when provided.
  Future<void> _loadPdf(DocumentSignatures? signatures) async {
    final bytes = signatures == null
        ? await LeaseSignatureOverlay.loadRawPdf()
        : await LeaseSignatureOverlay.loadSignedPdf(signatures.signatures);
    if (!mounted) return;
    setState(() => _pdfBytes = bytes);
  }

  @override
  void dispose() {
    _isExpanded.dispose();
    _cubit.close();
    super.dispose();
  }

  /// Legacy demo navigation, preserved for callers that don't pass a document.
  void _handleDemoNavigation() {
    if (widget.directlyOpenOfferDetail) {
      Navigator.pushAndRemoveUntil(
        context,
        OfferReservationView.route(
          '',
          widget.propertyId ?? '',
        ),
        (route) => route.settings.name == AppRoutes.bottomNavigationBarView,
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) =>
              LeaseAgreementDetails(propertyId: widget.propertyId),
        ),
      );
    }
  }

  void _openSignaturePad() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignatureScreen(
          submitText: AppLocalizations.of(context).offerToLeaseSubmit,
          showSteps: false,
          onSubmit: (String signature, String signatureType) async {
            if (!widget._useApi) {
              _handleDemoNavigation();
              return;
            }

            final success = await _cubit.submitSignature(
              signatureData: signature,
              signatureType: signatureType,
            );

            if (!mounted) return;
            if (success) {
              Navigator.push(
                context,
                MaterialPageRoute(
          builder: (ctx) =>
              LeaseAgreementDetails(propertyId: widget.propertyId),
        ),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<DocumentSignCubit, DocumentSignState>(
        // Re-render the lease with the latest signatures whenever the
        // all-signatures response changes (initial load + after a submit).
        listenWhen: (prev, curr) => prev.signatures != curr.signatures,
        listener: (context, state) => _loadPdf(state.signatures),
        child: Scaffold(
        appBar: CommonAppbar(
          titleWidget: Text(
            AppLocalizations.of(context).offerToLeaseAgreementToLease,
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 40.h,
                width: 40.w,
                child: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isExpanded,
            builder: (context, isExpanded, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              "${AppLocalizations.of(context).offerToLeaseReview} ",
                          style:
                              AppTextStyleSU.semiBold24(AppColors.primaryText),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context)
                              .offerToLeaseAgreementToLease,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget._useApi) _buildSignersSection(),
                  24.verticalSpace,
                  if (isExpanded) ...[
                    Expanded(child: _buildPdfContainer(isExpanded)),
                    _buildToggleButton(isExpanded),
                  ] else
                    SizedBox(
                      height: 536.h,
                      child: _buildPdfContainer(isExpanded),
                    ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: 42.h,
            top: 12.h,
          ),
          child: BlocBuilder<DocumentSignCubit, DocumentSignState>(
            builder: (context, state) {
              // Once the current user has signed, there is nothing to sign —
              // hide the button.
              if (widget._useApi && state.hasSigned) {
                return const SizedBox.shrink();
              }
              return AppCommonButton(
                backgroundColor: AppColors.newPrimaryColor,
                borderColor: AppColors.newPrimaryColor,
                text: AppLocalizations.of(context).offerToLeaseClickToSign,
                borderRadius: BorderRadius.circular(16.r),
                width: double.infinity,
                height: 50.h,
                isLoading: state.isSubmitting,
                onPressed: _openSignaturePad,
              );
            },
          ),
        ),
      ),
      ),
    );
  }

  /// Compact "who has signed" strip backed by Endpoint 2 (all-signatures).
  Widget _buildSignersSection() {
    return BlocBuilder<DocumentSignCubit, DocumentSignState>(
      builder: (context, state) {
        if (state.isLoading) {
          return Padding(
            padding: EdgeInsets.only(top: 16.h),
            child: SizedBox(
              height: 20.h,
              width: 20.h,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.newPrimaryColor,
              ),
            ),
          );
        }

        final signatures = state.signatures;
        if (signatures == null || signatures.signatures.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: EdgeInsets.only(top: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${signatures.signedCount} of ${signatures.totalSigners} signed",
                style: AppTextStyleSU.regular14(AppColors.primaryText),
              ),
              12.verticalSpace,
              SizedBox(
                height: 56.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: signatures.signatures.length,
                  separatorBuilder: (_, __) => 12.horizontalSpace,
                  itemBuilder: (context, index) =>
                      _buildSignerAvatar(signatures.signatures[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSignerAvatar(DocumentSigner signer) {
    final hasPhoto =
        signer.profilePhoto != null && signer.profilePhoto!.isNotEmpty;
    return Stack(
      children: [
        CircleAvatar(
          radius: 24.r,
          backgroundColor: const Color(0xFFF3F4F6),
          backgroundImage: hasPhoto ? NetworkImage(signer.profilePhoto!) : null,
          child: hasPhoto
              ? null
              : Text(
                  (signer.name?.isNotEmpty == true ? signer.name![0] : "?")
                      .toUpperCase(),
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
        ),
        if (signer.isSigned)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.all(2.r),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 16.r,
                color: AppColors.newPrimaryColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPdfContainer(bool isExpanded) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: _pdfBytes == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.newPrimaryColor,
                      ),
                    )
                  : SfPdfViewer.memory(
                      _pdfBytes!,
                      canShowPageLoadingIndicator: true,
                    ),
            ),
          ),
          // Fade "Show More" peek only while collapsed. When expanded the
          // overlay is removed so it never covers the bottom of the page or
          // blocks scrolling — the toggle is rendered below the viewer instead.
          if (!isExpanded)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () => _isExpanded.value = !_isExpanded.value,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16.r),
                    bottomRight: Radius.circular(16.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                    child: Container(
                      height: 48.h,
                      color: Colors.white,
                      alignment: Alignment.center,
                      child: Text(
                        AppLocalizations.of(context).offerToLeaseShowMore,
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Standalone toggle shown below the viewer in the expanded state so the
  /// "Show Less" control never overlaps the document content.
  Widget _buildToggleButton(bool isExpanded) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _isExpanded.value = !_isExpanded.value,
      child: Container(
        height: 48.h,
        alignment: Alignment.center,
        child: Text(
          isExpanded
              ? AppLocalizations.of(context).offerToLeaseShowLess
              : AppLocalizations.of(context).offerToLeaseShowMore,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ),
    );
  }
}
