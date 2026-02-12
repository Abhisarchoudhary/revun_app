import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/settings_service.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_state.dart';
import 'package:rypm_app/models/settings/support_ticket_model.dart';

class SupportTicketCubit extends Cubit<SupportTicketState> {
  SupportTicketCubit() : super(SupportTicketState());

  /// Fetch list of my tickets
  Future<void> fetchTickets({int page = 1, int limit = 20, String? status}) async {
    try {
      emit(state.copyWith(isLoading: true, errorMessage: null));

      final response = await SettingsService.getMyTickets(
        page: page,
        limit: limit,
        status: status,
      );

      if (response != null && response.success == true && response.data != null) {
        emit(
          state.copyWith(
            tickets: response.data!.tickets ?? [],
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            tickets: [],
            isLoading: false,
            errorMessage: response?.message ?? 'Failed to load tickets',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Error loading tickets: $e',
        ),
      );
    }
  }

  /// Fetch single ticket by ID (for detail screen)
  Future<void> fetchTicketById(String id) async {
    try {
      emit(state.copyWith(isLoadingDetail: true, errorMessage: null));

      final response = await SettingsService.getTicketById(id);

      if (response != null && response.success == true && response.data != null) {
        emit(
          state.copyWith(
            selectedTicket: response.data,
            isLoadingDetail: false,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoadingDetail: false,
            errorMessage: response?.message ?? 'Failed to load ticket',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingDetail: false,
          errorMessage: 'Error loading ticket: $e',
        ),
      );
    }
  }

  /// Create a new support ticket
  Future<SupportTicket?> createTicket({
    required List<String> issueTypes,
    required String description,
    List<String>? filePaths,
  }) async {
    try {
      emit(state.copyWith(isSubmitting: true, errorMessage: null));

      final response = await SettingsService.createSupportTicket(
        issueTypes: issueTypes,
        description: description,
        filePaths: filePaths,
      );

      if (response != null && response.success == true && response.data != null) {
        emit(state.copyWith(isSubmitting: false, errorMessage: null));
        return response.data;
      } else {
        emit(
          state.copyWith(
            isSubmitting: false,
            errorMessage: response?.message ?? 'Failed to create ticket',
          ),
        );
        return null;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Error creating ticket: $e',
        ),
      );
      return null;
    }
  }

  /// Cancel ticket
  Future<bool> cancelTicket(String id) async {
    try {
      emit(state.copyWith(isSubmitting: true, errorMessage: null));

      final response = await SettingsService.cancelTicket(id);

      if (response != null && response.success == true) {
        emit(state.copyWith(isSubmitting: false, errorMessage: null));
        if (state.selectedTicket?.id == id && response.data != null) {
          emit(state.copyWith(selectedTicket: response.data));
        }
        return true;
      } else {
        emit(
          state.copyWith(
            isSubmitting: false,
            errorMessage: response?.message ?? 'Failed to cancel ticket',
          ),
        );
        return false;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Error cancelling ticket: $e',
        ),
      );
      return false;
    }
  }

  /// Resolve ticket
  Future<bool> resolveTicket(String id) async {
    try {
      emit(state.copyWith(isSubmitting: true, errorMessage: null));

      final response = await SettingsService.resolveTicket(id);

      if (response != null && response.success == true) {
        emit(state.copyWith(isSubmitting: false, errorMessage: null));
        if (state.selectedTicket?.id == id && response.data != null) {
          emit(state.copyWith(selectedTicket: response.data));
        }
        return true;
      } else {
        emit(
          state.copyWith(
            isSubmitting: false,
            errorMessage: response?.message ?? 'Failed to resolve ticket',
          ),
        );
        return false;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Error resolving ticket: $e',
        ),
      );
      return false;
    }
  }

  /// Clear selected ticket (e.g. when leaving detail screen)
  void clearSelectedTicket() {
    emit(state.copyWith(clearSelectedTicket: true));
  }

  /// Clear error message
  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }
}
