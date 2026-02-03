import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/chat/model/contact_model.dart';

import 'contact_list_state.dart';

class ContactListCubit extends Cubit<ContactListState> {
  ContactListCubit() : super(const ContactListState());

  /// Initialize and load contacts
  Future<void> loadContacts() async {
    emit(state.copyWith(status: ContactListStatus.loading));

    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(milliseconds: 500));

      final contacts = _getSampleContacts();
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

  /// Sample contacts data - replace with API response later
  List<ContactModel> _getSampleContacts() {
    return const [
      // Favorites
      ContactModel(
        id: '1',
        name: 'Amelia W',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
        isFavorite: true,
      ),
      ContactModel(
        id: '2',
        name: 'Bella F',
        avatarUrl: 'https://i.pravatar.cc/150?img=2',
        isFavorite: true,
      ),
      // A
      ContactModel(
        id: '3',
        name: 'Aiden O',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
      ),
      ContactModel(
        id: '4',
        name: 'Amelia W',
        avatarUrl: 'https://i.pravatar.cc/150?img=4',
      ),
      ContactModel(
        id: '5',
        name: 'Asher S',
        avatarUrl: 'https://i.pravatar.cc/150?img=5',
      ),
      // B
      ContactModel(
        id: '6',
        name: 'Benny T',
        avatarUrl: 'https://i.pravatar.cc/150?img=6',
      ),
      ContactModel(
        id: '7',
        name: 'Bella E',
        avatarUrl: 'https://i.pravatar.cc/150?img=7',
      ),
      // C
      ContactModel(
        id: '8',
        name: 'Charlie M',
        avatarUrl: 'https://i.pravatar.cc/150?img=8',
      ),
      ContactModel(
        id: '9',
        name: 'Chloe R',
        avatarUrl: 'https://i.pravatar.cc/150?img=9',
      ),
      // D
      ContactModel(
        id: '10',
        name: 'Daniel K',
        avatarUrl: 'https://i.pravatar.cc/150?img=10',
      ),
      // E
      ContactModel(
        id: '11',
        name: 'Emma L',
        avatarUrl: 'https://i.pravatar.cc/150?img=11',
      ),
      ContactModel(
        id: '12',
        name: 'Ethan P',
        avatarUrl: 'https://i.pravatar.cc/150?img=12',
      ),
    ];
  }
}
