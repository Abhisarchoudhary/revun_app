import 'package:equatable/equatable.dart';
import 'package:rypm_app/models/roommate_preferences_model.dart';

class RoommateProfileState extends Equatable {
  final String firstName;
  final String middleName;
  final String surname;
  final String? gender;
  final DateTime? dateOfBirth;
  final bool showConfirmationDialog;
  final bool isProfileSaved;
  final bool isLoading;
  final bool isSavingPreferences;
  final bool isUploadingProfilePhoto;
  final bool isLoadingPreferences;
  final RoommatePreference? fetchedPreferences;
  final String? profilePhotoUrl;

  // Property preferences
  final String selectedCity;
  final List<String> selectedCities;
  final String searchLocality;
  final List<String>? localities;
  final List<String> selectedPropertyTypes;
  final double minPrice;
  final double maxPrice;
  final String? profileImagePath;

  // Additional property preference fields
  final DateTime? moveInDate;
  final String? leaseDuration;
  final int selectedBedroom;
  final int selectedBathroom;
  final int selectedParking;
  final String? furnishedType;
  final List<String> selectedPropertyFeatures;
  final List<String> selectedIncludedUtilities;
  final bool findRoommate;

  // UI state for property features
  final bool showPropertyFeatures;
  final bool showIncludedUtilities;
  final Map<String, bool> showAllFeatures;
  final double priceRangeStart;
  final double priceRangeEnd;
  final DateTime? selectedMoveInDate;

  // Roommate preferences
  final String? workSetup;
  final List<String> selectedWorkSetups;
  final String? sleepSchedule;
  final List<String> selectedSleepSchedules;
  final String? lifestyle;
  final List<String> selectedLifestyles;
  final String? cleanliness;
  final List<String> selectedCleanliness;
  final String? socialPreferences;
  final String? guestHosting;
  final String? quietHours;
  final String? cleanlinessLevel;
  final String? choreSplitting;
  final String? kitchenHabits;
  final List<String> selectedKitchenHabits;
  final String? dietaryNeeds;
  final String? currentPets;
  final String? acceptablePets;
  final List<String> selectedAcceptablePets;
  final String? petBoundaries;
  final List<String> selectedPetBoundaries;
  final String? petAllergies;
  final List<String> selectedPetAllergies;
  final String? socialVibe;
  final String? communicationStyle;
  final String? smokingHabits;
  final List<String> selectedSmokingHabits;
  final String? dealbreakers;
  final List<String> selectedDealbreakers;
  final String? hobbiesInterests;
  final List<String> selectedHobbiesInterests;
  final String? politicalViews;
  final String? religiousViews;
  final String? ethnicity;

  // Financial information
  final String? sourceOfIncome;
  final String? occupation;
  final String? serviceProvided;
  final String? governmentProgram;
  final String? schoolName;
  final String? monthlyIncome;
  final String? creditScore;
  final bool creditReportOrdered;

  // Occupant type
  final String? occupantType; // "single", "multiple_group", "multiple_family"

  // Occupant information
  final String? rentContribution;
  final String? relationship;
  final String? email;
  final String? phoneNumber;

