import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_preferences_page.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/roommate_profile_preview_page.dart';
import 'package:revun/app_pages/roomates/widgets/mystays_property_features.dart';
import 'package:revun/app_pages/roomates/widgets/roomates_property_included.dart';
import 'package:revun/app_pages/roomates/widgets/roomates_property_furnishing.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class PropertyPreferencesStep3Page extends StatefulWidget {
  final bool? isEdit;
  final bool? isPropertyPreferences;
  const PropertyPreferencesStep3Page({
    super.key,
    required this.isEdit,
    this.isPropertyPreferences,
  });

  @override
  State<PropertyPreferencesStep3Page> createState() =>
      _PropertyPreferencesStep3PageState();
}

class _PropertyPreferencesStep3PageState
    extends State<PropertyPreferencesStep3Page> {
  // Property furnishing options
  final List<String> furnishingOptions = [
    'Fully Furnished',
    'Semi-Furnished',
    'Unfurnished',
    'Flexible',
  ];

  // Property features by category
  final Map<String, List<String>> propertyFeatures = {
    "Parking & Transportation": [
      "Remote garage",
      "Visitors parking",
      "Parking garage",
      "Subway access",
      "Bus transit",
      "Car wash",
      "EV charging station",
      "Bike storage",
      "Parking security",
      "Wheelchair Access",
    ],
    "Outdoor Amenities": [
      "Barbecue area",
      "Rooftop Patio",
      "Outdoor Pool",
      "Outdoor Games",
      "Patio",
      "Child Play Area",
      "Cabanas",
      "Fire pit",
      "Jacuzzi",
      "Garden/Lawn",
      "Sports Facilities",
      "Outdoor light",
      "Fencing",
    ],
    "Recreational Amenities": [
      "Meeting room",
      "Gym",
      "Games room",
      "Library",
      "Billiards room",
      "Steam room",
      "Basketball",
      "Indoor pool",
      "Piano lounge",
      "Child play area",
      "Golf Range",
      "Yoga/Pilates Room",
      "Rec Room",
      "Party room",
      "Movie room",
      "Whirlpool",
      "Sauna",
      "Outdoor pool",
      "Tennis",
      "Bowling alley",
      "Mini Bar",
    ],
    "Laundry & HVAC": [
      "Central HVAC",
      "Heating & A/C Unit",
      "Washer & Dryer",
      "Water Heater Tank",
    ],
  };

  // Included Utilities data (separate from Property Features)
  final Map<String, List<String>> includedUtilities = {
    "Included Utilities": [
      "Electricity",
      "Water",
      "Gas",
      "Hot water tank",
      "Internet",
      "Cable TV",
    ],
  };

  String? selectedFurnishing;
  bool showMoreUtilities = false;

  @override
  void initState() {
    super.initState();
    print("widget.isEdit: ${widget.isEdit}");
  }

  Future<void> _handleSaveAndNext(
    BuildContext context,
    RoommateProfileState state,
  ) async {
    // Save preferences to API for step 3
    await context.read<RoommateProfileCubit>().saveRoommatePreferences(
      pageType: 'property_preferences_step3',
    );

    if (widget.isEdit != true) {
      // Navigate to roommate preferences page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RoommatePreferencesPage(isEdit: widget.isEdit),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => RoommateProfilePreviewPage(
                isEdit: widget.isEdit,
                isPropertyPreferences: widget.isPropertyPreferences,
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).propertyPreferencesTitle,

        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          RoommatePreferencesPage(isEdit: widget.isEdit),
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context).skip,
              style: AppTextStyleSU.regular14(
                AppColors.primaryColor,
                isUnderline: true,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            // Hero Image
            Container(
              height: 220.h,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(ImagePath.propertyPreferenceStep3Image),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RoomatesPropertyFurnishing(),
            ),

            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: MyStaysPropertyFeatures(
                propertyFeatures: propertyFeatures,
                title: AppLocalizations.of(context).propertyFeaturesTitle,
              ),
            ),

            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RoomatesIncludedUtilities(
                includedUtilities: includedUtilities,
              ),
            ),
            // Space for bottom button
          ],
        ),
      ),
      bottomNavigationBar:
          BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
            builder: (context, state) {
              // Check if form is valid
              bool isFormValid =
                  state.furnishedType != null &&
                  (state.selectedPropertyFeatures.isNotEmpty ||
                      state.selectedIncludedUtilities.isNotEmpty);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: AppCommonButton(
                      width: double.infinity,
                      height: 50.h,
                      text: '',
                      onPressed:
                          (isFormValid && !state.isSavingPreferences)
                              ? () {
                                _handleSaveAndNext(context, state);
                              }
                              : () {},
                      borderColor:
                          isFormValid
                              ? AppColors.primaryColor
                              : AppColors.lightGrayBorderColor,
                      backgroundColor:
                          isFormValid
                              ? AppColors.primaryColor
                              : AppColors.lightGrayBorderColor,
                      child:
                          state.isSavingPreferences
                              ? const LoadingIndicator()
                              : Text(
                                AppLocalizations.of(context).roommateSaveAndNext,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: PercentageStepIndicator(
                      currentStep: 3,
                      totalSteps: 5,
                      percentageCompleted: 0,
                    ),
                  ),
                  20.verticalSpace,
                ],
              );
            },
          ),
    );
  }
}

class PropertyFeature {
  final String name;
  final String iconName;
  bool isSelected;

  PropertyFeature(this.name, this.iconName, this.isSelected);
}
