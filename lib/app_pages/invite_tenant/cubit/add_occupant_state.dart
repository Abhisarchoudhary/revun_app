import 'package:revun/models/tenant_search/tenant_search_response.dart';

enum AddOccupantStatus { initial, success, failure }

class AddOccupantState {
  final List<TenantSearchItem> results;
  final bool isSearching;

  /// Id of the occupant currently being added (null when idle).
  final String? addingId;
  final AddOccupantStatus status;
  final String? errorMessage;

  const AddOccupantState({
    this.results = const [],
    this.isSearching = false,
    this.addingId,
    this.status = AddOccupantStatus.initial,
    this.errorMessage,
  });

  AddOccupantState copyWith({
    List<TenantSearchItem>? results,
    bool? isSearching,
    String? addingId,
    AddOccupantStatus? status,
    String? errorMessage,
  }) {
    return AddOccupantState(
      results: results ?? this.results,
      isSearching: isSearching ?? this.isSearching,
      addingId: addingId,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
