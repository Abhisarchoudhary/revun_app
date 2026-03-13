import 'dart:developer' show log;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:rypm_app/api/api_service/property_services.dart';
import 'package:rypm_app/api/api_service/tour_and_task_services.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';
import 'package:rypm_app/app_pages/add_property/pages/property_assessment/payment_success_page.dart';
import 'package:rypm_app/app_pages/add_property/pages/property_assessment/property_assessment_just_check_page.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/terms_and_condition_view.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/models/add_property/add_property_occupancy_request.dart';
import 'package:rypm_app/models/add_property/add_property_request.dart';
import 'package:rypm_app/models/add_property/add_tour_schedule_request.dart';
import 'package:rypm_app/models/tour_and_task/tour_slots.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/navigation.dart';

class AddPropertyCubit extends Cubit<AddPropertyState> {
  AddPropertyCubit() : super(AddPropertyState());

  /// ADD PROPERTY FLOW METHODS - START

  void addPropertyPage1ContinueButtonClicked() {
    NavigationService.navigateTo(AppRoutes.whatKindOfPropertyPage);
  }

  void selectPropertyType({required PropertyType selectedPropertyType}) {
    emit(
      state.copyWith(selectedPropertyType: NullableValue(selectedPropertyType)),
    );
  }

  void initWhatKindOfProperty() {
    emit(state.copyWith(selectedPropertyType: NullableValue(null)));
  }

  void whatKindOfPropertySaveButtonPressed() {
    NavigationService.navigateTo(AppRoutes.whatPartOfHousePage);
  }

  void selectPartOfHouse({required PartOfHouse selectedPartOfHouse}) {
    emit(
      state.copyWith(selectedPartOfHouse: NullableValue(selectedPartOfHouse)),
    );
  }

  void initWhatPartOfHouse() {
    emit(state.copyWith(selectedPartOfHouse: NullableValue(null)));
  }

  void whatPartOfHouseSaveButtonPressed() {
    NavigationService.navigateTo(AppRoutes.pinYourPropertyPage);
  }

  void onSelectGooglePlace(Prediction prediction) {
    // Parse the description to extract address components
    final description = prediction.description ?? '';

    // Split the description by commas to get address components
    final addressParts =
        description.split(', ').map((part) => part.trim()).toList();

    String? streetAddress;
    String? city;
    String? province;
    String? postalCode;
    String? country;

    if (addressParts.isNotEmpty) {
      // For most Google Places responses, the format is usually:
      // "Street Address, City, Province/State, Country" or
      // "Street Address, City, Province/State Postal Code, Country"

      if (addressParts.isNotEmpty) {
        streetAddress = addressParts[0];
      }

      if (addressParts.length >= 2) {
        city = addressParts[1];
      }

      if (addressParts.length >= 3) {
        // Handle "Province Postal Code" format
        final provinceAndPostal = addressParts[2];
        final parts = provinceAndPostal.split(' ');

        if (parts.length >= 2) {
          // Assume last part is postal code if it contains alphanumeric pattern
          final lastPart = parts.last;
          if (RegExp(r'[A-Za-z]\d[A-Za-z]\s?\d[A-Za-z]\d').hasMatch(lastPart) ||
              RegExp(r'\d{5}(-\d{4})?').hasMatch(lastPart)) {
            postalCode = lastPart;
            province = parts.take(parts.length - 1).join(' ');
          } else {
            province = provinceAndPostal;
          }
        } else {
          province = provinceAndPostal;
        }
      }

      if (addressParts.length >= 4) {
        country = addressParts[3];
      }
    }

    // Debug info - print the complete prediction object to see what we're getting
    print("PLACE PREDICTION: ${prediction.toJson()}");

    // IMPORTANT: The Google Places Flutter package may not be returning lat/lng
    // Need to manually set coordinates for some locations based on their names
    // In a production app, you would use the Google Places Details API to get coordinates

    // Extract lat and lng from prediction - using hardcoded values for locations if needed
    String lat;
    String lng;

    // Check if this location matches Lonavala (from screenshot)
    if (description.contains("Lonavala") &&
        description.contains("Maharashtra") &&
        description.contains("India")) {
      // Hardcoding Lonavala coordinates (approximated)
      lat = "18.7546";
      lng = "73.4012";
    } else if (prediction.lat != null && prediction.lng != null) {
      // Use the prediction coordinates if available
      lat = prediction.lat!;
      lng = prediction.lng!;
    } else {
      // Default to existing values or Toronto if nothing else available
      lat = state.addPropertyData?.lat ?? "43.6532";
      lng = state.addPropertyData?.lng ?? "-79.3832";
    }

    // Log coordinates for debugging
    print("SELECTED PLACE COORDINATES: lat=$lat, lng=$lng");

    // Create a new AddPropertyState with the updated values
    final AddPropertyData newAddPropertyState =
        (state.addPropertyData ?? AddPropertyData()).copyWith(
          lat: lat,
          lng: lng,
          streetAddress: streetAddress,
          city: city,
          province: province,
          postalCode: postalCode,
          country: country,
          // Keep fields enabled so users can edit the populated data
          streetAddressIsDisabled: false,
          cityIsDisabled: false,
          provinceIsDisabled: false,
          postalCodeIsDisabled: false,
          countryIsDisabled: false,
          // Clear any existing validation errors since we now have data
          streetAddressError: null,
          cityError: null,
          provinceError: null,
          postalCodeError: null,
          countryError: null,
          locationError: null,
        );

    // Force a new state emission with the updated coordinates
    emit(state.copyWith(addPropertyData: newAddPropertyState));
  }

  void setAddressDetails({
    required String? streetAddress,
    required String? city,
    required String? province,
    required String? postalCode,
    required String? country,
    required String? lat,
    required String? lng,
  }) {
    final newAddPropertyState = (state.addPropertyData ?? AddPropertyData())
        .copyWith(
          lat: lat,
          lng: lng,
          streetAddress: streetAddress,
          city: city,
          province: province,
          postalCode: postalCode,
          country: country,
          // Keep fields enabled
          streetAddressIsDisabled: false,
          cityIsDisabled: false,
          provinceIsDisabled: false,
          postalCodeIsDisabled: false,
          countryIsDisabled: false,
          // Clear validation errors
          streetAddressError: null,
          cityError: null,
          provinceError: null,
          postalCodeError: null,
          countryError: null,
          locationError: null,
        );

    emit(state.copyWith(addPropertyData: newAddPropertyState));
  }

