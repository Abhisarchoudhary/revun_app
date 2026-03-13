import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:rypm_app/models/tour_and_task/tour_slots.dart';
import 'package:rypm_app/utils/image_path.dart';

part 'enums.dart';
part 'state/bathroom_info_state.dart';
part 'state/bedroom_info_state.dart';
part 'state/den_info_state.dart';
part 'state/detailed_info_state.dart';
part 'state/essential_info_state.dart';
part 'state/furniture_state.dart';
part 'state/key_access_state.dart';
part 'state/kitchen_info_state.dart';
part 'state/laundry_info_state.dart';
part 'state/outdoor_amenities_state.dart';
part 'state/parking_info_state.dart';
part 'state/photo_and_video_state.dart';
part 'state/pricing_info_state.dart';
part 'state/property_assessment_state.dart';
part 'state/property_status_state.dart';
part 'state/recreational_amenities_state.dart';
part 'state/tour_setting_state.dart';
part 'state/utilities_info_state.dart';
part 'state/company_details_state.dart';

class AddPropertyState {
  final String? propertyId;
  final PropertyType? selectedPropertyType;
  final PartOfHouse? selectedPartOfHouse;
  final String? listingType;
  final String? featuredService;
  final String? meetingPreference;
  final String? roomPropertyType;
  final String? ownership;
  final AddPropertyData? addPropertyData;
  final EssentialInfoData? essentialInfoData;
  final PropertyAssessmentData? propertyAssessmentData;
  final PropertyStatusData? propertyStatusData;
  final List<Utilities>? utilitiesInfoList;
  final AddMoreDetails addMoreDetails;
  final DetailedInfo? detailedInfo;
  final FurnitureState? furnitureState;
  final KitchenInfoState? kitchenInfoState;
  final BedroomInfoState? bedroomInfoState;
  final BathroomInfoState? bathroomInfoState;
  final List<BedroomInfoState>? bedroomInfoStateList;
  final int currentBedroomIndex;
  final int currentBathroomIndex;
  final bool isEnSuiteBathroomFlow;
  final List<BathroomInfoState>? bathroomInfoStateList;
  final DenInfoState? denInfoState;
  final LaundryInfoState? laundryInfoState;
  final ParkingInfoState? parkingInfoState;
  final OutdoorAmenitiesState? outdoorAmenitiesState;
  final RecreationalAmenitiesState? recreationalAmenitiesState;
  final TourSettingState? tourSettingState;
  final KeyAccessState? keyAccessState;
  final PhotoAndVideoState? photoAndVideoState;
  final PricingInfoState? pricingInfoState;
  final DetailedInfoStep? currentDetailedInfoStep;
  final CompanyDetailsState? companyDetailsState;

  AddPropertyState({
    this.propertyId,
    this.selectedPropertyType,
    this.selectedPartOfHouse,
    this.listingType,
    this.featuredService,
    this.meetingPreference,
    this.roomPropertyType,
    this.ownership,
    this.addPropertyData,
    this.essentialInfoData,
    this.propertyAssessmentData,
    this.propertyStatusData,
    this.utilitiesInfoList,
    this.addMoreDetails = AddMoreDetails.fillNow,
    this.detailedInfo,
    this.furnitureState,
    this.kitchenInfoState,
    this.bedroomInfoState,
    this.bathroomInfoState,
    this.bedroomInfoStateList,
    this.currentBedroomIndex = 1,
    this.currentBathroomIndex = 1,
    this.isEnSuiteBathroomFlow = false,
    this.bathroomInfoStateList,
    this.denInfoState,
    this.laundryInfoState,
    this.parkingInfoState,
    this.outdoorAmenitiesState,
    this.recreationalAmenitiesState,
    this.tourSettingState,
    this.keyAccessState,
    this.photoAndVideoState,
    this.pricingInfoState,
    this.currentDetailedInfoStep,
    this.companyDetailsState,
  });

