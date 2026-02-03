import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:rypm_app/api/api_service/property_services.dart';
import 'package:rypm_app/api/api_service/auth_services.dart';

class RoommateProfileCubit extends Cubit<RoommateProfileState> {
  RoommateProfileCubit() : super(RoommateProfileState());

  /// Fetch roommate preferences from API
  Future<void> fetchRoommatePreferences() async {
    try {
      print('🚀 Starting to fetch roommate preferences...');
      emit(state.copyWith(isLoadingPreferences: true));

      final response = await PropertyServices.getRoommatePreferences();
      print('📡 API Response: $response');

      if (response != null && response.data.isNotEmpty) {
        // Take the first preference (most recent)
        final preferences = response.data.first;
        print('✅ Found ${response.data.length} preferences, using first one');
        print(
          '👤 Tenant: ${preferences.tenant?.firstName} ${preferences.tenant?.lastName}',
        );
        print('🖼️ Profile Photo URL: ${preferences.tenant?.profilePhoto}');

        // Parse move-in date
        DateTime? moveInDateParsed;
        if (preferences.moveInDate.isNotEmpty) {
          try {
            moveInDateParsed = DateTime.parse(preferences.moveInDate);
          } catch (e) {
            print('⚠️ Error parsing move-in date: $e');
          }
        }

        // Update state with all fetched data for prefilling
        emit(
          state.copyWith(
            isLoadingPreferences: false,
            fetchedPreferences: preferences,
            profilePhotoUrl: preferences.tenant?.profilePhoto,
            // Property preferences
            selectedCity: preferences.city,
            localities: preferences.localities,
            selectedPropertyTypes: [preferences.propertyType],
            minPrice: preferences.priceMin.toDouble(),
            maxPrice: preferences.priceMax.toDouble(),
            moveInDate: moveInDateParsed,
            leaseDuration: preferences.leaseDuration,
            selectedBedroom: int.tryParse(preferences.bedrooms) ?? 0,
            selectedBathroom: int.tryParse(preferences.bathrooms) ?? 0,
            selectedParking: int.tryParse(preferences.parking) ?? 0,
            furnishedType:
                preferences.propertyFurnishing.isNotEmpty
                    ? preferences.propertyFurnishing.first
                    : (preferences.furnished
                        ? "Fully Furnished"
                        : "Unfurnished"),
            // Convert propertyFeatures map to list
            selectedPropertyFeatures:
                preferences.propertyFeatures.entries
                    .where((e) => e.value == true)
                    .map((e) => e.key)
                    .toList(),
            // Convert utilities map to list
            selectedIncludedUtilities:
                preferences.utilities.entries
                    .where((e) => e.value == true)
                    .map((e) => e.key)
                    .toList(),
            // Roommate preferences
            selectedWorkSetups: preferences.bestDescribeWorkSetup,
            sleepSchedule:
                preferences.sleepSchedule.isNotEmpty
                    ? preferences.sleepSchedule.first
                    : null,
            selectedLifestyles: preferences.weekdayVibeAtHome,
            cleanliness:
                preferences.weekendVibeAtHome.isNotEmpty
                    ? preferences.weekendVibeAtHome.first
                    : null,
            guestHosting:
                preferences.howOftenHostGuest.isNotEmpty
                    ? preferences.howOftenHostGuest.first
                    : null,
            quietHours:
                preferences.doYouKeepQuietHours.isNotEmpty
                    ? preferences.doYouKeepQuietHours.first
                    : null,
            cleanlinessLevel:
                preferences.cleanlinessLevel.isNotEmpty
                    ? preferences.cleanlinessLevel.first
                    : null,
            choreSplitting:
                preferences.preferToSplitChore.isNotEmpty
                    ? preferences.preferToSplitChore.first
                    : null,
            selectedKitchenHabits: preferences.kitchenHabit,
            dietaryNeeds:
                preferences.dietaryNeedsOrAllergies.isNotEmpty
                    ? preferences.dietaryNeedsOrAllergies.first
                    : null,
            currentPets:
                preferences.havePets.isNotEmpty
                    ? preferences.havePets.first
                    : null,
            selectedAcceptablePets: preferences.petsOkayWithLiveIn,
            selectedPetBoundaries: preferences.yourPetsBoundaries,
            selectedPetAllergies: preferences.haveAllergies,
            selectedSmokingHabits: preferences.yourStanceOnSmokingAndSubstances,
            socialVibe:
                preferences.socialVibePreferAtHome.isNotEmpty
                    ? preferences.socialVibePreferAtHome.first
                    : null,
            communicationStyle:
                preferences.preferToCommunicate.isNotEmpty
                    ? preferences.preferToCommunicate.first
                    : null,
            selectedDealbreakers: preferences.yourDealBreaker,
            selectedHobbiesInterests: preferences.hobbiesAndInterests,
            politicalViews:
                preferences.politicalViews.isNotEmpty
                    ? preferences.politicalViews.first
                    : null,
            religiousViews:
                preferences.religiousViews.isNotEmpty
                    ? preferences.religiousViews.first
                    : null,
            ethnicity:
                preferences.ethnicity.isNotEmpty
                    ? preferences.ethnicity.first
                    : null,
          ),
        );
        print('✅ State updated with all fetched data for prefilling');
      } else {
        print('❌ No preferences found in response');
        emit(state.copyWith(isLoadingPreferences: false));
      }
    } catch (e) {
      print('💥 Error fetching roommate preferences: $e');
      emit(state.copyWith(isLoadingPreferences: false));
    }
  }

