enum ReserveStatus { initial, submitting, success, failure }

/// Shared state for the multi-screen "Reserve / Offer to Lease" flow.
/// Each screen writes its piece, and [ReserveCubit.submit] sends the whole
/// payload to `POST /my-stays/reserve` on the Offer Deadline screen.
class ReserveState {
  // Identifiers (set when the flow starts).
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;

  // Role selection screen.
  final String? userRole; // 'tenant' | 'agent'

  // Agent details screen.
  final bool? workingWithAgent;
  final String? agentId;

  // Move-in screen.
  final DateTime? moveInDate;

  // Offer deadline screen (date + time the offer expires).
  final DateTime? offerDeadline;

  // Rent screen.
  final num? monthlyRent;
  final num? depositAmount;

  // Prepaid months screen.
  final num? additionalMonthlyRent;

  // Additional notes screen.
  final String? additionalNotes;

  // Not collected pre-deadline yet — sensible defaults, setters exist for
  // wiring later screens.
  final String? contingencies;
  final int noOfOccupants;
  final String? howYouAddOccupants;
  final bool termsAndConditions;
  final bool offerCancellationPolicy;

  // Tenant stay id returned by the initial reserve API call.
  final String? tenantStayId;

  // Submission status.
  final ReserveStatus status;
  final String? errorMessage;

  const ReserveState({
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.tenantStayId,
    this.userRole,
    this.workingWithAgent,
    this.agentId,
    this.moveInDate,
    this.offerDeadline,
    this.monthlyRent,
    this.depositAmount,
    this.additionalMonthlyRent,
    this.additionalNotes,
    this.contingencies = 'None',
    this.noOfOccupants = 1,
    this.howYouAddOccupants = 'manual',
    this.termsAndConditions = true,
    this.offerCancellationPolicy = true,
    this.status = ReserveStatus.initial,
    this.errorMessage,
  });

  factory ReserveState.initial() => const ReserveState();

  ReserveState copyWith({
    String? tenantId,
    String? propertyId,
    String? ownerId,
    String? tenantStayId,
    String? userRole,
    bool? workingWithAgent,
    String? agentId,
    DateTime? moveInDate,
    DateTime? offerDeadline,
    num? monthlyRent,
    num? depositAmount,
    num? additionalMonthlyRent,
    String? additionalNotes,
    String? contingencies,
    int? noOfOccupants,
    String? howYouAddOccupants,
    bool? termsAndConditions,
    bool? offerCancellationPolicy,
    ReserveStatus? status,
    String? errorMessage,
  }) {
    return ReserveState(
      tenantId: tenantId ?? this.tenantId,
      propertyId: propertyId ?? this.propertyId,
      ownerId: ownerId ?? this.ownerId,
      tenantStayId: tenantStayId ?? this.tenantStayId,
      userRole: userRole ?? this.userRole,
      workingWithAgent: workingWithAgent ?? this.workingWithAgent,
      agentId: agentId ?? this.agentId,
      moveInDate: moveInDate ?? this.moveInDate,
      offerDeadline: offerDeadline ?? this.offerDeadline,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      depositAmount: depositAmount ?? this.depositAmount,
      additionalMonthlyRent: additionalMonthlyRent ?? this.additionalMonthlyRent,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      contingencies: contingencies ?? this.contingencies,
      noOfOccupants: noOfOccupants ?? this.noOfOccupants,
      howYouAddOccupants: howYouAddOccupants ?? this.howYouAddOccupants,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      offerCancellationPolicy:
          offerCancellationPolicy ?? this.offerCancellationPolicy,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
