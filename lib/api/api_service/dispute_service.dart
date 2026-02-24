import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:rypm_app/api/api_service/property_services.dart';
import 'package:rypm_app/api/api_url.dart';
import 'package:rypm_app/api/base_service.dart';
import 'package:rypm_app/models/dispute/dispute_case_model.dart';
import 'package:rypm_app/models/dispute/tenant_list_model.dart';
import 'package:rypm_app/models/properties_list_model.dart';

class DisputeService {
  /// GET dispute cases (my list) with pagination
  static Future<DisputeCaseListResponse?> getDisputeCases({
    int page = 1,
    int limit = 20,
  }) async {
    final data = await BaseService().get(
      ApiUrl.disputeCasesUrl,
      queryParameters: {'page': page, 'limit': limit},
    );
    if (data != null) {
      return DisputeCaseListResponse.fromJson(data);
    }
    return null;
  }

  /// GET single dispute case by ID
  static Future<DisputeCaseDetailResponse?> getDisputeCaseById(
    String id,
  ) async {
    final data = await BaseService().get(ApiUrl.disputeCaseByIdUrl(id));
    if (data != null) {
      return DisputeCaseDetailResponse.fromJson(data);
    }
    return null;
  }

  /// GET public tenants (for "disputed against" picker) with pagination and search
  static Future<TenantListResponse?> getTenants({
    int page = 1,
    int limit = 10,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sort_by': sortBy,
      'sort_order': sortOrder,
    };
    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }
    final data = await BaseService().get(
      ApiUrl.publicTenantsUrl,
      queryParameters: query,
    );
    if (data != null) {
      return TenantListResponse.fromJson(data);
    }
    return null;
  }

  /// GET properties list (reuse PropertyServices with pagination)
  static Future<PropertiesListModel?> getProperties({
    int page = 1,
    int limit = 10,
  }) async {
    return PropertyServices.getPropertiesList(
      pageNumber: page,
      pageSize: limit,
    );
  }

  /// POST create dispute case (multipart: fields + files)
  /// [incidents] list of {timeline: ISO string, description: string}
  /// [filePaths] list of file paths; [fileIncidentIndices] parallel list: incident index for each file
  static Future<CreateDisputeCaseResponse?> createDisputeCase({
    required String coreIssue,
    required String propertyId,
    required String disputedAgainstId,
    required List<Map<String, String>> incidents,
    required bool declarationAccepted,
    required List<String> filePaths,
    required List<int> fileIncidentIndices,
  }) async {
    final formData = FormData();

    formData.fields.add(MapEntry('core_issue', coreIssue));
    formData.fields.add(MapEntry('property_id', propertyId));
    formData.fields.add(MapEntry('disputed_against_id', disputedAgainstId));

    // Backend returns "Expected object, received array" when given JSON arrays.
    // Send incidents and file_metadata as objects keyed by index so server gets object.
    final incidentsAsObject = <String, dynamic>{};
    for (var i = 0; i < incidents.length; i++) {
      incidentsAsObject['$i'] = incidents[i];
    }
    formData.fields.add(MapEntry('incidents', jsonEncode(incidentsAsObject)));

    formData.fields.add(
      MapEntry('declaration_accepted', declarationAccepted.toString()),
    );

    final fileMetadataAsObject = <String, dynamic>{};
    for (var i = 0; i < fileIncidentIndices.length; i++) {
      fileMetadataAsObject['$i'] = {'incident_index': fileIncidentIndices[i]};
    }
    // formData.fields.add(
    //   MapEntry('file_metadata', jsonEncode(fileMetadataAsObject)),
    // );

    // Multiple parts with key "files" (same as Postman)
    final filesKey = 'files';
    for (int i = 0; i < filePaths.length; i++) {
      final path = filePaths[i];
      final name = path.split('/').last;
      formData.files.add(
        MapEntry(filesKey, await MultipartFile.fromFile(path, filename: name)),
      );
    }
    print('--- FormData Debug ---');

    // 1. Print all text fields
    for (var field in formData.fields) {
      print('Field: ${field.key} -> ${field.value}');
    }

    // 2. Print all file metadata
    for (var file in formData.files) {
      print('File Key: ${file.key}');
      print('File Name: ${file.value.filename}');
      print('Content Type: ${file.value.contentType}');
      print('Size: ${file.value.length} bytes');
    }

    print('Total Length: ${formData.length}');
    print('--- End FormData Debug ---');
    print('formData: ${formData.toString()}');
    print('formData: ${formData.fields.toString()}');
    print('formData: ${formData.files.toString()}');
    print('formData: ${formData.length}');

    final data = await BaseService().postFormData(
      ApiUrl.disputeCasesUrl,
      formData: formData,
      isShowMessage: true,
    );
    if (data != null) {
      return CreateDisputeCaseResponse.fromJson(data);
    }
    return null;
  }
}
