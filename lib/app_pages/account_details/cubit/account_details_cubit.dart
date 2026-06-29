import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_state.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/models/source_of_income_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

class AccountDetailsCubit extends Cubit<AccountDetailsState> {
  AccountDetailsCubit() : super(AccountDetailsState()) {
    print(
      'AccountDetailsCubit created with initial state - isLoading: ${state.isLoading}',
    );
  }

  /// Fetch account information from API
  Future<void> fetchAccountInformation() async {
    try {
      // Set loading state to true
      print('Setting loading to true...');
      emit(state.copyWith(isLoading: true));
      print('Loading state set to: ${state.isLoading}');

      final response = await AccountDetailsService.getAccountInformation();
      print('API response received: $response');

      if (response != null && response.success == true) {
        // Update state with API data
        print('Setting loading to false and updating progress...');

        // Debug: Check rent amount in API response
        print('=== API Response Debug ===');
        print('Full response: $response');
        print('Current Residence data: ${response.data?.currentResidence}');
        if (response.data?.currentResidence != null) {
          print(
            'Rent Amount from API: ${response.data!.currentResidence!.rentAmount}',
          );
          print(
            'Rent Amount type: ${response.data!.currentResidence!.rentAmount.runtimeType}',
          );
          print(
            'Rent Amount is null: ${response.data!.currentResidence!.rentAmount == null}',
          );
          print(
            'Rent Amount is 0: ${response.data!.currentResidence!.rentAmount == 0}',
          );
          print(
            'Full CurrentResidence object: ${response.data!.currentResidence!.toJson()}',
          );
        }

        // Calculate progress values based on data availability
        double personalInfoProgress = _calculatePersonalInfoProgress(
          response.data?.personalInformation,
        );
        double currentResidenceProgress = _calculateCurrentResidenceProgress(
          response.data?.currentResidence,
        );
        double sourceOfIncomeProgress = _calculateSourceOfIncomeProgress(
          response.data?.sourceOfIncome,
        );
        double petsProgress = _calculatePetsProgress(response.data?.pets);

        double vehiclesProgress = _calculateVehiclesProgress(
          response.data?.vehicles,
        );
        double documentsProgress = _calculateDocumentsProgress(
          response.data?.documents,
        );
        double bankDetailsProgress = _calculateBankDetailsProgress(
          response.data?.bankDetails,
        );

        double emergencyContactProgress = _calculateEmergencyContactProgress(
          response.data?.emergencyContact,
        );
        double referenceInfoProgress = _calculateReferenceInfoProgress(
          response.data?.references,
        );

        double introVideoProgress = _calculateIntroductoryVideoProgress(
          response.data?.introductoryVideo,
        );

        print("---------${introVideoProgress}");
        emit(
          state.copyWith(
            personalInfoProgress: personalInfoProgress,
            currentResidenceProgress: currentResidenceProgress,
            sourceOfIncomeProgress: sourceOfIncomeProgress,
            referencesProgress: referenceInfoProgress,
            // Not available in current model
            emergencyContactProgress: emergencyContactProgress,
            // Not available in current model
            vehiclesProgress: vehiclesProgress,
            petsProgress: petsProgress,
            documentsProgress: documentsProgress,
            bankDetailsProgress: bankDetailsProgress,
            introVideoProgress: introVideoProgress,
            // Not available in current model
            isLoading: false,
            // Set loading to false after success
            // Store API data for auto-fill purposes
            accountData: response.data,
          ),
        );
        print('Loading state set to: ${state.isLoading}');
        print('Progress values calculated:');
        print('Personal Info: $personalInfoProgress');
        print('Current Residence: $currentResidenceProgress');
        print('Source of Income: $sourceOfIncomeProgress');
        print('Vehicles: $vehiclesProgress');
        print('Pets: $petsProgress');
        print('Documents: $documentsProgress');
        print('Bank Details: $bankDetailsProgress');

        print('Account information fetched successfully: ${response.data}');
      } else {
        // Set loading to false even if API fails
        print('API failed, setting loading to false...');
        emit(state.copyWith(isLoading: false));
        print('Loading state set to: ${state.isLoading}');
        print('Failed to fetch account information');
      }
    } catch (e) {
      // Set loading to false on error
      print('API error, setting loading to false...');
      emit(state.copyWith(isLoading: false));
      print('Loading state set to: ${state.isLoading}');
      print('Error fetching account information: $e');
    }
  }

