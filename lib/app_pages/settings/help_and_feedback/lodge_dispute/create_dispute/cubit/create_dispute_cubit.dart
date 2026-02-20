import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/dispute_service.dart';
import 'package:rypm_app/models/dispute/dispute_case_model.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_state.dart';

class CreateDisputeCubit extends Cubit<CreateDisputeState> {
  CreateDisputeCubit() : super(CreateDisputeState());

  static const int _casesLimit = 20;
  static const int _tenantsLimit = 10;
  static const int _propertiesLimit = 10;

  /// Fetch dispute cases list (intro page) - initial load
  Future<void> fetchDisputeCases() async {
    emit(state.copyWith(isLoadingCases: true, errorMessage: null));
    try {
      final res = await DisputeService.getDisputeCases(page: 1, limit: _casesLimit);
      if (res != null && res.success == true) {
        final list = res.cases ?? [];
        final total = res.total ?? list.length;
        emit(state.copyWith(
          cases: list,
          casesPage: 1,
          hasMoreCases: list.length < total,
          isLoadingCases: false,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          cases: [],
          casesPage: 1,
          hasMoreCases: false,
          isLoadingCases: false,
          errorMessage: res?.message ?? 'Failed to load cases',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingCases: false,
        errorMessage: 'Error: $e',
      ));
    }
  }

  /// Load more dispute cases (pagination)
  Future<void> loadMoreDisputeCases() async {
    if (state.isLoadingMoreCases || !state.hasMoreCases) return;
    emit(state.copyWith(isLoadingMoreCases: true));
    try {
      final nextPage = state.casesPage + 1;
      final res = await DisputeService.getDisputeCases(page: nextPage, limit: _casesLimit);
      if (res != null && res.success == true) {
        final newList = [...state.cases, ...?res.cases];
        final total = res.total ?? newList.length;
        emit(state.copyWith(
          cases: newList,
          casesPage: nextPage,
          hasMoreCases: newList.length < (total),
          isLoadingMoreCases: false,
        ));
      } else {
        emit(state.copyWith(hasMoreCases: false, isLoadingMoreCases: false));
      }
    } catch (_) {
      emit(state.copyWith(isLoadingMoreCases: false));
    }
  }

  /// Fetch tenants (detail page) - initial or with search
  Future<void> fetchTenants({String? search, bool reset = false}) async {
    if (reset) {
      emit(state.copyWith(tenants: [], tenantsPage: 1, hasMoreTenants: true));
    }
    emit(state.copyWith(
      isLoadingTenants: true,
      tenantsSearchQuery: search ?? state.tenantsSearchQuery,
      errorMessage: null,
    ));
    try {
      final res = await DisputeService.getTenants(
        page: 1,
        limit: _tenantsLimit,
        search: search ?? state.tenantsSearchQuery,
      );
      if (res != null && res.success == true) {
        final list = res.data ?? [];
        final total = res.total ?? list.length;
        emit(state.copyWith(
          tenants: list,
          tenantsPage: 1,
          hasMoreTenants: list.length < total,
          isLoadingTenants: false,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          tenants: [],
          tenantsPage: 1,
          hasMoreTenants: false,
          isLoadingTenants: false,
          errorMessage: res?.message ?? 'Failed to load users',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingTenants: false,
        errorMessage: 'Error: $e',
      ));
    }
  }

  /// Load more tenants (pagination)
  Future<void> loadMoreTenants() async {
    if (state.isLoadingMoreTenants || !state.hasMoreTenants) return;
    emit(state.copyWith(isLoadingMoreTenants: true));
    try {
      final nextPage = state.tenantsPage + 1;
      final res = await DisputeService.getTenants(
        page: nextPage,
        limit: _tenantsLimit,
        search: state.tenantsSearchQuery,
      );
      if (res != null && res.success == true) {
        final newList = [...state.tenants, ...?res.data];
        final total = res.total ?? newList.length;
        emit(state.copyWith(
          tenants: newList,
          tenantsPage: nextPage,
          hasMoreTenants: newList.length < total,
          isLoadingMoreTenants: false,
        ));
      } else {
        emit(state.copyWith(hasMoreTenants: false, isLoadingMoreTenants: false));
      }
    } catch (_) {
      emit(state.copyWith(isLoadingMoreTenants: false));
    }
  }

  /// Fetch properties (detail page) - initial
  Future<void> fetchProperties({bool reset = false}) async {
    if (reset) {
      emit(state.copyWith(properties: [], propertiesPage: 1, hasMoreProperties: true));
    }
    emit(state.copyWith(isLoadingProperties: true, errorMessage: null));
    try {
      final res = await DisputeService.getProperties(page: 1, limit: _propertiesLimit);
      if (res != null && (res.success == true || res.data != null)) {
        final list = res.data ?? [];
        final total = res.totalCount ?? list.length;
        emit(state.copyWith(
          properties: list,
          propertiesPage: 1,
          hasMoreProperties: list.length < total,
          isLoadingProperties: false,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          properties: [],
          propertiesPage: 1,
          hasMoreProperties: false,
          isLoadingProperties: false,
          errorMessage: res?.message ?? 'Failed to load properties',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingProperties: false,
        errorMessage: 'Error: $e',
      ));
    }
  }

  /// Load more properties (pagination)
  Future<void> loadMoreProperties() async {
    if (state.isLoadingMoreProperties || !state.hasMoreProperties) return;
    emit(state.copyWith(isLoadingMoreProperties: true));
    try {
      final nextPage = state.propertiesPage + 1;
      final res = await DisputeService.getProperties(page: nextPage, limit: _propertiesLimit);
      if (res != null && res.data != null && res.data!.isNotEmpty) {
        final newList = [...state.properties, ...res.data!];
        final total = res.totalCount ?? newList.length;
        emit(state.copyWith(
          properties: newList,
          propertiesPage: nextPage,
          hasMoreProperties: newList.length < total,
          isLoadingMoreProperties: false,
        ));
      } else {
        emit(state.copyWith(hasMoreProperties: false, isLoadingMoreProperties: false));
      }
    } catch (_) {
      emit(state.copyWith(isLoadingMoreProperties: false));
    }
  }

  /// Fetch single case by ID (logged_case_details page)
  Future<void> fetchCaseById(String id) async {
    emit(state.copyWith(isLoadingCaseDetail: true, errorMessage: null, clearCaseDetail: true));
    try {
      final res = await DisputeService.getDisputeCaseById(id);
      if (res != null && res.success == true && res.data != null) {
        emit(state.copyWith(
          caseDetail: res.data,
          isLoadingCaseDetail: false,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          isLoadingCaseDetail: false,
          errorMessage: res?.message ?? 'Failed to load case',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingCaseDetail: false,
        errorMessage: 'Error: $e',
      ));
    }
  }

  /// Create dispute case (submit)
  /// [incidents] list of {timeline: ISO string, description: string}
  /// [filePaths] and [fileIncidentIndices] same length
  Future<CreateDisputeCaseData?> submitCase({
    required String coreIssue,
    required String propertyId,
    required String disputedAgainstId,
    required List<Map<String, String>> incidents,
    required bool declarationAccepted,
    required List<String> filePaths,
    required List<int> fileIncidentIndices,
  }) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      final res = await DisputeService.createDisputeCase(
        coreIssue: coreIssue,
        propertyId: propertyId,
        disputedAgainstId: disputedAgainstId,
        incidents: incidents,
        declarationAccepted: declarationAccepted,
        filePaths: filePaths,
        fileIncidentIndices: fileIncidentIndices,
      );
      if (res != null && res.success == true && res.data != null) {
        emit(state.copyWith(
          isSubmitting: false,
          createdCaseId: res.data!.id,
          errorMessage: null,
        ));
        return res.data;
      } else {
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: res?.message ?? 'Failed to submit case',
        ));
        return null;
      }
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Error: $e',
      ));
      return null;
    }
  }

  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }
}
