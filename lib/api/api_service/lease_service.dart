import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/lease/lease_model.dart';

class LeaseService {
  /// `GET /api/v2/leases/property/:propertyId`
  /// Returns the first lease for the given property, or null if none found.
  static Future<LeaseModel?> getLeaseByProperty(String propertyId) async {
    final response = await BaseService().get(
      ApiUrl.leaseByPropertyUrl(propertyId),
      skipEnvelopeCheck: true,
    );

    final leases = response?['leases'];
    if (leases is List && leases.isNotEmpty) {
      return LeaseModel.fromJson(leases.first as Map<String, dynamic>);
    }
    return null;
  }

  /// Returns all leases for the given property.
  static Future<List<LeaseModel>> getLeasesByProperty(String propertyId) async {
    final response = await BaseService().get(
      ApiUrl.leaseByPropertyUrl(propertyId),
      skipEnvelopeCheck: true,
    );

    final leases = response?['leases'];
    if (leases is List) {
      return leases
          .whereType<Map<String, dynamic>>()
          .map(LeaseModel.fromJson)
          .toList();
    }
    return [];
  }
}