  const RoommateProfileState({
    this.firstName = '',
    this.middleName = '',
    this.surname = '',
    this.gender,
    this.dateOfBirth,
    this.showConfirmationDialog = false,
    this.isProfileSaved = false,
    this.isLoading = false,
    this.isSavingPreferences = false,
    this.isUploadingProfilePhoto = false,
    this.isLoadingPreferences = false,
    this.fetchedPreferences,
    this.profilePhotoUrl,
    this.selectedCity = '',
    this.selectedCities = const [],
    this.searchLocality = '',
    this.localities = const [],
    this.selectedPropertyTypes = const [],
    this.minPrice = 1500,
    this.maxPrice = 9999,
    this.profileImagePath,
    this.moveInDate,
    this.leaseDuration,
    this.selectedBedroom = 0,
    this.selectedBathroom = 0,
    this.selectedParking = 0,
    this.furnishedType,
    this.selectedPropertyFeatures = const [],
    this.selectedIncludedUtilities = const [],
    this.findRoommate = false,
    this.showPropertyFeatures = false,
    this.showIncludedUtilities = false,
    this.showAllFeatures = const {},
    this.priceRangeStart = 1500,
    this.priceRangeEnd = 9999,
    this.selectedMoveInDate,
    this.workSetup,
    this.selectedWorkSetups = const [],
    this.sleepSchedule,
    this.selectedSleepSchedules = const [],
    this.lifestyle,
    this.selectedLifestyles = const [],
    this.cleanliness,
    this.selectedCleanliness = const [],
    this.socialPreferences,
    this.guestHosting,
    this.quietHours,
    this.cleanlinessLevel,
    this.choreSplitting,
    this.kitchenHabits,
    this.selectedKitchenHabits = const [],
    this.dietaryNeeds,
    this.currentPets,
    this.acceptablePets,
    this.selectedAcceptablePets = const [],
    this.petBoundaries,
    this.selectedPetBoundaries = const [],
    this.petAllergies,
    this.selectedPetAllergies = const [],
    this.socialVibe,
    this.communicationStyle,
    this.smokingHabits,
    this.selectedSmokingHabits = const [],
    this.dealbreakers,
    this.selectedDealbreakers = const [],
    this.hobbiesInterests,
    this.selectedHobbiesInterests = const [],
    this.politicalViews,
    this.religiousViews,
    this.ethnicity,
    this.sourceOfIncome,
    this.occupation,
    this.serviceProvided,
    this.governmentProgram,
    this.schoolName,
    this.monthlyIncome,
    this.creditScore,
    this.creditReportOrdered = false,
    this.occupantType,
    this.rentContribution,
    this.relationship,
    this.email,
    this.phoneNumber,
  });

