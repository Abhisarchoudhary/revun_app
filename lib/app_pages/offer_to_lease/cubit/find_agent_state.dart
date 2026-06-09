import 'package:revun/models/agent_search/agent_search_response.dart';

enum FindAgentStatus { initial, loading, loaded, loadingMore, failure }

class FindAgentState {
  final List<AgentItem> agents;
  final int totalCount;
  final FindAgentStatus status;

  /// Current (trimmed) search term sent to the API.
  final String searchQuery;

  /// Last page successfully loaded (1-based).
  final int pageNumber;

  /// Whether more pages are available to load.
  final bool hasMore;

  final String? errorMessage;

  const FindAgentState({
    this.agents = const [],
    this.totalCount = 0,
    this.status = FindAgentStatus.initial,
    this.searchQuery = '',
    this.pageNumber = 1,
    this.hasMore = false,
    this.errorMessage,
  });

  bool get isLoading => status == FindAgentStatus.loading;
  bool get isLoadingMore => status == FindAgentStatus.loadingMore;

  FindAgentState copyWith({
    List<AgentItem>? agents,
    int? totalCount,
    FindAgentStatus? status,
    String? searchQuery,
    int? pageNumber,
    bool? hasMore,
    String? errorMessage,
  }) {
    return FindAgentState(
      agents: agents ?? this.agents,
      totalCount: totalCount ?? this.totalCount,
      status: status ?? this.status,
      searchQuery: searchQuery ?? this.searchQuery,
      pageNumber: pageNumber ?? this.pageNumber,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
    );
  }
}
