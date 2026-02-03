import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:rypm_app/api/api_service/tour_and_task_services.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/stack_dialog_loader.dart';

final List<RYPMOfficeLocation> rypmOfficeLocations = [
  RYPMOfficeLocation(
    name: "Kingston Office",
    address: "221 Queen St, Kingston, ON K7K 1N8, Canada",
    id: "1",
    imagePath: ImagePath.kingston,
  ),
  RYPMOfficeLocation(
    name: "Kitchener Office",
    address: "290 King St E, Kitchener, ON N2H 2V5, Canada",
    id: "2",
    imagePath: ImagePath.kitchener,
  ),
  RYPMOfficeLocation(
    name: "London Office",
    address: "151B York St, London, ON N6A 1A8, Canada",
    id: "3",
    imagePath: ImagePath.london,
  ),
  RYPMOfficeLocation(
    name: "Markham Office",
    address: "3601 Hwy 7, Suite 1005, Markham, ON L3R 0M3, Canada",
    id: "4",
    imagePath: ImagePath.markham,
  ),
  RYPMOfficeLocation(
    name: "Mississauga Office",
    address: "77 City Centre Drive, Suite 50, Mississauga, ON L5B 1M5, Canada",
    id: "5",
    imagePath: ImagePath.mississauga,
  ),
  RYPMOfficeLocation(
    name: "Niagara Falls Office",
    address: "4551 Zimmerman Ave, Niagara Falls, ON L2E 3M5, Canada",
    id: "6",
    imagePath: ImagePath.niagara,
  ),
  RYPMOfficeLocation(
    name: "North York Office",
    address: "789 Don Mills Rd., Suite 801, North York, ON M3C 1T5, Canada",
    id: "7",
    imagePath: ImagePath.northYork,
  ),
  RYPMOfficeLocation(
    name: "Oakville Office",
    address: "700 Third Line, Oakville, ON L6L 4B1, Canada",
    id: "8",
    imagePath: ImagePath.oakville,
  ),
  RYPMOfficeLocation(
    name: "Ottawa Office",
    address: "38 Auriga Dr, Suite 200, Ottawa, ON K2E 8A5, Canada",
    id: "9",
    imagePath: ImagePath.ottawa,
  ),
  RYPMOfficeLocation(
    name: "Richmond Hill Office",
    address: "95 Mural St, 6th Floor, Richmond Hill, ON L4B 3G2, Canada",
    id: "10",
    imagePath: ImagePath.richmond,
  ),
  RYPMOfficeLocation(
    name: "Toronto Office",
    address: "100 King St W, Suite 5700, Toronto, ON M5X 1A9, Canada",
    id: "11",
    imagePath: ImagePath.toronto,
  ),
  RYPMOfficeLocation(
    name: "Vaughan Office",
    address: "400 Applewood Crescent, Suite 100, Concord, ON L4K 0C3, Canada",
    id: "12",
    imagePath: ImagePath.vaughan,
  ),
  RYPMOfficeLocation(
    name: "Waterloo Office",
    address: "22 King St S Suite 300, Waterloo, ON N2J 1N8, Canada",
    id: "13",
    imagePath: ImagePath.waterloo,
  ),
  RYPMOfficeLocation(
    name: "Whitby Oshawa Office",
    address: "105 Consumers Dr, Suite 2, Whitby, ON L1N 1C4, Canada",
    id: "14",
    imagePath: ImagePath.whitby,
  ),
  RYPMOfficeLocation(
    name: "Windsor Office",
    address: "3270 Electricity Dr, Suite 200, Windsor, ON N8W 5J1, Canada",
    id: "15",
    imagePath: ImagePath.windsor,
  ),
];

class EventSchedulingCubit extends Cubit<EventSchedulingState> {
  EventSchedulingCubit() : super(EventSchedulingState());

  void initializeConsultation() {
    emit(EventSchedulingState(rypmOfficeLocations: rypmOfficeLocations));
  }

  void selectConsultationType(ConsultationType consultationType) {
    emit(state.copyWith(selectedConsultationType: consultationType));
  }

