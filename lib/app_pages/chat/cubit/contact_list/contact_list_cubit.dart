import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/chat_services.dart';
import 'package:rypm_app/app_pages/chat/model/contact_model.dart';

import 'contact_list_state.dart';

class ContactListCubit extends Cubit<ContactListState> {
  ContactListCubit() : super(const ContactListState());

  /// Load contacts from GET /chat/my-agents
  Future<void> loadContacts() async {
    emit(state.copyWith(status: ContactListStatus.loading));

    try {
      final response = await ChatService.getMyAgents();

      if (response == null || !response.success) {
        emit(
          state.copyWith(
            status: ContactListStatus.error,
            errorMessage: response?.message ?? 'Failed to load contacts',
          ),
        );
        return;
      }

      final contacts =
          response.data.map((agent) => ContactModel.fromAgent(agent)).toList();

      emit(
        state.copyWith(
          status: ContactListStatus.loaded,
          allContacts: contacts,
          filteredContacts: contacts,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ContactListStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Search contacts by name
  void searchContacts(String query) {
    final searchQuery = query.trim().toLowerCase();

    if (searchQuery.isEmpty) {
      emit(
        state.copyWith(searchQuery: '', filteredContacts: state.allContacts),
      );
      return;
    }

    final filtered =
        state.allContacts
            .where(
              (contact) => contact.name.toLowerCase().contains(searchQuery),
            )
            .toList();

    emit(state.copyWith(searchQuery: query, filteredContacts: filtered));
  }

  /// Toggle favorite status of a contact
  void toggleFavorite(String contactId) {
    final updatedContacts =
        state.allContacts.map((contact) {
          if (contact.id == contactId) {
            return contact.copyWith(isFavorite: !contact.isFavorite);
          }
          return contact;
        }).toList();

    // Re-apply search filter if active
    final filteredContacts =
        state.searchQuery.isEmpty
            ? updatedContacts
            : updatedContacts
                .where(
                  (contact) => contact.name.toLowerCase().contains(
                    state.searchQuery.toLowerCase(),
                  ),
                )
                .toList();

    emit(
      state.copyWith(
        allContacts: updatedContacts,
        filteredContacts: filteredContacts,
      ),
    );
  }
}