  AddPropertyState copyWith({
    String? propertyId,
    NullableValue<PropertyType>? selectedPropertyType,
    NullableValue<PartOfHouse>? selectedPartOfHouse,
    String? listingType,
    String? featuredService,
    String? meetingPreference,
    String? roomPropertyType,
    String? ownership,
    AddPropertyData? addPropertyData,
    EssentialInfoData? essentialInfoData,
    PropertyAssessmentData? propertyAssessmentData,
    PropertyStatusData? propertyStatusData,
    List<Utilities>? utilitiesInfoList,
    AddMoreDetails? addMoreDetails,
    DetailedInfo? detailedInfo,
    FurnitureState? furnitureState,
    KitchenInfoState? kitchenInfoState,
    BedroomInfoState? bedroomInfoState,
    BathroomInfoState? bathroomInfoState,
    List<BedroomInfoState>? bedroomInfoStateList,
    int? currentBedroomIndex,
    int? currentBathroomIndex,
    bool? isEnSuiteBathroomFlow,
    List<BathroomInfoState>? bathroomInfoStateList,
    DenInfoState? denInfoState,
    LaundryInfoState? laundryInfoState,
    ParkingInfoState? parkingInfoState,
    OutdoorAmenitiesState? outdoorAmenitiesState,
    RecreationalAmenitiesState? recreationalAmenitiesState,
    TourSettingState? tourSettingState,
    KeyAccessState? keyAccessState,
    PhotoAndVideoState? photoAndVideoState,
    PricingInfoState? pricingInfoState,
    DetailedInfoStep? currentDetailedInfoStep,
    CompanyDetailsState? companyDetailsState,
  }) {
    return AddPropertyState(
      propertyId: propertyId ?? this.propertyId,
      selectedPropertyType:
          selectedPropertyType != null
              ? selectedPropertyType.value
              : this.selectedPropertyType,
      selectedPartOfHouse:
          selectedPartOfHouse != null
              ? selectedPartOfHouse.value
              : this.selectedPartOfHouse,
      listingType: listingType ?? this.listingType,
      featuredService: featuredService ?? this.featuredService,
      meetingPreference: meetingPreference ?? this.meetingPreference,
      roomPropertyType: roomPropertyType ?? this.roomPropertyType,
      ownership: ownership ?? this.ownership,
      addPropertyData: addPropertyData ?? this.addPropertyData,
      essentialInfoData: essentialInfoData ?? this.essentialInfoData,
      propertyAssessmentData:
          propertyAssessmentData ?? this.propertyAssessmentData,
      propertyStatusData: propertyStatusData ?? this.propertyStatusData,
      utilitiesInfoList: utilitiesInfoList ?? this.utilitiesInfoList,
      addMoreDetails: addMoreDetails ?? this.addMoreDetails,
      detailedInfo: detailedInfo ?? this.detailedInfo,
      furnitureState: furnitureState ?? this.furnitureState,
      kitchenInfoState: kitchenInfoState ?? this.kitchenInfoState,
      bedroomInfoState: bedroomInfoState ?? this.bedroomInfoState,
      bathroomInfoState: bathroomInfoState ?? this.bathroomInfoState,
      bedroomInfoStateList: bedroomInfoStateList ?? this.bedroomInfoStateList,
      currentBedroomIndex: currentBedroomIndex ?? this.currentBedroomIndex,
      currentBathroomIndex: currentBathroomIndex ?? this.currentBathroomIndex,
      isEnSuiteBathroomFlow: isEnSuiteBathroomFlow ?? this.isEnSuiteBathroomFlow,
      bathroomInfoStateList:
          bathroomInfoStateList ?? this.bathroomInfoStateList,
      denInfoState: denInfoState ?? this.denInfoState,
      laundryInfoState: laundryInfoState ?? this.laundryInfoState,
      parkingInfoState: parkingInfoState ?? this.parkingInfoState,
      outdoorAmenitiesState:
          outdoorAmenitiesState ?? this.outdoorAmenitiesState,
      recreationalAmenitiesState:
          recreationalAmenitiesState ?? this.recreationalAmenitiesState,
      tourSettingState: tourSettingState ?? this.tourSettingState,
      keyAccessState: keyAccessState ?? this.keyAccessState,
      photoAndVideoState: photoAndVideoState ?? this.photoAndVideoState,
      pricingInfoState: pricingInfoState ?? this.pricingInfoState,
      currentDetailedInfoStep:
          currentDetailedInfoStep ?? this.currentDetailedInfoStep,
      companyDetailsState: companyDetailsState ?? this.companyDetailsState,
    );
  }
}
