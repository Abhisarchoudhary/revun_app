import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/tenant_search/tenant_search_response.dart';

class TenantServices {
  static Future<TenantSearchResponse?> searchTenants(String query) async {
    final data = await BaseService().get(
      ApiUrl.tenantsUrl,
      queryParameters: {'search': query},
    );
    if (data != null) {
      return TenantSearchResponse.fromJson(data);
    }
    return null;
  }
}
