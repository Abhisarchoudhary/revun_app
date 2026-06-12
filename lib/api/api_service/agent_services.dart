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

  /// Fetch a single agent's details by [agentId].
  ///
  /// The backend exposes no "get user by id" endpoint, so this lists the
  /// leasing agents and matches client-side (mirrors the web app's
  /// `data.find(u => u.id === agentId)`).
  static Future<AgentItem?> getAgentById(
    String agentId, {
    String role = 'LEASING_AGENT',
  }) async {
    if (agentId.isEmpty) return null;
    final response = await searchAgents(role: role, pageSize: 100);
    if (response == null) return null;
    for (final agent in response.agents) {
      if (agent.id == agentId) return agent;
    }
    return null;
  }

  /// Fetch a single user/agent profile directly via `GET /api/v2/users/{agentId}`.
  ///
  /// Returns an [AgentItem] populated from the `data` object, including
  /// `tours_count`, `listings_count`, and `profile_photo`.
  static Future<AgentItem?> getAgentByIdDirect(String agentId) async {
    if (agentId.isEmpty) return null;
    final data = await BaseService().get(ApiUrl.userByIdUrl(agentId));
    if (data == null) return null;
    final userData = data['data'];
    if (userData is! Map<String, dynamic>) return null;
    return AgentItem.fromJson(userData);
  }
}
