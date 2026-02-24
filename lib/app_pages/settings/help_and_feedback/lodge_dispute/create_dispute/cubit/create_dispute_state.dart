import 'package:rypm_app/models/dispute/dispute_case_model.dart';
import 'package:rypm_app/models/dispute/tenant_list_model.dart';
import 'package:rypm_app/models/properties_list_model.dart';

class CreateDisputeState {
  // Cases list (intro page)
  final List<DisputeCaseListItem> cases;
  final int casesPage;
  final bool hasMoreCases;
  final bool isLoadingCases;
  final bool isLoadingMoreCases;

  // Tenants (detail page - disputed against)
  final List<TenantListItem> tenants;
  final int tenantsPage;
  final bool hasMoreTenants;
  final String? tenantsSearchQuery;
  final bool isLoadingTenants;
  final bool isLoadingMoreTenants;

  // Properties (detail page)
  final List<PropertiesListData> properties;
  final int propertiesPage;
  final bool hasMoreProperties;
  final bool isLoadingProperties;
  final bool isLoadingMoreProperties;

  // Single case detail (logged_case_details page)
  final DisputeCaseDetail? caseDetail;
  final bool isLoadingCaseDetail;

  // Submit
  final bool isSubmitting;
  final String? createdCaseId;

  final String? errorMessage;

  CreateDisputeState({
    this.cases = const [],
    this.casesPage = 1,
    this.hasMoreCases = true,
    this.isLoadingCases = false,
    this.isLoadingMoreCases = false,
    this.tenants = const [],
    this.tenantsPage = 1,
    this.hasMoreTenants = true,
    this.tenantsSearchQuery,
    this.isLoadingTenants = false,
    this.isLoadingMoreTenants = false,
    this.properties = const [],
    this.propertiesPage = 1,
    this.hasMoreProperties = true,
    this.isLoadingProperties = false,
    this.isLoadingMoreProperties = false,
    this.caseDetail,
    this.isLoadingCaseDetail = false,
    this.isSubmitting = false,
    this.createdCaseId,
    this.errorMessage,
  });

  CreateDisputeState copyWith({
    List<DisputeCaseListItem>? cases,
    int? casesPage,
    bool? hasMoreCases,
    bool? isLoadingCases,
    bool? isLoadingMoreCases,
    List<TenantListItem>? tenants,
    int? tenantsPage,
    bool? hasMoreTenants,
    String? tenantsSearchQuery,
    bool? isLoadingTenants,
    bool? isLoadingMoreTenants,
    List<PropertiesListData>? properties,
    int? propertiesPage,
    bool? hasMoreProperties,
    bool? isLoadingProperties,
    bool? isLoadingMoreProperties,
    DisputeCaseDetail? caseDetail,
    bool? isLoadingCaseDetail,
    bool clearCaseDetail = false,
    bool? isSubmitting,
    String? createdCaseId,
    String? errorMessage,
  }) {
    return CreateDisputeState(
      cases: cases ?? this.cases,
      casesPage: casesPage ?? this.casesPage,
      hasMoreCases: hasMoreCases ?? this.hasMoreCases,
      isLoadingCases: isLoadingCases ?? this.isLoadingCases,
      isLoadingMoreCases: isLoadingMoreCases ?? this.isLoadingMoreCases,
      tenants: tenants ?? this.tenants,
      tenantsPage: tenantsPage ?? this.tenantsPage,
      hasMoreTenants: hasMoreTenants ?? this.hasMoreTenants,
      tenantsSearchQuery: tenantsSearchQuery ?? this.tenantsSearchQuery,
      isLoadingTenants: isLoadingTenants ?? this.isLoadingTenants,
      isLoadingMoreTenants: isLoadingMoreTenants ?? this.isLoadingMoreTenants,
      properties: properties ?? this.properties,
      propertiesPage: propertiesPage ?? this.propertiesPage,
      hasMoreProperties: hasMoreProperties ?? this.hasMoreProperties,
      isLoadingProperties: isLoadingProperties ?? this.isLoadingProperties,
      isLoadingMoreProperties: isLoadingMoreProperties ?? this.isLoadingMoreProperties,
      caseDetail: clearCaseDetail ? null : (caseDetail ?? this.caseDetail),
      isLoadingCaseDetail: isLoadingCaseDetail ?? this.isLoadingCaseDetail,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdCaseId: createdCaseId ?? this.createdCaseId,
      errorMessage: errorMessage,
    );
  }
}
