import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/map_state.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/debouncer.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/text_field_storage.dart';

class PropertyLocationWidget extends StatefulWidget {
  final ValueChanged<List<FocusNode>>? onFocusNodesReady;

  const PropertyLocationWidget({super.key, this.onFocusNodesReady});

  @override
  State<PropertyLocationWidget> createState() => LocationSectionWidgetState();
}

class LocationSectionWidgetState extends State<PropertyLocationWidget> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final FocusNode cityFocusNode = FocusNode();
  final FocusNode localitiesFocusNode = FocusNode();
  // List<String> citySuggestions = [];
  List<String> localitiesSuggestions = [];
  bool showSuggestions = false;
  bool showLocalitiesSuggestions = false;
  final Debouncer _debouncer = Debouncer(milliseconds: 500);

  final List<String> availableLocalities = [
    "Queen St",
    "Portland St",
    "King St",
    "Main St",
    "Broadway",
    "First Ave",
    "Second Ave",
    "Third Ave",
    "Fourth Ave",
    "Fifth Ave",
    "University Ave",
    "College St",
    "Bloor St",
    "Yonge St",
    "Bay St",
    "Church St",
    "Jarvis St",
    "Sherbourne St",
    "Parliament St",
    "Cherry St",
    "Front St",
    "Wellington St",
    "Adelaide St",
    "Richmond St",
    "Dundas St",
    "Gerrard St",
    "Carlton St",
    "Wellesley St",
    "Charles St",
    "Harbord St",
    "College Park",
    "Eaton Centre",
    "CN Tower",
    "Union Station",
    "St. Lawrence Market",
    "Distillery District",
    "Harbourfront",
    "Waterfront",
    "Financial District",
    "Entertainment District",
  ];

  @override
  void initState() {
    super.initState();
    // Load initial values from local storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadStoredValues();
        widget.onFocusNodesReady?.call([cityFocusNode, localitiesFocusNode]);
      }
    });

    // Add focus listener for localities field
    localitiesFocusNode.addListener(() {
      if (localitiesFocusNode.hasFocus) {
        // Show suggestions when field is focused
        final currentState = context.read<RoommateProfileCubit>().state;
        if ((currentState.localities ?? []).length < 3) {
          final filtered =
              availableLocalities
                  .where(
                    (locality) =>
                        !(currentState.localities ?? []).contains(locality),
                  ) // Exclude already selected
                  .take(5)
                  .toList();
          setState(() {
            showLocalitiesSuggestions = filtered.isNotEmpty;
            localitiesSuggestions = filtered;
          });
        }
      } else {
        setState(() {
          showLocalitiesSuggestions = false;
          localitiesSuggestions = [];
        });
      }
    });
  }

  Future<void> _loadStoredValues() async {
    final cityText = await TextFieldStorage.getCityText();
    final localitiesText = await TextFieldStorage.getLocalitiesText();

    if (mounted) {
      // Restore city field value
      if (cityText.isNotEmpty) {
        cityController.text = cityText;
      }

      // Restore localities field values
      if (localitiesText.isNotEmpty) {
        searchController.text = localitiesText;
      }
    }
  }

  // Method to save current text field values
  Future<void> saveCurrentValues() async {
    await TextFieldStorage.saveCityText(cityController.text);
    await TextFieldStorage.saveLocalitiesText(searchController.text);
  }

  // Method to clear text fields (called from clear all)
  void clearTextFields() {
    cityController.clear();
    searchController.clear();
  }

  @override
  void dispose() {
    searchController.dispose();
    cityController.dispose();
    cityFocusNode.dispose();
    localitiesFocusNode.dispose();
    super.dispose();
  }

  void _selectCity(String city) {
    setState(() {
      cityController.text = city; // Show selected city in field
      showSuggestions = false;
      // citySuggestions = [];
    });
    // Save city to local storage
    TextFieldStorage.saveCityText(city);
    context.read<RoommateProfileCubit>().updateSelectedCity(city);
    cityFocusNode.unfocus();
  }

  void _selectLocality(String locality) {
    // Check if we already have 3 selected locations
    final currentState = context.read<RoommateProfileCubit>().state;
    if ((currentState.localities ?? []).length >= 3) {
      // Show a message or just return without adding
      print('Maximum 3 locations allowed');
      return;
    }

    // Check if locality is already selected
    if ((currentState.localities ?? []).contains(locality)) {
      print('Location already selected');
      return;
    }

    setState(() {
      searchController.clear(); // Clear the field after selection
      showLocalitiesSuggestions = false;
      localitiesSuggestions = [];
    });
    // Add locality to selected locations
    context.read<RoommateProfileCubit>().addLocation(locality);
    // Save localities text to local storage
    TextFieldStorage.saveLocalitiesText("");
    localitiesFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    // print(
    //   'Building - showSuggestions: $showSuggestions, citySuggestions: ${citySuggestions.length}',
    // );
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            // Close suggestions when tapping outside
            setState(() {
              showSuggestions = false;
              showLocalitiesSuggestions = false;
            });
            cityFocusNode.unfocus();
            localitiesFocusNode.unfocus();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // City Text Field
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: cityController,
                builder: (context, value, child) {
                  return AppTextField(
                    controller: cityController,
                    focusNode: cityFocusNode,
                    hintText: AppLocalizations.of(context).locationSearchCity,
                    borderRadius: 8.r,
                    borderColor: AppColors.backButtonBorderColor,
                    focusedColor: AppColors.backButtonBorderColor,
                    hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
                    prefixIcon:
                        value.text.isNotEmpty
                            ? SvgPicture.asset(
                              ImagePath.location1,
                              fit: BoxFit.scaleDown,
                              height: 20,
                              width: 20,
                            )
                            : SvgPicture.asset(
                              ImagePath.location2,
                              fit: BoxFit.scaleDown,
                              height: 20,
                              width: 20,
                            ),
                    suffixIcon:
                        value.text.isNotEmpty
                            ? Padding(
                              padding: const EdgeInsets.all(12),
                              child: GestureDetector(
                                onTap: () {
                                  // Clear city selection and field
                                  context
                                      .read<RoommateProfileCubit>()
                                      .updateSelectedCity("");
                                  cityController.clear();
                                  // Clear from local storage
                                  TextFieldStorage.saveCityText("");
                                  setState(() {
                                    showSuggestions = false;
                                    // citySuggestions = [];
                                  });
                                  cityFocusNode.unfocus();
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.unselectedStar,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.clear,
                                    color: AppColors.textWhiteColor,
                                    size: 16,
                                  ),
                                ),
                              ),
                            )
                            : null,
                    onChanged: (value) {
                      context.read<RoommateProfileCubit>().updateSelectedCity(
                        value,
                      );
                      // Save city text as user types
                      TextFieldStorage.saveCityText(value);
                      _debouncer.run(() {
                        context.read<MapCubit>().fetchCitySuggestions(value);
                        setState(() {
                          showSuggestions = true;
                          // citySuggestions = filtered;
                        });
                      });
                      // if (value.isNotEmpty) {
                      //   final filtered =
                      //       availableCities
                      //           .where(
                      //             (city) => city.toLowerCase().contains(
                      //               value.toLowerCase(),
                      //             ),
                      //           )
                      //           .take(5)
                      //           .toList();
                      //
                      //   setState(() {
                      //     showSuggestions = filtered.isNotEmpty;
                      //     citySuggestions = filtered;
                      //   });
                      //   print(
                      //     'Suggestions updated: showSuggestions=$showSuggestions, count=${filtered.length}',
                      //   );
                      // } else {
                      //   setState(() {
                      //     showSuggestions = false;
                      //     citySuggestions = [];
                      //   });
                      // }
                    },
                  );
                },
              ),
              20.verticalSpace,
              // City Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      ["Toronto", "Mississauga", "Ottawa", "Vaughan"].map((
                        city,
                      ) {
                        return GestureDetector(
                          onTap: () => _selectCity(city),
                          child: Container(
                            margin: EdgeInsets.only(right: 16.w),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.textWhiteColor,
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color:
                                    state.selectedCity == city
                                        ? AppColors.primaryColor
                                        : AppColors.outlineBorderColor,
                              ),
                            ),
                            child: Text(
                              city,
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
              20.verticalSpace,
              // Search Localities
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: searchController,
                builder: (context, value, child) {
                  return AppTextField(
                    controller: searchController,
                    focusNode: localitiesFocusNode,
                    prefixIcon:
                        value.text.isNotEmpty
                            ? SvgPicture.asset(
                              ImagePath.location1,
                              fit: BoxFit.scaleDown,
                              height: 20,
                              width: 20,
                            )
                            : SvgPicture.asset(
                              ImagePath.location2,
                              fit: BoxFit.scaleDown,
                              height: 20,
                              width: 20,
                            ),

                    hintText:
                        AppLocalizations.of(
                          context,
                        ).locationSearchLocalitiesOrLandmarks,
                    borderRadius: 8.r,
                    focusedColor: AppColors.backButtonBorderColor,
                    hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
                    borderColor: AppColors.backButtonBorderColor,
                    onChanged: (value) {
                      // Save localities text as user types
                      TextFieldStorage.saveLocalitiesText(value);

                      // Check if we already have 3 selected locations
                      final currentState =
                          context.read<RoommateProfileCubit>().state;
                      if ((currentState.localities ?? []).length >= 3) {
                        setState(() {
                          showLocalitiesSuggestions = false;
                          localitiesSuggestions = [];
                        });
                        return;
                      }

                      if (value.isNotEmpty) {
                        final filtered =
                            availableLocalities
                                .where(
                                  (locality) =>
                                      locality.toLowerCase().contains(
                                        value.toLowerCase(),
                                      ) &&
                                      !(currentState.localities ?? []).contains(
                                        locality,
                                      ), // Exclude already selected
                                )
                                .take(5)
                                .toList();

                        setState(() {
                          showLocalitiesSuggestions = filtered.isNotEmpty;
                          localitiesSuggestions = filtered;
                        });
                        print(
                          'Localities suggestions updated: showLocalitiesSuggestions=$showLocalitiesSuggestions, count=${filtered.length}',
                        );
                      } else {
                        // Show all localities when field is empty (for easy selection)
                        final filtered =
                            availableLocalities
                                .where(
                                  (locality) =>
                                      !(currentState.localities ?? []).contains(
                                        locality,
                                      ),
                                ) // Exclude already selected
                                .take(5)
                                .toList();
                        setState(() {
                          showLocalitiesSuggestions = filtered.isNotEmpty;
                          localitiesSuggestions = filtered;
                        });
                      }
                    },
                  );
                },
              ),

              // Localities Suggestions Dropdown - Full width overlay
              if (showLocalitiesSuggestions)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColors.outlineBorderColor,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Show limit message if 3 locations are selected
                      if ((state.localities ?? []).length >= 3)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.lightText,
                                size: 16,
                              ),
                              8.horizontalSpace,
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).locationMaximumThreeLocationsSelected,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.lightText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        // Show suggestions
                        ...localitiesSuggestions.map((locality) {
                          return GestureDetector(
                            onTap: () => _selectLocality(locality),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: AppColors.outlineBorderColor
                                        .withOpacity(0.2),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: AppColors.primaryColor,
                                    size: 16,
                                  ),
                                  8.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      locality,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                    ],
                  ),
                ),
              if ((state.localities ?? []).isNotEmpty) 12.verticalSpace,
              // Selected Locations
              if ((state.localities ?? []).isNotEmpty)
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children:
                      (state.localities ?? []).map((location) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: AppColors.outlineBorderColor,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                location,
                                style: AppTextStyleSU.regular12(
                                  AppColors.primaryColor,
                                ),
                              ),
                              12.horizontalSpace,
                              GestureDetector(
                                onTap:
                                    () => context
                                        .read<RoommateProfileCubit>()
                                        .removeLocation(location),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.unselectedStar,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: 12,
                                    color: AppColors.textWhiteColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                ),
            ],
          ),
        );
      },
    );
  }
}
