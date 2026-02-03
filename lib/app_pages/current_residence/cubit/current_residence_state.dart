import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_state.dart';

class CurrentResidenceState {
  final String? aptOrUnit;
  final String? streetAddress;
  final String? city;
  final String? province;
  final String? selectedPropertyType;
  final String? selectedPropertyType2;
  final String? postalCode;
  final String? country;
  final bool? aptOrUnitIsDisabled;
  final bool? streetAddressIsDisabled;
  final bool? cityIsDisabled;
  final bool? provinceIsDisabled;
  final bool? postalCodeIsDisabled;
  final bool? countryIsDisabled;
  final ErrorMessage? aptOrUnitError;
  final ErrorMessage? streetAddressError;
  final ErrorMessage? cityError;
  final ErrorMessage? provinceError;
  final ErrorMessage? postalCodeError;
  final ErrorMessage? countryError;
  final ErrorMessage? locationError;

  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? email;

  final ErrorMessage? firstNameError;
  final ErrorMessage? lastNameError;
  final ErrorMessage? phoneNumberError;
  final ErrorMessage? emailError;
  final bool showEmailError;
  final bool showPhoneError;

  final List<String>? housingStatusList;
  final String? selectedHousingStatus;
  final List<String>? numbersList;
  final DateTime? livingSinceDate;
  final String? rentAmount;
  final String? selectedBedroomNumber;
  final String? selectedBathroomNumber;
  final bool? selectedPaymentObligation;
  final ErrorMessage? livingSinceDateError;
  final ErrorMessage? rentAmountError;
  final ErrorMessage? selectedBedroomNumberError;
  final ErrorMessage? selectedBathroomNumberError;
  final ErrorMessage? selectedPaymentObligationError;
  final bool isLoading;

  CurrentResidenceState({
    this.aptOrUnit,
    this.streetAddress,
    this.city,
    this.province,
    this.selectedPropertyType,
    this.selectedPropertyType2,
    this.postalCode,
    this.country,
    this.aptOrUnitIsDisabled = false,
    this.streetAddressIsDisabled = false,
    this.cityIsDisabled = false,
    this.provinceIsDisabled = false,
    this.postalCodeIsDisabled = false,
    this.countryIsDisabled = false,
    this.aptOrUnitError,
    this.streetAddressError,
    this.cityError,
    this.provinceError,
    this.postalCodeError,
    this.countryError,
    this.locationError,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.email,
    this.firstNameError,
    this.lastNameError,
    this.phoneNumberError,
    this.emailError,
    this.showEmailError = false,
    this.showPhoneError = false,
    this.housingStatusList,
    this.selectedHousingStatus,
    this.numbersList,
    this.livingSinceDate,
    this.rentAmount,
    this.selectedBedroomNumber,
    this.selectedBathroomNumber,
    this.selectedPaymentObligation,
    this.livingSinceDateError,
    this.rentAmountError,
    this.selectedBedroomNumberError,
    this.selectedBathroomNumberError,
    this.selectedPaymentObligationError,
    this.isLoading = false,
  });

  CurrentResidenceState copyWith({
    String? aptOrUnit,
    String? streetAddress,
    String? city,
    String? province,
    String? selectedPropertyType,
    String? selectedPropertyType2,
    String? postalCode,
    String? country,
    ErrorMessage? aptOrUnitError,
    ErrorMessage? streetAddressError,
    ErrorMessage? cityError,
    ErrorMessage? provinceError,
    ErrorMessage? postalCodeError,
    ErrorMessage? countryError,
    ErrorMessage? locationError,
    bool? aptOrUnitIsDisabled,
    bool? streetAddressIsDisabled,
    bool? cityIsDisabled,
    bool? provinceIsDisabled,
    bool? postalCodeIsDisabled,
    bool? countryIsDisabled,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    ErrorMessage? firstNameError,
    ErrorMessage? lastNameError,
    ErrorMessage? phoneNumberError,
    ErrorMessage? emailError,
    bool? showEmailError,
    bool? showPhoneError,
    List<String>? housingStatusList,
    String? selectedHousingStatus,
    List<String>? numbersList,
    NullableValue<DateTime>? livingSinceDate,
    String? rentAmount,
    String? selectedBedroomNumber,
    String? selectedBathroomNumber,
    bool? selectedPaymentObligation,
    ErrorMessage? livingSinceDateError,
    ErrorMessage? rentAmountError,
    ErrorMessage? selectedBedroomNumberError,
    ErrorMessage? selectedBathroomNumberError,
    ErrorMessage? selectedPaymentObligationError,
    bool? isLoading,
  }) {
    return CurrentResidenceState(
      aptOrUnit: aptOrUnit ?? this.aptOrUnit,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      selectedPropertyType: selectedPropertyType ?? this.selectedPropertyType,
      selectedPropertyType2:
          selectedPropertyType2 ?? this.selectedPropertyType2,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      aptOrUnitError: aptOrUnitError,
      streetAddressError: streetAddressError,
      cityError: cityError,
      provinceError: provinceError,
      postalCodeError: postalCodeError,
      countryError: countryError,
      locationError: locationError,
      aptOrUnitIsDisabled: aptOrUnitIsDisabled ?? this.aptOrUnitIsDisabled,
      streetAddressIsDisabled:
          streetAddressIsDisabled ?? this.streetAddressIsDisabled,
      cityIsDisabled: cityIsDisabled ?? this.cityIsDisabled,
      provinceIsDisabled: provinceIsDisabled ?? this.provinceIsDisabled,
      postalCodeIsDisabled: postalCodeIsDisabled ?? this.postalCodeIsDisabled,
      countryIsDisabled: countryIsDisabled ?? this.countryIsDisabled,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      firstNameError: firstNameError,
      lastNameError: lastNameError,
      phoneNumberError: phoneNumberError,
      emailError: emailError,
      showEmailError: showEmailError ?? this.showEmailError,
      showPhoneError: showPhoneError ?? this.showPhoneError,
      housingStatusList: housingStatusList ?? this.housingStatusList,
      selectedHousingStatus:
          selectedHousingStatus ?? this.selectedHousingStatus,
      numbersList: numbersList ?? this.numbersList,
      rentAmount: rentAmount ?? this.rentAmount,
      livingSinceDate:
          livingSinceDate != null
              ? livingSinceDate.value
              : this.livingSinceDate,
      selectedBedroomNumber:
          selectedBedroomNumber ?? this.selectedBedroomNumber,
      selectedBathroomNumber:
          selectedBathroomNumber ?? this.selectedBathroomNumber,
      selectedPaymentObligation:
          selectedPaymentObligation ?? this.selectedPaymentObligation,
      livingSinceDateError: livingSinceDateError,
      rentAmountError: rentAmountError,
      selectedBedroomNumberError: selectedBedroomNumberError,
      selectedBathroomNumberError: selectedBathroomNumberError,
      selectedPaymentObligationError: selectedPaymentObligationError,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