  // Load initial data from MapCubit
  void loadInitialData({
    double? priceStart,
    double? priceEnd,
    int? bedroom,
    int? bathroom,
    int? parking,
    List<String>? selectedPropertyTypes,
    String? moveInDate,
  }) {
    // Always update with provided data, but preserve existing selections if they exist
    emit(
      state.copyWith(
        minPrice: priceStart ?? state.minPrice,
        maxPrice: priceEnd ?? state.maxPrice,
        selectedBedroom: bedroom ?? state.selectedBedroom,
        selectedBathroom: bathroom ?? state.selectedBathroom,
        selectedParking: parking ?? state.selectedParking,
        selectedPropertyTypes:
            selectedPropertyTypes ?? state.selectedPropertyTypes,
        moveInDate:
            moveInDate != null
                ? DateTime.tryParse(moveInDate)
                : state.moveInDate,
      ),
    );
  }

  void init() {
    emit(RoommateProfileState());
  }

  void updateFirstName(String firstName) {
    emit(state.copyWith(firstName: firstName));
  }

  void updateMiddleName(String middleName) {
    emit(state.copyWith(middleName: middleName));
  }

  void updateSurname(String surname) {
    emit(state.copyWith(surname: surname));
  }

  void updateGender(String? gender) {
    emit(state.copyWith(gender: gender));
  }

  void updateDateOfBirth(DateTime? dateOfBirth) {
    emit(state.copyWith(dateOfBirth: dateOfBirth));
  }

  void showConfirmationDialog() {
    emit(state.copyWith(showConfirmationDialog: true));
  }

  void hideConfirmationDialog() {
    emit(state.copyWith(showConfirmationDialog: false));
  }

  void confirmDetails() {
    // TODO: Implement API call to save roommate profile
    emit(state.copyWith(showConfirmationDialog: false, isProfileSaved: true));
  }

  void editDetails() {
    emit(state.copyWith(showConfirmationDialog: false));
  }

  bool get isFormValid {
    return state.firstName.isNotEmpty &&
        state.surname.isNotEmpty &&
        state.gender != null &&
        state.gender!.isNotEmpty &&
        state.dateOfBirth != null;
  }

