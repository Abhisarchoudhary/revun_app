import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_state.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/models/account_details/current_residence_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/constants.dart' as constants;
import 'package:revun/utils/navigation.dart';

import '../../account_details/cubit/account_details_cubit.dart';

/// Every route that belongs to the current-residence create/edit flow. After a
/// save, the flow is unwound back to its launcher (Account Details) and the
/// summary is shown on top — so back from the summary returns to My Details.
const Set<String> kResidenceFlowRoutes = {
  AppRoutes.propertyStepOne,
  AppRoutes.propertyStepTwo,
  AppRoutes.addLocationView,
  AppRoutes.currentResidenceView1,
  AppRoutes.currentResidenceView2,
  AppRoutes.currentResidenceView3,
  AppRoutes.currentResidenceSummary,
};

class CurrentResidenceCubit extends Cubit<CurrentResidenceState> {
  CurrentResidenceCubit() : super(CurrentResidenceState());

  /// True while a blank "Add Residence" flow is in progress. The flow screens
  /// read this to SKIP their defensive prefill-from-saved-residence, so adding
  /// a new residence starts genuinely empty even when one is already saved.
  /// Any real data load (autoFillCurrentResidence) clears it.
  bool startFreshAdd = false;

  /// Id of the residence being edited. Non-null → the save goes out as a PUT
  /// (update that record); null → POST (create a new residence).
  String? editingResidenceId;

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

      print('addressParts.length----: ${addressParts}');

      if (addressParts.length >= 3) {
        // Handle "Province Postal Code" format or just "Province"
        final provinceAndPostal = addressParts[2];
        final parts = provinceAndPostal.split(' ');
        print('parts----: $parts');

        // Check if this part contains a postal code
        bool hasPostalCode = false;
        String? extractedPostalCode;
        String? extractedProvince;

        if (parts.length >= 2) {
          // Check if last part is a postal code
          final lastPart = parts.last;
          if (RegExp(r'[A-Za-z]\d[A-Za-z]\s?\d[A-Za-z]\d').hasMatch(lastPart) ||
              RegExp(r'\d{5}(-\d{4})?').hasMatch(lastPart)) {
            extractedPostalCode = lastPart;
            extractedProvince = parts.take(parts.length - 1).join(' ');
            hasPostalCode = true;
          }
        }

        // If no postal code found, check if it's a 2-letter state code (like "IL", "CA", etc.)
        if (!hasPostalCode) {
          if (provinceAndPostal.length == 2 &&
              RegExp(r'^[A-Z]{2}$').hasMatch(provinceAndPostal)) {
            // It's a state code
            province = provinceAndPostal;
          } else {
            // Might be province with postal code, or just province
            province = provinceAndPostal;
          }
        } else {
          province = extractedProvince;
          postalCode = extractedPostalCode;
        }
      }

