import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/models/my_stays/sign_document_request.dart';
import 'package:revun/models/my_stays/signing_document.dart';
import 'package:revun/models/reserve/add_occupant_request.dart';
import 'package:revun/models/reserve/reserve_request.dart';

class MyStaysService {
  /// Reserve a property (submit an offer to lease).
  /// `POST /api/v2/my-stays/reserve`
  static Future<Map<String, dynamic>?> reserve(ReserveRequest request) async {
    return BaseService().post(ApiUrl.reserveUrl, data: request.toJson());
  }

  /// List the current tenant's reservations / offers.
  /// `GET /api/v2/my-stays/reserves?tenant_id=<id>`
  static Future<List<Reserve>> getReserves({required String tenantId}) async {
    final response = await BaseService().get(
      ApiUrl.reservesUrl,
      queryParameters: {'tenant_id': tenantId},
    );

    final data = response?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(Reserve.fromJson)
          .toList();
    }
    return const [];
  }

  /// Add an existing user as an occupant of the current stay.
  /// `POST /api/v2/my-stays/add-occupant`
  static Future<Map<String, dynamic>?> addOccupant(
    AddOccupantRequest request,
  ) async {
    return BaseService().post(ApiUrl.addOccupantUrl, data: request.toJson());
  }

  /// List the documents the current user still needs to sign.
  /// `GET /api/v2/my-stays/documents/for-signing`
  static Future<List<SigningDocument>> getDocumentsForSigning({
    String? propertyId,
    String? documentType,
  }) async {
    final query = <String, dynamic>{
      if (propertyId != null) 'property_id': propertyId,
      if (documentType != null) 'document_type': documentType,
    };

    final response = await BaseService().get(
      ApiUrl.documentsForSigningUrl,
      queryParameters: query.isEmpty ? null : query,
    );

    final data = response?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(SigningDocument.fromJson)
          .toList();
    }
    return const [];
  }

  /// Fetch all signers (and their status) for a single document.
  /// `GET /api/v2/my-stays/documents/{documentId}/all-signatures`
  static Future<DocumentSignatures?> getDocumentSignatures(
    String documentId,
  ) async {
    final response = await BaseService().get(
      ApiUrl.documentAllSignaturesUrl(documentId),
    );

    final data = response?['data'];
    if (data is Map<String, dynamic>) {
      return DocumentSignatures.fromJson(data);
    }
    return null;
  }

  /// Submit the current user's signature for a document.
  /// `POST /api/v2/my-stays/documents/sign`
  static Future<Map<String, dynamic>?> signDocument(
    SignDocumentRequest request,
  ) async {
    return BaseService().post(
      ApiUrl.signMyStaysDocumentUrl,
      data: request.toJson(),
      isShowMessage: false,
    );
  }
}