  int get age {
    if (state.dateOfBirth == null) return 0;
    final now = DateTime.now();
    final birthDate = state.dateOfBirth!;
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  // Property preferences methods
  void updateSelectedCity(String city) {
    final currentCities = List<String>.from(state.selectedCities);

    if (currentCities.contains(city)) {
      currentCities.remove(city);
    } else {
      currentCities.add(city);
    }

    emit(state.copyWith(selectedCity: city, selectedCities: currentCities));
  }

  void addSelectedCity(String city) {
    print('addSelectedCity called with: $city');
    final currentCities = List<String>.from(state.selectedCities);
    print('Current selected cities: $currentCities');
    if (!currentCities.contains(city)) {
      currentCities.add(city);
      print('Adding city to list. New list: $currentCities');
      emit(state.copyWith(selectedCity: city, selectedCities: currentCities));
      print('State emitted with selectedCities: $currentCities');
    } else {
      print('City already exists in list');
    }
  }

  void removeSelectedCity(String city) {
    final currentCities = List<String>.from(state.selectedCities);
    currentCities.remove(city);
    emit(state.copyWith(selectedCities: currentCities));
  }

  void updateSearchLocality(String locality) {
    emit(state.copyWith(searchLocality: locality));
  }

  void addLocation(String locality) {
    final currentLocalities = List<String>.from(state.localities ?? []);
    if (!currentLocalities.contains(locality)) {
      currentLocalities.add(locality);
      emit(state.copyWith(localities: currentLocalities));
    }
  }

  void removeLocation(String locality) {
    final currentLocalities = List<String>.from(state.localities ?? []);
    currentLocalities.remove(locality);
    emit(state.copyWith(localities: currentLocalities));
  }

  void updatePropertyType(String propertyType) {
    final currentTypes = List<String>.from(state.selectedPropertyTypes);

    if (currentTypes.contains(propertyType)) {
      currentTypes.remove(propertyType);
    } else {
      currentTypes.add(propertyType);
    }

    emit(state.copyWith(selectedPropertyTypes: currentTypes));
  }

  void updatePriceRange(double minPrice, double maxPrice) {
    // Ensure values are within valid range
    final clampedMinPrice = minPrice.clamp(1500.0, 9999.0);
    final clampedMaxPrice = maxPrice.clamp(1500.0, 9999.0);

    // Ensure minPrice is not greater than maxPrice
    final finalMinPrice =
        clampedMinPrice <= clampedMaxPrice ? clampedMinPrice : clampedMaxPrice;
    final finalMaxPrice =
        clampedMaxPrice >= clampedMinPrice ? clampedMaxPrice : clampedMinPrice;

    emit(
      state.copyWith(
        minPrice: finalMinPrice,
        maxPrice: finalMaxPrice,
        priceRangeStart: finalMinPrice,
        priceRangeEnd: finalMaxPrice,
      ),
    );
  }

  void updateProfileImagePath(String? imagePath) {
    emit(state.copyWith(profileImagePath: imagePath));
  }

  bool get isPropertyPreferencesValid {
    return state.selectedCities.isNotEmpty &&
        state.selectedPropertyTypes.isNotEmpty &&
        (state.localities ?? []).isNotEmpty &&
        state.minPrice >= 1500 &&
        state.maxPrice <= 9999 &&
        state.minPrice <= state.maxPrice;
  }

  // Additional property preference methods
  void updateMoveInDate(DateTime? date) {
    emit(state.copyWith(moveInDate: date));
  }

  void updateLeaseDuration(String? duration) {
    emit(state.copyWith(leaseDuration: duration));
  }

  void updateBedroom(int bedroom) {
    emit(state.copyWith(selectedBedroom: bedroom));
  }

  void updateBathroom(int bathroom) {
    emit(state.copyWith(selectedBathroom: bathroom));
  }

  void updateParking(int parking) {
    emit(state.copyWith(selectedParking: parking));
  }

  void updateFurnishedType(String? furnishedType) {
    emit(state.copyWith(furnishedType: furnishedType));
  }

  void updatePropertyFeature(String feature) {
    final currentFeatures = List<String>.from(state.selectedPropertyFeatures);
    if (currentFeatures.contains(feature)) {
      currentFeatures.remove(feature);
    } else {
      currentFeatures.add(feature);
    }
    emit(state.copyWith(selectedPropertyFeatures: currentFeatures));
  }

  void updateIncludedUtility(String utility) {
    final currentUtilities = List<String>.from(state.selectedIncludedUtilities);
    if (currentUtilities.contains(utility)) {
      currentUtilities.remove(utility);
    } else {
      currentUtilities.add(utility);
    }
    emit(state.copyWith(selectedIncludedUtilities: currentUtilities));
  }

  void updateFindRoommate(bool findRoommate) {
    emit(state.copyWith(findRoommate: findRoommate));
  }

  // Toggle property features section
  void togglePropertyFeatures() {
    emit(state.copyWith(showPropertyFeatures: !state.showPropertyFeatures));
  }

  // Toggle included utilities section
  void toggleIncludedUtilities() {
    emit(state.copyWith(showIncludedUtilities: !state.showIncludedUtilities));
  }

  // Toggle show all features for a category
  void toggleShowAllFeatures(String category) {
    Map<String, bool> updatedShowAll = Map.from(state.showAllFeatures);
    updatedShowAll[category] = !(updatedShowAll[category] ?? false);
    emit(state.copyWith(showAllFeatures: updatedShowAll));
  }

  // Update work setup (single selection - keeping for backward compatibility)
  void updateWorkSetup(String? workSetup) {
    emit(state.copyWith(workSetup: workSetup));
  }

  // Update work setup (multiple selection)
  void updateWorkSetupMultiple(String workSetup) {
    final currentSetups = List<String>.from(state.selectedWorkSetups);

    if (currentSetups.contains(workSetup)) {
      currentSetups.remove(workSetup);
    } else {
      currentSetups.add(workSetup);
    }

    emit(state.copyWith(selectedWorkSetups: currentSetups));
  }

  // Update sleep schedule (single selection - keeping for backward compatibility)
  void updateSleepSchedule(String? sleepSchedule) {
    emit(state.copyWith(sleepSchedule: sleepSchedule));
  }

  // Update sleep schedule (multiple selection)
  void updateSleepScheduleMultiple(String sleepSchedule) {
    final currentSchedules = List<String>.from(state.selectedSleepSchedules);

    if (currentSchedules.contains(sleepSchedule)) {
      currentSchedules.remove(sleepSchedule);
    } else {
      currentSchedules.add(sleepSchedule);
    }

    emit(state.copyWith(selectedSleepSchedules: currentSchedules));
  }

  // Update lifestyle (single selection - keeping for backward compatibility)
  void updateLifestyle(String? lifestyle) {
    emit(state.copyWith(lifestyle: lifestyle));
  }

  // Update lifestyle (multiple selection)
  void updateLifestyleMultiple(String lifestyle) {
    final currentLifestyles = List<String>.from(state.selectedLifestyles);

    if (currentLifestyles.contains(lifestyle)) {
      currentLifestyles.remove(lifestyle);
    } else {
      currentLifestyles.add(lifestyle);
    }

    emit(state.copyWith(selectedLifestyles: currentLifestyles));
  }

  // Update cleanliness (single selection - keeping for backward compatibility)
  void updateCleanliness(String? cleanliness) {
    emit(state.copyWith(cleanliness: cleanliness));
  }

  // Update cleanliness (multiple selection)
  void updateCleanlinessMultiple(String cleanliness) {
    final currentCleanliness = List<String>.from(state.selectedCleanliness);

    if (currentCleanliness.contains(cleanliness)) {
      currentCleanliness.remove(cleanliness);
    } else {
      currentCleanliness.add(cleanliness);
    }

    emit(state.copyWith(selectedCleanliness: currentCleanliness));
  }

  // Update social preferences
  void updateSocialPreferences(String? socialPreferences) {
    emit(state.copyWith(socialPreferences: socialPreferences));
  }

  // Update guest hosting
  void updateGuestHosting(String? guestHosting) {
    emit(state.copyWith(guestHosting: guestHosting));
  }

  // Update quiet hours
  void updateQuietHours(String? quietHours) {
    emit(state.copyWith(quietHours: quietHours));
  }

  // Update cleanliness level
  void updateCleanlinessLevel(String? cleanlinessLevel) {
    emit(state.copyWith(cleanlinessLevel: cleanlinessLevel));
  }

  // Update chore splitting
  void updateChoreSplitting(String? choreSplitting) {
    emit(state.copyWith(choreSplitting: choreSplitting));
  }

  // Update kitchen habits
  void updateKitchenHabits(String? kitchenHabits) {
    emit(state.copyWith(kitchenHabits: kitchenHabits));
  }

  void updateKitchenHabitsMultiple(String kitchenHabit) {
    final currentHabits = List<String>.from(state.selectedKitchenHabits);
    if (currentHabits.contains(kitchenHabit)) {
      currentHabits.remove(kitchenHabit);
    } else {
      currentHabits.add(kitchenHabit);
    }
    emit(state.copyWith(selectedKitchenHabits: currentHabits));
  }

  // Update dietary needs
  void updateDietaryNeeds(String? dietaryNeeds) {
    emit(state.copyWith(dietaryNeeds: dietaryNeeds));
  }

  // Update current pets
  void updateCurrentPets(String? currentPets) {
    emit(state.copyWith(currentPets: currentPets));
  }

  // Update acceptable pets
  void updateAcceptablePets(String? acceptablePets) {
    emit(state.copyWith(acceptablePets: acceptablePets));
  }

  void updateAcceptablePetsMultiple(String acceptablePet) {
    final currentPets = List<String>.from(state.selectedAcceptablePets);
    if (currentPets.contains(acceptablePet)) {
      currentPets.remove(acceptablePet);
    } else {
      currentPets.add(acceptablePet);
    }
    emit(state.copyWith(selectedAcceptablePets: currentPets));
  }

  // Update pet boundaries
  void updatePetBoundaries(String? petBoundaries) {
    emit(state.copyWith(petBoundaries: petBoundaries));
  }

  void updatePetBoundariesMultiple(String petBoundary) {
    final currentBoundaries = List<String>.from(state.selectedPetBoundaries);
    if (currentBoundaries.contains(petBoundary)) {
      currentBoundaries.remove(petBoundary);
    } else {
      currentBoundaries.add(petBoundary);
    }
    emit(state.copyWith(selectedPetBoundaries: currentBoundaries));
  }

  // Update pet allergies
  void updatePetAllergies(String? petAllergies) {
    emit(state.copyWith(petAllergies: petAllergies));
  }

  void updatePetAllergiesMultiple(String petAllergy) {
    final currentAllergies = List<String>.from(state.selectedPetAllergies);
    if (currentAllergies.contains(petAllergy)) {
      currentAllergies.remove(petAllergy);
    } else {
      currentAllergies.add(petAllergy);
    }
    emit(state.copyWith(selectedPetAllergies: currentAllergies));
  }

  // Update social vibe
  void updateSocialVibe(String? socialVibe) {
    emit(state.copyWith(socialVibe: socialVibe));
  }

  // Update communication style
  void updateCommunicationStyle(String? communicationStyle) {
    emit(state.copyWith(communicationStyle: communicationStyle));
  }

  // Update smoking habits (single selection)
  void updateSmokingHabits(String? smokingHabits) {
    emit(state.copyWith(smokingHabits: smokingHabits));
  }

  // Toggle smoking habits (multiple selection)
  void toggleSmokingHabits(String smokingHabit) {
    final currentHabits = List<String>.from(state.selectedSmokingHabits);
    if (currentHabits.contains(smokingHabit)) {
      currentHabits.remove(smokingHabit);
    } else {
      currentHabits.add(smokingHabit);
    }
    emit(state.copyWith(selectedSmokingHabits: currentHabits));
  }

  // Update dealbreakers
  void updateDealbreakers(String? dealbreakers) {
    emit(state.copyWith(dealbreakers: dealbreakers));
  }

  void updateDealbreakersMultiple(String dealbreaker) {
    final currentDealbreakers = List<String>.from(state.selectedDealbreakers);
    if (currentDealbreakers.contains(dealbreaker)) {
      currentDealbreakers.remove(dealbreaker);
    } else {
      currentDealbreakers.add(dealbreaker);
    }
    emit(state.copyWith(selectedDealbreakers: currentDealbreakers));
  }

  // Update hobbies interests
  void updateHobbiesInterests(String? hobbiesInterests) {
    emit(state.copyWith(hobbiesInterests: hobbiesInterests));
  }

  void updateHobbiesInterestsMultiple(String hobbyInterest) {
    final currentHobbies = List<String>.from(state.selectedHobbiesInterests);
    if (currentHobbies.contains(hobbyInterest)) {
      currentHobbies.remove(hobbyInterest);
    } else {
      currentHobbies.add(hobbyInterest);
    }
    emit(state.copyWith(selectedHobbiesInterests: currentHobbies));
  }

  // Update political views
  void updatePoliticalViews(String? politicalViews) {
    emit(state.copyWith(politicalViews: politicalViews));
  }

  // Update religious views
  void updateReligiousViews(String? religiousViews) {
    emit(state.copyWith(religiousViews: religiousViews));
  }

  // Update ethnicity
  void updateEthnicity(String? ethnicity) {
    emit(state.copyWith(ethnicity: ethnicity));
  }

  // Financial information methods
  void updateSourceOfIncome(String? sourceOfIncome) {
    emit(state.copyWith(sourceOfIncome: sourceOfIncome));
  }

  void updateOccupation(String? occupation) {
    emit(state.copyWith(occupation: occupation));
  }

  void updateServiceProvided(String? serviceProvided) {
    emit(state.copyWith(serviceProvided: serviceProvided));
  }

  void updateGovernmentProgram(String? governmentProgram) {
    emit(state.copyWith(governmentProgram: governmentProgram));
  }

  void updateSchoolName(String? schoolName) {
    emit(state.copyWith(schoolName: schoolName));
  }

  void updateMonthlyIncome(String? monthlyIncome) {
    emit(state.copyWith(monthlyIncome: monthlyIncome));
  }

  void updateCreditScore(String? creditScore) {
    emit(state.copyWith(creditScore: creditScore));
  }

  void updateOccupantType(String? occupantType) {
    emit(state.copyWith(occupantType: occupantType));
  }

  void updateRentContribution(String? rentContribution) {
    emit(state.copyWith(rentContribution: rentContribution));
  }

  void updateRelationship(String? relationship) {
    emit(state.copyWith(relationship: relationship));
  }

  void updateEmail(String? email) {
    emit(state.copyWith(email: email));
  }

  void updatePhoneNumber(String? phoneNumber) {
    emit(state.copyWith(phoneNumber: phoneNumber));
  }

  void updateCreditReportOrdered(bool ordered) {
    emit(state.copyWith(creditReportOrdered: ordered));
  }

  bool get isFinancialInfoValid {
    // Source of income is always required
    if (state.sourceOfIncome == null) return false;

    // Credit score is optional if credit report is ordered

    // For "Student - No Income", only source of income and school name are required
    if (state.sourceOfIncome == "Student - No Income") {
      return (state.schoolName ?? '').isNotEmpty;
    }

    // For "Student - Supported by parents or osap", source of income, school name, monthly income, and credit score (if not ordered) are required
    if (state.sourceOfIncome == "Student - Supported by parents or osap") {
      bool basicValid =
          (state.schoolName ?? '').isNotEmpty &&
          (state.monthlyIncome ?? '').isNotEmpty;

      // if (creditScoreRequired) {
      //   return basicValid && (state.creditScore ?? '').isNotEmpty;
      // }
      return basicValid;
    }

    // For "Employed", occupation, monthly income, and credit score (if not ordered) are required
    if (state.sourceOfIncome == "Employed") {
      bool basicValid =
          (state.occupation ?? '').isNotEmpty &&
          (state.monthlyIncome ?? '').isNotEmpty;

      // if (creditScoreRequired) {
      //   return basicValid && (state.creditScore ?? '').isNotEmpty;
      // }
      return basicValid;
    }

    // For "Self Employed", service provided, monthly income, and credit score (if not ordered) are required
    if (state.sourceOfIncome == "Self Employed") {
      bool basicValid =
          (state.serviceProvided ?? '').isNotEmpty &&
          (state.monthlyIncome ?? '').isNotEmpty;

      // if (creditScoreRequired) {
      //   return basicValid && (state.creditScore ?? '').isNotEmpty;
      // }
      return basicValid;
    }

    // For "Government Assistance", government program, monthly income, and credit score (if not ordered) are required
    if (state.sourceOfIncome == "Government Assistance") {
      bool basicValid =
          (state.governmentProgram ?? '').isNotEmpty &&
          (state.monthlyIncome ?? '').isNotEmpty;

      // if (creditScoreRequired) {
      //   return basicValid && (state.creditScore ?? '').isNotEmpty;
      // }
      return basicValid;
    }

    return false;
  }

  Future<void> saveRoommatePreferences({
    String? pageType,
    bool? isCompleted,
  }) async {
    try {
      // Set loading state
      emit(state.copyWith(isSavingPreferences: true));

      // Prepare the data for API based on page type
      print('=== API Payload Debug for $pageType ===');

      // Base data that's always included
      Map<String, dynamic> preferencesData = {"type": "roommate_preference"};

      // Add is_completed if provided
      if (isCompleted != null) {
        preferencesData["is_completed"] = isCompleted;
      }

      // Add all existing values first (preserve previous page data)
      _addAllExistingValues(preferencesData);

      // Add data based on page type (this will override/add to existing values)
      // Since we already added all existing values above, we just need to ensure
      // the current page's values are properly included
      switch (pageType) {
        case 'property_preferences_step1':
          // Ensure step 1 values are included (already added by _addAllExistingValues)
          print('Step 1: Adding city, localities, property type, price range');
          break;

        case 'property_preferences_step2':
          // Ensure step 2 values are included (already added by _addAllExistingValues)
          print('Step 2: Adding move-in date, bedrooms, bathrooms, parking');
          break;

        case 'property_preferences_step3':
          // Ensure step 3 values are included (already added by _addAllExistingValues)
          print('Step 3: Adding furnishing, property features, utilities');
          break;

        case 'roommate_preferences_page1':
          // Ensure page 1 values are included (already added by _addAllExistingValues)
          print('Roommate Page 1: Adding guest hosting, quiet hours');
          break;

        case 'roommate_preferences_page2':
          // Ensure page 2 values are included (already added by _addAllExistingValues)
          print('Roommate Page 2: Adding cleanliness level, chore splitting');
          break;

        case 'roommate_kitchen_habits':
          // Ensure kitchen habits are included (already added by _addAllExistingValues)
          print('Kitchen Habits: Adding kitchen habits');
          break;

        case 'roommate_dietary_needs':
          // Ensure dietary needs are included (already added by _addAllExistingValues)
          print('Dietary Needs: Adding dietary needs');
          break;

        case 'roommate_pets':
          // Ensure pets data is included (already added by _addAllExistingValues)
          print('Pets: Adding pet ownership and acceptance');
          break;

        case 'roommate_pet_boundaries':
          // Ensure pet boundaries are included (already added by _addAllExistingValues)
          print('Pet Boundaries: Adding pet boundaries and allergies');
          break;

        case 'smoking_habits':
          // Ensure smoking habits are included (already added by _addAllExistingValues)
          print('Smoking Habits: Adding smoking stance');
          break;

        case 'roommate_vibe':
          // Ensure vibe data is included (already added by _addAllExistingValues)
          print('Vibe: Adding social vibe and communication');
          break;

        case 'roommate_dealbreakers':
          // Ensure dealbreakers are included (already added by _addAllExistingValues)
          print('Dealbreakers: Adding deal breakers');
          break;

        case 'roommate_hobbies_interests':
          // Ensure hobbies are included (already added by _addAllExistingValues)
          print('Hobbies: Adding hobbies and interests');
          break;

        case 'roommate_political_views':
          // Ensure political views are included (already added by _addAllExistingValues)
          print('Political Views: Adding political views');
          break;

        case 'roommate_religious_views':
          // Ensure religious views are included (already added by _addAllExistingValues)
          print('Religious Views: Adding religious views');
          break;

        case 'roommate_ethnicity':
          // Ensure ethnicity is included (already added by _addAllExistingValues)
          print('Ethnicity: Adding ethnicity');
          break;

        default:
          // If no page type specified, all values are already included
          print('Default: All values already included');
          break;
      }

      print('Final API Payload: $preferencesData');
      print('========================');

      // Call API
      final result = await PropertyServices.saveRoommatePreferences(
        preferencesData: preferencesData,
      );

      if (result != null) {
        // Success - reset loading state
        emit(state.copyWith(isSavingPreferences: false));
      } else {
        // Error - reset loading state
        emit(state.copyWith(isSavingPreferences: false));
      }
    } catch (e) {
      // Error - reset loading state
      emit(state.copyWith(isSavingPreferences: false));
      print('Error saving roommate preferences: $e');
    }
  }

  // Helper method to add all existing values to preserve previous page data
  void _addAllExistingValues(Map<String, dynamic> preferencesData) {
    // Property preferences
    if (state.selectedCity.isNotEmpty) {
      preferencesData["city"] = state.selectedCity;
    }
    if (state.localities != null && state.localities!.isNotEmpty) {
      preferencesData["localities"] = state.localities;
    }
    if (state.selectedPropertyTypes.isNotEmpty) {
      preferencesData["property_type"] = state.selectedPropertyTypes.first;
    }
    preferencesData["price_min"] = state.minPrice.toInt();
    preferencesData["price_max"] = state.maxPrice.toInt();

    if (state.moveInDate != null) {
      preferencesData["move_in_date"] =
          state.moveInDate!.toIso8601String().split('T')[0];
    }
    if (state.leaseDuration != null && state.leaseDuration!.isNotEmpty) {
      preferencesData["lease_duration"] = state.leaseDuration;
    }

    // Only add bedroom, bathroom, parking if they have been set (not default 0)
    if (state.selectedBedroom > 0) {
      preferencesData["bedrooms"] = state.selectedBedroom.toString();
    }
    if (state.selectedBathroom > 0) {
      preferencesData["bathrooms"] = state.selectedBathroom.toString();
    }
    if (state.selectedParking > 0) {
      preferencesData["parking"] = state.selectedParking.toString();
    }

    if (state.furnishedType != null) {
      preferencesData["furnished"] = state.furnishedType == "Fully Furnished";
      preferencesData["property_furnishing"] = [state.furnishedType!];
    }

    // Add property features (only selected ones as true)
    for (String feature in state.selectedPropertyFeatures) {
      String apiKey = _convertToApiKey(feature);
      preferencesData[apiKey] = true;
    }

    // Add included utilities (only selected ones as true)
    for (String utility in state.selectedIncludedUtilities) {
      String apiKey = _convertToApiKey(utility);
      preferencesData[apiKey] = true;
    }

    // Roommate preferences
    if (state.selectedWorkSetups.isNotEmpty) {
      preferencesData["best_describe_work_setup"] = state.selectedWorkSetups;
    }
    if (state.sleepSchedule != null && state.sleepSchedule!.isNotEmpty) {
      preferencesData["sleep_schedule"] = [state.sleepSchedule!];
    }
    if (state.selectedLifestyles.isNotEmpty) {
      preferencesData["weekday_vibe_at_home"] = state.selectedLifestyles;
    }
    if (state.cleanliness != null && state.cleanliness!.isNotEmpty) {
      preferencesData["weekend_vibe_at_home"] = [state.cleanliness!];
    }
    if (state.guestHosting != null && state.guestHosting!.isNotEmpty) {
      preferencesData["how_often_host_guest"] = [state.guestHosting!];
    }
    if (state.quietHours != null && state.quietHours!.isNotEmpty) {
      preferencesData["do_you_keep_quiet_hours"] = [state.quietHours!];
    }
    if (state.cleanlinessLevel != null && state.cleanlinessLevel!.isNotEmpty) {
      preferencesData["cleanliness_level"] = [state.cleanlinessLevel!];
    }
    if (state.choreSplitting != null && state.choreSplitting!.isNotEmpty) {
      preferencesData["prefer_to_split_chore"] = [state.choreSplitting!];
    }
    if (state.selectedKitchenHabits.isNotEmpty) {
      preferencesData["kitchen_habit"] = state.selectedKitchenHabits;
    }
    if (state.dietaryNeeds != null && state.dietaryNeeds!.isNotEmpty) {
      preferencesData["dietary_needs_or_allergies"] = [state.dietaryNeeds!];
    }
    if (state.currentPets != null && state.currentPets!.isNotEmpty) {
      preferencesData["have_pets"] = [state.currentPets!];
    }
    if (state.selectedAcceptablePets.isNotEmpty) {
      preferencesData["pets_okay_with_live_in"] = state.selectedAcceptablePets;
    }
    if (state.selectedPetBoundaries.isNotEmpty) {
      preferencesData["your_pets_boundaries"] = state.selectedPetBoundaries;
    }
    if (state.selectedPetAllergies.isNotEmpty) {
      preferencesData["have_allergies"] = state.selectedPetAllergies;
    }
    if (state.selectedSmokingHabits.isNotEmpty) {
      preferencesData["your_stance_on_smoking_and_substances"] =
          state.selectedSmokingHabits;
    }
    if (state.socialVibe != null && state.socialVibe!.isNotEmpty) {
      preferencesData["social_vibe_prefer_at_home"] = [state.socialVibe!];
    }
    if (state.communicationStyle != null &&
        state.communicationStyle!.isNotEmpty) {
      preferencesData["prefer_to_communicate"] = [state.communicationStyle!];
    }
    if (state.selectedDealbreakers.isNotEmpty) {
      preferencesData["your_deal_breaker"] = state.selectedDealbreakers;
    }
    if (state.selectedHobbiesInterests.isNotEmpty) {
      preferencesData["hobbies_and_interests"] = state.selectedHobbiesInterests;
    }
    if (state.politicalViews != null && state.politicalViews!.isNotEmpty) {
      preferencesData["political_views"] = [state.politicalViews!];
    }
    if (state.religiousViews != null && state.religiousViews!.isNotEmpty) {
      preferencesData["religious_views"] = [state.religiousViews!];
    }
    if (state.ethnicity != null && state.ethnicity!.isNotEmpty) {
      preferencesData["ethnicity"] = [state.ethnicity!];
    }
  }

  // Helper method to convert feature names to API keys (snake_case)
  String _convertToApiKey(String featureName) {
    // Convert to lowercase and replace spaces/special characters with underscores
    String apiKey = featureName
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll('&', '_and_')
        .replaceAll('/', '_')
        .replaceAll('-', '_')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('.', '');

    // Handle specific mappings for API compatibility
    Map<String, String> specialMappings = {
      'remote garage': 'remote_garage',
      'visitors parking': 'visitor_parking',
      'parking garage': 'parking_garage',
      'subway access': 'subway_access',
      'bus transit': 'bus_transit',
      'car wash': 'car_wash',
      'ev charging station': 'ev_charging_station',
      'bike storage': 'bike_storage',
      'parking security': 'parking_security',
      'wheelchair access': 'wheelchair_access',
      'barbecue area': 'barbecue_area',
      'rooftop patio': 'rooftop_patio',
      'outdoor pool': 'outdoor_pool',
      'outdoor games': 'outdoor_games',
      'child play area': 'child_play_area',
      'fire pit': 'fire_pit',
      'garden/lawn': 'garden_lawn',
      'sports facilities': 'sports_facility',
      'outdoor light': 'outdoor_light',
      'meeting room': 'meeting_room',
      'games room': 'game_room',
      'billiards room': 'billiards_room',
      'steam room': 'steam_room',
      'indoor pool': 'indoor_pool',
      'piano lounge': 'piano_lounge',
      'golf range': 'golf_range',
      'yoga/pilates room': 'yoga_pilates_room',
      'rec room': 'rec_room',
      'party room': 'party_room',
      'movie room': 'movie_room',
      'bowling alley': 'bowling_alley',
      'mini bar': 'mini_bar',
      'central hvac': 'central_hvac',
      'heating & a/c unit': 'heating_ac_unit',
      'washer & dryer': 'washer_dryer',
      'water heater tank': 'water_heater_tank',
      'keyless entry': 'keyless_entry',
      'buzzer system': 'buzzer_system',
      'onsite staff': 'onsite_staff',
      'security onsite': 'security_onsite',
      'concierge service': 'concierge_service',
      'bicycle storage': 'bicycle_storage',
      'guest suite': 'guest_suite',
      'laundry facility': 'laundry_facility',
      'lawn snow': 'lawn_snow',
      'pet spa': 'pet_spa',
      'electricity': 'electricity_not_covered_by_rent',
      'water': 'water_not_covered_by_rent',
      'gas': 'gas_not_covered_by_rent',
      'hot water tank': 'hot_water_tank_not_covered_by_rent',
      'internet': 'internet_not_covered_by_rent',
      'cable tv': 'cable_tv_not_covered_by_rent',
    };

    return specialMappings[featureName.toLowerCase()] ?? apiKey;
  }

  // Update profile photo URL in state
  void updateProfilePhotoUrl(String? photoUrl) {
    emit(state.copyWith(profilePhotoUrl: photoUrl));
  }

  // Upload profile photo
  Future<bool> uploadProfilePhoto(File imageFile) async {
    print('Uploading profile photo: $imageFile');
    try {
      // Set loading state
      emit(state.copyWith(isUploadingProfilePhoto: true));

      // Call API
      final response = await AuthServices.uploadProfilePhoto(imageFile);

      if (response != null && response['success'] == true) {
        // Success - update profile photo URL if provided in response
        final photoUrl = response['data']?['profile_photo'];
        emit(
          state.copyWith(
            isUploadingProfilePhoto: false,
            profilePhotoUrl: photoUrl,
          ),
        );
        return true;
      } else {
        // Error - reset loading state
        emit(state.copyWith(isUploadingProfilePhoto: false));
        return false;
      }
    } catch (e) {
      // Error - reset loading state
      emit(state.copyWith(isUploadingProfilePhoto: false));
      print('Error uploading profile photo: $e');
      return false;
    }
  }
}
