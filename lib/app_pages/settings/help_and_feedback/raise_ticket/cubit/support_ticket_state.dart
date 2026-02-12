import 'package:rypm_app/models/settings/support_ticket_model.dart';

class SupportTicketState {
  final List<SupportTicket> tickets;
  final SupportTicket? selectedTicket;
  final bool isLoading;
  final bool isLoadingDetail;
  final bool isSubmitting;
  final String? errorMessage;

  SupportTicketState({
    this.tickets = const [],
    this.selectedTicket,
    this.isLoading = false,
    this.isLoadingDetail = false,
    this.isSubmitting = false,
    this.errorMessage,
  });

  SupportTicketState copyWith({
    List<SupportTicket>? tickets,
    SupportTicket? selectedTicket,
    bool clearSelectedTicket = false,
    bool? isLoading,
    bool? isLoadingDetail,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return SupportTicketState(
      tickets: tickets ?? this.tickets,
      selectedTicket: clearSelectedTicket ? null : (selectedTicket ?? this.selectedTicket),
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}
