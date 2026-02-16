part of '../add_property_state.dart';

class CompanyDetailsState extends Equatable {
  final String companyName;
  final String corporationNumber;
  final String taxId;
  final String companyPhoneNumber;
  final String website;
  final String? companyAddress;
  final double? companyLat;
  final double? companyLng;

  const CompanyDetailsState({
    this.companyName = '',
    this.corporationNumber = '',
    this.taxId = '',
    this.companyPhoneNumber = '',
    this.website = '',
    this.companyAddress,
    this.companyLat,
    this.companyLng,
  });

  CompanyDetailsState copyWith({
    String? companyName,
    String? corporationNumber,
    String? taxId,
    String? companyPhoneNumber,
    String? website,
    String? companyAddress,
    double? companyLat,
    double? companyLng,
  }) {
    return CompanyDetailsState(
      companyName: companyName ?? this.companyName,
      corporationNumber: corporationNumber ?? this.corporationNumber,
      taxId: taxId ?? this.taxId,
      companyPhoneNumber: companyPhoneNumber ?? this.companyPhoneNumber,
      website: website ?? this.website,
      companyAddress: companyAddress ?? this.companyAddress,
      companyLat: companyLat ?? this.companyLat,
      companyLng: companyLng ?? this.companyLng,
    );
  }

  @override
  List<Object?> get props => [
        companyName,
        corporationNumber,
        taxId,
        companyPhoneNumber,
        website,
        companyAddress,
        companyLat,
        companyLng,
      ];
}