  void onPersonalInformationTap() {
    NavigationService.navigateTo(AppRoutes.personalInformationView);
  }

  /// Upload the cropped profile photo. Shows the local file instantly for a
  /// snappy preview, then returns the new network URL from the API so callers
  /// can propagate it everywhere (e.g. AuthCubit). Returns null on failure.
  Future<String?> uploadProfilePhoto(File imageFile) async {
    // Instant local preview while the upload is in flight.
    emit(
      state.copyWith(
        localProfilePhotoPath: imageFile.path,
        isUploadingPhoto: true,
      ),
    );

    try {
      final response = await AuthServices.uploadProfilePhoto(imageFile);
      // Backend returns the new URL at data.photo_url (and also
      // data.tenant.profile_photo) — fall back across both.
      final data = response?['data'] as Map<String, dynamic>?;
      final String? url =
          (data?['photo_url'] ??
                  (data?['tenant'] as Map<String, dynamic>?)?['profile_photo'])
              as String?;

      emit(
        state.copyWith(
          isUploadingPhoto: false,
          profilePhotoUrl: (url != null && url.isNotEmpty) ? url : null,
        ),
      );
      return (url != null && url.isNotEmpty) ? url : null;
    } catch (e) {
      print('Error uploading profile photo: $e');
      emit(state.copyWith(isUploadingPhoto: false));
      return null;
    }
  }

  /// Get stored account data for auto-fill purposes
  AccountData? getAccountData() {
    return state.accountData;
  }

  /// Get personal information data for auto-fill
  PersonalInformation? getPersonalInformation() {
    return state.accountData?.personalInformation;
  }

  Reference? getReference() {
    return state.accountData?.references;
  }

  BankDetails? getBankDetails() {
    return state.accountData?.bankDetails;
  }

  EmergencyContact? getEmergencyContact() {
    return state.accountData?.emergencyContact;
  }

  // --- Time Known (local state only) ---
  void saveReferenceTimeKnown(String? value) {
    emit(state.copyWith(referenceTimeKnown: value));
  }

  String? getReferenceTimeKnown() => state.referenceTimeKnown;

  void saveEmergencyTimeKnown(String? value) {
    emit(state.copyWith(emergencyTimeKnown: value));
  }

  String? getEmergencyTimeKnown() => state.emergencyTimeKnown;

  /// Get current residence data for auto-fill
  CurrentResidence? getCurrentResidence() {
    return state.accountData?.currentResidence;
  }

  /// All saved residences (the API returns `current_residence` as a list). The
  /// summary screen renders one card per entry.
  List<CurrentResidence> getCurrentResidences() {
    return state.accountData?.currentResidences ?? const [];
  }

  void onCurrentResidenceTap() {
    // // Always open the property-type step (start of the residence flow).
    // NavigationService.navigateTo(AppRoutes.propertyStepOne);

    //Previous behaviour: show the summary if an address was already saved.
    final residence = getCurrentResidence();
    final hasAddress = residence?.addressLine1?.isNotEmpty == true;
    if (hasAddress) {
      NavigationService.navigateTo(AppRoutes.currentResidenceSummary);
    } else {
      NavigationService.navigateTo(AppRoutes.propertyStepOne);
    }
  }

  void onSourceOfIncomeTap() {
    NavigationService.navigateTo(
      AppRoutes.sourceOfIncomeView,
      arguments: {'hideContinueButton': true},
    );
  }

  void onReferencesTap() {
    NavigationService.navigateTo(AppRoutes.referencesView);
  }

  void onEmergencyContactTap() {
    NavigationService.navigateTo(AppRoutes.emergencyContactView);
  }

  void onVehiclesTap() {
    NavigationService.navigateTo(AppRoutes.vehiclesView);
  }

  void onPetsTap() {
    NavigationService.navigateTo(AppRoutes.petsView);
  }

  void onDocumentsTap() {
    NavigationService.navigateTo(AppRoutes.documentsView);
  }

  void onBankDetailsTap() {
    NavigationService.navigateTo(AppRoutes.bankDetailsView);
  }

  void onIntroductoryVideoTap() {
    NavigationService.navigateTo(AppRoutes.introductoryVideoView);
  }

