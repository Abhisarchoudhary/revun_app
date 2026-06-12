import 'dart:io';

import 'package:dio/dio.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/lease/lease_document.dart';
import 'package:revun/models/lease/pet_info.dart';
import 'package:revun/models/lease/stay_non_account_occupant.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/invite_occupant_request.dart';
import 'package:revun/models/my_stays/occupant.dart';
import 'package:revun/models/my_stays/occupant_respond_request.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/models/my_stays/leave_notice.dart';
import 'package:revun/models/my_stays/leave_notice_request.dart';
import 'package:revun/models/my_stays/sign_document_request.dart';
import 'package:revun/models/my_stays/signing_document.dart';
import 'package:revun/models/reserve/add_occupant_request.dart';
import 'package:revun/models/reserve/reserve_request.dart';

class MyStaysService {
  /// Create an initial reservation (called on Reserve button click).
  /// `POST /api/v2/my-stays/reserve`
  static Future<Map<String, dynamic>?> reserve(ReserveRequest request) async {
    return BaseService().post(ApiUrl.reserveUrl, data: request.toJson());
  }

  /// Update a reservation with full offer details (called at end of form flow).
  /// `PUT /api/v2/my-stays/reserves` — the reserve is identified by `stay_id`
  /// in the body.
  static Future<Map<String, dynamic>?> updateReserve(
    ReserveRequest request,
  ) async {
    return BaseService().put(
      ApiUrl.updateReserveUrl,
      data: request.toUpdateJson(),
    );
  }

