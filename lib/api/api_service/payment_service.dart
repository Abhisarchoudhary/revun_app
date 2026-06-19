import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';

class PaymentService {
  /// Process a payment for a maintenance request (or any reference).
  /// `POST /payments/process`
  ///
  /// [amount] is the charge total (e.g. the request's `estimated_cost`).
  /// [method] identifies the selected option, e.g. `apple_pay` | `stripe`.
  ///
  /// NOTE: the exact body shape should be confirmed against the backend — these
  /// field names mirror the maintenance request payload conventions used
  /// elsewhere in the app.
  static Future<Map<String, dynamic>?> processPayment({
    required num amount,
    String? maintenanceRequestId,
    String method = 'stripe',
    String currency = 'CAD',
    String? tenantId,
    String? propertyId,
    String? ownerId,
    String? buildingId,
  }) async {
    final body = <String, dynamic>{
      'amount': amount,
      'currency': currency,
      'payment_method': method,
      if (maintenanceRequestId != null)
        'maintenance_request_id': maintenanceRequestId,
      if (tenantId != null) 'tenant_id': tenantId,
      if (propertyId != null) 'property_id': propertyId,
      if (ownerId != null) 'owner_id': ownerId,
      if (buildingId != null) 'building_id': buildingId,
    };
    return BaseService().post(ApiUrl.paymentsProcessUrl, data: body);
  }
}