  /// Calculate personal information progress based on filled fields
  double _calculatePersonalInfoProgress(PersonalInformation? personalInfo) {
    if (personalInfo == null) return 0.0;

    int filledFields = 0;
    int totalFields = 15; // Total number of fields in PersonalInformation

    if (personalInfo.firstName?.isNotEmpty == true) filledFields++;
    if (personalInfo.middleName?.isNotEmpty == true) filledFields++;
    if (personalInfo.surName?.isNotEmpty == true) filledFields++;
    if (personalInfo.email?.isNotEmpty == true) filledFields++;
    if (personalInfo.mobileNumber?.isNotEmpty == true) filledFields++;
    if (personalInfo.countryCode?.isNotEmpty == true) filledFields++;
    if (personalInfo.gender?.isNotEmpty == true) filledFields++;
    if (personalInfo.maritalStatus?.isNotEmpty == true) filledFields++;
    if (personalInfo.creditScore?.isNotEmpty == true) filledFields++;
    if (personalInfo.governmentIdName?.isNotEmpty == true) filledFields++;
    if (personalInfo.governmentIdNumber?.isNotEmpty == true) filledFields++;
    if (personalInfo.socialInsuranceNumber?.isNotEmpty == true) filledFields++;
    if (personalInfo.createdAt?.isNotEmpty == true) filledFields++;
    if (personalInfo.updatedAt?.isNotEmpty == true) filledFields++;
    if (personalInfo.id?.isNotEmpty == true) filledFields++;

    return filledFields / totalFields;
  }

  /// Calculate current residence progress based on filled fields
  double _calculateCurrentResidenceProgress(
    CurrentResidence? currentResidence,
  ) {
    if (currentResidence == null) return 0.0;

    int filledFields = 0;
    int totalFields = 22; // Total number of fields in CurrentResidence

    if (currentResidence.housingStatus?.isNotEmpty == true) filledFields++;
    if (currentResidence.livingSince?.isNotEmpty == true) filledFields++;
    if (currentResidence.addressLine1?.isNotEmpty == true) filledFields++;
    if (currentResidence.addressLine2?.isNotEmpty == true) filledFields++;
    if (currentResidence.city?.isNotEmpty == true) filledFields++;
    if (currentResidence.province?.isNotEmpty == true) filledFields++;
    if (currentResidence.postalCode?.isNotEmpty == true) filledFields++;
    if (currentResidence.country?.isNotEmpty == true) filledFields++;
    if (currentResidence.landlordFirstName?.isNotEmpty == true) filledFields++;
    if (currentResidence.landlordLastName?.isNotEmpty == true) filledFields++;
    if (currentResidence.landlordPhoneNumber?.isNotEmpty == true)
      filledFields++;
    if (currentResidence.landlordCountryCode?.isNotEmpty == true)
      filledFields++;
    if (currentResidence.landlordEmail?.isNotEmpty == true) filledFields++;
    if (currentResidence.rentAmount != null) filledFields++;
    if (currentResidence.mortgageAmount != null) filledFields++;
    if (currentResidence.paymentObligation != null) filledFields++;
    if (currentResidence.bedroom != null) filledFields++;
    if (currentResidence.bathroom != null) filledFields++;
    if (currentResidence.createdAt?.isNotEmpty == true) filledFields++;
    if (currentResidence.updatedAt?.isNotEmpty == true) filledFields++;
    if (currentResidence.id?.isNotEmpty == true) filledFields++;
    if (currentResidence.tenantId?.isNotEmpty == true) filledFields++;

    return filledFields / totalFields;
  }

  double _calculateSourceOfIncomeProgress(List<SourceOfIncomeModel>? incomes) {
    if (incomes == null || incomes.isEmpty) return 0.0;

    // Take only the first income for simplicity. The list holds typed
    // SourceOfIncomeModel objects (not raw maps), so read the field directly.
    final first = incomes.first;

    int filled = 0;
    int totalFields = 1;

    if (first.sourceOfIncome?.isNotEmpty == true) filled++;

    return filled / totalFields;
  }

  /// Calculate bank details progress
  double _calculateBankDetailsProgress(BankDetails? bankDetails) {
    if (bankDetails == null) return 0.0;

    int filledFields = 0;
    int totalFields = 5; // Total number of fields in BankDetails

    if (bankDetails.accountNumber?.isNotEmpty == true) filledFields++;
    if (bankDetails.bankName?.isNotEmpty == true) filledFields++;
    if (bankDetails.accountHolderName?.isNotEmpty == true) filledFields++;
    if (bankDetails.directDepositForm?.isNotEmpty == true) filledFields++;
    if (bankDetails.institutionNumber?.isNotEmpty == true) filledFields++;

    return filledFields / totalFields;
  }