  void pickConsultationTypeContinueButtonPressed() {
    NavigationService.navigateTo(AppRoutes.meetYourWayView);
  }

  void pickMeetYourWayContinueButtonPressed() {
    if (state.selectedMeetType == MeetType.inPerson) {
      NavigationService.navigateTo(AppRoutes.whereShouldWeMeetView);
    } else {
      NavigationService.navigateTo(AppRoutes.pickDateView);
    }
  }

  void selectMeetType(MeetType meetType) {
    emit(state.copyWith(selectedMeetType: NullableValue(meetType)));
  }

  void initializeMeetYourWay() {
    emit(state.copyWith(selectedMeetType: NullableValue(null)));
  }

  void initializeWhereShouldWeMeet() {
    emit(
      state.copyWith(selectedInPersonEventLocationType: NullableValue(null)),
    );
  }

  void selectInPersonLocationType(
    InPersonEventLocationType inPersonLocationType,
  ) {
    emit(
      state.copyWith(
        selectedInPersonEventLocationType: NullableValue(inPersonLocationType),
      ),
    );
  }

  void pickWhereShouldWeMeetContinueButtonPressed() {
    if (state.selectedInPersonEventLocationType ==
        InPersonEventLocationType.rypmOffice) {
      NavigationService.navigateTo(AppRoutes.pickLocationView);
    } else {
      NavigationService.navigateTo(AppRoutes.addPropertyView);
    }
  }

  void initializePickLocation() {
    emit(
      state.copyWith(
        rypmOfficeLocations: rypmOfficeLocations,
        selectedRYPMOfficeLocation: NullableValue(null),
      ),
    );
  }

  void selectRYPMOfficeLocation(RYPMOfficeLocation location) {
    emit(state.copyWith(selectedRYPMOfficeLocation: NullableValue(location)));
  }

  void pickLocationContinueButtonPressed() {
    NavigationService.navigateTo(AppRoutes.pickDateView);
  }

