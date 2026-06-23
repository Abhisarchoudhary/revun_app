import 'dart:io';

import 'package:dio/dio.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/lease/lease_document.dart';
import 'package:revun/models/lease/pet_info.dart';
import 'package:revun/models/lease/stay_non_account_occupant.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:revun/models/my_stays/invite_occupant_request.dart';
import 'package:revun/models/my_stays/key_access.dart';
import 'package:revun/models/my_stays/my_signature_status.dart';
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
          final isTenantList = key == 'tenants';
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
                'is_tenant': isTenantList,
                'tenant_stay_id': person['tenant_stay_id'] ?? reserveId,
              }));
            }
          }
        }
      }
    }

    return result;
  }

  /// Return the set of property IDs the logged-in user is already attached to
  /// (as primary tenant OR as an occupant) via `GET /my-stays/my-occupants`.
  ///
  /// Used to hide the Reserve button on a property the user has already
  /// reserved — each reserve in the response carries a `property_id`.
  static Future<Set<String>> getReservedPropertyIds({
    String? tenantId,
    String type = 'MY_STAYS',
  }) async {
    final response = await BaseService().get(
      ApiUrl.myOccupantsUrl,
      queryParameters: {
        if (tenantId != null && tenantId.isNotEmpty) 'tenant_id': tenantId,
        'type': type,
      },
    );

    final data = response?['data'];
    if (data is! Map<String, dynamic>) return <String>{};
    final reserves = data['reserves'];
    if (reserves is! List) return <String>{};

    final ids = <String>{};
    for (final reserve in reserves.whereType<Map<String, dynamic>>()) {
      final propertyId = reserve['property_id']?.toString() ??
          (reserve['property'] is Map<String, dynamic>
              ? reserve['property']['id']?.toString()
              : null);
      if (propertyId != null && propertyId.isNotEmpty) ids.add(propertyId);
    }
    return ids;
  }

  /// Discover the reserves the logged-in user belongs to — as primary tenant
  /// OR merely as an occupant — and load each one's FULL data.
  ///
  /// `GET /my-stays/reserves?tenant_id=<id>` only returns reserves the user
  /// *owns* (is the primary tenant of), so an occupant's My Stays screen comes
  /// back empty. This method instead reads `GET /my-stays/my-occupants` to find
  /// every reserve the user is attached to (each carries `id`, `property_id`
  /// and a `primary_tenant`), then re-fetches each reserve through
  /// [getReserves] keyed on the reserve's PRIMARY tenant so the complete
  /// payload (rent, bedrooms, documents, key access, …) is returned.
  static Future<List<Reserve>> getOccupantReserves({
    required String tenantId,
    String type = 'MY_STAYS',
  }) async {
    final response = await BaseService().get(
      ApiUrl.myOccupantsUrl,
      queryParameters: {
        if (tenantId.isNotEmpty) 'tenant_id': tenantId,
        'type': type,
      },
    );

    final data = response?['data'];
    if (data is! Map<String, dynamic>) return const [];
    final reserves = data['reserves'];
    if (reserves is! List) return const [];

    // Collect the (primaryTenantId, propertyId) needed to re-fetch each reserve,
    // deduped by reserve id so the same stay isn't loaded twice.
    final stubs = <({String primaryTenantId, String propertyId})>[];
    final seen = <String>{};
    for (final reserve in reserves.whereType<Map<String, dynamic>>()) {
      final reserveId = reserve['id']?.toString();
      final propertyId = reserve['property_id']?.toString() ??
          (reserve['property'] is Map<String, dynamic>
              ? reserve['property']['id']?.toString()
              : null);
      final primaryTenantId = reserve['primary_tenant'] is Map<String, dynamic>
          ? reserve['primary_tenant']['id']?.toString()
          : null;
      if (propertyId == null ||
          propertyId.isEmpty ||
          primaryTenantId == null ||
          primaryTenantId.isEmpty) {
        continue;
      }
      final key = reserveId ?? '$primaryTenantId|$propertyId';
      if (!seen.add(key)) continue;
      stubs.add((primaryTenantId: primaryTenantId, propertyId: propertyId));
    }

    if (stubs.isEmpty) return const [];

    // Load each reserve's full data in parallel.
    final results = await Future.wait(
      stubs.map(
        (s) => getReserves(tenantId: s.primaryTenantId, propertyId: s.propertyId),
      ),
    );
    return results.expand((r) => r).toList();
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

  /// Fetch the current user's own signature status for a document.
  /// `GET /my-stays/documents/{documentId}/signature-status`
  static Future<MySignatureStatus?> getMySignatureStatus(
    String documentId,
  ) async {
    final response = await BaseService().get(
      ApiUrl.documentSignatureStatusUrl(documentId),
    );

    final data = response?['data'];
    if (data is Map<String, dynamic>) {
      return MySignatureStatus.fromJson(data);
    }
    return null;
  }

  /// Remind a document's pending signers to sign.
  /// `POST /my-stays/documents/{documentId}/notify-signature`
  ///
  /// Pass [tenantId] to remind a single signer; omit it to remind everyone who
  /// is still pending. Returns the raw response so callers can read the success
  /// flag / message.
  static Future<Map<String, dynamic>?> notifyPendingSigners(
    String documentId, {
    String? tenantId,
  }) async {
    return BaseService().post(
      ApiUrl.documentNotifySignatureUrl(documentId),
      data: {
        if (tenantId != null && tenantId.isNotEmpty) 'tenant_id': tenantId,
      },
      isShowMessage: false,
    );
  }

  /// List uploaded documents for a stay/reservation.
  /// `GET /api/v2/my-stays/documents?tenant_stay_id=<id>[&document_type=<type>]`
  ///
  /// Pass [documentType] (e.g. `ELECTRICITY`, `LEASE_AGREEMENT`) to filter the
  /// list to a single document type.
  static Future<List<LeaseDocument>> getLeaseDocuments(
    String tenantStayId, {
    String? documentType,
  }) async {
    final response = await BaseService().get(
      ApiUrl.myStaysDocumentsUrl,
      queryParameters: {
        'tenant_stay_id': tenantStayId,
        if (documentType != null && documentType.isNotEmpty)
          'document_type': documentType,
      },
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

  /// Upload a document for a stay/reservation.
  /// `POST /api/v2/my-stays/documents/upload` (multipart)
  ///
  /// [documentType] must be one of the backend's allowed values, e.g.
  /// `LEASE_AGREEMENT`, `TENANT_INSURANCE`, `ELECTRICITY`, `WATER_TRANSFER`,
  /// `GAS_TRANSFER`, `HOT_WATER_TANK`, `EMPLOYMENT_LETTER`, `PAY_STUB`,
  /// `LEAVE_NOTICE`, `OFFER_TO_LEASE`.
  ///
  /// [tenantId] is optional — pass an occupant's id to attach the document to
  /// that occupant; omit it to attach it to the logged-in user. The backend
  /// derives `property_id` / `owner_id` from the stay, so they aren't sent.
  static Future<Map<String, dynamic>?> uploadLeaseDocument({
    required String tenantStayId,
    required String documentType,
    required File file,
    String? tenantId,
  }) async {
    final formData = FormData.fromMap({
      'tenant_stay_id': tenantStayId,
      'document_type': documentType,
      if (tenantId != null && tenantId.isNotEmpty) 'tenant_id': tenantId,
      'file': await MultipartFile.fromFile(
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
  ///
  /// Handles both response shapes the backend has used:
  /// - `data: [ {notice}, ... ]` (flat list), and
  /// - `data: { leaveNotices: [ [ {notice}, ... ], <count> ] }` (paginated
  ///   tuple — the notices array followed by a total count).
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
    List? noticesJson;
    if (data is List) {
      noticesJson = data;
    } else if (data is Map<String, dynamic>) {
      final leaveNotices = data['leaveNotices'];
      if (leaveNotices is List) {
        // Tuple shape `[ [notices], count ]` → unwrap the inner list; otherwise
        // treat the list itself as the notices.
        noticesJson = leaveNotices.isNotEmpty && leaveNotices.first is List
            ? leaveNotices.first as List
            : leaveNotices;
      }
    }

    if (noticesJson == null) return const [];
    return noticesJson
        .whereType<Map<String, dynamic>>()
        .map(LeaveNotice.fromJson)
        .toList();
  }

  /// Submit a leave notice for the current tenant.
  /// `POST /api/v2/my-stays/leave-notices`
  static Future<Map<String, dynamic>?> submitLeaveNotice(
    LeaveNoticeRequest request,
  ) async {
    return BaseService().post(ApiUrl.leaveNoticesUrl, data: request.toJson());
  }

  /// Tenant response to an existing leave notice via the same upsert endpoint.
  /// `POST /api/v2/my-stays/leave-notices`
  ///
  /// - Accept / Decline: pass [status] `ACCEPTED` / `DECLINED` only.
  /// - Counter-back (tenant proposes a new date): pass [status] `COUNTERED`
  ///   together with [moveOutDate] (and optionally [legalTerminationDate]).
  ///
  /// The backend derives `property_id` / `owner_id` from [tenantStayId].
  static Future<Map<String, dynamic>?> respondToLeaveNotice({
    required String tenantStayId,
    required String status,
    String? moveOutDate,
    String? legalTerminationDate,
  }) async {
    return BaseService().post(
      ApiUrl.leaveNoticesUrl,
      data: {
        'tenant_stay_id': tenantStayId,
        'status': status,
        if (moveOutDate != null && moveOutDate.isNotEmpty)
          'move_out_date': moveOutDate,
        if (legalTerminationDate != null && legalTerminationDate.isNotEmpty)
          'legal_termination_date': legalTerminationDate,
      },
    );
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

  // -------------------------  Keys & Lockbox -------------------------

  /// Fetch the key access record for a single stay.
  /// `GET /my-stays/key-access?tenant_stay_id=<id>`
  ///
  /// The combined `GET /my-stays/reserves` call already embeds this as
  /// `key_access`, so prefer reading `Reserve.keyAccess`; use this only when a
  /// standalone refresh is needed.
  static Future<KeyAccess?> getKeyAccess(String tenantStayId) async {
    final response = await BaseService().get(
      ApiUrl.keyAccessUrl,
      queryParameters: {'tenant_stay_id': tenantStayId},
    );

    final data = response?['data'];
    if (data is Map<String, dynamic>) {
      return KeyAccess.fromJson(data);
    }
    return null;
  }

  /// Create or update (upsert) a stay's key access record.
  /// `POST /my-stays/key-access`
  ///
  /// Upserts on [tenantStayId]; send only the fields that change.
  /// - Confirm Retrieval → [status] `RETRIEVED` + [keysRetrieved] +
  ///   [liabilityAgreed].
  /// - Confirm Return (End of Lease) → [status] `RETURNED`.
  ///
  /// [status] is one of `GRANTED` | `RETRIEVED` | `RETURNED`.
  static Future<Map<String, dynamic>?> upsertKeyAccess({
    required String tenantStayId,
    String? status,
    String? accessTime,
    String? returnDeadline,
    Map<String, int>? keysRetrieved,
    bool? liabilityAgreed,
    String? retrievedAt,
    String? returnedAt,
  }) async {
    return BaseService().post(
      ApiUrl.keyAccessUrl,
      data: {
        'tenant_stay_id': tenantStayId,
        if (status != null) 'status': status,
        if (accessTime != null) 'access_time': accessTime,
        if (returnDeadline != null) 'return_deadline': returnDeadline,
        if (keysRetrieved != null) 'keys_retrieved': keysRetrieved,
        if (liabilityAgreed != null) 'liability_agreed': liabilityAgreed,
        if (retrievedAt != null) 'retrieved_at': retrievedAt,
        if (returnedAt != null) 'returned_at': returnedAt,
      },
    );
  }

  /// Tenant requests early move-in (status starts `PENDING`).
  /// `POST /my-stays/key-access/early-access`
  static Future<Map<String, dynamic>?> requestEarlyAccess({
    required String tenantStayId,
    required String requestedMoveInDate,
    String? requestedTime,
    String? reason,
  }) async {
    return BaseService().post(
      ApiUrl.earlyAccessUrl,
      data: {
        'tenant_stay_id': tenantStayId,
        'requested_move_in_date': requestedMoveInDate,
        if (requestedTime != null && requestedTime.isNotEmpty)
          'requested_time': requestedTime,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
  }

  /// Owner approves / declines an early-access request.
  /// `POST /my-stays/key-access/early-access/:id/respond`
  ///
  /// [status] is `APPROVED` | `DECLINED`; [declineReason] only on decline.
  static Future<Map<String, dynamic>?> respondToEarlyAccess({
    required String requestId,
    required String status,
    String? declineReason,
  }) async {
    return BaseService().post(
      ApiUrl.earlyAccessRespondUrl(requestId),
      data: {
        'status': status,
        if (declineReason != null && declineReason.isNotEmpty)
          'decline_reason': declineReason,
      },
    );
  }

  /// Create a key work order — order extra keys or report an issue.
  /// `POST /my-stays/key-work-orders` (status starts `SUBMITTED`)
  ///
  /// [type] is `ORDER_EXTRA_KEYS` | `REPORT_ISSUE`. For `REPORT_ISSUE` pass
  /// [issueType]. Pass [agentId] + [scheduledDate] (from the picked tour slot)
  /// so the backend blocks that agent's calendar.
  static Future<Map<String, dynamic>?> createKeyWorkOrder({
    required String tenantStayId,
    required String type,
    String? issueType,
    Map<String, int>? requestedKeys,
    String? keyLocation,
    bool? needsLockbox,
    String? agentId,
    String? scheduledDate,
    String? scheduledTime,
    String? scopeOfWork,
  }) async {
    return BaseService().post(
      ApiUrl.keyWorkOrdersUrl,
      data: {
        'tenant_stay_id': tenantStayId,
        'type': type,
        if (issueType != null) 'issue_type': issueType,
        if (requestedKeys != null) 'requested_keys': requestedKeys,
        if (keyLocation != null) 'key_location': keyLocation,
        if (needsLockbox != null) 'needs_lockbox': needsLockbox,
        if (agentId != null && agentId.isNotEmpty) 'agent_id': agentId,
        if (scheduledDate != null) 'scheduled_date': scheduledDate,
        if (scheduledTime != null) 'scheduled_time': scheduledTime,
        if (scopeOfWork != null) 'scope_of_work': scopeOfWork,
      },
    );
  }

  /// Update a key work order (status timeline + rating).
  /// `PATCH /my-stays/key-work-orders/:id`
  ///
  /// [status] values — Extra Keys: `SUBMITTED → PICK_UP → DUPLICATION →
  /// DELIVERED`; Report Issue: `SUBMITTED → INSPECT → IN_PROGRESS → COMPLETE`;
  /// `CANCELLED` any time. [rating] is 1–5.
  static Future<Map<String, dynamic>?> updateKeyWorkOrder({
    required String workOrderId,
    String? status,
    int? rating,
    String? scopeOfWork,
  }) async {
    return BaseService().patch(
      ApiUrl.keyWorkOrderByIdUrl(workOrderId),
      data: {
        if (status != null) 'status': status,
        if (rating != null) 'rating': rating,
        if (scopeOfWork != null) 'scope_of_work': scopeOfWork,
      },
    );
  }

  /// Upload one key/lockbox photo or video (owner). Call once per file.
  /// `POST /properties2/keys/upload-photo` (multipart)
  ///
  /// [keyType] e.g. `front_door`, `back_door`, `lockbox`, `lockbox_zoomed`.
  /// [mediaType] is `PHOTO` (default) | `VIDEO`.
  static Future<Map<String, dynamic>?> uploadKeyMedia({
    required String propertyId,
    required String keyType,
    required File file,
    String mediaType = 'PHOTO',
  }) async {
    final formData = FormData.fromMap({
      'property_id': propertyId,
      'key_type': keyType,
      'media_type': mediaType,
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });
    return BaseService().postFormData(
      ApiUrl.keysUploadPhotoUrl,
      formData: formData,
    );
  }
}
