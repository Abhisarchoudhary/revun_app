import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/signing_document.dart';

enum DocumentSignStatus {
  initial,
  loading,
  loaded,
  submitting,
  signed,
  failure,
}

/// State for the document-signing flow (OfferToLeaseView + SignatureScreen).
///
/// [document] comes from `GET /my-stays/documents/for-signing` (Endpoint 1),
/// [signatures] from `GET /my-stays/documents/{id}/all-signatures` (Endpoint 2).
class DocumentSignState {
  final DocumentSignStatus status;
  final SigningDocument? document;
  final DocumentSignatures? signatures;
  final String? errorMessage;

  const DocumentSignState({
    this.status = DocumentSignStatus.initial,
    this.document,
    this.signatures,
    this.errorMessage,
  });

  factory DocumentSignState.initial() => const DocumentSignState();

  /// The document id we are working with, whether it was passed in directly
  /// or resolved from the "for-signing" list.
  String? get documentId => document?.id;

  bool get isLoading => status == DocumentSignStatus.loading;
  bool get isSubmitting => status == DocumentSignStatus.submitting;

  DocumentSignState copyWith({
    DocumentSignStatus? status,
    SigningDocument? document,
    DocumentSignatures? signatures,
    String? errorMessage,
  }) {
    return DocumentSignState(
      status: status ?? this.status,
      document: document ?? this.document,
      signatures: signatures ?? this.signatures,
      errorMessage: errorMessage,
    );
  }
}