  /// List the current tenant's reservations / offers.
  /// `GET /api/v2/my-stays/reserves?tenant_id=<id>&property_id=<id>`
  static Future<List<Reserve>> getReserves({
    required String tenantId,
    String? propertyId,
  }) async {
    final response = await BaseService().get(
      ApiUrl.reservesUrl,
      queryParameters: {
        'tenant_id': tenantId,
        if (propertyId != null && propertyId.isNotEmpty)
          'property_id': propertyId,
      },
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

  /// Remove (unlink) an occupant from the current stay.
  /// `DELETE /api/v2/my-stays/occupants/{occupantId}?tenant_stay_id=<id>&type=MY_STAYS`
  static Future<Map<String, dynamic>?> deleteOccupant(
    String occupantId, {
    String? tenantStayId,
    String type = 'MY_STAYS',
  }) async {
    return BaseService().delete(
      ApiUrl.deleteOccupantUrl(occupantId),
      queryParameters: {
        'type': type,
        if (tenantStayId != null) 'tenant_stay_id': tenantStayId,
      },
    );
  }

  /// Add an existing user as an occupant of the current stay.
  /// `POST /api/v2/my-stays/add-occupant`
  static Future<Map<String, dynamic>?> addOccupant(
    AddOccupantRequest request,
  ) async {
    return BaseService().post(ApiUrl.addOccupantUrl, data: request.toJson());
  }

  /// Invite a new (non-account) user as an occupant of the current stay.
  /// `POST /api/v2/my-stays/invite-occupant`
  ///
  /// Creates a new account + linkage (status: PENDING) and sends the occupant
  /// a push notification.
  static Future<Map<String, dynamic>?> inviteOccupant(
    InviteOccupantRequest request,
  ) async {
    return BaseService().post(ApiUrl.inviteOccupantUrl, data: request.toJson());
  }

  /// Accept or decline an occupant invite for the logged-in user.
  /// `POST /api/v2/my-stays/occupants/respond`
  ///
  /// [status] must be `"ACCEPTED"` or `"DECLINED"`. The adder receives a push
  /// notification after this call. Refresh the occupants list afterwards.
  static Future<Map<String, dynamic>?> respondToOccupantInvite(
    OccupantRespondRequest request,
  ) async {
    return BaseService().post(ApiUrl.respondOccupantUrl, data: request.toJson());
  }

  /// List the documents the current user still needs to sign.
  /// `GET /api/v2/my-stays/documents/for-signing`
  static Future<List<SigningDocument>> getDocumentsForSigning({
    String? propertyId,
    String? documentType,
  }) async {
    final query = <String, dynamic>{
      if (propertyId != null && propertyId.isNotEmpty)
        'property_id': propertyId,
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

  /// Fetch all occupants across the logged-in user's reservations.
  /// `GET /api/v2/my-stays/my-occupants?type=MY_STAYS`
  ///
  /// Response shape (new): `data: { tenant: {...}, reserves: [{ id, property, primary_tenant, tenants, occupants }] }`
  /// The logged-in user (data.tenant) is prepended at index 0 with `isPrimary = true`.
  /// People from every reserve's `tenants` and `occupants` lists are appended
  /// after, each carrying `status`, `canDelete`, `tenantStayId`, and `addedBy*`
  /// fields. Entries are deduped by id — the logged-in user may also appear
  /// inside a reserve they were added to by someone else.
  ///
  /// Pass [tenantId] to identify the logged-in tenant, [tenantStayId] to
  /// scope results to a single reserve, or [propertyId] to scope them to a
  /// single property.
  static Future<List<Occupant>> getMyOccupants({
    String? tenantId,
    String type = 'MY_STAYS',
    String? tenantStayId,
    String? propertyId,
  }) async {
    final response = await BaseService().get(
      ApiUrl.myOccupantsUrl,
      queryParameters: {
        if (tenantId != null && tenantId.isNotEmpty) 'tenant_id': tenantId,
        'type': type,
        if (tenantStayId != null && tenantStayId.isNotEmpty)
          'tenant_stay_id': tenantStayId,
        if (propertyId != null && propertyId.isNotEmpty)
          'property_id': propertyId,
      },
    );

    final data = response?['data'];
    if (data is! Map<String, dynamic>) return const [];

    final result = <Occupant>[];
    final seenIds = <String>{};

    void add(Occupant occupant) {
      final id = occupant.id;
      if (id != null && id.isNotEmpty && !seenIds.add(id)) return;
      result.add(occupant);
    }

    final tenantJson = data['tenant'];
    if (tenantJson is Map<String, dynamic>) {
      add(Occupant.fromJson({...tenantJson, 'is_primary': true}));
    }

    final reserves = data['reserves'];
    if (reserves is List) {
      for (final reserve in reserves) {
        if (reserve is! Map<String, dynamic>) continue;
        final reserveId = reserve['id']?.toString();

        final primaryTenant = reserve['primary_tenant'];
        if (primaryTenant is Map<String, dynamic>) {
          add(Occupant.fromJson({
            ...primaryTenant,
            'is_primary': true,
            'tenant_stay_id': primaryTenant['tenant_stay_id'] ?? reserveId,
          }));
        }

        for (final key in const ['tenants', 'occupants']) {
          final people = reserve[key];
          if (people is List) {
            for (final person in people.whereType<Map<String, dynamic>>()) {
              final personId = person['id']?.toString();
              if (personId != null && seenIds.contains(personId)) {
                // Already added — update status/tenantStayId if the existing
                // entry is missing it (e.g. logged-in user added from data.tenant
                // without status, now found in occupants with PENDING status).
                if (person['status'] != null) {
                  final idx = result.indexWhere((o) => o.id == personId);
                  if (idx >= 0 && result[idx].status == null) {
                    result[idx] = result[idx].copyWith(
                      status: person['status']?.toString(),
                      tenantStayId:
                          (person['tenant_stay_id'] ?? reserveId)?.toString(),
                    );
                  }
                }
                continue;
              }
              add(Occupant.fromJson({
                ...person,
                'tenant_stay_id': person['tenant_stay_id'] ?? reserveId,
              }));
            }
          }
        }
      }
    }

    return result;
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

  /// List uploaded lease documents for a property.
  /// `GET /api/v2/my-stays/documents?property_id=<id>`
  static Future<List<LeaseDocument>> getLeaseDocuments(
    String propertyId,
  ) async {
    final response = await BaseService().get(
      ApiUrl.myStaysDocumentsUrl,
      queryParameters: {'property_id': propertyId},
    );

    final data = response?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(LeaseDocument.fromJson)
          .toList();
    }
    return const [];
  }

  /// Upload a lease document.
  /// `POST /api/v2/my-stays/documents/upload` (multipart)
  static Future<Map<String, dynamic>?> uploadLeaseDocument({
    required String propertyId,
    required String documentType,
    required File file,
  }) async {
    final formData = FormData.fromMap({
      'property_id': propertyId,
      'document_type': documentType,
      'files': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });
    return BaseService().postFormData(
      ApiUrl.myStaysDocumentUploadUrl,
      formData: formData,
    );
  }

  /// Fetch non-account occupants (residents without tenant accounts).
  /// `GET /api/v2/my-stays/details`
  static Future<List<StayNonAccountOccupant>> getNonAccountOccupants() async {
    final response = await BaseService().get(ApiUrl.myStaysDetailsUrl);

    final data = response?['data'];
    if (data is! Map<String, dynamic>) return const [];

    final tenants = data['tenants'];
    if (tenants is! List) return const [];

    final result = <StayNonAccountOccupant>[];
    for (final tenant in tenants) {
      if (tenant is! Map<String, dynamic>) continue;
      final occupants = tenant['occupants'];
      if (occupants is List) {
        result.addAll(
          occupants
              .whereType<Map<String, dynamic>>()
              .map(StayNonAccountOccupant.fromJson),
        );
      }
    }
    return result;
  }

  /// Fetch leave notices for the current tenant.
  /// `GET /api/v2/my-stays/leave-notices?tenant_id=<id>&property_id=<id>&status=<status>`
  static Future<List<LeaveNotice>> getLeaveNotices({
    required String tenantId,
    required String propertyId,
    String? status,
  }) async {
    final response = await BaseService().get(
      ApiUrl.leaveNoticesUrl,
      queryParameters: {
        'tenant_id': tenantId,
        'property_id': propertyId,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );

    final data = response?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(LeaveNotice.fromJson)
          .toList();
    }
    return const [];
  }

  /// Submit a leave notice for the current tenant.
  /// `POST /api/v2/my-stays/leave-notices`
  static Future<Map<String, dynamic>?> submitLeaveNotice(
    LeaveNoticeRequest request,
  ) async {
    return BaseService().post(ApiUrl.leaveNoticesUrl, data: request.toJson());
  }

  /// Fetch pets registered by the logged-in user.
  /// `GET /api/v2/account-information?type=PETS`
  static Future<List<PetInfo>> getMyPets() async {
    final response = await BaseService().get(
      ApiUrl.accountInformation,
      queryParameters: {'type': 'PETS'},
    );

    final data = response?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(PetInfo.fromJson)
          .toList();
    }
    return const [];
  }
}
