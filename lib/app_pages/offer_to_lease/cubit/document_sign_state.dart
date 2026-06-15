import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/my_signature_status.dart';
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

  /// The current (logged-in) user's own signature status for this document,
  /// from `GET /my-stays/documents/{id}/signature-status`. Used to hide the
  /// "Click to Sign" button once the user has already signed.
  final MySignatureStatus? mySignatureStatus;
  final String? errorMessage;

  const DocumentSignState({
    this.status = DocumentSignStatus.initial,
    this.document,
    this.signatures,
    this.mySignatureStatus,
    this.errorMessage,
  });

  factory DocumentSignState.initial() => const DocumentSignState();

  /// The document id we are working with, whether it was passed in directly
  /// or resolved from the "for-signing" list.
  String? get documentId => document?.id;

  bool get isLoading => status == DocumentSignStatus.loading;
  bool get isSubmitting => status == DocumentSignStatus.submitting;

  /// Whether the current user has already signed — either reported by the
  /// signature-status endpoint or just signed in this session.
  bool get hasSigned =>
      status == DocumentSignStatus.signed ||
      (mySignatureStatus?.isSigned ?? false);

  DocumentSignState copyWith({
    DocumentSignStatus? status,
    SigningDocument? document,
    DocumentSignatures? signatures,
    MySignatureStatus? mySignatureStatus,
    String? errorMessage,
  }) {
    return DocumentSignState(
      status: status ?? this.status,
      document: document ?? this.document,
      signatures: signatures ?? this.signatures,
      mySignatureStatus: mySignatureStatus ?? this.mySignatureStatus,
      errorMessage: errorMessage,
    );
  }
}
