import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/agent_search/agent_search_response.dart';

class AgentServices {
  /// Search / list leasing agents.
  /// `GET /api/v2/users?role=LEASING_AGENT&search=&page_number=&page_size=`
  ///
  /// The backend matches [search] against name/email. Omit it to list all
  /// agents for the given page.
  static Future<AgentSearchResponse?> searchAgents({
    String? search,
    String role = 'LEASING_AGENT',
    int pageNumber = 1,
    int pageSize = 20,
    bool? isActive,
  }) async {
    final query = search?.trim() ?? '';
    final data = await BaseService().get(
      ApiUrl.usersUrl,
      queryParameters: {
        'role': role,
        'page_number': pageNumber,
        'page_size': pageSize,
        if (query.isNotEmpty) 'search': query,
        if (isActive != null) 'is_active': isActive,
      },
    );
    if (data != null) {
      return AgentSearchResponse.fromJson(data);
    }
    return null;
  }
}