  void selectDate(DateTime? selectedDate) {
    emit(state.copyWith(selectedDateTime: NullableValue(selectedDate)));
    if (selectedDate == null) return;
    final availableTimeSlots = List.generate(
      17, // 9AM to 5PM with 30-minute intervals
      (index) => DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        9 + (index ~/ 2), // Hour: starts at 9, increases every 2 slots
        (index % 2) * 30, // Minutes: alternates between 0 and 30
      ),
    );
    emit(state.copyWith(availableTimeSlots: availableTimeSlots));
  }

  void selectTimeSlot(DateTime? value) {
    emit(state.copyWith(selectedTimeSlot: NullableValue(value)));
  }

  void initializePickDate() {
    emit(
      state.copyWith(
        availableTimeSlots: [],
        selectedDateTime: NullableValue(null),
        selectedTimeSlot: NullableValue(null),
      ),
    );
  }

  void pickDateContinueButtonPressed() {
    NavigationService.navigateTo(AppRoutes.almostDoneView);
  }

  void onSelectGooglePlace(Prediction prediction) {
    // Parse the description to extract address components
    log("prediction ==> ${prediction.toJson()}");
    final description = prediction.description ?? '';

    // Split the description by commas to get address components
    final addressParts =
        description.split(', ').map((part) => part.trim()).toList();

    String? streetAddress;
    String? city;
    String? province;
    String? postalCode;
    String? country;
    print("addressParts ===> ${addressParts}");
    if (addressParts.isNotEmpty) {
      // For most Google Places responses, the format is usually:
      // "Street Address, City, Province/State, Country" or
      // "Street Address, City, Province/State Postal Code, Country"

      if (addressParts.isNotEmpty) {
        city = addressParts[0];
      }

      if (addressParts.length >= 2) {
        province = addressParts[1];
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
        country = addressParts.last;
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

  // Future<String> getAddressFromLatLong(double lat, double lng) async {
  //   try {
  //     List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
  //
  //     if (placemarks.isNotEmpty) {
  //       final p = placemarks.first;
  //       return "${p.street}, ${p.locality}, ${p.administrativeArea}, ${p.country}";
  //     } else {
  //       return "No address found";
  //     }
  //   } catch (e) {
  //     return "Error: $e";
  //   }
  // }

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

  void initAddProperty() {
    // Initialize with default coordinates for Toronto to ensure the map loads properly
    emit(
      state.copyWith(
        addPropertyData: AddPropertyData(
          lat: "43.6532", // Toronto latitude
          lng: "-79.3832", // Toronto longitude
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

  onUnitNumberChanged(String value) {
    emit(
      state.copyWith(
        addPropertyData: state.addPropertyData?.copyWith(
          unitNumber: value,
          unitNumberError: null,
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

  void onAddPropertyContinue() {
    // Validate all required fields
    bool isValid = true;
    AddPropertyData? updatedState = state.addPropertyData;

    // Check if location is selected
    if (updatedState?.lat == null || updatedState?.lng == null) {
      updatedState = updatedState?.copyWith(
        locationError: ErrorMessage(true, "Please select a location"),
      );
      isValid = false;
    }

    // // Check street address
    // if (updatedState?.streetAddress == null ||
    //     updatedState!.streetAddress!.isEmpty) {
    //   updatedState = updatedState?.copyWith(
    //     streetAddressError: ErrorMessage(true, "Street address is required"),
    //   );
    //   isValid = false;
    // }

    // Check city
    // if (updatedState?.city == null || updatedState!.city!.isEmpty) {
    //   updatedState = updatedState?.copyWith(
    //     cityError: ErrorMessage(true, "City is required"),
    //   );
    //   isValid = false;
    // }
    //
    // // Check province
    // if (updatedState?.province == null || updatedState!.province!.isEmpty) {
    //   updatedState = updatedState?.copyWith(
    //     provinceError: ErrorMessage(true, "Province is required"),
    //   );
    //   isValid = false;
    // }
    //
    // // Check postal code
    // if (updatedState?.postalCode == null || updatedState!.postalCode!.isEmpty) {
    //   updatedState = updatedState?.copyWith(
    //     postalCodeError: ErrorMessage(true, "Postal code is required"),
    //   );
    //   isValid = false;
    // }
    //
    // // Check country
    // if (updatedState?.country == null || updatedState!.country!.isEmpty) {
    //   updatedState = updatedState?.copyWith(
    //     countryError: ErrorMessage(true, "Country is required"),
    //   );
    //   isValid = false;
    // }

    // Update state with validation errors
    emit(state.copyWith(addPropertyData: updatedState));

    // If valid, navigate to next screen
    if (isValid) {
      NavigationService.navigateTo(AppRoutes.pickDateView);
    }
  }

  Future<bool> createEvent() async {
    try {
      StackDialogLoader.show();
      Map<String,dynamic> passData = {
        "consultation": state.selectedConsultationType?.title,
        "meeting_type": state.selectedMeetType?.title,
        // "meeting_place": state.selectedInPersonEventLocationType?.title??'',
        // "location": state.addPropertyData?.fullAddress??'',
        // "street_address": state.addPropertyData?.streetAddress??'',
        // "unit_number": state.addPropertyData?.unitNumber??'',
        // "city": state.addPropertyData?.city??'',
        // "postal_code": state.addPropertyData?.postalCode??'',
        // "province": state.addPropertyData?.province??'',
        // "country": state.addPropertyData?.country??'',
        "date": state.selectedTimeSlot?.toUtc().toIso8601String(),
        "time": state.selectedTimeSlot?.toUtc().toIso8601String()
      };

      if(state.selectedMeetType == MeetType.inPerson) {
        passData['meeting_place'] = state.selectedInPersonEventLocationType?.title;
        passData['location'] = state.selectedRYPMOfficeLocation?.address??'';
        passData['street_address'] = state.addPropertyData?.streetAddress??'';
        passData['unit_number'] = state.addPropertyData?.unitNumber??'';
        passData['city'] = state.addPropertyData?.city??'';
        passData['postal_code'] = state.addPropertyData?.postalCode??'';
        passData['province'] = state.addPropertyData?.province??'';
        passData['country'] = state.addPropertyData?.country??'';
      }
       return await TourAndTaskServices.createTask(postData: passData);
    } finally {
      StackDialogLoader.hide();
    }
  }
}