      // Country is always the last part of the address
      if (addressParts.length >= 2) {
        country = addressParts.last;
      }
    }

    emit(
      state.copyWith(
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
      ),
    );

    print('=== State updated after Google Places selection ===');
    print('New state cityIsDisabled: ${state.cityIsDisabled}');
    print('New state city: ${state.city}');
  }

  void updateSelectedPropertyType(String type) {
    emit(state.copyWith(selectedPropertyType: type));
  }

  void updateSelectedPropertyType2(String type) {
    emit(state.copyWith(selectedPropertyType2: type));
  }

  void init() {
    editingResidenceId = null;
    emit(CurrentResidenceState());
  }

  /// Start a blank "Add Residence" flow: wipe any leftover state and flag the
  /// flow so its screens don't re-prefill from the existing saved residence.
  void startNewResidence() {
    startFreshAdd = true;
    editingResidenceId = null;
    emit(CurrentResidenceState());
  }

  /// Start editing [residence]: wipe any stale state first, then load only this
  /// residence's data so the flow opens clean (no leftovers from a prior edit).
  /// Records the id so the final save is a PUT (update) on that record.
  void startEditResidence(CurrentResidence residence) {
    startFreshAdd = false;
    emit(CurrentResidenceState());
    autoFillCurrentResidence(residence);
    editingResidenceId = residence.id;
  }

  void init3() {
    emit(
      state.copyWith(
        housingStatusList: [
          'Rented',
          'Owned – With Mortgage',
          'Owned – Mortgage-free',
          'Living with Family/ friends',
          'Shelter',
        ],
        numbersList: ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'],
        // Preserve existing values instead of resetting to null
        livingSinceDate:
            state.livingSinceDate != null
                ? NullableValue(state.livingSinceDate!)
                : null,
        selectedBedroomNumber: state.selectedBedroomNumber,
        selectedBathroomNumber: state.selectedBathroomNumber,
        rentAmount: state.rentAmount,
        selectedHousingStatus: state.selectedHousingStatus,
        selectedPaymentObligation: state.selectedPaymentObligation,
      ),
    );
  }

  /// Force auto-fill from API data
  void forceAutoFill() {
    print('=== Force Auto-fill Called ===');
    // This will be called from the UI to trigger auto-fill
    // The actual auto-fill logic is in autoFillCurrentResidence method
  }

  void initHousingStatus() {
    emit(
      state.copyWith(
        // Don't reset selectedHousingStatus - preserve the selected value
        housingStatusList: [
          'Rented',
          'Owned – With Mortgage',
          'Owned – Mortgage-free',
          'Living with Family/ friends',
          'Shelter',
        ],
        // Only reset other housing-related fields if they haven't been set
        rentAmount: state.rentAmount,
        selectedBedroomNumber: state.selectedBedroomNumber,
        selectedBathroomNumber: state.selectedBathroomNumber,
        selectedPaymentObligation: state.selectedPaymentObligation,
        livingSinceDate:
            state.livingSinceDate != null
                ? NullableValue(state.livingSinceDate!)
                : null,
      ),
    );
  }

  /// The canonical housing status values used by the dropdown items and the
  /// `isForm3Valid` / widget switch statements. Keep this in sync with the
  /// `housingStatusList` set in [init3] / [initHousingStatus].
  static const List<String> housingStatusOptions = [
    'Rented',
    'Owned – With Mortgage',
    'Owned – Mortgage-free',
    'Living with Family/ friends',
    'Shelter',
  ];

  /// Maps a housing status coming from the API back to one of the canonical
  /// [housingStatusOptions]. The backend may return the value with different
  /// casing (e.g. "rented"), which would otherwise not match any dropdown item
  /// and crash `DropdownButtonFormField2`. Returns null for unknown values so
  /// the dropdown falls back to its hint instead of asserting.
  String? _normalizeHousingStatus(String? apiStatus) {
    if (apiStatus == null || apiStatus.trim().isEmpty) return null;
    final normalized = apiStatus.trim();
    for (final option in housingStatusOptions) {
      if (option.toLowerCase() == normalized.toLowerCase()) return option;
    }
    return null;
  }

  /// Auto-fill current residence data from API response
  /// Only fills fields when current state values are null or empty
  void autoFillCurrentResidence(CurrentResidence? currentResidence) {
    if (currentResidence == null) return;
    // Loading real data → no longer a blank "add" flow.
    startFreshAdd = false;

    print('=== Auto-fill Current Residence Debug ===');
    print('API rentAmount: ${currentResidence.rentAmount}');
    print('API rentAmount type: ${currentResidence.rentAmount.runtimeType}');
    print('API rentAmount is null: ${currentResidence.rentAmount == null}');
    print('API rentAmount is 0: ${currentResidence.rentAmount == 0}');
    print('API rentAmount is 0.0: ${currentResidence.rentAmount == 0.0}');
    print(
      'API rentAmount toString: ${currentResidence.rentAmount?.toString()}',
    );

    // Convert livingSince string to DateTime if available and state is null
    DateTime? livingSinceDate;
    if ((state.livingSinceDate == null) &&
        (currentResidence.livingSince?.isNotEmpty == true)) {
      try {
        livingSinceDate = DateTime.parse(currentResidence.livingSince!);
      } catch (e) {
        print('Error parsing livingSince date: $e');
      }
    }

    // Convert bedroom and bathroom to strings for dropdown
    String? selectedBedroomNumber;
    String? selectedBathroomNumber;
    if (currentResidence.bedroom != null) {
      selectedBedroomNumber = currentResidence.bedroom!.toString();
    }
    if (currentResidence.bathroom != null) {
      selectedBathroomNumber = currentResidence.bathroom!.toString();
    }

    // Convert num amounts to strings safely
    String? rentAmountStr;
    bool? paymentObligation;

    if (currentResidence.rentAmount != null) {
      // Convert to double to check if it's greater than 0
      double? rentAmountDouble = currentResidence.rentAmount!.toDouble();
      print('Rent amount as double: $rentAmountDouble');
      if (rentAmountDouble > 0) {
        rentAmountStr = currentResidence.rentAmount.toString();
        print('Rent amount processed: $rentAmountStr');
      } else {
        print('Rent amount is 0 or negative, not auto-filling');
      }
    } else {
      print('Rent amount API data is null, not auto-filling');
    }

    if (currentResidence.paymentObligation != null) {
      paymentObligation = currentResidence.paymentObligation;
    }

    emit(
      state.copyWith(
        // Always auto-fill if API has data
        streetAddress:
            currentResidence.addressLine1?.isNotEmpty == true
                ? currentResidence.addressLine1
                : state.streetAddress,
        aptOrUnit:
            currentResidence.addressLine2?.isNotEmpty == true
                ? currentResidence.addressLine2
                : state.aptOrUnit,
        city:
            currentResidence.city?.isNotEmpty == true
                ? currentResidence.city
                : state.city,
        province:
            currentResidence.province?.isNotEmpty == true
                ? currentResidence.province
                : state.province,
        postalCode:
            currentResidence.postalCode?.isNotEmpty == true
                ? currentResidence.postalCode
                : state.postalCode,
        country:
            currentResidence.country?.isNotEmpty == true
                ? currentResidence.country
                : state.country,
        selectedHousingStatus: () {
          print('=== Housing Status Auto-fill Logic ===');
          print(
            'Current state selectedHousingStatus: "${state.selectedHousingStatus ?? "null"}"',
          );
          print(
            'API housingStatus: "${currentResidence.housingStatus ?? "null"}"',
          );

          // Always use API data if available, otherwise use current state.
          // Normalize so the value matches a dropdown item (the backend may
          // return different casing, e.g. "rented" vs "Rented").
          final normalizedStatus = _normalizeHousingStatus(
            currentResidence.housingStatus,
          );
          if (normalizedStatus != null) {
            print('Using API housing status: "$normalizedStatus"');
            return normalizedStatus;
          } else {
            print(
              'No (valid) API housing status, using current state: "${state.selectedHousingStatus ?? "null"}"',
            );
            return state.selectedHousingStatus;
          }
        }(),
        livingSinceDate:
            livingSinceDate != null ? NullableValue(livingSinceDate) : null,
        firstName:
            currentResidence.landlordFirstName?.isNotEmpty == true
                ? currentResidence.landlordFirstName
                : state.firstName,
        lastName:
            currentResidence.landlordLastName?.isNotEmpty == true
                ? currentResidence.landlordLastName
                : state.lastName,
        phoneNumber:
            currentResidence.landlordPhoneNumber?.isNotEmpty == true
                ? currentResidence.landlordPhoneNumber
                : state.phoneNumber,
        email:
            currentResidence.landlordEmail?.isNotEmpty == true
                ? currentResidence.landlordEmail
                : state.email,
        rentAmount: () {
          String? finalRentAmount =
              rentAmountStr != null
                  ? rentAmountStr
                  : (state.rentAmount == "empty" ? null : state.rentAmount);
          print('Final rentAmount being set: "$finalRentAmount"');
          return finalRentAmount;
        }(),
        selectedPaymentObligation: paymentObligation,
        selectedBedroomNumber: selectedBedroomNumber,
        selectedBathroomNumber: selectedBathroomNumber,
        // Restore the two property-type selections (page 1 & page 2). These are
        // chosen on earlier pages, so an in-flight user selection must win over
        // the saved API value — otherwise this autofill (which also runs on the
        // address/detail pages) would revert the user's change before it saves.
        selectedPropertyType:
            state.selectedPropertyType?.isNotEmpty == true
                ? state.selectedPropertyType
                : currentResidence.propertyType,
        selectedPropertyType2:
            state.selectedPropertyType2?.isNotEmpty == true
                ? state.selectedPropertyType2
                : currentResidence.houseType,
      ),
    );
  }

  void onAptOrUnitChanged(String value) {
    emit(state.copyWith(aptOrUnit: value));
  }

  void onStreetAddressChanged(String value) {
    emit(state.copyWith(streetAddress: value));
  }

  void onCityChanged(String value) {
    emit(state.copyWith(city: value));
  }

  void onProvinceChanged(String value) {
    emit(state.copyWith(province: value));
  }

  void onPostalCodeChanged(String value) {
    emit(state.copyWith(postalCode: value));
  }

  void onCountryChanged(String value) {
    emit(state.copyWith(country: value));
  }

  void onEmailChanged(String value) {
    // Validate email and set showEmailError flag like References page
    final trimmedEmail = value.trim();
    final isValid =
        trimmedEmail.isNotEmpty ? isValidEmail(trimmedEmail) : false;

    emit(
      state.copyWith(
        email: trimmedEmail.isEmpty ? null : trimmedEmail,
        showEmailError: trimmedEmail.isNotEmpty && !isValid,
      ),
    );
  }

  void onPhoneChanged({
    required String countryCode,
    required String phone,
    String? showError,
  }) {
    // Validate phone and set showPhoneError flag like References page
    final trimmedPhone = phone.trim();
    final isValid =
        trimmedPhone.isNotEmpty
            ? constants.isValidPhoneNumber(trimmedPhone)
            : false;

    emit(
      state.copyWith(
        phoneNumber: trimmedPhone.isEmpty ? null : trimmedPhone,
        showPhoneError: trimmedPhone.isNotEmpty && !isValid,
      ),
    );
  }

  void onFirstNameChanged(String value) {
    emit(state.copyWith(firstName: value));
  }

  void onLastNameChanged(String value) {
    emit(state.copyWith(lastName: value));
  }

  void onNextButton1Pressed(BuildContext context) {
    // Set loading state to true
    emit(state.copyWith(isLoading: true));

    // First save the current residence data via API with empty housing status
    // Pass empty string if no housing status is selected yet
    _saveCurrentResidence(
      context: context,
      housingStatus:
          state.selectedHousingStatus?.isNotEmpty == true
              ? state.selectedHousingStatus
              : "",
    ).then((_) {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));

      // Navigate directly to view 3 (housing details) after API call
      NavigationService.navigateTo(AppRoutes.currentResidenceView3);
    });
  }

  void validateForm1(TextEditingController locationController) {
    ErrorMessage? aptOrUnitError;
    ErrorMessage? streetAddressError;
    ErrorMessage? cityError;
    ErrorMessage? provinceError;
    ErrorMessage? postalCodeError;
    ErrorMessage? countryError;
    ErrorMessage? locationError;

    // Apt/Unit is required for Condominium and Apartment
    final isAptOrUnitRequired =
        state.selectedPropertyType == "Condominium" ||
        state.selectedPropertyType == "Apartment";

    if (isAptOrUnitRequired &&
        (state.aptOrUnit == null || state.aptOrUnit!.isEmpty)) {
      aptOrUnitError = ErrorMessage(true, 'Apt/Unit number is required');
    } else {
      aptOrUnitError = null;
    }

    if (state.streetAddress == null || state.streetAddress!.isEmpty) {
      streetAddressError = ErrorMessage(true, 'Street address is required');
    } else {
      streetAddressError = null;
    }

    if (state.city == null || state.city!.isEmpty) {
      cityError = ErrorMessage(true, 'City is required');
    } else {
      cityError = null;
    }

    if (state.province == null || state.province!.isEmpty) {
      provinceError = ErrorMessage(true, 'Province is required');
    } else {
      provinceError = null;
    }

    if (state.postalCode == null || state.postalCode!.isEmpty) {
      postalCodeError = ErrorMessage(true, 'Postal code is required');
    } else {
      postalCodeError = null;
    }

    if (state.country == null || state.country!.isEmpty) {
      countryError = ErrorMessage(true, 'Country is required');
    } else {
      countryError = null;
    }

    if (locationController.text.isEmpty) {
      locationError = ErrorMessage(true, 'Location is required');
    } else {
      locationError = null;
    }

    emit(
      state.copyWith(
        aptOrUnitError: aptOrUnitError,
        streetAddressError: streetAddressError,
        cityError: cityError,
        provinceError: provinceError,
        postalCodeError: postalCodeError,
        countryError: countryError,
        locationError: locationError,
      ),
    );
  }

  bool get isForm1Valid {
    // Apt/Unit is required for Condominium and Apartment
    final isAptOrUnitRequired =
        state.selectedPropertyType == "Condominium" ||
        state.selectedPropertyType == "Apartment";

    final aptOrUnitValid =
        isAptOrUnitRequired
            ? (state.aptOrUnit != null && state.aptOrUnit!.isNotEmpty)
            : true; // Optional for other property types

    return state.streetAddress != null &&
        state.streetAddress!.isNotEmpty &&
        state.city != null &&
        state.city!.isNotEmpty &&
        state.province != null &&
        state.province!.isNotEmpty &&
        state.postalCode != null &&
        state.postalCode!.isNotEmpty &&
        state.country != null &&
        state.country!.isNotEmpty &&
        aptOrUnitValid;
  }

  void onNextButton2Pressed(BuildContext context) {
    print("----2");
    // Set loading state to true
    emit(state.copyWith(isLoading: true));

    // First save the current residence data via API with selected housing status
    _saveCurrentResidence(
      context: context,
      housingStatus: state.selectedHousingStatus,
    ).then((_) {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));
      // Unwind the whole flow back to My Details and show the summary on top,
      // regardless of how many steps were pushed (create vs edit).
      NavigationService.navigateToReplacingFlow(
        AppRoutes.currentResidenceSummary,
        flowRoutes: kResidenceFlowRoutes,
      );
    });
  }

  void onNextButton4Pressed(BuildContext context) {
    print("----2");
    // Set loading state to true
    emit(state.copyWith(isLoading: true));

    // First save the current residence data via API with selected housing status
    _saveCurrentResidence(
      context: context,
      housingStatus: state.selectedHousingStatus,
    ).then((_) {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));
      // Unwind the whole flow back to My Details and show the summary on top,
      // regardless of how many steps were pushed (create vs edit).
      NavigationService.navigateToReplacingFlow(
        AppRoutes.currentResidenceSummary,
        flowRoutes: kResidenceFlowRoutes,
      );
    });
  }

  void selectHousingStatus(String? value) {
    print('=== selectHousingStatus called ===');
    print('Value: "$value"');
    print(
      'Current selectedHousingStatus: "${state.selectedHousingStatus ?? "null"}"',
    );

    if (value != null) {
      emit(
        state.copyWith(
          selectedHousingStatus: value,
          // Only reset fields that are specific to housing status selection
          // Don't reset rentAmount, bedroom, bathroom, etc. as they might be valid for the new selection
        ),
      );

      print('=== After emit ===');
      print(
        'New selectedHousingStatus: "${state.selectedHousingStatus ?? "null"}"',
      );
      print('New state rentAmount: "${state.rentAmount ?? "null"}"');
      print('New state rentAmount is null: ${state.rentAmount == null}');
      print('New state rentAmount is empty: ${state.rentAmount == ""}');
    } else {
      print('Value is null, not updating state');
    }
  }

  void onRentAmountChanged(String value) {
    print('=== onRentAmountChanged called ===');
    print('Input value: "$value"');
    print('Value is empty: ${value.isEmpty}');
    print('Will set rentAmount to: ${value.isEmpty ? "null" : value}');

    emit(state.copyWith(rentAmount: value));

    print('=== After emit ===');
    print('New state rentAmount: "${state.rentAmount ?? "null"}"');
  }

  void setNumberOfBedrooms(String? value) {
    if (value != null) {
      emit(state.copyWith(selectedBedroomNumber: value.isEmpty ? null : value));
    }
  }

  void setNumberOfBathrooms(String? value) {
    if (value != null) {
      emit(
        state.copyWith(selectedBathroomNumber: value.isEmpty ? null : value),
      );
    }
  }

  void selectLivingSinceDate(BuildContext context) {
    constants
        .showCustomDatePicker(
          context: context,
          initialDate: state.livingSinceDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        )
        .then((selectedDate) {
          if (selectedDate != null) {
            emit(state.copyWith(livingSinceDate: NullableValue(selectedDate)));
          }
        });
  }

  void onNextButton3Pressed(BuildContext context) {
    print("----3");
    // Set loading state to true
    emit(state.copyWith(isLoading: true));

    // First save the current residence data via API with selected housing status
    _saveCurrentResidence(
      context: context,
      housingStatus: state.selectedHousingStatus,
    ).then((_) {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));
      // Navigator.of(context).pop();
      // Navigator.of(context).pop();
      // Navigator.of(context).pop();
      // Navigate to next step after API call
      NavigationService.navigateTo(AppRoutes.currentResidenceView2);
    });
  }

  bool get isForm3Valid {
    switch (state.selectedHousingStatus) {
      case 'Rented':
        return state.livingSinceDate != null &&
            state.rentAmount != null &&
            state.rentAmount!.isNotEmpty &&
            state.selectedBedroomNumber != null &&
            state.selectedBathroomNumber != null;
      case 'Owned – With Mortgage':
        return state.livingSinceDate != null &&
            state.rentAmount != null &&
            state.rentAmount!.isNotEmpty &&
            state.selectedPaymentObligation != null;
      case 'Owned – Mortgage-free':
        return state.livingSinceDate != null;
      case 'Living with Family/ friends':
        return state.livingSinceDate != null &&
            state.rentAmount != null &&
            state.rentAmount!.isNotEmpty;
      case 'Shelter':
        return state.livingSinceDate != null;
      default:
        return false;
    }
  }

  void selectPaymentObligation(String? value) {
    if (value != null) {
      print("----${value}");
      bool data = value == "Yes" ? true : false;
      emit(state.copyWith(selectedPaymentObligation: data));
    }
  }

  void validateForm3() {
    ErrorMessage? livingSinceDateError;
    ErrorMessage? rentAmountError;
    ErrorMessage? selectedBedroomNumberError;
    ErrorMessage? selectedBathroomNumberError;
    ErrorMessage? selectedPaymentObligationError;

    if (state.livingSinceDate == null) {
      livingSinceDateError = ErrorMessage(
        true,
        'Living since date is required',
      );
    } else {
      livingSinceDateError = null;
    }
    if (state.rentAmount == null || state.rentAmount!.isEmpty) {
      rentAmountError = ErrorMessage(true, 'Rent amount is required');
    } else {
      rentAmountError = null;
    }
    if (state.selectedBedroomNumber == null) {
      selectedBedroomNumberError = ErrorMessage(
        true,
        'Number of bedrooms is required',
      );
    } else {
      selectedBedroomNumberError = null;
    }
    if (state.selectedBathroomNumber == null) {
      selectedBathroomNumberError = ErrorMessage(
        true,
        'Number of bathrooms is required',
      );
    } else {
      selectedBathroomNumberError = null;
    }
    if (state.selectedPaymentObligation == null) {
      selectedPaymentObligationError = ErrorMessage(
        true,
        'Payment obligation is required',
      );
    } else {
      selectedPaymentObligationError = null;
    }

    emit(
      state.copyWith(
        livingSinceDateError: livingSinceDateError,
        rentAmountError: rentAmountError,
        selectedBedroomNumberError: selectedBedroomNumberError,
        selectedBathroomNumberError: selectedBathroomNumberError,
        selectedPaymentObligationError: selectedPaymentObligationError,
      ),
    );
  }

  void validateForm2() {
    ErrorMessage? firstNameError;
    ErrorMessage? lastNameError;
    ErrorMessage? phoneNumberError;
    ErrorMessage? emailError;

    final hasEmail = state.email != null && state.email!.isNotEmpty;
    final hasPhone = state.phoneNumber != null && state.phoneNumber!.isNotEmpty;

    // First name is mandatory.
    if (state.firstName == null || state.firstName!.isEmpty) {
      firstNameError = ErrorMessage(true, 'First name is required');
    } else {
      firstNameError = null;
    }

    // Last name is optional.
    lastNameError = null;

    // At least one of email / phone is required (not both). Validate whichever
    // contact the user provided.
    if (!hasEmail && !hasPhone) {
      emailError = ErrorMessage(true, 'Enter an email or phone number');
      phoneNumberError = ErrorMessage(true, 'Enter an email or phone number');
    } else {
      if (hasEmail && !isValidEmail(state.email!)) {
        emailError = ErrorMessage(true, 'Email is invalid');
      } else {
        emailError = null;
      }
      phoneNumberError = null;
    }

    emit(
      state.copyWith(
        firstNameError: firstNameError,
        lastNameError: lastNameError,
        phoneNumberError: phoneNumberError,
        emailError: emailError,
      ),
    );
  }

  bool get isForm2Valid {
    final hasFirstName = state.firstName != null && state.firstName!.isNotEmpty;
    final hasEmail = state.email != null && state.email!.isNotEmpty;
    final hasPhone = state.phoneNumber != null && state.phoneNumber!.isNotEmpty;
    // First name is mandatory; at least one of email/phone is mandatory (not
    // both). Last name is optional. Any provided contact must be valid.
    return hasFirstName &&
        (hasEmail || hasPhone) &&
        (!hasEmail || !state.showEmailError) &&
        (!hasPhone || !state.showPhoneError);
  }

  // Add show/clear error methods like References page
  void showEmailError() {
    emit(state.copyWith(showEmailError: true));
  }

  void clearEmailError() {
    emit(state.copyWith(showEmailError: false));
  }

  void showPhoneError() {
    emit(state.copyWith(showPhoneError: true));
  }

  void clearPhoneError() {
    emit(state.copyWith(showPhoneError: false));
  }

  /// Save current residence data via API
  Future<void> _saveCurrentResidence({
    required BuildContext context,
    String? housingStatus,
  }) async {
    try {
      // Create the data object with all current residence values. When editing,
      // include the id so the save goes out as a PUT (update) on that record.
      final data = CurrentResidenceData(
        id: editingResidenceId,
        addressLine1: state.streetAddress,
        addressLine2: state.aptOrUnit,
        city: state.city,
        province: state.province,
        postalCode: state.postalCode,
        country: state.country,
        housingStatus:
            (housingStatus?.isNotEmpty == true)
                ? housingStatus
                : (state.selectedHousingStatus?.isNotEmpty == true)
                ? state.selectedHousingStatus
                : "",
        livingSince: state.livingSinceDate?.toIso8601String().split('T')[0],
        // Convert DateTime to YYYY-MM-DD string
        landlordFirstName: state.firstName,
        landlordLastName: state.lastName,
        landlordPhoneNumber: state.phoneNumber,
        landlordEmail: state.email,
        rentAmount: () {
          if (state.rentAmount != null && state.rentAmount!.isNotEmpty) {
            // Remove dollar sign and any non-numeric characters except decimal point
            String cleanAmount = state.rentAmount!.replaceAll(
              RegExp(r'[^\d.]'),
              '',
            );
            double? parsedAmount = double.tryParse(cleanAmount);
            print('=== Rent Amount Save Debug ===');
            print('Original state.rentAmount: "${state.rentAmount}"');
            print('Cleaned amount: "$cleanAmount"');
            print('Parsed amount: $parsedAmount');
            return parsedAmount;
          }
          return null;
        }(),
        mortgageAmount: null,
        // Not available in current state
        paymentObligation: () {
          print("start----${state.selectedPaymentObligation}");
          if (state.selectedPaymentObligation != null) {
            // Remove dollar sign and any non-numeric characters except decimal point
            bool? paymentObligation = state.selectedPaymentObligation;
            print('=== Payment Obligation Save Debug ===');
            print(
              'Original selectedPaymentObligation: "${state.selectedPaymentObligation}"',
            );

            return paymentObligation;
          } else {
            return null;
          }
        }(),
        bedroom:
            state.selectedBedroomNumber != null
                ? int.tryParse(state.selectedBedroomNumber!)
                : null,
        bathroom:
            state.selectedBathroomNumber != null
                ? int.tryParse(state.selectedBathroomNumber!)
                : null,
        // Page 1 selection (Room/Condominium/Apartment/Detached…) and the
        // page 2 selection (Full House/Above Ground/Basement…).
        propertyType: state.selectedPropertyType,
        houseType: state.selectedPropertyType2,
      );

      // Create the main model with type and data
      final model = CurrentResidenceModel(
        type: "CURRENT_RESIDENCE",
        data: [data],
      );

      print('Saving current residence: ${model.toJson()}');

      // Call the API service: PUT to update the edited record, POST to create.
      final response =
          editingResidenceId != null
              ? await AccountDetailsService.updateCurrentResidence(model)
              : await AccountDetailsService.saveCurrentResidence(model);

      if (response != null) {
        // Refresh the account data and wait for it to complete
        await _refreshAccountData(context);
        print('Current residence saved successfully: $response');
      } else {
        print('Failed to save current residence');
      }
    } catch (e) {
      print('Error saving current residence: $e');
    }
  }

  /// Refresh account data and auto-fill the current state
  Future<void> _refreshAccountData(BuildContext context) async {
    try {
      print('=== Starting account data refresh ===');

      final accountDetailsCubit = context.read<AccountDetailsCubit>();

      // Fetch the latest account information from the API
      await accountDetailsCubit.fetchAccountInformation();

      // Small delay to ensure state is updated
      await Future.delayed(Duration(milliseconds: 100));

      // Get the updated current residence data
      final currentResidence = accountDetailsCubit.getCurrentResidence();

      if (currentResidence != null) {
        print('=== Refreshing state with latest data ===');
        print('Updated Housing Status: ${currentResidence.housingStatus}');
        print('Updated Rent Amount: ${currentResidence.rentAmount}');
        print('Updated Bedroom: ${currentResidence.bedroom}');
        print('Updated Bathroom: ${currentResidence.bathroom}');

        // Auto-fill with the refreshed data
        autoFillCurrentResidence(currentResidence);

        print('=== State refresh completed ===');
      } else {
        print('No current residence data available after refresh');
      }
    } catch (e) {
      print('Error refreshing account data: $e');
    }
  }

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
    return emailRegex.hasMatch(email);
  }
}
