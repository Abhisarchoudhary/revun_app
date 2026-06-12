import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/date_picker_field.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/roomates/screens/skiable_pages/skiable_pages/property_preferences_step3.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';

class PropertyPreferencesStep2Page extends StatefulWidget {
  final bool? isPropertyPreferences;
  final bool? isEdit;
  const PropertyPreferencesStep2Page({
    super.key,
    required this.isEdit,
    this.isPropertyPreferences,
  });

  @override
  State<PropertyPreferencesStep2Page> createState() =>
      _PropertyPreferencesStep2PageState();
}

class _PropertyPreferencesStep2PageState
    extends State<PropertyPreferencesStep2Page> {
  DateTime? selectedMoveInDate;
  String? selectedLeaseDuration;
  int bedroomCount = 0;
  int bathroomCount = 0; // 0 means "Any"
  int parkingCount = 0; // 0 means "Any"
  bool bathroomInteracted = false;
  bool parkingInteracted = false;

  // Text controller for date picker
  final TextEditingController _moveInDateController = TextEditingController();

  final List<String> leaseDurations = [
    "1-3 months",
    "3-6 months",
    "6-12 months",
    "12-24 months",
    "24+ months",
  ];

  @override
  void initState() {
    super.initState();
    // Load data from cubit state if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final cubit = context.read<RoommateProfileCubit>();
        final state = cubit.state;

        setState(() {
          if (state.moveInDate != null) {
            selectedMoveInDate = state.moveInDate;
            // Format date for the controller
            final formattedDate =
                "${state.moveInDate!.day}/${state.moveInDate!.month}/${state.moveInDate!.year}";
            _moveInDateController.text = formattedDate;
          }

          if (state.leaseDuration != null) {
            selectedLeaseDuration = state.leaseDuration;
          }

          if (state.selectedBedroom > 0) {
            bedroomCount = state.selectedBedroom;
          }

          if (state.selectedBathroom > 0) {
            bathroomCount = state.selectedBathroom;
          }

          if (state.selectedParking > 0) {
            parkingCount = state.selectedParking;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _moveInDateController.dispose();
    super.dispose();
  }

  // Check if at least 3 values are filled
  bool get isFormValid {
    int filledCount = 0;

    if (selectedMoveInDate != null) filledCount++;
    if (selectedLeaseDuration != null) filledCount++;
    if (bedroomCount > 0) filledCount++;
    // For bathrooms and parking, only count if they have a value > 0
    // 0 means "Any" which is the default, so don't count it unless user explicitly selected it
    if (bathroomCount > 0) filledCount++;
    if (parkingCount > 0) filledCount++;

    return filledCount >= 3;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).roommatePropertyPreferences,
      ),
      body: SingleChildScrollView(
        // padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            // Hero Image
            Container(
              height: 200.h,
              width: double.infinity,
              decoration: BoxDecoration(
                // borderRadius: BorderRadius.circular(12.r),
                image: DecorationImage(
                  image: AssetImage(ImagePath.propertyPreferenceStep2Image),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            24.verticalSpace,

            // All fields in a single column with proper spacing
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Move-In Date
                  _buildMoveInDateField(),

                  24.verticalSpace,

                  // Lease Duration
                  _buildLeaseDurationField(),

                  24.verticalSpace,

                  // Bedrooms
                  _buildCounterField(
                    label: AppLocalizations.of(context).roommateBedrooms,
                    showAny: true,
                    value: bedroomCount,
                    onIncrement: () {
                      setState(() {
                        bedroomCount++;
                      });
                    },
                    onDecrement: () {
                      setState(() {
                        if (bedroomCount > 0) {
                          bedroomCount--;
                        }
                      });
                    },
                  ),

                  24.verticalSpace,

                  // Bathrooms
                  _buildCounterField(
                    label: AppLocalizations.of(context).roommateBathrooms,
                    value: bathroomCount,
                    onIncrement: () {
                      setState(() {
                        bathroomCount++;
                        bathroomInteracted = true;
                      });
                    },
                    onDecrement: () {
                      setState(() {
                        if (bathroomCount > 0) {
                          bathroomCount--;
                        }
                        bathroomInteracted = true;
                      });
                    },
                    showAny: true,
                  ),

                  24.verticalSpace,

                  // Parking
                  _buildCounterField(
                    label: AppLocalizations.of(context).roommateParking,
                    value: parkingCount,
                    onIncrement: () {
                      setState(() {
                        parkingCount++;
                        parkingInteracted = true;
                      });
                    },
                    onDecrement: () {
                      setState(() {
                        if (parkingCount > 0) {
                          parkingCount--;
                        }
                        parkingInteracted = true;
                      });
                    },
                    showAny: true,
                  ),
                ],
              ),
            ),

            40.verticalSpace, // Space for bottom button
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<
        RoommateProfileCubit,
        RoommateProfileState
      >(
        builder: (context, state) {
          final cubit = context.read<RoommateProfileCubit>();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Save & Next button
              Padding(
                padding: EdgeInsets.all(16.w),
                child: AppCommonButton(
                  width: double.infinity,
                  text: '',
                  onPressed:
                      isFormValid && !state.isSavingPreferences
                          ? () async {
                            // Update cubit with selected values before API call
                            cubit.updateMoveInDate(selectedMoveInDate);
                            cubit.updateLeaseDuration(selectedLeaseDuration);
                            cubit.updateBedroom(bedroomCount);
                            cubit.updateBathroom(bathroomCount);
                            cubit.updateParking(parkingCount);

                            // Call API to save preferences for step 2
                            await cubit.saveRoommatePreferences(
                              pageType: 'property_preferences_step2',
                            );

                            // Navigate to step 3 after API call
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => PropertyPreferencesStep3Page(
                                        isEdit: widget.isEdit,
                                        isPropertyPreferences:
                                            widget.isPropertyPreferences,
                                      ),
                                ),
                              );
                            }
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

              // Padding(
              //   padding: EdgeInsets.all(16.w),
              //   child:
              //       state.isSavingPreferences
              //           ? Container(
              //             height: 50.h,
              //             width: double.infinity,
              //             decoration: BoxDecoration(
              //               color: AppColors.primaryColor,
              //               borderRadius: BorderRadius.circular(8.r),
              //             ),
              //             child: Center(
              //               child: Row(
              //                 mainAxisAlignment: MainAxisAlignment.center,
              //                 children: [
              //                   SizedBox(
              //                     width: 20.w,
              //                     height: 20.h,
              //                     child: CircularProgressIndicator(
              //                       strokeWidth: 2,
              //                       valueColor: AlwaysStoppedAnimation<Color>(
              //                         Colors.white,
              //                       ),
              //                     ),
              //                   ),
              //                   12.horizontalSpace,
              //                   Text(
              //                     "Saving...",
              //                     style: AppTextStyleSU.semiBold16(
              //                       Colors.white,
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //             ),
              //           )
              //           : AppCommonButton(
              //             width: double.infinity,
              //             text: "Save & Next",
              //             onPressed:
              //                 isFormValid && !state.isSavingPreferences
              //                     ? () async {
              //                       // Update cubit with selected values
              //                       cubit.updateMoveInDate(selectedMoveInDate);
              //                       cubit.updateBedroom(bedroomCount);
              //                       cubit.updateBathroom(bathroomCount);
              //                       cubit.updateParking(parkingCount);

              //                       // Call API to save preferences
              //                       await cubit.saveRoommatePreferences();

              //                       // Navigate to step 3 after API call
              //                       if (mounted) {
              //                         Navigator.push(
              //                           context,
              //                           MaterialPageRoute(
              //                             builder:
              //                                 (
              //                                   context,
              //                                 ) => PropertyPreferencesStep3Page(
              //                                   isEdit: widget.isEdit,
              //                                   isPropertyPreferences:
              //                                       widget
              //                                           .isPropertyPreferences,
              //                                 ),
              //                           ),
              //                         );
              //                       }
              //                     }
              //                     : () {},
              //             borderColor:
              //                 isFormValid && !state.isSavingPreferences
              //                     ? AppColors.primaryColor
              //                     : AppColors.lightGrayBorderColor,
              //             backgroundColor:
              //                 isFormValid && !state.isSavingPreferences
              //                     ? AppColors.primaryColor
              //                     : AppColors.lightGrayBorderColor,
              //           ),
              // ),

              // Progress indicator
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: PercentageStepIndicator(
                  currentStep: 2,
                  totalSteps: 5,
                  percentageCompleted: 60,
                ),
              ),
              24.verticalSpace,
            ],
          );
        },
      ),
    );
  }

  Widget _buildMoveInDateField() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Label
        Text(
          AppLocalizations.of(context).roommateMoveInDate,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),

        // 10.horizontalSpace,

        // Date field
        SizedBox(
          width: 172.w,
          height: 40.h,
          child: DatePickerField(
            controller: _moveInDateController,
            textStyle: AppTextStyleSU.regular14(AppColors.primaryText),
            onDateChanged: (String formattedDate) {
              print("DEBUG: Date picker returned: $formattedDate");

              // Parse the date and update selectedMoveInDate
              DateTime? parsedDate;

              // Try different date formats
              try {
                // Try YYYY-MM-DD format first (most common for date pickers)
                if (formattedDate.contains('-') && formattedDate.length == 10) {
                  final parts = formattedDate.split('-');
                  if (parts.length == 3) {
                    final year = int.parse(parts[0]);
                    final month = int.parse(parts[1]);
                    final day = int.parse(parts[2]);
                    parsedDate = DateTime(year, month, day);
                    print("DEBUG: Parsed as YYYY-MM-DD: $parsedDate");
                  }
                }
              } catch (e) {
                print("DEBUG: Error parsing YYYY-MM-DD format: $e");
              }

              // Try DD/MM/YYYY format first (since date picker returns this format)
              if (parsedDate == null && formattedDate.contains('/')) {
                try {
                  final parts = formattedDate.split('/');
                  if (parts.length == 3) {
                    final day = int.parse(parts[0]);
                    final month = int.parse(parts[1]);
                    final year = int.parse(parts[2]);
                    // Validate that day and month are reasonable
                    if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
                      parsedDate = DateTime(year, month, day);
                      print("DEBUG: Parsed as DD/MM/YYYY: $parsedDate");
                    }
                  }
                } catch (e) {
                  print("DEBUG: Error parsing DD/MM/YYYY format: $e");
                }
              }

              // Try MM/DD/YYYY format as fallback
              if (parsedDate == null && formattedDate.contains('/')) {
                try {
                  final parts = formattedDate.split('/');
                  if (parts.length == 3) {
                    final month = int.parse(parts[0]);
                    final day = int.parse(parts[1]);
                    final year = int.parse(parts[2]);
                    // Validate that day and month are reasonable
                    if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
                      parsedDate = DateTime(year, month, day);
                      print("DEBUG: Parsed as MM/DD/YYYY: $parsedDate");
                    }
                  }
                } catch (e) {
                  print("DEBUG: Error parsing MM/DD/YYYY format: $e");
                }
              }

              if (parsedDate != null) {
                // Check if the date is not in the past (for move-in date)
                final today = DateTime.now();
                final todayOnly = DateTime(today.year, today.month, today.day);
                final selectedOnly = DateTime(
                  parsedDate.year,
                  parsedDate.month,
                  parsedDate.day,
                );

                if (selectedOnly.isBefore(todayOnly)) {
                  print("DEBUG: Selected date is in the past: $parsedDate");
                  // You might want to show an error message to the user here
                  // For now, we'll still set it but log the warning
                }

                print("DEBUG: Successfully parsed date: $parsedDate");
                print(
                  "DEBUG: Date in ISO format: ${parsedDate.toIso8601String().split('T')[0]}",
                );
                setState(() {
                  selectedMoveInDate = parsedDate;
                  print(
                    "DEBUG: selectedMoveInDate set to: $selectedMoveInDate",
                  );
                });
              } else {
                print("DEBUG: Could not parse date: $formattedDate");
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLeaseDurationField() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Label
        Text(
          AppLocalizations.of(context).roommateLeaseDuration,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),

        16.horizontalSpace,

        SizedBox(
          width: 172.w,

          height: 40.h,
          child: DropdownButtonFormField2<String>(
            value: selectedLeaseDuration,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      selectedLeaseDuration != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      selectedLeaseDuration != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      selectedLeaseDuration != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      selectedLeaseDuration != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color:
                      selectedLeaseDuration != null
                          ? AppColors.lightText
                          : AppColors.backButtonBorderColor,
                  width: 1.5,
                ),
              ),
            ),
            hint: Text(
              AppLocalizations.of(context).roommateSelect,
              style: AppTextStyleSU.regular16(AppColors.lightText),
            ),
            items:
                leaseDurations.map((String duration) {
                  return DropdownMenuItem<String>(
                    value: duration,
                    child: Text(
                      duration,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  );
                }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                selectedLeaseDuration = newValue;
              });
            },
            buttonStyleData: const ButtonStyleData(
              padding: EdgeInsets.only(right: 8),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
              ),
              iconSize: 24,
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 300.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
              ),
              elevation: 4,
              offset: const Offset(0, 0),
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCounterField({
    required String label,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    bool showAny = false,
  }) {
    String displayValue =
        showAny && value == 0
            ? AppLocalizations.of(context).roommateAny
            : value.toString().padLeft(2, '0');

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Label
        Text(label, style: AppTextStyleSU.semiBold16(AppColors.primaryText)),

        16.horizontalSpace,

        // Counter field
        SizedBox(
          width: 172.w,
          height: 40.h,
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    value > 0
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                // Decrement button
                GestureDetector(
                  onTap: onDecrement,
                  child: SvgIcon(
                    assetPath: ImagePath.minusIcon,
                    height: 18.h,
                    width: 18.w,
                  ),
                ),

                // Value
                Expanded(
                  child: Text(
                    displayValue,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),

                // Increment button
                GestureDetector(
                  onTap: onIncrement,
                  child: SvgIcon(
                    assetPath: ImagePath.plusIcon,
                    height: 18.h,
                    width: 18.w,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
