import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/models/reserve/reserve_request.dart';

import 'reserve_state.dart';

class ReserveCubit extends Cubit<ReserveState> {
  ReserveCubit() : super(ReserveState.initial());

  /// Begins a fresh reservation. Called when the user enters the flow
  /// (Reserve role selection screen). Resets any previous offer data.
  void start({String? tenantId, String? propertyId, String? ownerId, String? tenantStayId}) {
    emit(
      ReserveState.initial().copyWith(
        tenantId: tenantId,
        propertyId: propertyId,
        ownerId: ownerId,
        tenantStayId: tenantStayId,
      ),
    );
  }

  void setRole(String role) => emit(state.copyWith(userRole: role));

  void setWorkingWithAgent(bool value) =>
      emit(state.copyWith(workingWithAgent: value));

  void setAgentId(String? id) => emit(state.copyWith(agentId: id));

  void setMoveInDate(DateTime date) =>
      emit(state.copyWith(moveInDate: date));

  /// Date and time the offer expires (collected on the Offer Deadline screen).
  void setOfferDeadline(DateTime deadline) =>
      emit(state.copyWith(offerDeadline: deadline));

  /// Monthly rent offer. Deposit defaults to one month's rent unless set
  /// explicitly via [setDepositAmount].
  void setMonthlyRent(num rent) => emit(
        state.copyWith(
          monthlyRent: rent,
          depositAmount: state.depositAmount ?? rent,
        ),
      );

  void setDepositAmount(num amount) =>
      emit(state.copyWith(depositAmount: amount));

  void setAdditionalMonthlyRent(num amount) =>
      emit(state.copyWith(additionalMonthlyRent: amount));

  void setAdditionalNotes(String notes) =>
      emit(state.copyWith(additionalNotes: notes));

  void setContingencies(String contingencies) =>
      emit(state.copyWith(contingencies: contingencies));

  void setOccupants({int? count, String? howYouAddOccupants}) => emit(
        state.copyWith(
          noOfOccupants: count,
          howYouAddOccupants: howYouAddOccupants,
        ),
      );

  void setTermsAndConditions(bool value) =>
      emit(state.copyWith(termsAndConditions: value));

  void setOfferCancellationPolicy(bool value) =>
      emit(state.copyWith(offerCancellationPolicy: value));

  /// Submits the accumulated offer via `PUT /my-stays/reserve/{id}`.
  /// Returns `true` on success. [BaseService] already surfaces error toasts.
  ///
  /// Pass [stayId] to override the stay this update targets — needed when the
  /// user reaches this point without going through the reserve flow that seeds
  /// [ReserveState.tenantStayId] (e.g. accepting an invite via "Sign Now"),
  /// so the PUT isn't rejected with "stay_id must be a string".
  Future<bool> submit({String? stayId}) async {
    emit(state.copyWith(status: ReserveStatus.submitting, errorMessage: null));

    final request = ReserveRequest(
      tenantId: state.tenantId,
      propertyId: state.propertyId,
      ownerId: state.ownerId,
      monthlyRent: state.monthlyRent,
      moveInDate: state.moveInDate,
      additionalMonthlyRent: state.additionalMonthlyRent ?? 0,
      contingencies: state.contingencies,
      depositAmount: state.depositAmount,
      termsAndConditions: state.termsAndConditions,
      offerCancellationPolicy: state.offerCancellationPolicy,
      additionalNotes: state.additionalNotes,
      noOfOccupants: state.noOfOccupants,
      howYouAddOccupants: state.howYouAddOccupants,
      offerDeadline: state.offerDeadline,
      agentId: state.agentId,
      stayId: stayId ?? state.tenantStayId,
    );

    log("Submitting reservation: ${request.toJson()}");

    final response = await MyStaysService.updateReserve(request);

    final isSuccess = response != null &&
        (response['success'] == true || response['status'] == true);

    if (isSuccess) {
      emit(state.copyWith(status: ReserveStatus.success));
      return true;
    }

    emit(
      state.copyWith(
        status: ReserveStatus.failure,
        errorMessage: response?['message']?.toString() ?? 'Reservation failed',
      ),
    );
    return false;
  }
}
