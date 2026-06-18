import 'package:revun/app_pages/chat/model/contact_model.dart';

enum ContactListStatus { initial, loading, loaded, error }

class ContactListState {
  final ContactListStatus status;
  final List<ContactModel> allContacts;
  final List<ContactModel> filteredContacts;
  final String searchQuery;
  final String? errorMessage;

  /// Ids of contacts ticked in multi-select (reel share) mode.
  final Set<String> selectedIds;

  const ContactListState({
    this.status = ContactListStatus.initial,
    this.allContacts = const [],
    this.filteredContacts = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.selectedIds = const {},
  });

  /// Contacts currently ticked, resolved against the full list.
  List<ContactModel> get selectedContacts =>
      allContacts.where((c) => selectedIds.contains(c.id)).toList();

  /// Get favorite contacts
  List<ContactModel> get favorites =>
      filteredContacts.where((c) => c.isFavorite).toList();

  /// Get non-favorite contacts grouped by first letter
  Map<String, List<ContactModel>> get groupedContacts {
    final nonFavorites = filteredContacts.where((c) => !c.isFavorite).toList();
    final Map<String, List<ContactModel>> grouped = {};

    for (final contact in nonFavorites) {
      final letter = contact.firstLetter;
      if (!grouped.containsKey(letter)) {
        grouped[letter] = [];
      }
      grouped[letter]!.add(contact);
    }

    // Sort keys alphabetically
    final sortedKeys = grouped.keys.toList()..sort();
    return {for (var key in sortedKeys) key: grouped[key]!};
  }

  bool get isLoading => status == ContactListStatus.loading;

  ContactListState copyWith({
    ContactListStatus? status,
    List<ContactModel>? allContacts,
    List<ContactModel>? filteredContacts,
    String? searchQuery,
    String? errorMessage,
    Set<String>? selectedIds,
  }) {
    return ContactListState(
      status: status ?? this.status,
      allContacts: allContacts ?? this.allContacts,
      filteredContacts: filteredContacts ?? this.filteredContacts,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }
}
