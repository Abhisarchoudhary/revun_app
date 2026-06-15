import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/my_signature_status.dart';
import 'package:revun/models/my_stays/sign_document_request.dart';
import 'package:revun/models/my_stays/signing_document.dart';

import 'document_sign_state.dart';

/// Drives the document-signing flow used by [OfferToLeaseView] and
/// [SignatureScreen]:
///   1. resolve which document to sign (Endpoint 1, if not passed in),
///   2. load all signers + progress (Endpoint 2),
///   3. submit the current user's signature (Endpoint 3).
class DocumentSignCubit extends Cubit<DocumentSignState> {
  DocumentSignCubit() : super(DocumentSignState.initial());

  /// Loads the document and its signers.
  ///
  /// Pass [documentId] when it is already known. Otherwise pass [propertyId]
  /// (and optionally [documentType]) and the matching pending document is
  /// resolved from `for-signing`.
  Future<void> load({
    String? documentId,
    String? propertyId,
    String? documentType,
  }) async {
    emit(state.copyWith(status: DocumentSignStatus.loading, errorMessage: null));

    SigningDocument? document;

    if (documentId == null) {
      final documents = await MyStaysService.getDocumentsForSigning(
        propertyId: propertyId,
        documentType: documentType,
      );
      if (documents.isNotEmpty) {
        document = documents.firstWhere(
          (d) => documentType == null || d.documentType == documentType,
          orElse: () => documents.first,
        );
        documentId = document.id;
      }
    } else {
      // Minimal placeholder so callers always have property/type context.
      document = SigningDocument(
        id: documentId,
        propertyId: propertyId,
        documentType: documentType,
      );
    }

    if (documentId == null) {
      emit(
        state.copyWith(
          status: DocumentSignStatus.failure,
          document: document,
          errorMessage: 'No document found to sign.',
        ),
      );
      return;
    }

    final results = await Future.wait([
      MyStaysService.getDocumentSignatures(documentId),
      MyStaysService.getMySignatureStatus(documentId),
    ]);

    emit(
      state.copyWith(
        status: DocumentSignStatus.loaded,
        document: document,
        signatures: results[0] as DocumentSignatures?,
        mySignatureStatus: results[1] as MySignatureStatus?,
      ),
    );
  }

  /// Refreshes the signer list (Endpoint 2) and the current user's own
  /// signature status (Endpoint 4) for the current document.
  Future<void> refreshSignatures() async {
    final id = state.documentId;
    if (id == null) return;
    final results = await Future.wait([
      MyStaysService.getDocumentSignatures(id),
      MyStaysService.getMySignatureStatus(id),
    ]);
    emit(
      state.copyWith(
        signatures: results[0] as DocumentSignatures?,
        mySignatureStatus: results[1] as MySignatureStatus?,
      ),
    );
  }

  /// Submits the signature (Endpoint 3). Returns `true` on success.
  /// [BaseService] surfaces error toasts on failure.
  Future<bool> submitSignature({
    required String signatureData,
    required String signatureType, // SIGNATURE | INITIALS
    String? ipAddress,
    String? userAgent,
  }) async {
    final document = state.document;
    final documentId = document?.id;
    final propertyId = document?.propertyId;
    final documentType = document?.documentType;

    if (documentId == null || propertyId == null || documentType == null) {
      emit(
        state.copyWith(
          status: DocumentSignStatus.failure,
          errorMessage: 'Missing document details — cannot submit signature.',
        ),
      );
      return false;
    }

    emit(state.copyWith(status: DocumentSignStatus.submitting, errorMessage: null));

    final request = SignDocumentRequest(
      documentId: documentId,
      documentType: documentType,
      propertyId: propertyId,
      signatureType: signatureType,
      signatureData: signatureData,
      isLegallyConfirmed: true,
      ipAddress: ipAddress,
      userAgent: userAgent,
    );

    log("Submitting signature for document $documentId ($signatureType)");

    final response = await MyStaysService.signDocument(request);

    final isSuccess = response != null &&
        (response['success'] == true ||
            response['status'] == true ||
            (response['statusCode'] is int &&
                response['statusCode'] >= 200 &&
                response['statusCode'] < 300) ||
            response['data'] != null);

    if (isSuccess) {
      emit(state.copyWith(status: DocumentSignStatus.signed));
      // Reflect the new signer status for any "all-signatures" UI.
      await refreshSignatures();
      return true;
    }

    emit(
      state.copyWith(
        status: DocumentSignStatus.failure,
        errorMessage:
            response?['message']?.toString() ?? 'Failed to submit signature.',
      ),
    );
    return false;
  }
}
