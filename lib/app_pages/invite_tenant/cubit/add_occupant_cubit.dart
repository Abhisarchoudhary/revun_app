import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/api/api_service/tenant_services.dart';
import 'package:revun/models/reserve/add_occupant_request.dart';

import 'add_occupant_state.dart';

class AddOccupantCubit extends Cubit<AddOccupantState> {
  AddOccupantCubit() : super(const AddOccupantState());

  /// Monotonic counter used to discard out-of-order search responses.
  int _searchSeq = 0;

  /// Search existing users to add as an occupant by email or phone number.
  /// Hits `GET /tenants?search=` which matches server-side on name/email/phone.
  Future<void> search(String query) async {
    final trimmed = query.trim();

    // Mirror the existing "find existing user" flow: only search once the
    // user has typed enough to produce meaningful matches.
    if (trimmed.length < 3) {
      emit(state.copyWith(results: const [], isSearching: false));
      return;
    }

    final seq = ++_searchSeq;
    emit(state.copyWith(isSearching: true));

    final response = await TenantServices.searchTenants(trimmed);

    // A newer search started while this request was in flight — drop it.
    if (seq != _searchSeq) return;

    emit(
      state.copyWith(
        results: response?.tenants ?? const [],
        isSearching: false,
      ),
    );
  }

  /// Links the selected existing user as an occupant of the current stay.
  /// Returns `true` on success. [BaseService] surfaces error toasts.
  Future<bool> addOccupant({
    required String occupantId,
    String? tenantId,
    String? tenantStayId,
  }) async {
    emit(
      state.copyWith(
        addingId: occupantId,
        status: AddOccupantStatus.initial,
        errorMessage: null,
      ),
    );

    final request = AddOccupantRequest(
      occupantId: occupantId,
      tenantId: tenantId,
      tenantStayId: tenantStayId,
    );

    log("Adding occupant: ${request.toJson()}");

    final response = await MyStaysService.addOccupant(request);

    final isSuccess = response != null &&
        (response['success'] == true || response['status'] == true);

    emit(
      state.copyWith(
        addingId: null,
        status: isSuccess ? AddOccupantStatus.success : AddOccupantStatus.failure,
        errorMessage:
            isSuccess ? null : response?['message']?.toString() ?? 'Failed to add occupant',
      ),
    );
    return isSuccess;
  }
}
