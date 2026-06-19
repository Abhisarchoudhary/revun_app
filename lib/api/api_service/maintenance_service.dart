import 'dart:io';

import 'package:dio/dio.dart';
import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';

class MaintenanceService {
  static Future<Map<String, dynamic>?> uploadFiles({
    required String referenceId,
    required List<File> files,
    String? tenantId,
    String? propertyId,
    String? buildingId,
    String? ownerId,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('reference_id', referenceId));
    if (tenantId != null) formData.fields.add(MapEntry('tenant_id', tenantId));
    if (propertyId != null) formData.fields.add(MapEntry('property_id', propertyId));
    if (buildingId != null) formData.fields.add(MapEntry('building_id', buildingId));
    if (ownerId != null) formData.fields.add(MapEntry('owner_id', ownerId));

    final hasVideo = files.any((f) {
      final ext = f.path.split('.').last.toLowerCase();
      return ['mp4', 'mov', 'avi', 'mkv'].contains(ext);
    });
    formData.fields.add(MapEntry('type', hasVideo ? 'video' : 'photo'));

    for (final file in files) {
      final filename = file.path.split(RegExp(r'[/\\]')).last;
      final ext = filename.split('.').last.toLowerCase();
      formData.files.add(MapEntry(
        'files',
        await MultipartFile.fromFile(
          file.path,
          filename: filename,
          contentType: DioMediaType(_mimeMain(ext), _mimeSub(ext)),
        ),
      ));
    }

    return BaseService().postFormData(ApiUrl.maintenanceRequestUploadUrl, formData: formData);
  }

  static String _mimeMain(String ext) {
    switch (ext) {
      case 'mp4':
      case 'mov':
      case 'avi':
      case 'mkv':
        return 'video';
      default:
        return 'image';
    }
  }

  static String _mimeSub(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'jpeg';
      case 'png':
        return 'png';
      case 'gif':
        return 'gif';
      case 'webp':
        return 'webp';
      case 'mp4':
        return 'mp4';
      case 'mov':
        return 'quicktime';
      case 'avi':
        return 'x-msvideo';
      case 'mkv':
        return 'x-matroska';
      default:
        return 'jpeg';
    }
  }


  static Future<Map<String, dynamic>?> createRequest({
    required String description,
    String? tenantId,
    String? propertyId,
    String? ownerId,
    String? buildingId,
    String? serviceCategory,
    List<String>? affectedItems,
    String? location,
    String? issueStartTime,
    String? preferredCompletionTime,
  }) async {
    final body = <String, dynamic>{
      'description': description,
      'status': 'PENDING',
      if (tenantId != null) 'tenant_id': tenantId,
      if (propertyId != null) 'property_id': propertyId,
      if (ownerId != null) 'owner_id': ownerId,
      if (buildingId != null) 'building_id': buildingId,
      if (serviceCategory != null) 'service_category': serviceCategory,
      if (affectedItems != null) 'affected_items': affectedItems,
      if (location != null) 'location': location,
      if (issueStartTime != null) 'issue_start_time': issueStartTime,
      if (preferredCompletionTime != null)
        'preferred_completion_time': preferredCompletionTime,
    };
    return BaseService().post(ApiUrl.maintenanceRequestUrl, data: body);
  }

  /// Run AI analysis on a request (description + uploaded photos).
  /// `POST /maintenance/request/:id/analyze`
  ///
  /// Saves the AI results (service_category, priority, scope_of_work,
  /// estimated_cost, …) and moves the request to `AWAITING_APPROVAL`.
  static Future<Map<String, dynamic>?> analyzeRequest(String id) async {
    return BaseService().post(
      ApiUrl.maintenanceRequestAnalyzeUrl(id),
      data: const {},
    );
  }

  /// Fetch a single maintenance request (with its `uploads[]`).
  /// `GET /maintenance/request/:id`
  static Future<Map<String, dynamic>?> getRequestById(String id) async {
    return BaseService().get(ApiUrl.maintenanceRequestByIdUrl(id));
  }

  /// Owner approves a request (optionally overriding scope/cost/promo).
  /// `PATCH /maintenance/request/:id/approve`
  static Future<Map<String, dynamic>?> approveRequest(
    String id, {
    String? scopeOfWork,
    num? estimatedCost,
    String? promo,
  }) async {
    final body = <String, dynamic>{
      if (scopeOfWork != null) 'scope_of_work': scopeOfWork,
      if (estimatedCost != null) 'estimated_cost': estimatedCost,
      if (promo != null && promo.isNotEmpty) 'promo': promo,
    };
    return BaseService().patch(
      ApiUrl.maintenanceRequestApproveUrl(id),
      data: body,
    );
  }

  /// Owner rejects a request.
  /// `PATCH /maintenance/request/:id/reject`
  static Future<Map<String, dynamic>?> rejectRequest(
    String id, {
    String? reason,
  }) async {
    return BaseService().patch(
      ApiUrl.maintenanceRequestRejectUrl(id),
      data: {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
  }

  static Future<Map<String, dynamic>?> scheduleRequest({
    required String maintenanceRequestId,
    required String date,
    required String time,
    required String isPresent,
    String? tenantId,
    String? propertyId,
    String? ownerId,
    String? buildingId,
    String? keyLocation,
    String? lockBoxCode,
  }) async {
    final body = <String, dynamic>{
      'maintenance_request_id': maintenanceRequestId,
      'status': 'SCHEDULED',
      'date': date,
      'time': time,
      'is_present': isPresent,
      if (tenantId != null) 'tenant_id': tenantId,
      if (propertyId != null) 'property_id': propertyId,
      if (ownerId != null) 'owner_id': ownerId,
      if (buildingId != null) 'building_id': buildingId,
      if (keyLocation != null) 'key_location': keyLocation,
      if (lockBoxCode != null && lockBoxCode.isNotEmpty) 'lock_box_code': lockBoxCode,
    };
    return BaseService().post(ApiUrl.maintenanceScheduleUrl, data: body);
  }

  static Future<Map<String, dynamic>?> getRequests({
    int page = 1,
    int limit = 10,
    String sortOrder = 'desc',
    String sortBy = 'created_at',
    String? tenantId,
    String? propertyId,
    String? ownerId,
    String? buildingId,
    String? search,
    String? status,
    String? serviceCategory,
    String? issueStartTime,
    String? createdAfter,
    String? createdBefore,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sort_order': sortOrder,
      'sort_by': sortBy,
      if (tenantId != null) 'tenant_id': tenantId,
      if (propertyId != null) 'property_id': propertyId,
      if (ownerId != null) 'owner_id': ownerId,
      if (buildingId != null) 'building_id': buildingId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null) 'status': status,
      if (serviceCategory != null) 'service_category': serviceCategory,
      if (issueStartTime != null) 'issue_start_time': issueStartTime,
      if (createdAfter != null) 'created_after': createdAfter,
      if (createdBefore != null) 'created_before': createdBefore,
    };
    return BaseService().get(ApiUrl.maintenanceRequestsUrl, queryParameters: query);
  }
}