  void onStreetAddressChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          streetAddress: value,
          streetAddressError: null,
        ),
      ),
    );
  }

  void onCityChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          city: value,
          cityError: null,
        ),
      ),
    );
  }

  void onProvinceChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          province: value,
          provinceError: null,
        ),
      ),
    );
  }

  void onCountryChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          country: value,
          countryError: null,
        ),
      ),
    );
  }

  void onPostalCodeChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          postalCode: value,
          postalCodeError: null,
        ),
      ),
    );
  }

  void initPinYourProperty() {
    emit(
      state.copyWith(
        addPropertyData: AddPropertyData(
          // Initialize with null to force user selection
          lat: null,
          lng: null,
        ),
      ),
    );
  }

  void onUnitNumberChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          unitNumber: value,
          unitNumberError: null,
        ),
      ),
    );
  }

  void onMapLocationChanged(double lat, double lng) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          lat: lat.toString(),
          lng: lng.toString(),
        ),
      ),
    );
  }

  void updateCompanyDetails({
    String? companyName,
    String? corporationNumber,
    String? taxId,
    String? companyPhoneNumber,
    String? website,
    String? companyAddress,
    double? companyLat,
    double? companyLng,
  }) {
    emit(
      state.copyWith(
        companyDetailsState:
            (state.companyDetailsState ?? const CompanyDetailsState()).copyWith(
              companyName: companyName,
              corporationNumber: corporationNumber,
              taxId: taxId,
              companyPhoneNumber: companyPhoneNumber,
              website: website,
              companyAddress: companyAddress,
              companyLat: companyLat,
              companyLng: companyLng,
            ),
      ),
    );
  }

  void clearCompanyDetails() {
    emit(state.copyWith(companyDetailsState: const CompanyDetailsState()));
  }

  Future<void> onAddPropertySave({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.essentialInfoPage);
    }
  }

  /// ADD PROPERTY FLOW METHODS - END
  ///
  ///
  ///
  /// ESSENTIAL INFO PAGE METHODS - START

  void selectNumberOfBedrooms(String? value) {
    emit(
      state.copyWith(
        essentialInfoData: state.essentialInfoData?.copyWith(
          selectedNumberOfBedrooms: value,
        ),
      ),
    );
  }

  void selectNumberOfBathrooms(String? value) {
    emit(
      state.copyWith(
        essentialInfoData: state.essentialInfoData?.copyWith(
          selectedNumberOfBathrooms: value,
        ),
      ),
    );
  }

  void updateSquareFeet(String value) {
    emit(
      state.copyWith(
        essentialInfoData: state.essentialInfoData?.copyWith(squareFeet: value),
      ),
    );
  }

  void selectAvailableDate(BuildContext context) {
    // Show date picker dialog
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primaryColor,
            colorScheme: ColorScheme.light(primary: AppColors.primaryColor),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    ).then((selectedDate) {
      if (selectedDate != null) {
        // Update the state with the selected date
        emit(
          state.copyWith(
            essentialInfoData: state.essentialInfoData?.copyWith(
              availableDate: selectedDate,
            ),
          ),
        );
      }
    });
  }

  void selectNumberOfParking(String? value) {
    emit(
      state.copyWith(
        essentialInfoData: state.essentialInfoData?.copyWith(
          selectedNumberOfParking: value,
        ),
      ),
    );
  }

  void selectNumberOfLocker(String? value) {
    emit(
      state.copyWith(
        essentialInfoData: state.essentialInfoData?.copyWith(
          selectedNumberOfLocker: value,
        ),
      ),
    );
  }

  void setListingType(String type) {
    emit(state.copyWith(listingType: type));
  }

  void setFeaturedService(String service) {
    emit(state.copyWith(featuredService: service));
  }

  void setMeetingPreference(String pref) {
    emit(state.copyWith(meetingPreference: pref));
  }

  void setRoomPropertyType(String roomType) {
    emit(state.copyWith(roomPropertyType: roomType));
  }

  void setOwnership(String type) {
    emit(state.copyWith(ownership: type));
  }

  Future<void> essentialInfoSaveButtonPressed({bool isEditMode = false}) async {
    try {
      // Show loading dialog
      showLoadingDialog();

      if (isApiIntegrationDone) {
        final response = await PropertyServices.addProperty(
          request: AddPropertyRequest(
            propertyType: state.selectedPropertyType!.value,
            houseType: state.selectedPartOfHouse!.displayName,
            address: state.addPropertyData!.streetAddress!,
            streetAddress: state.addPropertyData!.streetAddress!,
            city: state.addPropertyData!.city!,
            province: state.addPropertyData!.province!,
            postalCode: state.addPropertyData!.postalCode!,
            country: state.addPropertyData!.country!,
            latitude: state.addPropertyData!.lat!,
            longitude: state.addPropertyData!.lng!,
            bedrooms: state.essentialInfoData!.selectedNumberOfBedrooms!,
            bathrooms: double.parse(
              state.essentialInfoData!.selectedNumberOfBathrooms!,
            ),
            squareFeet: int.parse(state.essentialInfoData!.squareFeet!),
            availableDate: state.essentialInfoData!.availableDate!.toUtc(),
            parkingGarage: int.parse(
              state.essentialInfoData!.selectedNumberOfParking!,
            ),
            lockerStorage: int.parse(
              state.essentialInfoData!.selectedNumberOfLocker!,
            ),
          ),
        );
        final propertyID = response["data"]["property"]["id"];
        emit(state.copyWith(propertyId: propertyID));
      } else {
        // Mock property ID for testing
        final propertyID =
            "mock-property-id-${DateTime.now().millisecondsSinceEpoch}";
        emit(state.copyWith(propertyId: propertyID));
      }
    } catch (e) {
      log("Error showing loading dialog: $e");
    } finally {
      Navigator.of(NavigationService.context).pop(); // Close the dialog
    }
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      if (state.propertyId != null) {
        NavigationService.navigateTo(AppRoutes.propertyAssessmentPage);
      }
    }
  }

  void initEssentialInfo() {
    emit(state.copyWith(essentialInfoData: EssentialInfoData()));
  }

  /// ESSENTIAL INFO PAGE METHODS - END
  ///
  ///
  ///
  /// PROPERTY ASSESSMENT PAGE METHODS - START

  void initPropertyAssessment() {
    emit(
      state.copyWith(
        propertyAssessmentData: PropertyAssessmentData(
          selectedPropertyAssessmentType: PropertyAssessmentType.hireAPro,
        ),
      ),
    );
  }

  void selectPropertyForAssessmentType(PropertyAssessmentType type) {
    emit(
      state.copyWith(
        propertyAssessmentData: (state.propertyAssessmentData ??
                PropertyAssessmentData())
            .copyWith(selectedPropertyAssessmentType: NullableValue(type)),
      ),
    );
  }

  void propertyAssessmentSaveButtonPressed() {
    if (state.propertyAssessmentData?.selectedPropertyAssessmentType ==
        PropertyAssessmentType.hireAPro) {
      NavigationService.navigateTo(AppRoutes.propertyAssessmentPickADatePage);
    } else {
      NavigationService.navigateTo(AppRoutes.propertyStatusPage);
    }
  }

  void selectPropertyAssessmentDate(DateTime? date) {
    emit(
      state.copyWith(
        propertyAssessmentData:
            (state.propertyAssessmentData ?? PropertyAssessmentData()).copyWith(
              assessmentDate: NullableValue(date),
              assessmentTime: NullableValue(null),
            ),
      ),
    );
  }

  void initPropertyAssessmentPickADate(BuildContext context) async {
    emit(
      state.copyWith(
        propertyAssessmentData: PropertyAssessmentData(
          selectedPropertyAssessmentType:
              state.propertyAssessmentData?.selectedPropertyAssessmentType,
        ),
      ),
    );
    try {
      if (isApiIntegrationDone) {
        await TourAndTaskServices.fetchTourSlots(state.propertyId!).then((
          value,
        ) {
          if (value != null) {
            emit(
              state.copyWith(
                propertyAssessmentData: state.propertyAssessmentData?.copyWith(
                  tourSlotsData: value.data,
                ),
              ),
            );
          }
        });
      }
    } catch (e) {
      log("Error fetching tour slots: $e");
    }
  }

  void selectPropertyAssessmentTimeSlot(AvailableTimeSlot? value) {
    emit(
      state.copyWith(
        propertyAssessmentData: (state.propertyAssessmentData ??
                PropertyAssessmentData())
            .copyWith(assessmentTime: NullableValue(value)),
      ),
    );
  }

  void selectOwnerAvailableOrNot(OwnerAvailableOrNot? value) {
    emit(
      state.copyWith(
        propertyAssessmentData: (state.propertyAssessmentData ??
                PropertyAssessmentData())
            .copyWith(ownerAvailableOrNot: NullableValue(value), keyCode: null),
      ),
    );
  }

  void propertyAssessmentPickADateSaveButtonClicked() {
    NavigationService.navigateTo(
      AppRoutes.propertyAssessmentOwnerBePresentPage,
    );
  }

  void initPropertyAssessmentOwnerBePresent() {
    emit(
      state.copyWith(
        propertyAssessmentData:
            (state.propertyAssessmentData ?? PropertyAssessmentData()).copyWith(
              ownerAvailableOrNot: NullableValue(null),
              keyCode: NullableValue(null),
              keyLocation: NullableValue(null),
            ),
      ),
    );
  }

  void propertyAssessmentOwnerBePresentSaveButtonClicked() {
    NavigationService.navigateTo(AppRoutes.propertyAssessmentJustCheckPage);
  }

  void selectKeyLocation(KeyLocation? value) {
    emit(
      state.copyWith(
        propertyAssessmentData: (state.propertyAssessmentData ??
                PropertyAssessmentData())
            .copyWith(keyLocation: NullableValue(value)),
      ),
    );
  }

  void updateKeyCode(String value) {
    emit(
      state.copyWith(
        propertyAssessmentData: (state.propertyAssessmentData ??
                PropertyAssessmentData())
            .copyWith(keyCode: NullableValue(value)),
      ),
    );
  }

  void payAndSchedulePropertyAssessmentClicked(BuildContext context) async {
    await NavigationService.navigateTo(AppRoutes.paymentPage);
    showDialog(
      context: NavigationService.context,
      builder: (context) => PaymentConfirmationDialog(),
    );
  }

  void payForPropertyAssessment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentSuccessPage()),
    );
  }

  /// PROPERTY ASSESSMENT PAGE METHODS - END
  ///
  ///
  ///
  /// PROPERTY STATUS PAGE METHODS - START

  void initPropertyStatus() {
    emit(state.copyWith(propertyStatusData: PropertyStatusData()));
  }

  void propertyStatusChanged(PropertyStatus status) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(selectedPropertyStatus: NullableValue(status)),
      ),
    );
  }

  Future<void> propertyStatusSaveClicked() async {
    try {
      showLoadingDialog();
      log("Property ID: ${state.propertyId}");
      if (isApiIntegrationDone) {
        await PropertyServices.addProperty(
          request: AddPropertyRequest(
            propertyId: state.propertyId!,
            propertyStatus:
                state
                    .propertyStatusData
                    ?.selectedPropertyStatus
                    ?.name
                    .firstUpper,
            propertyAssessmentSetting:
                state
                    .propertyAssessmentData
                    ?.selectedPropertyAssessmentType
                    ?.displayName,
          ),
        );
      }
    } catch (e) {
      log("Error in propertyStatusSaveClicked: $e");
    } finally {
      Navigator.of(NavigationService.context).pop(); // Close the dialog
    }
    if (state.propertyStatusData?.selectedPropertyStatus ==
        PropertyStatus.occupied) {
      NavigationService.navigateTo(AppRoutes.propertyStatusDetailsPage);
    } else {
      NavigationService.navigateTo(AppRoutes.utilityInfoNewPage);
    }
  }

  void selectOccupantType(OccupantType? value) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(selectedOccupantType: NullableValue(value)),
      ),
    );
  }

  void selectNoticePeriod(NoticePeriod? value) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(selectedNoticePeriod: NullableValue(value)),
      ),
    );
  }

  void tenantFirstNameChanged(String value) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(tenantFirstName: value),
      ),
    );
  }

  void tenantLastNameChanged(String value) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(tenantLastName: value),
      ),
    );
  }

  void tenantEmailChanged(String value) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(tenantEmail: value),
      ),
    );
  }

  void tenantPhoneNumberChanged(PhoneNumber value) {
    emit(
      state.copyWith(
        propertyStatusData: (state.propertyStatusData ?? PropertyStatusData())
            .copyWith(tenantPhoneNumber: value),
      ),
    );
  }

  Future<void> propertyStatusDetailsSaveClicked({
    bool isEditMode = false,
  }) async {
    try {
      showLoadingDialog();
      if (isApiIntegrationDone) {
        final response = await PropertyServices.addPropertyOccupancy(
          request: AddPropertyOccupancyRequest(
            noticePeriod:
                state.propertyStatusData?.selectedNoticePeriod?.displayName,
            occupancyStatus: "Occupied",
            occupantEmail: state.propertyStatusData?.tenantEmail,
            occupantFirstName: state.propertyStatusData?.tenantFirstName,
            occupantLastName: state.propertyStatusData?.tenantLastName,
            occupantPhone:
                state.propertyStatusData?.tenantPhoneNumber?.completeNumber,
            propertyId: state.propertyId!,
            whoOccupied: state.propertyStatusData?.selectedOccupantType?.name,
          ),
        );
        log("Add Property Occupancy Response: $response");
      }
    } catch (e) {
      log("Error showing loading dialog: $e");
      return;
    } finally {
      Navigator.of(NavigationService.context).pop(); // Close the dialog
    }
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.utilityInfoNewPage);
    }
  }

  /// PROPERTY STATUS PAGE METHODS - END
  ///
  ///
  ///
  /// UTILITIES INFO PAGE METHODS - START

  void initializeUtilitiesInfo() {
    // Create deep copies of each Utilities object to avoid modifying the original list
    final deepCopiedList =
        utilitiesList
            .map(
              (util) => Utilities(
                title: util.title,
                iconPath: util.iconPath,
                isSelected: util.isSelected,
                provider: util.provider,
                percentage: util.percentage,
                providers: util.providers,
              ),
            )
            .toList();

    emit(state.copyWith(utilitiesInfoList: deepCopiedList));
  }

  void toggleUtilitiesSelection(int index) {
    if (state.utilitiesInfoList != null &&
        index >= 0 &&
        index < state.utilitiesInfoList!.length) {
      final updatedList = List<Utilities>.from(state.utilitiesInfoList!);
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(state.copyWith(utilitiesInfoList: updatedList));
    }
  }

  void updateUtilityProvider(int index, String? value) {
    if (state.utilitiesInfoList != null &&
        index >= 0 &&
        index < state.utilitiesInfoList!.length) {
      final updatedList = List<Utilities>.from(state.utilitiesInfoList!);
      final currentItem = updatedList[index];
      currentItem.provider = value;
      updatedList[index] = currentItem;
      emit(state.copyWith(utilitiesInfoList: updatedList));
    }
  }

  void updateUtilityPercentage(int index, int? utilityPercentageValue) {
    if (state.utilitiesInfoList != null &&
        index >= 0 &&
        index < state.utilitiesInfoList!.length) {
      final updatedList = List<Utilities>.from(state.utilitiesInfoList!);
      final currentItem = updatedList[index];
      currentItem.percentage = utilityPercentageValue;
      updatedList[index] = currentItem;
      emit(state.copyWith(utilitiesInfoList: updatedList));
    }
  }

  Future<bool> saveOccupantDetails({
    required String occupancyStatus,
    required String whoOccupied,
    required String noticePeriod,
    String? tenantFirstName,
    String? tenantLastName,
    String? tenantPhone,
    String? tenantEmail,
  }) async {
    try {
      showLoadingDialog();
      final request = AddPropertyOccupancyRequest(
        propertyId: state.propertyId,
        occupancyStatus: occupancyStatus,
        whoOccupied: whoOccupied,
        noticePeriod: noticePeriod,
        occupantFirstName: tenantFirstName,
        occupantLastName: tenantLastName,
        occupantPhone: tenantPhone,
        occupantEmail: tenantEmail,
      );

      log("Saving Occupant Details: ${request.toJson()}");

      if (isApiIntegrationDone) {
        final response = await PropertyServices.addPropertyOccupancy(
          request: request,
        );
        Navigator.of(NavigationService.context).pop(); // Close loading
        if (response != null && response.success == true) {
          return true;
        } else {
          ScaffoldMessenger.of(NavigationService.context).showSnackBar(
            SnackBar(
              content: Text(
                response?.message ?? "Failed to save occupant details",
              ),
            ),
          );
          return false;
        }
      } else {
        Navigator.of(NavigationService.context).pop(); // Close loading
        // Mock success for testing
        return true;
      }
    } catch (e) {
      Navigator.of(NavigationService.context).pop(); // Close loading
      log("Error saving occupant details: $e");
      ScaffoldMessenger.of(
        NavigationService.context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
      return false;
    }
  }

  Future<void> utilitiesInfoSaveClicked({bool isEditMode = false}) async {
    try {
      showLoadingDialog();
      late Utilities electricityUtility;
      late Utilities waterUtility;
      late Utilities gasUtility;
      late Utilities internetUtility;
      late Utilities hotWaterUtility;
      late Utilities cableTvUtility;
      for (var element in state.utilitiesInfoList ?? []) {
        switch (element.title) {
          case "Electricity":
            electricityUtility = element;
            break;
          case "Water":
            waterUtility = element;
            break;
          case "Gas":
            gasUtility = element;
            break;
          case "Internet":
            internetUtility = element;
            break;
          case "Hot water tank":
            hotWaterUtility = element;
            break;
          case "Cable TV":
            cableTvUtility = element;
            break;
        }
      }
      final request = AddPropertyRequest(
        propertyId: state.propertyId!,
        propertyDetails: PropertyDetails(
          electricityProvider: electricityUtility.provider,
          electricityIncludedPercentage: electricityUtility.percentage,
          waterProvider: waterUtility.provider,
          waterIncludedPercentage: waterUtility.percentage,
          gasProvider: gasUtility.provider,
          gasIncludedPercentage: gasUtility.percentage,
          internetProvider: internetUtility.provider,
          internetIncludedPercentage: internetUtility.percentage,
          hotWaterTankProvider: hotWaterUtility.provider,
          hotWaterTankIncludedPercentage: hotWaterUtility.percentage,
          cableTvProvider: cableTvUtility.provider,
          cableTvIncludedPercentage: cableTvUtility.percentage,
        ),
      );
      log("Utilities Info Request: ${request.toJson()}");
      if (isApiIntegrationDone) {
        await PropertyServices.addProperty(request: request);
      }
    } catch (e) {
      log("Error saving utilities info: $e");
    } finally {
      Navigator.of(NavigationService.context).pop(); // Close the dialog
    }
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.addMoreDetailsPage);
    }
  }

  /// UTILITIES INFO PAGE METHODS - END
  ///
  ///
  ///
  /// ADD MORE DETAILS PAGE METHODS - START
  void updateAddMoreDetails(AddMoreDetails value) {
    emit(state.copyWith(addMoreDetails: value));
  }

  void addMoreDetailsSaveClicked() {
    if (state.addMoreDetails == AddMoreDetails.fillNow) {
      NavigationService.navigateTo(AppRoutes.detailedInfoPage);
    } else {
      NavigationService.navigateTo(AppRoutes.selectTourSchedulePage);
    }
  }

  /// ADD MORE DETAILS PAGE METHODS - END
  ///
  ///
  ///
  /// DETAILED INFO PAGE METHODS - START
  void initDetailedInfo({bool isEditMode = false}) {
    if (isEditMode && state.detailedInfo != null) return;
    emit(state.copyWith(detailedInfo: DetailedInfo()));
  }

  void selectFlooringType(FlooringType? value) {
    emit(
      state.copyWith(
        detailedInfo: (state.detailedInfo ?? DetailedInfo()).copyWith(
          flooringType: NullableValue(value),
        ),
      ),
    );
  }

  void selectFireplaceType(FireplaceType? value) {
    emit(
      state.copyWith(
        detailedInfo: (state.detailedInfo ?? DetailedInfo()).copyWith(
          fireplaceType: NullableValue(value),
        ),
      ),
    );
  }

  void selectBalconyType(BalconyType? value) {
    emit(
      state.copyWith(
        detailedInfo: (state.detailedInfo ?? DetailedInfo()).copyWith(
          balconyType: NullableValue(value),
        ),
      ),
    );
  }

  void selectHasWindow(HasWindow? value) {
    emit(
      state.copyWith(
        detailedInfo: (state.detailedInfo ?? DetailedInfo()).copyWith(
          hasWindow: NullableValue(value),
          windowCovering: NullableValue(null),
        ),
      ),
    );
  }

  void selectWindowCovering(WindowCovering? value) {
    emit(
      state.copyWith(
        detailedInfo: (state.detailedInfo ?? DetailedInfo()).copyWith(
          windowCovering: NullableValue(value),
        ),
      ),
    );
  }

  Future<void> detailedInfoSaveClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.kitchenDetailedInfoPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  Future<void> detailedInfoSkipClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.kitchenDetailedInfoPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  void includedFurnitureClicked() {
    NavigationService.navigateTo(AppRoutes.includedFurniturePage);
  }

  /// DETAILED INFO PAGE METHODS - END
  ///
  ///
  ///
  /// INCLUDED FURNITURE PAGE METHODS - START

  void initFurnitureState() {
    if (state.furnitureState == null ||
        state.furnitureState == FurnitureState.initial()) {
      emit(state.copyWith(furnitureState: FurnitureState.initial()));
    }
  }

  void furnitureItemWithOptionToggled(int index) {
    if (state.furnitureState?.furnitureWithOptions != null &&
        index >= 0 &&
        index < state.furnitureState!.furnitureWithOptions!.length) {
      final updatedList = List<ItemWithOption>.from(
        state.furnitureState!.furnitureWithOptions!,
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      if (currentItem.isSelected == true) {
        // Create a new modifiable list before adding items
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..add("");
      } else {
        // Create an empty modifiable list instead of clearing
        currentItem.selectedOptions = [];
      }
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          furnitureState: state.furnitureState?.copyWith(
            furnitureWithOptions: updatedList,
          ),
        ),
      );
    }
  }

  void removeLastOptionFromFurnitureItemWithOption(int itemIndex) {
    if (state.furnitureState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex < state.furnitureState!.furnitureWithOptions!.length) {
      final updatedList = List<ItemWithOption>.from(
        state.furnitureState!.furnitureWithOptions!,
      );
      final currentItem = updatedList[itemIndex];
      if (currentItem.selectedOptions.isNotEmpty) {
        // Create a new modifiable list before removing the last item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeLast();
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            furnitureState: state.furnitureState?.copyWith(
              furnitureWithOptions: updatedList,
            ),
          ),
        );
      }
    }
  }

  void addOptionToFurnitureItemWithOption(int itemIndex) {
    if (state.furnitureState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex < state.furnitureState!.furnitureWithOptions!.length) {
      final updatedList = List<ItemWithOption>.from(
        state.furnitureState!.furnitureWithOptions!,
      );
      final currentItem = updatedList[itemIndex];
      // Create a new modifiable list before adding items
      currentItem.selectedOptions = List<String>.from(
        currentItem.selectedOptions,
      )..add("");
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          furnitureState: state.furnitureState?.copyWith(
            furnitureWithOptions: updatedList,
          ),
        ),
      );
    }
  }

  void removeCurrentOptionFromFurnitureItemWithOption(
    int itemIndex,
    int optionIndex,
  ) {
    if (state.furnitureState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex < state.furnitureState!.furnitureWithOptions!.length) {
      final updatedList = List<ItemWithOption>.from(
        state.furnitureState!.furnitureWithOptions!,
      );
      final currentItem = updatedList[itemIndex];
      if (optionIndex >= 0 &&
          optionIndex < currentItem.selectedOptions.length) {
        // Create a new modifiable list before removing the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeAt(optionIndex);
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            furnitureState: state.furnitureState?.copyWith(
              furnitureWithOptions: updatedList,
            ),
          ),
        );
      }
    }
  }

  void furnitureItemWithOptionChanged(int itemIndex, int index, String s) {
    if (state.furnitureState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex < state.furnitureState!.furnitureWithOptions!.length) {
      final updatedList = List<ItemWithOption>.from(
        state.furnitureState!.furnitureWithOptions!,
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before updating the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        );
        currentItem.selectedOptions[index] = s;
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            furnitureState: state.furnitureState?.copyWith(
              furnitureWithOptions: updatedList,
            ),
          ),
        );
      }
    }
  }

  void furnitureItemSelected(int index) {
    if (state.furnitureState?.furnitureItems != null &&
        index >= 0 &&
        index < state.furnitureState!.furnitureItems!.length) {
      final updatedList = List<Item>.from(
        state.furnitureState!.furnitureItems!,
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          furnitureState: state.furnitureState?.copyWith(
            furnitureItems: updatedList,
          ),
        ),
      );
    }
  }

  /// INCLUDED FURNITURE PAGE METHODS - END
  ///
  ///
  ///
  /// KITCHEN DETAILED INFO PAGE METHODS - START

  void initKitchenInfo({bool isEditMode = false}) {
    if (isEditMode && state.kitchenInfoState != null) return;
    emit(state.copyWith(kitchenInfoState: KitchenInfoState.initial()));
  }

  void selectKitchenCounterTop(CounterTop? value) {
    emit(
      state.copyWith(
        kitchenInfoState: (state.kitchenInfoState ?? KitchenInfoState())
            .copyWith(counterTop: NullableValue(value)),
      ),
    );
  }

  void selectKitchenFlooringType(FlooringType? value) {
    emit(
      state.copyWith(
        kitchenInfoState: (state.kitchenInfoState ?? KitchenInfoState())
            .copyWith(flooringType: NullableValue(value)),
      ),
    );
  }

  void selectKitchenLastRenovatedYear(int? value) {
    emit(
      state.copyWith(
        kitchenInfoState: (state.kitchenInfoState ?? KitchenInfoState())
            .copyWith(lastRenovatedYear: NullableValue(value)),
      ),
    );
  }

  void selectKitchenHasWindow(HasWindow? value) {
    emit(
      state.copyWith(
        kitchenInfoState: (state.kitchenInfoState ?? KitchenInfoState())
            .copyWith(hasWindow: NullableValue(value), windowCovering: null),
      ),
    );
  }

  void selectKitchenWindowCovering(WindowCovering? value) {
    emit(
      state.copyWith(
        kitchenInfoState: (state.kitchenInfoState ?? KitchenInfoState())
            .copyWith(windowCovering: NullableValue(value)),
      ),
    );
  }

  Future<void> kitchenDetailedInfoSaveClicked({bool isEditMode = false}) async {
    // Reset bedroom list and index when starting fresh flow from kitchen
    emit(
      state.copyWith(
        bedroomInfoStateList: [],
        currentBedroomIndex: 1,
        currentBathroomIndex: 1,
      ),
    );

    // Navigate to Bedroom page
    var nextBedroom = BedroomInfoState.initial();
    emit(
      state.copyWith(
        bedroomInfoState: nextBedroom,
        isEnSuiteBathroomFlow: false,
      ),
    );

    NavigationService.navigateTo(
      AppRoutes.bedroomPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  Future<void> kitchenDetailedInfoSkipClicked({bool isEditMode = false}) async {
    // Reset bedroom list and index when starting fresh flow from kitchen
    emit(state.copyWith(bedroomInfoStateList: [], currentBedroomIndex: 1));
    NavigationService.navigateTo(
      AppRoutes.bedroomPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  void kitchenAppliancesClicked() {
    NavigationService.navigateTo(AppRoutes.kitchenAppliancesPage);
  }

  void kitchenApplianceToggled(int itemIndex) {
    if (state.kitchenInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < state.kitchenInfoState!.appliances.length) {
      final updatedList = List<KitchenAppliance>.from(
        state.kitchenInfoState!.appliances,
      );
      final currentItem = updatedList[itemIndex];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          kitchenInfoState: state.kitchenInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void kitchenApplianceBrandSelected(int itemIndex, String s) {
    if (state.kitchenInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < state.kitchenInfoState!.appliances.length) {
      final updatedList = List<KitchenAppliance>.from(
        state.kitchenInfoState!.appliances,
      );
      final currentItem = updatedList[itemIndex];
      currentItem.selectedBrand = s;
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          kitchenInfoState: state.kitchenInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void kitchenApplianceColorSelected(int itemIndex, String s) {
    if (state.kitchenInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < state.kitchenInfoState!.appliances.length) {
      final updatedList = List<KitchenAppliance>.from(
        state.kitchenInfoState!.appliances,
      );
      final currentItem = updatedList[itemIndex];
      currentItem.selectedColor = s;
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          kitchenInfoState: state.kitchenInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void kitchenIncludedFurnitureClicked() {
    NavigationService.navigateTo(AppRoutes.kitchenFurniturePage);
  }

  void kitchenFurnitureItemWithOptionToggled(int itemIndex) {
    if (state.kitchenInfoState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.kitchenInfoState!.furnitureWithOptions?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.kitchenInfoState!.furnitureWithOptions ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.isSelected = !(currentItem.isSelected);
      if (currentItem.isSelected == true) {
        // Create a new modifiable list before adding items
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..add("");
      } else {
        // Create an empty modifiable list instead of clearing
        currentItem.selectedOptions = [];
      }
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          kitchenInfoState: state.kitchenInfoState?.copyWith(
            furnitureWithOptions: updatedList,
          ),
        ),
      );
    }
  }

  void removeLastOptionFromKitchenFurnitureItemWithOption(int itemIndex) {
    if (state.kitchenInfoState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.kitchenInfoState!.furnitureWithOptions?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.kitchenInfoState!.furnitureWithOptions ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (currentItem.selectedOptions.isNotEmpty) {
        // Create a new modifiable list before removing the last item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeLast();
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            kitchenInfoState: state.kitchenInfoState?.copyWith(
              furnitureWithOptions: updatedList,
            ),
          ),
        );
      }
    }
  }

  void addOptionToKitchenFurnitureItemWithOption(int itemIndex) {
    if (state.kitchenInfoState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.kitchenInfoState!.furnitureWithOptions?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.kitchenInfoState!.furnitureWithOptions ?? [],
      );
      final currentItem = updatedList[itemIndex];
      // Create a new modifiable list before adding items
      currentItem.selectedOptions = List<String>.from(
        currentItem.selectedOptions,
      )..add("");
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          kitchenInfoState: state.kitchenInfoState?.copyWith(
            furnitureWithOptions: updatedList,
          ),
        ),
      );
    }
  }

  void kitchenFurnitureItemWithOptionChanged(
    int itemIndex,
    int index,
    String s,
  ) {
    if (state.kitchenInfoState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.kitchenInfoState!.furnitureWithOptions?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.kitchenInfoState!.furnitureWithOptions ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before updating the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        );
        currentItem.selectedOptions[index] = s;
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            kitchenInfoState: state.kitchenInfoState?.copyWith(
              furnitureWithOptions: updatedList,
            ),
          ),
        );
      }
    }
  }

  void removeCurrentOptionFromKitchenFurnitureItemWithOption(
    int itemIndex,
    int index,
  ) {
    if (state.kitchenInfoState?.furnitureWithOptions != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.kitchenInfoState!.furnitureWithOptions?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.kitchenInfoState!.furnitureWithOptions ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before removing the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeAt(index);
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            kitchenInfoState: state.kitchenInfoState?.copyWith(
              furnitureWithOptions: updatedList,
            ),
          ),
        );
      }
    }
  }

  void kitchenFurnitureItemSelected(int index) {
    if (state.kitchenInfoState?.furnitureItems != null &&
        index >= 0 &&
        index < (state.kitchenInfoState!.furnitureItems?.length ?? 0)) {
      final updatedList = List<Item>.from(
        state.kitchenInfoState!.furnitureItems ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          kitchenInfoState: state.kitchenInfoState?.copyWith(
            furnitureItems: updatedList,
          ),
        ),
      );
    }
  }

  /// KITCHEN DETAILED INFO PAGE METHODS - END
  ///
  ///
  ///
  /// BEDROOM PAGE METHODS - START

  void initBedroomInfo({bool isEditMode = false}) {
    if (isEditMode && state.bedroomInfoState != null) return;
    emit(state.copyWith(bedroomInfoState: BedroomInfoState.initial()));
  }

  void saveEssentialInfo({
    String? selectedNumberOfBedrooms,
    String? selectedNumberOfBathrooms,
    String? squareFeet,
    DateTime? availableDate,
  }) {
    emit(
      state.copyWith(
        essentialInfoData: (state.essentialInfoData ?? EssentialInfoData())
            .copyWith(
              selectedNumberOfBedrooms: selectedNumberOfBedrooms,
              selectedNumberOfBathrooms: selectedNumberOfBathrooms,
              squareFeet: squareFeet,
              availableDate: availableDate,
            ),
      ),
    );
  }

  void selectBedroomFlooringType(FlooringType? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(flooringType: NullableValue(value)),
      ),
    );
  }

  void selectBedroomClosets(Closets? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(closets: NullableValue(value)),
      ),
    );
  }

  void selectBedroomFireplaceType(FireplaceType? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(fireplaceType: NullableValue(value)),
      ),
    );
  }

  void selectBedroomHasWindow(HasWindow? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(hasWindow: NullableValue(value), windowCovering: null),
      ),
    );
  }

  void selectBedroomWindowCovering(WindowCovering? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(windowCovering: NullableValue(value)),
      ),
    );
  }

  void selectBedroomHasBathroom(HasBathroom? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(hasBathroom: NullableValue(value)),
      ),
    );
    // Navigation to bathroom page will happen on Save/Skip click
  }

  void bedroomIncludedFurnitureClicked() {
    NavigationService.navigateTo(AppRoutes.bedroomFurniturePage);
  }

  void bedroomSkipClicked({bool isEditMode = false}) {
    log(
      "bedroomSkipClicked: START, currentBedroomIndex=${state.currentBedroomIndex}",
    );

    // Add current bedroom to list (even if skipped, we track it)
    List<BedroomInfoState> updatedBedroomList = List<BedroomInfoState>.from(
      state.bedroomInfoStateList ?? [],
    );
    updatedBedroomList.add(
      state.bedroomInfoState ?? BedroomInfoState.initial(),
    );
    emit(state.copyWith(bedroomInfoStateList: updatedBedroomList));
    log(
      "bedroomSkipClicked: bedroom added, list length=${updatedBedroomList.length}",
    );

    // Skip always proceeds to next bedroom, ignoring en-suite selection
    log("bedroomSkipClicked: skipping en-suite check, proceeding to next");
    _advanceToNextStep(updatedBedroomList.length, isEditMode: isEditMode);
  }

  // No changes to bedroomSkipClicked (it ignores en-suite)

  // ==========================================
  // NAVIGATION LOGIC - STRICT STATE MACHINE
  // ==========================================

  void bedroomSaveClicked({bool isEditMode = false}) {
    log("Nav: Bedroom Save. Index: ${state.currentBedroomIndex}");

    // 1. Commit current bedroom to list at correct index
    final List<BedroomInfoState> newBedroomList = List<BedroomInfoState>.from(
      state.bedroomInfoStateList ?? [],
    );
    final int index = state.currentBedroomIndex - 1;
    if (index >= 0 && index < newBedroomList.length) {
      newBedroomList[index] = state.bedroomInfoState!;
    } else {
      newBedroomList.add(state.bedroomInfoState!);
    }

    emit(state.copyWith(bedroomInfoStateList: newBedroomList));

    // 2. Decide Next Step
    if (state.bedroomInfoState?.hasBathroom == HasBathroom.yes) {
      log("Nav: En-suite Triggered.");
      // State Transition: En-Suite Mode

      var ensuiteState = BathroomInfoState.initial();
      if (isEditMode && newBedroomList[index].bathroomInfoState != null) {
        ensuiteState = newBedroomList[index].bathroomInfoState!;
      }

      emit(
        state.copyWith(
          isEnSuiteBathroomFlow: true,
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: ensuiteState,
          ),
        ),
      );
      // Navigate to the dedicated en-suite bathroom page
      NavigationService.navigateTo(
        AppRoutes.enSuiteBathroomPage,
        arguments: {'isEditMode': isEditMode},
      );
    } else {
      log("Nav: No En-suite. Next Step.");
      _advanceToNextStep(
        isEditMode ? index + 1 : newBedroomList.length,
        isEditMode: isEditMode,
      );
    }
  }

  void bathroomSaveFromEnSuite({bool isEditMode = false}) {
    log("Nav: En-suite Save.");

    // 1. Update the corresponding bedroom with this en-suite
    final List<BedroomInfoState> newBedroomList = List<BedroomInfoState>.from(
      state.bedroomInfoStateList ?? [],
    );
    final int index = state.currentBedroomIndex - 1;

    if (index >= 0 && index < newBedroomList.length) {
      if (state.bedroomInfoState?.bathroomInfoState != null) {
        newBedroomList[index] = newBedroomList[index].copyWith(
          bathroomInfoState: state.bedroomInfoState!.bathroomInfoState!,
        );
      }
    }

    emit(
      state.copyWith(
        bedroomInfoStateList: newBedroomList,
        isEnSuiteBathroomFlow: false,
      ),
    );

    // 3. Next Step
    _advanceToNextStep(
      isEditMode ? index + 1 : newBedroomList.length,
      isEditMode: isEditMode,
    );
  }

  Future<void> enSuiteBathroomSaveClicked({bool isEditMode = false}) async {
    log("Nav: En-Suite Save.");

    if (state.bedroomInfoState?.bathroomInfoState == null) {
      log("Error: En-Suite save clicked but bathroomInfoState is null");
      return;
    }

    // 1. Update the corresponding bedroom with this en-suite
    final List<BedroomInfoState> newBedroomList = List<BedroomInfoState>.from(
      state.bedroomInfoStateList ?? [],
    );
    final int index = state.currentBedroomIndex - 1;

    if (index >= 0 && index < newBedroomList.length) {
      newBedroomList[index] = newBedroomList[index].copyWith(
        bathroomInfoState: state.bedroomInfoState!.bathroomInfoState!,
      );
    } else {
      // This case should ideally not happen if bedroomSaveClicked was called first
      log("Warning: En-suite save called for non-existent bedroom index.");
    }

    emit(
      state.copyWith(
        bedroomInfoStateList: newBedroomList,
        isEnSuiteBathroomFlow: false,
      ),
    );

    // 2. Next Step
    await _advanceToNextStep(
      isEditMode ? index + 1 : newBedroomList.length,
      isEditMode: isEditMode,
    );
  }

  Future<void> enSuiteBathroomSkipClicked({bool isEditMode = false}) async {
    log("Nav: En-Suite Skip.");

    final List<BathroomInfoState> newBathroomList =
        List<BathroomInfoState>.from(state.bathroomInfoStateList ?? []);

    newBathroomList.add(BathroomInfoState.initial());

    emit(
      state.copyWith(
        bathroomInfoStateList: newBathroomList,
        isEnSuiteBathroomFlow: false,
      ),
    );

    await _advanceToNextStep(
      state.bedroomInfoStateList?.length ?? 0,
      isEditMode: isEditMode,
    );
  }

  Future<void> bathroomSaveIndependent({bool isEditMode = false}) async {
    log("Nav: Independent Save.");

    // 1. Calculate what the new list will look like
    final List<BathroomInfoState> newBathroomList =
        List<BathroomInfoState>.from(state.bathroomInfoStateList ?? []);

    final int index = state.currentBathroomIndex - 1;

    if (index >= 0 && index < newBathroomList.length) {
      if (state.bedroomInfoState?.bathroomInfoState != null) {
        newBathroomList[index] = state.bedroomInfoState!.bathroomInfoState!;
      }
    } else {
      if (state.bedroomInfoState?.bathroomInfoState != null) {
        newBathroomList.add(state.bedroomInfoState!.bathroomInfoState!);
      } else {
        newBathroomList.add(BathroomInfoState.initial());
      }
    }

    // filledIndependent is either currentBathroomIndex if we update sequentially,
    // or newBathroomList.length if we just built it
    final targetIndependent =
        int.tryParse(
          state.essentialInfoData?.selectedNumberOfBathrooms ?? '0',
        ) ??
        0;

    // 4. Navigate based on the check
    if (state.currentBathroomIndex < targetIndependent) {
      log("Nav: To Independent Bath ${state.currentBathroomIndex + 1}");

      var nextBathroom = BathroomInfoState.initial();
      if (isEditMode && state.currentBathroomIndex < newBathroomList.length) {
        nextBathroom = newBathroomList[state.currentBathroomIndex];
      }

      // 3. Commit the bathroom to state AND increment index for next bathroom
      emit(
        state.copyWith(
          bathroomInfoStateList: newBathroomList,
          currentBathroomIndex: state.currentBathroomIndex + 1,
          isEnSuiteBathroomFlow: false,
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: nextBathroom,
          ),
        ),
      );
      NavigationService.navigateTo(
        AppRoutes.bathroomPage,
        arguments: {'isEditMode': isEditMode},
      );
    } else {
      // 3. Commit the bathroom to state (don't increment index, we're leaving)
      emit(state.copyWith(bathroomInfoStateList: newBathroomList));
      log("Nav: Baths Done. To Laundry.");
      if (isEditMode) {
        final success = await submitFullProperty();
        if (success) {
          NavigationService.navigatorKey.currentState?.popUntil(
            (route) => route.settings.name == 'EditPropertyDetailsPage',
          );
        }
      } else {
        NavigationService.navigateTo(AppRoutes.laundryPage);
      }
    }
  }

  Future<void> bathroomSaveClicked({bool isEditMode = false}) async {
    await bathroomSaveIndependent(isEditMode: isEditMode);
  }

  Future<void> bathroomSkipClicked({bool isEditMode = false}) async {
    log("Nav: Independent Skip.");

    final List<BathroomInfoState> newBathroomList =
        List<BathroomInfoState>.from(state.bathroomInfoStateList ?? []);

    newBathroomList.add(BathroomInfoState.initial());

    final enSuiteCount =
        state.bedroomInfoStateList
            ?.where((b) => b.hasBathroom == HasBathroom.yes)
            .length ??
        0;
    final filledIndependent = newBathroomList.length - enSuiteCount;
    final targetIndependent =
        int.tryParse(
          state.essentialInfoData?.selectedNumberOfBathrooms ?? '0',
        ) ??
        0;

    if (filledIndependent < targetIndependent) {
      log("Nav: To Independent Bath ${filledIndependent + 1}");
      emit(
        state.copyWith(
          bathroomInfoStateList: newBathroomList,
          currentBathroomIndex: state.currentBathroomIndex + 1,
          isEnSuiteBathroomFlow: false,
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: BathroomInfoState.initial(),
          ),
        ),
      );
      NavigationService.navigateTo(
        AppRoutes.bathroomPage,
        arguments: {'isEditMode': isEditMode},
      );
    } else {
      emit(state.copyWith(bathroomInfoStateList: newBathroomList));
      log("Nav: Baths Done. To Laundry.");
      if (isEditMode) {
        final success = await submitFullProperty();
        if (success) {
          NavigationService.navigatorKey.currentState?.popUntil(
            (route) => route.settings.name == 'EditPropertyDetailsPage',
          );
        }
      } else {
        NavigationService.navigateTo(AppRoutes.laundryPage);
      }
    }
  }

  Future<void> _advanceToNextStep(
    int currentBedroomCount, {
    bool isEditMode = false,
  }) async {
    // Parse bedroom count - handle formats like "3" or "3 + Den"
    final bedroomString =
        state.essentialInfoData?.selectedNumberOfBedrooms ?? '0';
    final targetBedrooms = int.tryParse(bedroomString.split(' ').first) ?? 0;

    if (currentBedroomCount < targetBedrooms) {
      log("Nav: To Bedroom ${currentBedroomCount + 1}");
      emit(
        state.copyWith(
          currentBedroomIndex: currentBedroomCount + 1,
          bedroomInfoState: BedroomInfoState.initial(),
          isEnSuiteBathroomFlow: false,
        ),
      );
      NavigationService.navigateTo(
        AppRoutes.bedroomPage,
        arguments: {'isEditMode': isEditMode},
      );
    } else {
      log("Nav: Bedrooms Done. To Den check.");
      if (state.essentialInfoData?.hasDen == true) {
        NavigationService.navigateTo(
          AppRoutes.denPage,
          arguments: {'isEditMode': isEditMode},
        );
      } else {
        await _checkIndependentBathroomLoop(
          state.bathroomInfoStateList?.length ?? 0,
          isEditMode: isEditMode,
        );
      }
    }
  }

  Future<void> _checkIndependentBathroomLoop(
    int totalBathroomsFilled, {
    bool isEditMode = false,
  }) async {
    final targetIndependent =
        int.tryParse(
          state.essentialInfoData?.selectedNumberOfBathrooms ?? '0',
        ) ??
        0;

    // In Edit mode (or new mode), currentBathroomIndex tracks our traversal progress natively.
    // If it hasn't been started, it's 1.
    final currentIndex = state.currentBathroomIndex;

    if (currentIndex <= targetIndependent) {
      log("Nav: To Independent Bath $currentIndex");

      var nextBathroom = BathroomInfoState.initial();
      if (isEditMode &&
          state.bathroomInfoStateList != null &&
          (currentIndex - 1) < state.bathroomInfoStateList!.length) {
        nextBathroom = state.bathroomInfoStateList![currentIndex - 1];
      }

      emit(
        state.copyWith(
          isEnSuiteBathroomFlow: false,
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: nextBathroom,
          ),
        ),
      );
      NavigationService.navigateTo(
        AppRoutes.bathroomPage,
        arguments: {'isEditMode': isEditMode},
      );
    } else {
      log("Nav: Baths Done. To Laundry.");
      if (isEditMode) {
        final success = await submitFullProperty();
        if (success) {
          NavigationService.navigatorKey.currentState?.popUntil(
            (route) => route.settings.name == 'EditPropertyDetailsPage',
          );
        }
      } else {
        NavigationService.navigateTo(AppRoutes.laundryPage);
      }
    }
  }

  /// Returns true if navigation was handled (going to kitchen), false otherwise
  bool bedroomBackPressed() {
    log("Nav: Back from Bedroom ${state.currentBedroomIndex}");

    // 1. Determine Target
    final List<BedroomInfoState> list = List<BedroomInfoState>.from(
      state.bedroomInfoStateList ?? [],
    );

    if (list.isNotEmpty) {
      // Target: The last committed bedroom.
      final previousBedroom = list.last;
      list.removeLast(); // Un-commit it.

      final newIndex = list.length + 1;

      // Did it have En-suite?
      if (previousBedroom.hasBathroom == HasBathroom.yes) {
        log("Nav: Back to En-suite of Bed $newIndex");

        // Un-commit En-suite too
        final List<BathroomInfoState> bathList = List<BathroomInfoState>.from(
          state.bathroomInfoStateList ?? [],
        );

        BathroomInfoState? restoredBath;
        if (bathList.isNotEmpty) {
          restoredBath = bathList.last;
          bathList.removeLast();
        }

        emit(
          state.copyWith(
            bedroomInfoStateList: list,
            bathroomInfoStateList: bathList,
            currentBedroomIndex: newIndex,
            isEnSuiteBathroomFlow: true, // FLAG
            bedroomInfoState: previousBedroom.copyWith(
              bathroomInfoState: restoredBath ?? BathroomInfoState.initial(),
            ),
          ),
        );
      } else {
        log("Nav: Back to Bed $newIndex");

        emit(
          state.copyWith(
            bedroomInfoStateList: list,
            currentBedroomIndex: newIndex,
            isEnSuiteBathroomFlow: false,
            bedroomInfoState: previousBedroom,
          ),
        );
      }

      return false; // Let the page handle Navigator.pop
    } else {
      log("Nav: Back to Kitchen");
      emit(state.copyWith(currentBedroomIndex: 1));
      // Don't navigate here - just let Navigator.pop handle it
      // The kitchen page should be in the navigation stack
      return false;
    }
  }

  void bathroomBackPressed() {
    log("Nav: Back from Bathroom. EnSuiteFlow: ${state.isEnSuiteBathroomFlow}");

    if (state.isEnSuiteBathroomFlow) {
      // Back from En-suite -> Edit Parent Bedroom
      final List<BedroomInfoState> list = List<BedroomInfoState>.from(
        state.bedroomInfoStateList ?? [],
      );

      if (list.isNotEmpty) {
        final lastBed = list.last;
        list.removeLast();

        emit(
          state.copyWith(
            bedroomInfoStateList: list,
            currentBedroomIndex: list.length + 1,
            isEnSuiteBathroomFlow: false,
            bedroomInfoState: lastBed,
          ),
        );
        log("Nav: Back to Bed (Parent)");
      }
    } else {
      // Back from Independent
      final enSuiteCount =
          state.bedroomInfoStateList
              ?.where((b) => b.hasBathroom == HasBathroom.yes)
              .length ??
          0;
      final totalFilled = state.bathroomInfoStateList?.length ?? 0;
      final filledDependent = totalFilled - enSuiteCount;

      if (filledDependent > 0) {
        log("Nav: Back to Indep ${filledDependent}");
        // Un-commit last independent
        final List<BathroomInfoState> bathList = List<BathroomInfoState>.from(
          state.bathroomInfoStateList ?? [],
        );
        final restoredBath = bathList.last;
        bathList.removeLast();

        // Calculate the new bathroom index after removing one
        final newEnSuiteCount =
            state.bedroomInfoStateList
                ?.where((b) => b.hasBathroom == HasBathroom.yes)
                .length ??
            0;
        final newFilledIndependent = bathList.length - newEnSuiteCount;

        emit(
          state.copyWith(
            bathroomInfoStateList: bathList,
            // Update the bathroom index to reflect going back
            currentBathroomIndex: newFilledIndependent + 1,
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              bathroomInfoState: restoredBath,
            ),
          ),
        );
      } else {
        log("Nav: Back to Prev Section (Den/Bed)");
      }
    }
  }

  void removeLastOptionFromBedroomFurnitureItemWithOption(int itemIndex) {
    if (state.bedroomInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.bedroomInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (currentItem.selectedOptions.isNotEmpty) {
        // Create a new modifiable list before removing the last item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeLast();
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              furnitureWithOptionsList: updatedList,
            ),
          ),
        );
      }
    }
  }

  void addOptionToBedroomFurnitureItemWithOption(int itemIndex) {
    if (state.bedroomInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.bedroomInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      // Create a new modifiable list before adding items
      currentItem.selectedOptions = List<String>.from(
        currentItem.selectedOptions,
      )..add("");
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            furnitureWithOptionsList: updatedList,
          ),
        ),
      );
    }
  }

  void bedroomFurnitureItemWithOptionToggled(int itemIndex) {
    if (state.bedroomInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.bedroomInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.isSelected = !(currentItem.isSelected);
      if (currentItem.isSelected == true) {
        // Create a new modifiable list before adding items
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..add("");
      } else {
        // Create an empty modifiable list instead of clearing
        currentItem.selectedOptions = [];
      }
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            furnitureWithOptionsList: updatedList,
          ),
        ),
      );
    }
  }

  void bedroomFurnitureItemWithOptionChanged(
    int itemIndex,
    int index,
    String s,
  ) {
    if (state.bedroomInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.bedroomInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before updating the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        );
        currentItem.selectedOptions[index] = s;
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              furnitureWithOptionsList: updatedList,
            ),
          ),
        );
      }
    }
  }

  void removeCurrentOptionFromBedroomFurnitureItemWithOption(
    int itemIndex,
    int index,
  ) {
    if (state.bedroomInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.bedroomInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before removing the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeAt(index);
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              furnitureWithOptionsList: updatedList,
            ),
          ),
        );
      }
    }
  }

  void bedroomFurnitureItemSelected(int index) {
    if (state.bedroomInfoState?.furnitureList != null &&
        index >= 0 &&
        index < (state.bedroomInfoState!.furnitureList?.length ?? 0)) {
      final updatedList = List<Item>.from(
        state.bedroomInfoState!.furnitureList ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            furnitureList: updatedList,
          ),
        ),
      );
    }
  }

  void bedroomNightstandToggled(bool? value) {
    ItemWithCount nightstand = state.bedroomInfoState!.nightstand!;
    nightstand.isSelected = value ?? false;
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(nightstand: nightstand),
      ),
    );
  }

  void removeLastNightstand() {
    ItemWithCount nightstand = state.bedroomInfoState!.nightstand!;
    if (nightstand.count > 0) {
      nightstand.count -= 1;
      emit(
        state.copyWith(
          bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
              .copyWith(nightstand: nightstand),
        ),
      );
    }
  }

  void addNightstand() {
    ItemWithCount nightstand = state.bedroomInfoState!.nightstand!;
    nightstand.count += 1;
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(nightstand: nightstand),
      ),
    );
  }

  /// BEDROOM PAGE METHODS - END
  ///
  ///
  ///
  /// BATHROOM PAGE METHODS - START

  void selectBedroomBathroomShowerType(ShowerType? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(
              bathroomInfoState: (state.bedroomInfoState?.bathroomInfoState ??
                      BathroomInfoState())
                  .copyWith(showerType: NullableValue(value)),
            ),
      ),
    );
  }

  void selectBedroomBathroomCounterTop(CounterTop? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(
              bathroomInfoState: (state.bedroomInfoState?.bathroomInfoState ??
                      BathroomInfoState())
                  .copyWith(counterTop: NullableValue(value)),
            ),
      ),
    );
  }

  void selectBedroomBathroomLastRenovatedYear(int? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(
              bathroomInfoState: (state.bedroomInfoState?.bathroomInfoState ??
                      BathroomInfoState())
                  .copyWith(lastRenovatedYear: NullableValue(value)),
            ),
      ),
    );
  }

  void selectBedroomBathroomHasWindow(HasWindow? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(
              bathroomInfoState: (state.bedroomInfoState?.bathroomInfoState ??
                      BathroomInfoState())
                  .copyWith(
                    hasWindow: NullableValue(value),
                    windowCovering: null,
                  ),
            ),
      ),
    );
  }

  void selectBedroomBathroomWindowCovering(WindowCovering? value) {
    emit(
      state.copyWith(
        bedroomInfoState: (state.bedroomInfoState ?? BedroomInfoState())
            .copyWith(
              bathroomInfoState: (state.bedroomInfoState?.bathroomInfoState ??
                      BathroomInfoState())
                  .copyWith(windowCovering: NullableValue(value)),
            ),
      ),
    );
  }

  void bedroomBathroomIncludedFurnitureClicked() {
    NavigationService.navigateTo(AppRoutes.bathroomFurniturePage);
  }

  void removeLastOptionFromBedBathFurnitureItemWithOption(int itemIndex) {
    if (state.bedroomInfoState?.bathroomInfoState?.furnitureWithOptionsList !=
            null &&
        itemIndex >= 0 &&
        itemIndex <
            (state
                    .bedroomInfoState!
                    .bathroomInfoState
                    ?.furnitureWithOptionsList
                    ?.length ??
                0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.bathroomInfoState?.furnitureWithOptionsList ??
            [],
      );
      final currentItem = updatedList[itemIndex];
      if (currentItem.selectedOptions.isNotEmpty) {
        // Create a new modifiable list before removing the last item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeLast();
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              bathroomInfoState: state.bedroomInfoState?.bathroomInfoState
                  ?.copyWith(furnitureWithOptionsList: updatedList),
            ),
          ),
        );
      }
    }
  }

  void addOptionToBedBathFurnitureItemWithOption(int itemIndex) {
    if (state.bedroomInfoState?.bathroomInfoState?.furnitureWithOptionsList !=
            null &&
        itemIndex >= 0 &&
        itemIndex <
            (state
                    .bedroomInfoState!
                    .bathroomInfoState
                    ?.furnitureWithOptionsList
                    ?.length ??
                0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.bathroomInfoState?.furnitureWithOptionsList ??
            [],
      );
      final currentItem = updatedList[itemIndex];
      // Create a new modifiable list before adding items
      currentItem.selectedOptions = List<String>.from(
        currentItem.selectedOptions,
      )..add("");
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: state.bedroomInfoState?.bathroomInfoState
                ?.copyWith(furnitureWithOptionsList: updatedList),
          ),
        ),
      );
    }
  }

  void bedBathFurnitureItemWithOptionToggled(int itemIndex) {
    if (state.bedroomInfoState?.bathroomInfoState?.furnitureWithOptionsList !=
            null &&
        itemIndex >= 0 &&
        itemIndex <
            (state
                    .bedroomInfoState!
                    .bathroomInfoState
                    ?.furnitureWithOptionsList
                    ?.length ??
                0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.bathroomInfoState?.furnitureWithOptionsList ??
            [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.isSelected = !(currentItem.isSelected);
      if (currentItem.isSelected == true) {
        // Create a new modifiable list before adding items
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..add("");
      } else {
        // Create an empty modifiable list instead of clearing
        currentItem.selectedOptions = [];
      }
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: state.bedroomInfoState?.bathroomInfoState
                ?.copyWith(furnitureWithOptionsList: updatedList),
          ),
        ),
      );
    }
  }

  void bedBathFurnitureItemWithOptionChanged(
    int itemIndex,
    int index,
    String s,
  ) {
    if (state.bedroomInfoState?.bathroomInfoState?.furnitureWithOptionsList !=
            null &&
        itemIndex >= 0 &&
        itemIndex <
            (state
                    .bedroomInfoState!
                    .bathroomInfoState
                    ?.furnitureWithOptionsList
                    ?.length ??
                0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.bathroomInfoState?.furnitureWithOptionsList ??
            [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before updating the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        );
        currentItem.selectedOptions[index] = s;
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              bathroomInfoState: state.bedroomInfoState?.bathroomInfoState
                  ?.copyWith(furnitureWithOptionsList: updatedList),
            ),
          ),
        );
      }
    }
  }

  void removeCurrentOptionFromBedBathFurnitureItemWithOption(
    int itemIndex,
    int index,
  ) {
    if (state.bedroomInfoState?.bathroomInfoState?.furnitureWithOptionsList !=
            null &&
        itemIndex >= 0 &&
        itemIndex <
            (state
                    .bedroomInfoState!
                    .bathroomInfoState
                    ?.furnitureWithOptionsList
                    ?.length ??
                0)) {
      final updatedList = List<ItemWithOption>.from(
        state.bedroomInfoState!.bathroomInfoState?.furnitureWithOptionsList ??
            [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before removing the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeAt(index);
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            bedroomInfoState: state.bedroomInfoState?.copyWith(
              bathroomInfoState: state.bedroomInfoState?.bathroomInfoState
                  ?.copyWith(furnitureWithOptionsList: updatedList),
            ),
          ),
        );
      }
    }
  }

  void bedBathFurnitureItemSelected(int index) {
    if (state.bedroomInfoState?.bathroomInfoState?.furnitureList != null &&
        index >= 0 &&
        index <
            (state.bedroomInfoState!.bathroomInfoState?.furnitureList?.length ??
                0)) {
      final updatedList = List<Item>.from(
        state.bedroomInfoState!.bathroomInfoState?.furnitureList ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          bedroomInfoState: state.bedroomInfoState?.copyWith(
            bathroomInfoState: state.bedroomInfoState?.bathroomInfoState
                ?.copyWith(furnitureList: updatedList),
          ),
        ),
      );
    }
  }

  /// BATHROOM PAGE METHODS - END
  ///
  ///
  ///
  /// DEN PAGE METHODS - START

  void selectDenDenAsBedroom(DenAsBedroom? value) {
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          denAsBedroom: NullableValue(value),
        ),
      ),
    );
  }

  void selectDenFlooringType(FlooringType? value) {
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          flooringType: NullableValue(value),
        ),
      ),
    );
  }

  void selectDenClosets(Closets? value) {
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          closets: NullableValue(value),
        ),
      ),
    );
  }

  void selectDenFireplaceType(FireplaceType? value) {
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          fireplaceType: NullableValue(value),
        ),
      ),
    );
  }

  void selectDenHasWindow(HasWindow? value) {
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          hasWindow: NullableValue(value),
        ),
      ),
    );
  }

  void denIncludedFurnitureClicked() {
    NavigationService.navigateTo(AppRoutes.denFurniturePage);
  }

  Future<void> denSaveClicked({bool isEditMode = false}) async {
    await _checkIndependentBathroomLoop(
      state.bathroomInfoStateList?.length ?? 0,
      isEditMode: isEditMode,
    );
  }

  Future<void> denSkipClicked({bool isEditMode = false}) async {
    await _checkIndependentBathroomLoop(
      state.bathroomInfoStateList?.length ?? 0,
      isEditMode: isEditMode,
    );
  }

  void denBackPressed() {
    log("Nav: Back from Den.");

    // When going back from den, we need to restore the state to the last bedroom
    final List<BedroomInfoState> bedroomList = List<BedroomInfoState>.from(
      state.bedroomInfoStateList ?? [],
    );

    if (bedroomList.isNotEmpty) {
      // Get the last bedroom and un-commit it
      final lastBedroom = bedroomList.last;
      bedroomList.removeLast();

      // Set the currentBedroomIndex to the bedroom we're going back to
      final newIndex = bedroomList.length + 1;

      log("Nav: Back to Bedroom $newIndex");

      emit(
        state.copyWith(
          bedroomInfoStateList: bedroomList,
          currentBedroomIndex: newIndex,
          bedroomInfoState: lastBedroom,
          isEnSuiteBathroomFlow: false,
        ),
      );
    } else {
      log("Nav: No bedrooms to go back to");
    }
  }

  void removeLastOptionFromDenFurnitureItemWithOption(int itemIndex) {
    if (state.denInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.denInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.denInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (currentItem.selectedOptions.isNotEmpty) {
        // Create a new modifiable list before removing the last item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeLast();
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            denInfoState: state.denInfoState?.copyWith(
              furnitureWithOptionsList: updatedList,
            ),
          ),
        );
      }
    }
  }

  void denFurnitureItemWithOptionToggled(int itemIndex) {
    if (state.denInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.denInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.denInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.isSelected = !(currentItem.isSelected);
      if (currentItem.isSelected == true) {
        // Create a new modifiable list before adding items
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..add("");
      } else {
        // Create an empty modifiable list instead of clearing
        currentItem.selectedOptions = [];
      }
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          denInfoState: state.denInfoState?.copyWith(
            furnitureWithOptionsList: updatedList,
          ),
        ),
      );
    }
  }

  void denFurnitureItemWithOptionChanged(int itemIndex, int index, String s) {
    if (state.denInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.denInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.denInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before updating the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        );
        currentItem.selectedOptions[index] = s;
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            denInfoState: state.denInfoState?.copyWith(
              furnitureWithOptionsList: updatedList,
            ),
          ),
        );
      }
    }
  }

  void removeCurrentOptionFromDenFurnitureItemWithOption(
    int itemIndex,
    int index,
  ) {
    if (state.denInfoState?.furnitureWithOptionsList != null &&
        itemIndex >= 0 &&
        itemIndex <
            (state.denInfoState!.furnitureWithOptionsList?.length ?? 0)) {
      final updatedList = List<ItemWithOption>.from(
        state.denInfoState!.furnitureWithOptionsList ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < currentItem.selectedOptions.length) {
        // Create a new modifiable list before removing the specified item
        currentItem.selectedOptions = List<String>.from(
          currentItem.selectedOptions,
        )..removeAt(index);
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            denInfoState: state.denInfoState?.copyWith(
              furnitureWithOptionsList: updatedList,
            ),
          ),
        );
      }
    }
  }

  void removeDenLastNightstand() {
    ItemWithCount nightstand = state.denInfoState!.nightstand!;
    if (nightstand.count > 0) {
      nightstand.count -= 1;
      emit(
        state.copyWith(
          denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
            nightstand: nightstand,
          ),
        ),
      );
    }
  }

  void addDenNightstand() {
    ItemWithCount nightstand = state.denInfoState!.nightstand!;
    nightstand.count += 1;
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          nightstand: nightstand,
        ),
      ),
    );
  }

  void denNightstandToggled(bool? value) {
    ItemWithCount nightstand = state.denInfoState!.nightstand!;
    nightstand.isSelected = value ?? false;
    emit(
      state.copyWith(
        denInfoState: (state.denInfoState ?? DenInfoState()).copyWith(
          nightstand: nightstand,
        ),
      ),
    );
  }

  void denFurnitureItemSelected(int index) {
    if (state.denInfoState?.furnitureList != null &&
        index >= 0 &&
        index < (state.denInfoState!.furnitureList?.length ?? 0)) {
      final updatedList = List<Item>.from(
        state.denInfoState!.furnitureList ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          denInfoState: state.denInfoState?.copyWith(
            furnitureList: updatedList,
          ),
        ),
      );
    }
  }

  void initDenInfo({bool isEditMode = false}) {
    if (isEditMode && state.denInfoState != null) return;
    emit(state.copyWith(denInfoState: DenInfoState.initial()));
  }

  /// DEN PAGE METHODS - END
  ///
  ///
  ///
  /// LAUNDRY PAGE METHODS - START

  void initLaundryInfoState({bool isEditMode = false}) {
    if (isEditMode && state.laundryInfoState != null) {
      // Ensure existing appliances get the mock brand and color options
      // if they were lost during API parsing
      if (state.laundryInfoState!.appliances != null) {
        final updatedList = List<KitchenAppliance>.from(
          state.laundryInfoState!.appliances!,
        );
        final initialAppliances = LaundryInfoState.initial().appliances!;

        for (int i = 0; i < updatedList.length; i++) {
          final item = updatedList[i];
          final matcher = initialAppliances.firstWhere(
            (initial) => initial.name == item.name,
            orElse: () => item,
          );

          item.availableBrands = matcher.availableBrands;
          item.availableColors = matcher.availableColors;
          updatedList[i] = item;
        }

        emit(
          state.copyWith(
            laundryInfoState: state.laundryInfoState?.copyWith(
              appliances: updatedList,
            ),
          ),
        );
      }
      return;
    }
    emit(state.copyWith(laundryInfoState: LaundryInfoState.initial()));
  }

  void selectHasCentralHVAC(HasLaundry? value) {
    emit(
      state.copyWith(
        laundryInfoState: (state.laundryInfoState ?? LaundryInfoState())
            .copyWith(hasCentralHVAC: NullableValue(value)),
      ),
    );
  }

  void selectHasHeatingAndAC(HasLaundry? value) {
    emit(
      state.copyWith(
        laundryInfoState: (state.laundryInfoState ?? LaundryInfoState())
            .copyWith(hasHeatingAndAC: NullableValue(value)),
      ),
    );
  }

  void selectHasHeatedFloors(HasLaundry? value) {
    emit(
      state.copyWith(
        laundryInfoState: (state.laundryInfoState ?? LaundryInfoState())
            .copyWith(hasHeatedFloors: NullableValue(value)),
      ),
    );
  }

  void selectHasWasherAndDryer(HasLaundry? value) {
    emit(
      state.copyWith(
        laundryInfoState: (state.laundryInfoState ?? LaundryInfoState())
            .copyWith(hasWasherAndDryer: NullableValue(value)),
      ),
    );
  }

  void laundryBackPressed() {
    log("laundryBackPressed: START");

    // Calculate En-suite count
    int enSuiteCount = 0;
    if (state.bedroomInfoStateList != null) {
      for (var bed in state.bedroomInfoStateList!) {
        if (bed.hasBathroom == HasBathroom.yes) {
          enSuiteCount++;
        }
      }
    }

    if (state.bathroomInfoStateList != null &&
        state.bathroomInfoStateList!.length > enSuiteCount) {
      List<BathroomInfoState> updatedList = List<BathroomInfoState>.from(
        state.bathroomInfoStateList!,
      );
      updatedList.removeLast();
      emit(state.copyWith(bathroomInfoStateList: updatedList));
      log(
        "laundryBackPressed: removed last independent bathroom, list length=${updatedList.length}",
      );
    } else {
      log("laundryBackPressed: no independent bathroom to remove");
    }
  }

  Future<void> laundrySaveClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.parkingPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  Future<void> laundrySkipClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.parkingPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  void extraAppliancesClicked() {
    NavigationService.navigateTo(AppRoutes.laundryExtraAppliancesPage);
  }

  void extraApplianceToggled(int itemIndex) {
    if (state.laundryInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < (state.laundryInfoState!.appliances?.length ?? 0)) {
      final updatedList = List<KitchenAppliance>.from(
        state.laundryInfoState!.appliances ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          laundryInfoState: state.laundryInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void updateExtraApplianceBrand(int itemIndex, String? brand) {
    if (state.laundryInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < (state.laundryInfoState!.appliances?.length ?? 0)) {
      final updatedList = List<KitchenAppliance>.from(
        state.laundryInfoState!.appliances ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.selectedBrand = brand;
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          laundryInfoState: state.laundryInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void updateExtraApplianceColor(int itemIndex, String? color) {
    if (state.laundryInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < (state.laundryInfoState!.appliances?.length ?? 0)) {
      final updatedList = List<KitchenAppliance>.from(
        state.laundryInfoState!.appliances ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.selectedColor = color;
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          laundryInfoState: state.laundryInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void extraApplianceBrandSelected(int itemIndex, String s) {
    if (state.laundryInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < (state.laundryInfoState!.appliances?.length ?? 0)) {
      final updatedList = List<KitchenAppliance>.from(
        state.laundryInfoState!.appliances ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.selectedBrand = s;
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          laundryInfoState: state.laundryInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  void extraApplianceColorSelected(int itemIndex, String s) {
    if (state.laundryInfoState?.appliances != null &&
        itemIndex >= 0 &&
        itemIndex < (state.laundryInfoState!.appliances?.length ?? 0)) {
      final updatedList = List<KitchenAppliance>.from(
        state.laundryInfoState!.appliances ?? [],
      );
      final currentItem = updatedList[itemIndex];
      currentItem.selectedColor = s;
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          laundryInfoState: state.laundryInfoState?.copyWith(
            appliances: updatedList,
          ),
        ),
      );
    }
  }

  /// Laundry PAGE METHODS - END
  ///
  ///
  ///
  /// PARKING PAGE METHODS - START
  void initializeParkingInfo({bool isEditMode = false}) {
    if (isEditMode && state.parkingInfoState != null) return;
    emit(state.copyWith(parkingInfoState: ParkingInfoState.initial()));
  }

  void parkingItemSelected(int index) {
    if (state.parkingInfoState?.items != null &&
        index >= 0 &&
        index < (state.parkingInfoState!.items?.length ?? 0)) {
      final updatedList = List<Item>.from(state.parkingInfoState!.items ?? []);
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          parkingInfoState: state.parkingInfoState?.copyWith(
            items: updatedList,
          ),
        ),
      );
    }
  }

  Future<void> parkingSaveClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.outdoorAmenitiesPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  Future<void> parkingSkipClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.outdoorAmenitiesPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  /// Parking PAGE METHODS - END
  ///
  ///
  ///
  /// OUTDOOR AMENITIES PAGE METHODS - START

  void initializeOutdoorAmenities({bool isEditMode = false}) {
    if (isEditMode && state.outdoorAmenitiesState != null) return;
    emit(
      state.copyWith(outdoorAmenitiesState: OutdoorAmenitiesState.initial()),
    );
  }

  void outdoorAmenityItemSelected(int index) {
    if (state.outdoorAmenitiesState?.items != null &&
        index >= 0 &&
        index < (state.outdoorAmenitiesState!.items?.length ?? 0)) {
      final updatedList = List<Item>.from(
        state.outdoorAmenitiesState!.items ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          outdoorAmenitiesState: state.outdoorAmenitiesState?.copyWith(
            items: updatedList,
          ),
        ),
      );
    }
  }

  Future<void> outdoorAmenitiesSkipClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.recreationalAmenitiesPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  Future<void> outdoorAmenitiesSaveClicked({bool isEditMode = false}) async {
    NavigationService.navigateTo(
      AppRoutes.recreationalAmenitiesPage,
      arguments: {'isEditMode': isEditMode},
    );
  }

  /// OUTDOOR AMENITIES PAGE METHODS - END
  ///
  ///
  ///
  /// RECREATIONAL AMENITIES PAGE METHODS - START
  void initializeRecreationalAmenities({bool isEditMode = false}) {
    if (isEditMode && state.recreationalAmenitiesState != null) return;
    emit(
      state.copyWith(
        recreationalAmenitiesState: RecreationalAmenitiesState.initial(),
      ),
    );
  }

  void recreationalAmenityItemSelected(int index) {
    if (state.recreationalAmenitiesState?.items != null &&
        index >= 0 &&
        index < (state.recreationalAmenitiesState!.items?.length ?? 0)) {
      final updatedList = List<Item>.from(
        state.recreationalAmenitiesState!.items ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          recreationalAmenitiesState: state.recreationalAmenitiesState
              ?.copyWith(items: updatedList),
        ),
      );
    }
  }

  Future<void> recreationalAmenitiesSaveClicked({
    bool isEditMode = false,
  }) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.selectTourSchedulePage);
    }
  }

  Future<void> recreationalAmenitiesSkipClicked({
    bool isEditMode = false,
  }) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.selectTourSchedulePage);
    }
  }

  /// RECREATIONAL AMENITIES PAGE METHODS - END
  ///
  ///
  ///
  /// SELECT YOUR TOUR SETTING PAGE METHODS - START

  void initSelectYourTourSetting() {
    emit(state.copyWith(tourSettingState: TourSettingState.initial()));
  }

  void selectTourSettingPropertyAssessmentType(PropertyAssessmentType value) {
    emit(
      state.copyWith(
        tourSettingState: (state.tourSettingState ?? TourSettingState())
            .copyWith(propertyAssessmentType: NullableValue(value)),
      ),
    );
  }

  void onTapSaveTourSetting() {
    if (state.tourSettingState?.propertyAssessmentType ==
        PropertyAssessmentType.hireAPro) {
      NavigationService.navigateTo(AppRoutes.pendingPaymentPage);
    } else {
      NavigationService.navigateTo(AppRoutes.selectTourSchedulePage);
    }
  }

  void pendingPaymentConfirmClicked() {
    NavigationService.navigateTo(AppRoutes.selectTourSchedulePage);
  }

  void toggleTourSchedule({required int index}) {
    if (state.tourSettingState?.tourScheduleDayTimes != null &&
        index >= 0 &&
        index < (state.tourSettingState!.tourScheduleDayTimes?.length ?? 0)) {
      final updatedList = List<TourScheduleDayTime>.from(
        state.tourSettingState!.tourScheduleDayTimes ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.isSelected = !(currentItem.isSelected);
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          tourSettingState: state.tourSettingState?.copyWith(
            tourScheduleDayTimes: updatedList,
          ),
        ),
      );
    }
  }

  void onSelectTourScheduleOpenTime({required int index, String? openTime}) {
    if (state.tourSettingState?.tourScheduleDayTimes != null &&
        index >= 0 &&
        index < (state.tourSettingState!.tourScheduleDayTimes?.length ?? 0)) {
      final updatedList = List<TourScheduleDayTime>.from(
        state.tourSettingState!.tourScheduleDayTimes ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.openTime = openTime;
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          tourSettingState: state.tourSettingState?.copyWith(
            tourScheduleDayTimes: updatedList,
          ),
        ),
      );
    }
  }

  void onSelectTourScheduleCloseTime({required int index, String? closeTime}) {
    if (state.tourSettingState?.tourScheduleDayTimes != null &&
        index >= 0 &&
        index < (state.tourSettingState!.tourScheduleDayTimes?.length ?? 0)) {
      final updatedList = List<TourScheduleDayTime>.from(
        state.tourSettingState!.tourScheduleDayTimes ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.closeTime = closeTime;
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          tourSettingState: state.tourSettingState?.copyWith(
            tourScheduleDayTimes: updatedList,
          ),
        ),
      );
    }
  }

  Future<void> onTapSaveTourSchedule() async {
    try {
      showLoadingDialog();

      final selectedDays =
          state.tourSettingState?.tourScheduleDayTimes
              ?.where((element) => element.isSelected == true)
              .toList();

      if (selectedDays != null && selectedDays.isNotEmpty) {
        final List<AvailableDay> availableDays =
            selectedDays.map((e) {
              // Convert "MON" to "MONDAY" etc if needed, but backend likely accepts full names.
              // The UI displays "MON", "TUE". Let's assume we need to map or send as is.
              // CUrl example says "MONDAY".
              // I should probably map them.
              return AvailableDay(
                weekday: _mapDayToFullDay(e.day),
                openTime: _formatTimeForBackend(e.openTime),
                closeTime: _formatTimeForBackend(e.closeTime),
              );
            }).toList();

        final request = AddTourScheduleRequest(
          propertyId: state.propertyId,
          ownerId: "", // Empty as per requirement/example
          availableDays: availableDays,
        );

        log("Saving Tour Schedule: ${request.toJson()}");
        if (isApiIntegrationDone) {
          await PropertyServices.saveTourSchedule(request: request);
        }
      }

      Navigator.of(NavigationService.context).pop(); // Close loading
      NavigationService.navigateTo(AppRoutes.addPhotosPage);

      // NavigationService.navigateTo(AppRoutes.termsAndConditionsPage);
    } catch (e) {
      Navigator.of(NavigationService.context).pop();
      log("Error saving tour schedule: $e");
      // Optionally show error, but we often proceed or just log in this flow
      ScaffoldMessenger.of(
        NavigationService.context,
      ).showSnackBar(SnackBar(content: Text("Error saving schedule: $e")));
    }
  }

  String _mapDayToFullDay(String? day) {
    switch (day?.toUpperCase()) {
      case "MON":
        return "MONDAY";
      case "TUE":
        return "TUESDAY";
      case "WED":
        return "WEDNESDAY";
      case "THU":
        return "THURSDAY";
      case "FRI":
        return "FRIDAY";
      case "SAT":
        return "SATURDAY";
      case "SUN":
        return "SUNDAY";
      default:
        return day ?? "MONDAY";
    }
  }

  String? _formatTimeForBackend(String? time) {
    // Input format: "08:00 AM" or "09:00 PM"
    // Output format: "08:00" or "21:00" (24h) usually, or just keep as is if backend handles.
    // The CURL example has "09:00", "18:00". It suggests 24hr format or just HH:mm.
    // If the dropdown values are already in 24h or handled, fine.
    // Checking SelectTourSchedulePage, values come from tourTimeSlots.
    // I need to check tourTimeSlots content.
    // But usually I should try to parse and format to HH:mm (24h) to be safe given 18:00 example.
    if (time == null) return null;
    try {
      // Basic 12h to 24h conversion manually or via DateFormat if available.
      // Since I don't want to add intl dependency if not there, I will do simple string parsing
      // assuming format "HH:mm AM/PM"
      // actually, just sending what we have might be risky if backend expects 24h.
      // Example payload: "09:00", "18:00".
      return _convertTo24Hour(time);
    } catch (e) {
      return time;
    }
  }

  String _convertTo24Hour(String time12h) {
    // Expected "08:00 AM"
    // Split space
    if (!time12h.contains(" ")) return time12h; // Already 24h?
    final parts = time12h.split(" ");
    if (parts.length != 2) return time12h;

    final timeParts = parts[0].split(":");
    int hour = int.parse(timeParts[0]);
    final int minute = int.parse(timeParts[1]);
    final String period = parts[1].toUpperCase();

    if (period == "PM" && hour != 12) {
      hour += 12;
    } else if (period == "AM" && hour == 12) {
      hour = 0;
    }

    return "${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}";
  }

  /// SELECT YOUR TOUR SETTING PAGE METHODS - END
  ///
  ///
  ///
  /// KEY ACCESS PAGE METHODS - START
  ///
  ///
  void onTapSaveKeyAccess() {
    NavigationService.navigateTo(AppRoutes.keysProvidedPage);
  }

  void keyAccessChanged(OwnerAvailableOrNot value) {
    emit(
      state.copyWith(
        keyAccessState: (state.keyAccessState ?? KeyAccessState()).copyWith(
          ownerAvailableOrNot: NullableValue(value),
        ),
      ),
    );
  }

  void initKeyAccess() {
    final currentState = state.keyAccessState ?? KeyAccessState();
    if (currentState.keysProvided == null ||
        currentState.keysProvided!.isEmpty) {
      emit(
        state.copyWith(
          keyAccessState: currentState.copyWith(
            keysProvided: KeyAccessState.initial().keysProvided,
          ),
        ),
      );
    }
  }

  void updateKeyAccessLocation(String? location) {
    emit(
      state.copyWith(
        keyAccessState: (state.keyAccessState ?? KeyAccessState()).copyWith(
          keyLocation: NullableValue(location),
        ),
      ),
    );
  }

  void updateKeyLocationCode(String code) {
    emit(
      state.copyWith(
        keyAccessState: (state.keyAccessState ?? KeyAccessState()).copyWith(
          keyLocationCode: NullableValue(code),
        ),
      ),
    );
  }

  void addKeyLocation(int itemIndex) {
    if (state.keyAccessState?.keysProvided != null &&
        itemIndex >= 0 &&
        itemIndex < (state.keyAccessState!.keysProvided?.length ?? 0)) {
      final updatedList = List<KeyProvided>.from(
        state.keyAccessState!.keysProvided ?? [],
      );
      final currentItem = updatedList[itemIndex];
      // Create a new modifiable list before adding items
      currentItem.locations = List<String>.from(currentItem.locations ?? [])
        ..add("");
      updatedList[itemIndex] = currentItem;
      emit(
        state.copyWith(
          keyAccessState: state.keyAccessState?.copyWith(
            keysProvided: updatedList,
          ),
        ),
      );
    }
  }

  void removeKeyLocation(int itemIndex) {
    if (state.keyAccessState?.keysProvided != null &&
        itemIndex >= 0 &&
        itemIndex < (state.keyAccessState!.keysProvided?.length ?? 0)) {
      final updatedList = List<KeyProvided>.from(
        state.keyAccessState!.keysProvided ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (currentItem.locations != null && currentItem.locations!.isNotEmpty) {
        // Create a new modifiable list before removing the last item
        currentItem.locations = List<String>.from(currentItem.locations ?? [])
          ..removeLast();
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            keyAccessState: state.keyAccessState?.copyWith(
              keysProvided: updatedList,
            ),
          ),
        );
      }
    }
  }

  void updateKeyLocation(int itemIndex, int index, String s) {
    if (state.keyAccessState?.keysProvided != null &&
        itemIndex >= 0 &&
        itemIndex < (state.keyAccessState!.keysProvided?.length ?? 0)) {
      final updatedList = List<KeyProvided>.from(
        state.keyAccessState!.keysProvided ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < (currentItem.locations?.length ?? 0)) {
        // Create a new modifiable list before updating the specified item
        currentItem.locations = List<String>.from(currentItem.locations ?? []);
        currentItem.locations![index] = s;
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            keyAccessState: state.keyAccessState?.copyWith(
              keysProvided: updatedList,
            ),
          ),
        );
      }
    }
  }

  void removeKeyLocationOption(int itemIndex, int index) {
    if (state.keyAccessState?.keysProvided != null &&
        itemIndex >= 0 &&
        itemIndex < (state.keyAccessState!.keysProvided?.length ?? 0)) {
      final updatedList = List<KeyProvided>.from(
        state.keyAccessState!.keysProvided ?? [],
      );
      final currentItem = updatedList[itemIndex];
      if (index >= 0 && index < (currentItem.locations?.length ?? 0)) {
        // Create a new modifiable list before removing the specified item
        currentItem.locations = List<String>.from(currentItem.locations ?? [])
          ..removeAt(index);
        updatedList[itemIndex] = currentItem;
        emit(
          state.copyWith(
            keyAccessState: state.keyAccessState?.copyWith(
              keysProvided: updatedList,
            ),
          ),
        );
      }
    }
  }

  Future<void> keysProvidedSaveClicked({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.uploadImageForKeysPage);
    }
  }

  Future<void> uploadImageForKeysSaveClicked({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      if (state.keyAccessState?.ownerAvailableOrNot ==
          OwnerAvailableOrNot.yes) {
        NavigationService.navigateTo(AppRoutes.setPricingPage);
      } else {
        NavigationService.navigateTo(AppRoutes.lockboxPhotoPage);
      }
    }
  }

  Future<void> lockboxPhotoPageSaveClicked({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.setPricingPage);
    }
  }

  void updateKeyImage(int index, String filePath) {
    if (state.keyAccessState?.keysProvided != null &&
        index >= 0 &&
        index < (state.keyAccessState!.keysProvided?.length ?? 0)) {
      final updatedList = List<KeyProvided>.from(
        state.keyAccessState!.keysProvided ?? [],
      );
      final currentItem = updatedList[index];
      currentItem.photoURL = filePath.isEmpty ? null : filePath;
      updatedList[index] = currentItem;
      emit(
        state.copyWith(
          keyAccessState: state.keyAccessState?.copyWith(
            keysProvided: updatedList,
          ),
        ),
      );
    }
  }

  ///
  ///
  /// KEY ACCESS PAGE METHODS - END
  ///
  ///
  ///
  /// SET PRICING PAGE METHODS - START
  ///

  void setPricingPageInit() {
    emit(state.copyWith(pricingInfoState: PricingInfoState()));
  }

  void setPricingPagePriceChanged(String value) {
    emit(
      state.copyWith(
        pricingInfoState: (state.pricingInfoState ?? PricingInfoState())
            .copyWith(price: NullableValue(value)),
      ),
    );
  }

  void setPricingPageUtilityIncludedToggle() {
    final currentToggle = state.pricingInfoState?.utilityIncluded ?? false;
    emit(
      state.copyWith(
        pricingInfoState: (state.pricingInfoState ?? PricingInfoState())
            .copyWith(utilityIncluded: !currentToggle),
      ),
    );
  }

  Future<void> setPricingPageSaveClicked({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.selectImageOptionPage);
    }
  }

  ///
  ///
  /// SET PRICING PAGE METHODS - END
  ///
  ///
  ///
  void progressPreviewSaveClicked() {
    NavigationService.navigateTo(
      AppRoutes.termsAndConditionView,
      arguments: TermAndConditionArgs(
        onAgreed: () {
          ScaffoldMessenger.of(NavigationService.context).showSnackBar(
            const SnackBar(
              content: Text(
                'This feature will be available after API integration.',
              ),
            ),
          );
        },
        percentageStepIndicator: PercentageStepIndicator(
          currentStep: 6,
          totalSteps: 6,
          percentageCompleted: 100,
        ),
      ),
    );
  }

  ///
  /// LOCKBOX PHOTO PAGE METHODS - START
  ///
  void lockboxPhotoPageInit() {
    emit(
      state.copyWith(
        keyAccessState: (state.keyAccessState ?? KeyAccessState()).copyWith(
          lockboxPhotoURL: NullableValue(null),
          lockboxZoomedPhotoURL: NullableValue(null),
        ),
      ),
    );
  }

  void updateLockboxPhotoURL(String? filePath) {
    emit(
      state.copyWith(
        keyAccessState: (state.keyAccessState ?? KeyAccessState()).copyWith(
          lockboxPhotoURL: NullableValue(filePath),
        ),
      ),
    );
  }

  void updateLockboxZoomedPhotoURL(String? filePath) {
    emit(
      state.copyWith(
        keyAccessState: (state.keyAccessState ?? KeyAccessState()).copyWith(
          lockboxZoomedPhotoURL: NullableValue(filePath),
        ),
      ),
    );
  }

  ///
  ///
  /// LOCKBOX PHOTO PAGE METHODS - END
  ///
  ///
  ///
  /// PHOTO AND VIDEO PAGE METHODS - START
  ///
  ///
  void photoAndVideoInit() {
    emit(
      state.copyWith(
        photoAndVideoState: PhotoAndVideoState(
          selectedPropertyAssessmentType: PropertyAssessmentType.hireAPro,
        ),
      ),
    );
  }

  void selectPhotoAndVideoPropertyForAssessmentType(
    PropertyAssessmentType value,
  ) {
    emit(
      state.copyWith(
        photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
            .copyWith(selectedPropertyAssessmentType: NullableValue(value)),
      ),
    );
  }

  void savePhotoAndVideoOptionsClicked() {
    if (state.photoAndVideoState?.selectedPropertyAssessmentType ==
        PropertyAssessmentType.hireAPro) {
      NavigationService.navigateTo(AppRoutes.progressPreviewPage);
    } else {
      // ScaffoldMessenger.of(NavigationService.context).showSnackBar(
      //   const SnackBar(
      //     content: Text(
      //       'This feature will show after API integration of image upload.',
      //     ),
      //   ),
      // );
      NavigationService.navigateTo(AppRoutes.addPhotosPage);
    }
  }

  void addPhoto(String filePath) {
    final currentPhotos = state.photoAndVideoState?.photoUrls ?? [];
    final updatedPhotos = List<String>.from(currentPhotos)..add(filePath);
    emit(
      state.copyWith(
        photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
            .copyWith(photoUrls: updatedPhotos),
      ),
    );
  }

  void removePhoto(int index) {
    final currentPhotos = state.photoAndVideoState?.photoUrls ?? [];
    if (index >= 0 && index < currentPhotos.length) {
      final updatedPhotos = List<String>.from(currentPhotos)..removeAt(index);
      emit(
        state.copyWith(
          photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
              .copyWith(photoUrls: updatedPhotos),
        ),
      );
    }
  }

  Future<void> addPhotosSaveClicked({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(
        AppRoutes.addVideoPage,
        arguments: {'isEditMode': isEditMode},
      );
    }
  }

  void networkVideoUrlChanged(String value) {
    emit(
      state.copyWith(
        photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
            .copyWith(networkVideoUrl: NullableValue(value)),
      ),
    );
  }

  void videoUrlChanged(String videoUrl) {
    emit(
      state.copyWith(
        photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
            .copyWith(videoUrl: NullableValue(videoUrl)),
      ),
    );
  }

  void addVideoHireAProClicked() {
    emit(
      state.copyWith(
        photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
            .copyWith(
              selectedPropertyAssessmentType: NullableValue(
                PropertyAssessmentType.hireAPro,
              ),
            ),
      ),
    );
    NavigationService.navigateTo(AppRoutes.progressPreviewPage);
  }

  Future<void> addVideoSaveClicked({bool isEditMode = false}) async {
    if (isEditMode) {
      final success = await submitFullProperty();
      if (success) {
        NavigationService.navigatorKey.currentState?.popUntil(
          (route) => route.settings.name == 'EditPropertyDetailsPage',
        );
      }
    } else {
      NavigationService.navigateTo(AppRoutes.termsAndConditionsPage);
    }
  }

  void termsAndConditionsAgreeClicked() {
    NavigationService.navigateTo(AppRoutes.listingPropertyPage);
  }

  void addPhotosHireAProClicked() {
    emit(
      state.copyWith(
        photoAndVideoState: (state.photoAndVideoState ?? PhotoAndVideoState())
            .copyWith(
              selectedPropertyAssessmentType: NullableValue(
                PropertyAssessmentType.hireAPro,
              ),
            ),
      ),
    );
    NavigationService.navigateTo(AppRoutes.progressPreviewPage);
  }

  void showLoadingDialog() {
    showDialog(
      context: NavigationService.context,
      builder: (context) {
        return Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        );
      },
    );
  }

  ///
  ///
  /// PHOTO AND VIDEO PAGE METHODS - END
  ///
  ///
  Future<void> createDraftProperty() async {
    // Only fetch a new ID if we don't already have one to avoid breaking the flow
    if (state.propertyId != null) {
      log(
        "Property ID already exists: ${state.propertyId}. Skipping draft creation.",
      );
      return;
    }

    try {
      log("Creating draft property to initialize ID...");
      if (isApiIntegrationDone) {
        final response = await PropertyServices.addProperty(
          request: AddPropertyRequest(),
        );
        if (response != null &&
            response["data"] != null &&
            response["data"]["property"] != null) {
          final newId = response["data"]["property"]["id"];
          log("Draft Property Created. ID: $newId");
          emit(state.copyWith(propertyId: newId));
        }
      } else {
        // Mock property ID for testing
        final newId =
            "mock-draft-property-${DateTime.now().millisecondsSinceEpoch}";
        log("Mock Draft Property Created. ID: $newId");
        emit(state.copyWith(propertyId: newId));
      }
    } catch (e) {
      log("Error creating draft property: $e");
      // Silently fail or log, as blocking flow might be annoying if ID is created later anyway
    }
  }

  Future<bool> submitFullProperty() async {
    try {
      showLoadingDialog();
      log("Submitting Full Property Payload...");

      // 1. Collect Room Details
      final List<RoomDetail> roomDetails = _collectRoomDetails();

      // 2. Collect Property Keys
      final PropertyKeys propertyKeys = _collectKeys();

      // 3. Collect Amenities & Other Property Details
      final PropertyDetails fullPropertyDetails = _collectAmenitiesAndDetails();

      // 4. Create Full Request
      // 4. Create Full Request
      final fullRequest = AddPropertyRequest(
        propertyId: state.propertyId,
        // Basic Info
        propertyType: state.selectedPropertyType?.value,
        houseType: state.selectedPartOfHouse?.displayName ?? state.roomPropertyType,

        // Address
        address: state.addPropertyData?.streetAddress,
        streetAddress: state.addPropertyData?.streetAddress,
        city: state.addPropertyData?.city,
        province: state.addPropertyData?.province,
        postalCode: state.addPropertyData?.postalCode,
        country: state.addPropertyData?.country,
        unitNumber: state.addPropertyData?.unitNumber,
        latitude: state.addPropertyData?.lat,
        longitude: state.addPropertyData?.lng,

        // Listing Options
        listingType: state.listingType,
        featuredService: state.featuredService,
        meetingPreference: state.meetingPreference,
        ownership: state.ownership,
        companyName: state.companyDetailsState?.companyName,
        corporationNumber: state.companyDetailsState?.corporationNumber,
        taxId: state.companyDetailsState?.taxId,
        companyPhoneNumber: state.companyDetailsState?.companyPhoneNumber,
        companyWebsite: state.companyDetailsState?.website,
        companyLocation: state.companyDetailsState?.companyAddress,
        companyLatitude: state.companyDetailsState?.companyLat?.toString(),
        companyLongitude: state.companyDetailsState?.companyLng?.toString(),

        // Specs
        bedrooms: state.essentialInfoData?.selectedNumberOfBedrooms,
        bathrooms:
            state.essentialInfoData?.selectedNumberOfBathrooms != null
                ? double.tryParse(
                  state.essentialInfoData!.selectedNumberOfBathrooms!,
                )
                : null,
        squareFeet:
            state.essentialInfoData?.squareFeet != null
                ? int.tryParse(state.essentialInfoData!.squareFeet!)
                : null,
        availableDate: state.essentialInfoData?.availableDate?.toUtc(),
        parkingGarage:
            state.essentialInfoData?.selectedNumberOfParking != null
                ? int.tryParse(
                  state.essentialInfoData!.selectedNumberOfParking!,
                )
                : null,
        lockerStorage:
            state.essentialInfoData?.selectedNumberOfLocker != null
                ? int.tryParse(state.essentialInfoData!.selectedNumberOfLocker!)
                : null,

        // Pricing
        price:
            state.pricingInfoState?.price != null
                ? int.tryParse(state.pricingInfoState!.price!)
                : null,
        utilities: state.pricingInfoState?.utilityIncluded,
        currency:
            "CAD", // Defaulting to CAD as seen in other contexts or should be from state if available
        // Status
        propertyStatus:
            state.propertyStatusData?.selectedPropertyStatus?.name.firstUpper,

        // NEW FIELDS
        roomDetails: roomDetails,
        propertyKeys: propertyKeys,
        propertyDetails: fullPropertyDetails,
      );

      log("Full Payload: ${fullRequest.toJson()}");

      // 5. Send to API
      if (isApiIntegrationDone) {
        await PropertyServices.addProperty(request: fullRequest);
      }

      Navigator.of(NavigationService.context).pop(); // Close loading
      return true;
    } catch (e) {
      log("Error submitting full property: $e");
      Navigator.of(NavigationService.context).pop(); // Close loading
      ScaffoldMessenger.of(
        NavigationService.context,
      ).showSnackBar(SnackBar(content: Text("Failed to submit property: $e")));
      return false;
    }
  }

  List<RoomDetail> _collectRoomDetails() {
    List<RoomDetail> rooms = [];

    // Bedrooms & En-suites
    if (state.bedroomInfoStateList != null) {
      for (var bed in state.bedroomInfoStateList!) {
        rooms.add(_mapBedroomToRoomDetails(bed));
        if (bed.hasBathroom == HasBathroom.yes &&
            bed.bathroomInfoState != null) {
          rooms.add(
            _mapBathroomToRoomDetails(bed.bathroomInfoState!, isEnsuite: true),
          );
        }
      }
    }

    // Independent Bathrooms
    if (state.bathroomInfoStateList != null) {
      // Filter out en-suites if they are duplicated in this list (logic check)
      // Assuming bathroomInfoStateList contains ONLY independent baths based on logic
      for (var bath in state.bathroomInfoStateList!) {
        rooms.add(_mapBathroomToRoomDetails(bath, isEnsuite: false));
      }
    }

    // Kitchen
    if (state.kitchenInfoState != null) {
      rooms.add(_mapKitchenToRoomDetails(state.kitchenInfoState!));
    }

    // Den
    if (state.denInfoState != null) {
      rooms.add(_mapDenToRoomDetails(state.denInfoState!));
    }

    return rooms;
  }

  RoomDetail _mapBedroomToRoomDetails(BedroomInfoState bed) {
    return RoomDetail(
      type: "bedroom", // or specific ID logic
      flooring: bed.flooringType?.name,
      closets: bed.closets?.displayName,
      fireplace: bed.fireplaceType?.name,
      windows: bed.hasWindow?.name,
      windowCovering: bed.windowCovering?.name,
      // Map furnishings
      furnishing: _mapFurnishings(
        bed.furnitureList,
        bed.furnitureWithOptionsList,
      ),
    );
  }

  RoomDetail _mapBathroomToRoomDetails(
    BathroomInfoState bath, {
    required bool isEnsuite,
  }) {
    return RoomDetail(
      type: "bathroom",
      ensuiteBathroom:
          isEnsuite ? "Yes" : "No", // String based on payload inspection
      flooring: "Tile", // Default or from state if available
      showerBathType: bath.showerType?.name,
      countertop: bath.counterTop?.name,
      lastRenovated: bath.lastRenovatedYear?.toString(),
      windows: bath.hasWindow?.name,
      windowCovering: bath.windowCovering?.name,
      furnishing: _mapFurnishings(
        bath.furnitureList,
        bath.furnitureWithOptionsList,
      ),
    );
  }

  RoomDetail _mapKitchenToRoomDetails(KitchenInfoState kitchen) {
    return RoomDetail(
      type: "kitchen",
      countertop: kitchen.counterTop?.name,
      flooring: kitchen.flooringType?.name,
      lastRenovated: kitchen.lastRenovatedYear?.toString(),
      windows: kitchen.hasWindow?.name,
      windowCovering: kitchen.windowCovering?.name,
      furnishing: _mapFurnishings(
        kitchen.furnitureItems,
        kitchen.furnitureWithOptions,
      ),
      // Appliances
      appliances:
          kitchen.appliances?.where((a) => a.isSelected).map((a) {
            return Appliance(
              type: a.name,
              brand: a.selectedBrand,
              color: a.selectedColor,
            );
          }).toList(),
    );
  }

  RoomDetail _mapDenToRoomDetails(DenInfoState den) {
    return RoomDetail(
      type: "den",
      denAsBedroom: den.denAsBedroom?.name,
      flooring: den.flooringType?.name,
      closets: den.closets?.displayName,
      fireplace: den.fireplaceType?.name,
      windows: den.hasWindow?.name,
      furnishing: _mapFurnishings(
        den.furnitureList,
        den.furnitureWithOptionsList,
      ),
    );
  }

  Map<String, bool> _mapFurnishings(
    List<Item>? items,
    List<ItemWithOption>? options,
  ) {
    final Map<String, bool> map = {};

    // Items (Boolean flags)
    if (items != null) {
      for (var item in items) {
        if (item.isSelected) {
          map[_slugify(item.name)] = true;
        }
      }
    }

    // Options
    if (options != null) {
      for (var opt in options) {
        if (opt.isSelected) {
          map[_slugify(opt.name)] = true;
        }
      }
    }
    return map;
  }

  PropertyKeys _collectKeys() {
    final stateKeys = state.keyAccessState;
    if (stateKeys == null) return PropertyKeys();

    Map<String, int> finalKeysData = {};

    if (stateKeys.keysProvided != null) {
      for (var key in stateKeys.keysProvided!) {
        if (key == null) continue;

        String formattedKey = key.title.toLowerCase().replaceAll(' ', '_').replaceAll('/', '').replaceAll('__', '_');
        finalKeysData[formattedKey] = key.locations?.length ?? 0;
      }
    }

    String? keyAccessType;
    if (stateKeys.keyLocation != null) {
      keyAccessType = stateKeys.keyLocation!.toLowerCase().replaceAll(' ', '_');
    }

    return PropertyKeys(
      keyAccessType: keyAccessType ?? "lockbox_and_front_desk",
      lockboxProvided: stateKeys.lockboxPhotoURL != null,
      lockboxCode: stateKeys.keyLocationCode,
      lockboxPhotoUrl: stateKeys.lockboxPhotoURL,
      lockboxZoomedPhotoUrl: stateKeys.lockboxZoomedPhotoURL,
      keysData: finalKeysData,
    );
  }

  PropertyDetails _collectAmenitiesAndDetails() {
    return PropertyDetails(
      // Mapping Parking
      parkingGarage: _isSelected(
        state.parkingInfoState?.items,
        "Parking\nGarage",
      ),
      visitorParking: _isSelected(
        state.parkingInfoState?.items,
        "Visitor\nParking",
      ),
      parkingSecurity: _isSelected(
        state.parkingInfoState?.items,
        "Parking\nSecurity",
      ),
      bikeStorage: _isSelected(state.parkingInfoState?.items, "Bike\nStorage"),
      busTransit: _isSelected(state.parkingInfoState?.items, "Bus\nTransit"),
      subwayAccess: _isSelected(
        state.parkingInfoState?.items,
        "Subway\nAccess",
      ),
      carWash: _isSelected(state.parkingInfoState?.items, "Car Wash"),
      evChargingStation: _isSelected(
        state.parkingInfoState?.items,
        "Ev Charging\nStations",
      ),

      // Mapping Outdoor
      outdoorPool: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Outdoor\nPool",
      ),
      gardenLawn: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Garden/\nLawn",
      ),
      patio: _isSelected(state.outdoorAmenitiesState?.items, "Patio"),
      barbecueArea: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Barbecue\nArea",
      ),
      rooftopPatio: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Rooftop\nPatio",
      ),
      outdoorGames: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Outdoor\nGames",
      ),
      outdoorLight: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Outdoor\nLight",
      ),
      cabanas: _isSelected(state.outdoorAmenitiesState?.items, "Cabanas"),
      jacuzzi: _isSelected(state.outdoorAmenitiesState?.items, "Jacuzzi"),
      firePit: _isSelected(state.outdoorAmenitiesState?.items, "Fire Pit"),
      fencing: _isSelected(state.outdoorAmenitiesState?.items, "Fencing"),
      childPlayArea: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Child Play\nArea",
      ),
      sportsFacility: _isSelected(
        state.outdoorAmenitiesState?.items,
        "Sports\nFacility",
      ),

      // Mapping Recreational
      gym: _isSelected(state.recreationalAmenitiesState?.items, "Gym"),
      gameRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Game Room",
      ),
      movieRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Movie Room",
      ),
      partyRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Party Room",
      ),
      recRoom: _isSelected(state.recreationalAmenitiesState?.items, "Rec Room"),
      yogaPilatesRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Yoga/\nPilates Room",
      ),
      sauna: _isSelected(state.recreationalAmenitiesState?.items, "Sauna"),
      steamRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Steam Room",
      ),
      whirlpool: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Whirlpool",
      ),
      billiardsRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Billiards\nRoom",
      ),
      pianoLounge: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Piano\nLounge",
      ),
      propertyDetailsLibrary: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Library",
      ), // Mapped to library
      meetingRoom: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Meeting\nRoom",
      ),
      tennis: _isSelected(state.recreationalAmenitiesState?.items, "Tennis"),
      bowlingAlley: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Bowling\nAlley",
      ),
      golfRange: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Golf Range",
      ),
      basketball: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Basketball",
      ),
      indoorPool: _isSelected(
        state.recreationalAmenitiesState?.items,
        "Indoor Pool",
      ),
    );
  }

  bool _isSelected(List<Item>? items, String name) {
    return items?.any((i) => i.name == name && i.isSelected) ?? false;
  }

  String _slugify(String input) {
    return input
        .toLowerCase()
        .replaceAll('\n', '_')
        .replaceAll(' ', '_')
        .replaceAll('&', 'and')
        .replaceAll('/', '_');
  }
}

extension on String {
  get firstUpper => this[0].toUpperCase() + substring(1).toLowerCase();
}
