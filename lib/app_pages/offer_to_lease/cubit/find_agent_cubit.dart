import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/agent_services.dart';

import 'find_agent_state.dart';

/// Drives the "Find Your Agent" screen — lists leasing agents from
/// `GET /users?role=LEASING_AGENT` with server-side search and pagination.
class FindAgentCubit extends Cubit<FindAgentState> {
  FindAgentCubit() : super(const FindAgentState());

  static const int _pageSize = 20;

  /// Monotonic counter used to discard out-of-order responses (a newer search
  /// or refresh started while an older request was still in flight).
  int _seq = 0;

  /// Loads the first page (called when the screen opens).
  Future<void> loadInitial() =>
      _fetch(page: 1, query: state.searchQuery, reset: true);

  /// Runs a fresh search, resetting the list and pagination.
  Future<void> search(String query) =>
      _fetch(page: 1, query: query.trim(), reset: true);

  /// Loads the next page and appends to the existing list.
  Future<void> loadMore() {
    if (state.isLoadingMore || state.isLoading || !state.hasMore) {
      return Future.value();
    }
    return _fetch(
      page: state.pageNumber + 1,
      query: state.searchQuery,
      reset: false,
    );
  }

  Future<void> _fetch({
    required int page,
    required String query,
    required bool reset,
  }) async {
    final seq = ++_seq;
    emit(
      state.copyWith(
        searchQuery: query,
        status: reset ? FindAgentStatus.loading : FindAgentStatus.loadingMore,
        errorMessage: null,
        // Clear immediately on a new search so stale results don't linger.
        agents: reset ? const [] : state.agents,
      ),
    );

    final response = await AgentServices.searchAgents(
      search: query.isEmpty ? null : query,
      pageNumber: page,
      pageSize: _pageSize,
    );

    // A newer request superseded this one — drop the result.
    if (seq != _seq) return;

    if (response == null) {
      emit(
        state.copyWith(
          status: FindAgentStatus.failure,
          errorMessage: 'Failed to load agents',
        ),
      );
      return;
    }

    final merged =
        reset ? response.agents : [...state.agents, ...response.agents];
    final hasMore =
        response.agents.isNotEmpty && merged.length < response.totalCount;

    emit(
      state.copyWith(
        agents: merged,
        totalCount: response.totalCount,
        status: FindAgentStatus.loaded,
        pageNumber: page,
        hasMore: hasMore,
      ),
    );
  }
}