  RoommateProfileState copyWith({
    String? firstName,
    String? middleName,
    String? surname,
    String? gender,
    DateTime? dateOfBirth,
    bool? showConfirmationDialog,
    bool? isProfileSaved,
    bool? isLoading,
    bool? isSavingPreferences,
    bool? isUploadingProfilePhoto,
    bool? isLoadingPreferences,
    RoommatePreference? fetchedPreferences,
    String? profilePhotoUrl,
    String? selectedCity,
    List<String>? selectedCities,
    String? searchLocality,
    List<String>? localities,
    List<String>? selectedPropertyTypes,
    double? minPrice,
    double? maxPrice,
    String? profileImagePath,
    DateTime? moveInDate,
    String? leaseDuration,
    int? selectedBedroom,
    int? selectedBathroom,
    int? selectedParking,
    String? furnishedType,
    List<String>? selectedPropertyFeatures,
    List<String>? selectedIncludedUtilities,
    bool? findRoommate,
    bool? showPropertyFeatures,
    bool? showIncludedUtilities,
    Map<String, bool>? showAllFeatures,
    double? priceRangeStart,
    double? priceRangeEnd,
    DateTime? selectedMoveInDate,
    String? workSetup,
    List<String>? selectedWorkSetups,
    String? sleepSchedule,
    List<String>? selectedSleepSchedules,
    String? lifestyle,
    List<String>? selectedLifestyles,
    String? cleanliness,
    List<String>? selectedCleanliness,
    String? socialPreferences,
    String? guestHosting,
    String? quietHours,
    String? cleanlinessLevel,
    String? choreSplitting,
    String? kitchenHabits,
    List<String>? selectedKitchenHabits,
    String? dietaryNeeds,
    String? currentPets,
    String? acceptablePets,
    List<String>? selectedAcceptablePets,
    String? petBoundaries,
    List<String>? selectedPetBoundaries,
    String? petAllergies,
    List<String>? selectedPetAllergies,
    String? socialVibe,
    String? communicationStyle,
    String? smokingHabits,
    List<String>? selectedSmokingHabits,
    String? dealbreakers,
    List<String>? selectedDealbreakers,
    String? hobbiesInterests,
    List<String>? selectedHobbiesInterests,
    String? politicalViews,
    String? religiousViews,
    String? ethnicity,
    String? sourceOfIncome,
    String? occupation,
    String? serviceProvided,
    String? governmentProgram,
    String? schoolName,
    String? monthlyIncome,
    String? creditScore,
    bool? creditReportOrdered,
    String? occupantType,
    String? rentContribution,
    String? relationship,
    String? email,
    String? phoneNumber,
  }) {
    return RoommateProfileState(
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      surname: surname ?? this.surname,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      showConfirmationDialog:
          showConfirmationDialog ?? this.showConfirmationDialog,
      isProfileSaved: isProfileSaved ?? this.isProfileSaved,
      isLoading: isLoading ?? this.isLoading,
      isSavingPreferences: isSavingPreferences ?? this.isSavingPreferences,
      isUploadingProfilePhoto:
          isUploadingProfilePhoto ?? this.isUploadingProfilePhoto,
      isLoadingPreferences: isLoadingPreferences ?? this.isLoadingPreferences,
      fetchedPreferences: fetchedPreferences ?? this.fetchedPreferences,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      selectedCity: selectedCity ?? this.selectedCity,
      selectedCities: selectedCities ?? this.selectedCities,
      searchLocality: searchLocality ?? this.searchLocality,
      localities: localities ?? this.localities,
      selectedPropertyTypes:
          selectedPropertyTypes ?? this.selectedPropertyTypes,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      moveInDate: moveInDate ?? this.moveInDate,
      leaseDuration: leaseDuration ?? this.leaseDuration,
      selectedBedroom: selectedBedroom ?? this.selectedBedroom,
      selectedBathroom: selectedBathroom ?? this.selectedBathroom,
      selectedParking: selectedParking ?? this.selectedParking,
      furnishedType: furnishedType ?? this.furnishedType,
      selectedPropertyFeatures:
          selectedPropertyFeatures ?? this.selectedPropertyFeatures,
      selectedIncludedUtilities:
          selectedIncludedUtilities ?? this.selectedIncludedUtilities,
      findRoommate: findRoommate ?? this.findRoommate,
      showPropertyFeatures: showPropertyFeatures ?? this.showPropertyFeatures,
      showIncludedUtilities:
          showIncludedUtilities ?? this.showIncludedUtilities,
      showAllFeatures: showAllFeatures ?? this.showAllFeatures,
      priceRangeStart: priceRangeStart ?? this.priceRangeStart,
      priceRangeEnd: priceRangeEnd ?? this.priceRangeEnd,
      selectedMoveInDate: selectedMoveInDate ?? this.selectedMoveInDate,
      workSetup: workSetup ?? this.workSetup,
      selectedWorkSetups: selectedWorkSetups ?? this.selectedWorkSetups,
      sleepSchedule: sleepSchedule ?? this.sleepSchedule,
      selectedSleepSchedules:
          selectedSleepSchedules ?? this.selectedSleepSchedules,
      lifestyle: lifestyle ?? this.lifestyle,
      selectedLifestyles: selectedLifestyles ?? this.selectedLifestyles,
      cleanliness: cleanliness ?? this.cleanliness,
      selectedCleanliness: selectedCleanliness ?? this.selectedCleanliness,
      socialPreferences: socialPreferences ?? this.socialPreferences,
      guestHosting: guestHosting ?? this.guestHosting,
      quietHours: quietHours ?? this.quietHours,
      cleanlinessLevel: cleanlinessLevel ?? this.cleanlinessLevel,
      choreSplitting: choreSplitting ?? this.choreSplitting,
      kitchenHabits: kitchenHabits ?? this.kitchenHabits,
      selectedKitchenHabits:
          selectedKitchenHabits ?? this.selectedKitchenHabits,
      dietaryNeeds: dietaryNeeds ?? this.dietaryNeeds,
      currentPets: currentPets ?? this.currentPets,
      acceptablePets: acceptablePets ?? this.acceptablePets,
      selectedAcceptablePets:
          selectedAcceptablePets ?? this.selectedAcceptablePets,
      petBoundaries: petBoundaries ?? this.petBoundaries,
      selectedPetBoundaries:
          selectedPetBoundaries ?? this.selectedPetBoundaries,
      petAllergies: petAllergies ?? this.petAllergies,
      selectedPetAllergies: selectedPetAllergies ?? this.selectedPetAllergies,
      socialVibe: socialVibe ?? this.socialVibe,
      communicationStyle: communicationStyle ?? this.communicationStyle,
      smokingHabits: smokingHabits ?? this.smokingHabits,
      selectedSmokingHabits:
          selectedSmokingHabits ?? this.selectedSmokingHabits,
      dealbreakers: dealbreakers ?? this.dealbreakers,
      selectedDealbreakers: selectedDealbreakers ?? this.selectedDealbreakers,
      hobbiesInterests: hobbiesInterests ?? this.hobbiesInterests,
      selectedHobbiesInterests:
          selectedHobbiesInterests ?? this.selectedHobbiesInterests,
      politicalViews: politicalViews ?? this.politicalViews,
      religiousViews: religiousViews ?? this.religiousViews,
      ethnicity: ethnicity ?? this.ethnicity,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      occupation: occupation ?? this.occupation,
      serviceProvided: serviceProvided ?? this.serviceProvided,
      governmentProgram: governmentProgram ?? this.governmentProgram,
      schoolName: schoolName ?? this.schoolName,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      creditScore: creditScore ?? this.creditScore,
      creditReportOrdered: creditReportOrdered ?? this.creditReportOrdered,
      occupantType: occupantType ?? this.occupantType,
      rentContribution: rentContribution ?? this.rentContribution,
      relationship: relationship ?? this.relationship,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  @override
  List<Object?> get props => [
    firstName,
    middleName,
    surname,
    gender,
    dateOfBirth,
    showConfirmationDialog,
    isProfileSaved,
    isLoading,
    isSavingPreferences,
    isUploadingProfilePhoto,
    isLoadingPreferences,
    fetchedPreferences,
    profilePhotoUrl,
    selectedCity,
    selectedCities,
    searchLocality,
    localities,
    selectedPropertyTypes,
    minPrice,
    maxPrice,
    profileImagePath,
    moveInDate,
    leaseDuration,
    selectedBedroom,
    selectedBathroom,
    selectedParking,
    furnishedType,
    selectedPropertyFeatures,
    selectedIncludedUtilities,
    findRoommate,
    showPropertyFeatures,
    showIncludedUtilities,
    showAllFeatures,
    priceRangeStart,
    priceRangeEnd,
    selectedMoveInDate,
    workSetup,
    selectedWorkSetups,
    sleepSchedule,
    selectedSleepSchedules,
    lifestyle,
    selectedLifestyles,
    cleanliness,
    selectedCleanliness,
    socialPreferences,
    guestHosting,
    quietHours,
    cleanlinessLevel,
    choreSplitting,
    kitchenHabits,
    selectedKitchenHabits,
    dietaryNeeds,
    currentPets,
    acceptablePets,
    selectedAcceptablePets,
    petBoundaries,
    selectedPetBoundaries,
    petAllergies,
    selectedPetAllergies,
    socialVibe,
    communicationStyle,
    smokingHabits,
    selectedSmokingHabits,
    dealbreakers,
    selectedDealbreakers,
    hobbiesInterests,
    selectedHobbiesInterests,
    politicalViews,
    religiousViews,
    ethnicity,
    sourceOfIncome,
    occupation,
    serviceProvided,
    governmentProgram,
    schoolName,
    monthlyIncome,
    creditScore,
    creditReportOrdered,
    occupantType,
    rentContribution,
    relationship,
    email,
    phoneNumber,
  ];
}