  double _calculateReferenceInfoProgress(Reference? reference) {
    if (reference == null) return 0.0;

    int filledFields = 0;
    int totalFields = 5; // total fields in Reference model

    if (reference.firstName?.isNotEmpty == true) filledFields++;
    if (reference.lastName?.isNotEmpty == true) filledFields++;
    if (reference.email?.isNotEmpty == true) filledFields++;
    if (reference.mobileNumber?.isNotEmpty == true) filledFields++;
    // if (reference.countryCode?.isNotEmpty == true) filledFields++;
    if (reference.relationship?.isNotEmpty == true) filledFields++;

    return filledFields / totalFields;
  }

  double _calculateEmergencyContactProgress(EmergencyContact? contact) {
    if (contact == null) return 0.0;

    int filledFields = 0;
    int totalFields = 5; // total fields in EmergencyContact model

    if (contact.firstName?.isNotEmpty == true) filledFields++;
    if (contact.lastName?.isNotEmpty == true) filledFields++;
    if (contact.email?.isNotEmpty == true) filledFields++;
    if (contact.mobileNumber?.isNotEmpty == true) filledFields++;
    if (contact.countryCode?.isNotEmpty == true) filledFields++;
    if (contact.relationship?.isNotEmpty == true) filledFields++;

    return filledFields / totalFields;
  }

  double _calculatePetsProgress(List<dynamic>? pets) {
    print("----start  $pets");
    if (pets == null || pets.isEmpty) return 0.0;

    // Take only the first pet (as a Map)
    final first = pets.first;
    if (first is! Map<String, dynamic>) return 0.0;

    int filled = 0;
    int totalFields = 6;

    if (first['has_pet'] == true) filled++;
    if ((first['pet_type'] as String?)?.isNotEmpty == true) filled++;
    if ((first['breed_type'] as String?)?.isNotEmpty == true) filled++;
    if ((first['weight']?.toString().isNotEmpty ?? false)) filled++;
    if ((first['gender'] as String?)?.isNotEmpty == true) filled++;
    if (first['is_neutered'] != null) filled++;

    print("--=---$filled ---------$totalFields ---${filled / totalFields}");
    return filled / totalFields;
  }

  double _calculateVehiclesProgress(List<dynamic>? vehicles) {
    if (vehicles == null || vehicles.isEmpty) return 0.0;

    // Take the first vehicle for simplicity
    final first = vehicles.first;
    if (first is! Map<String, dynamic>) return 0.0;

    int filled = 0;
    int totalFields = 5; // type, make, model, license_plate, car_ownership

    if ((first['type'] as String?)?.isNotEmpty == true) filled++;
    if ((first['make'] as String?)?.isNotEmpty == true) filled++;
    if ((first['model'] as String?)?.isNotEmpty == true) filled++;
    if ((first['license_plate'] as String?)?.isNotEmpty == true) filled++;
    if ((first['car_ownership'] as String?)?.isNotEmpty == true) filled++;

    return filled / totalFields;
  }

  double _calculateIntroductoryVideoProgress(List<IntroductoryVideo>? videos) {
    if (videos == null || videos.isEmpty) return 0.0;

    final video = videos.first;

    int filled = 0;
    int totalFields = 2; // url + file_name

    if ((video.url ?? '').isNotEmpty) filled++;
    if ((video.fileName ?? '').isNotEmpty) filled++;

    return filled / totalFields;
  }

  double _calculateDocumentsProgress(List<dynamic>? documents) {
    if (documents == null || documents.isEmpty) return 0.0;

    print("-----${documents.length}");
    int totalFields = 17; // url + file_name

    // Count only documents that actually have a file uploaded
    int uploadedCount =
        documents.where((doc) {
          final file = doc['url'];
          return file != null && file.toString().isNotEmpty;
        }).length;

    // Progress ratio (from 0.0 to 1.0)
    print(
      "-----${totalFields}----${totalFields}--${uploadedCount / totalFields}",
    );
    return uploadedCount / totalFields;
  }
}
