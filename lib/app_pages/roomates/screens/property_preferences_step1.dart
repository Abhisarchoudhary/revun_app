import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:rypm_app/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:rypm_app/app_pages/roomates/screens/property_preferences_step2.dart';
import 'package:rypm_app/app_pages/roomates/widgets/location.dart';
import 'package:rypm_app/app_pages/roomates/widgets/price.dart';
import 'package:rypm_app/app_pages/roomates/widgets/property_type.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/keyboard_toolbar.dart';
import 'package:rypm_app/common_widget/loading_indicator.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class PropertyPreferencesPage extends StatefulWidget {
  final bool? isEdit;
  final bool? isPropertyPreferences;
  const PropertyPreferencesPage({
    super.key,
    required this.isEdit,
    this.isPropertyPreferences,
  });

  @override
  State<PropertyPreferencesPage> createState() =>
      _PropertyPreferencesPageState();
}

class _PropertyPreferencesPageState extends State<PropertyPreferencesPage> {
  bool _isKeyboardVisible = false;
  List<FocusNode> _locationNodes = const [];
  List<FocusNode> _priceNodes = const [];

  void _onLocationNodesReady(List<FocusNode> nodes) {
    for (final n in _locationNodes) {
      n.removeListener(_onFocusChanged);
    }
    _locationNodes = nodes;
    for (final n in _locationNodes) {
      n.addListener(_onFocusChanged);
    }
  }

  void _onPriceNodesReady(List<FocusNode> nodes) {
    for (final n in _priceNodes) {
      n.removeListener(_onFocusChanged);
    }
    _priceNodes = nodes;
    for (final n in _priceNodes) {
      n.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() {
    final visible =
        _locationNodes.any((n) => n.hasFocus) ||
            _priceNodes.any((n) => n.hasFocus);
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    for (final n in _locationNodes) {
      n.removeListener(_onFocusChanged);
    }
    for (final n in _priceNodes) {
      n.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allNodes = [..._locationNodes, ..._priceNodes];
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: "Property Preferences"),
      body: Stack(
        children: [
          BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                PropertyLocationWidget(onFocusNodesReady: _onLocationNodesReady),
                24.verticalSpace,
                24.verticalSpace,
                // Property Type Section
                PreferencesTypeSectionWidget(),
                24.verticalSpace,
                PropertyPriceWidget(onFocusNodesReady: _onPriceNodesReady),
                16.verticalSpace,

                // Validation message
              ],
            ),
          );
        },
      ),
          if (_isKeyboardVisible && allNodes.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: allNodes),
            ),
        ],
      ),
      bottomNavigationBar: BlocBuilder<
        RoommateProfileCubit,
        RoommateProfileState
      >(
        builder: (context, state) {
          print('State in BlocBuilder: $state');
          print('isSavingPreferences: ${state.isSavingPreferences}');
          print(
            'isSavingPreferences type: ${state.isSavingPreferences.runtimeType}',
          );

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
                      cubit.isPropertyPreferencesValid &&
                              !state.isSavingPreferences
                          ? () async {
                            // Call API to save preferences
                            await cubit.saveRoommatePreferences(
                              pageType: 'property_preferences_step1',
                            );

                            // Navigate to ethnicity page after API call
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => PropertyPreferencesStep2Page(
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
                      cubit.isPropertyPreferencesValid
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  backgroundColor:
                      cubit.isPropertyPreferencesValid
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  child:
                      state.isSavingPreferences
                          ? const LoadingIndicator()
                          : Text(
                            "Save & Next",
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
              //                 cubit.isPropertyPreferencesValid &&
              //                         !state.isSavingPreferences
              //                     ? () async {
              //                       // Call API to save preferences
              //                       await cubit.saveRoommatePreferences();

              //                       // Navigate to next page after API call
              //                       if (mounted) {
              //                         Navigator.push(
              //                           context,
              //                           MaterialPageRoute(
              //                             builder:
              //                                 (
              //                                   context,
              //                                 ) => PropertyPreferencesStep2Page(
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
              //                 cubit.isPropertyPreferencesValid &&
              //                         !state.isSavingPreferences
              //                     ? AppColors.primaryColor
              //                     : AppColors.lightGrayBorderColor,
              //             backgroundColor:
              //                 cubit.isPropertyPreferencesValid &&
              //                         !state.isSavingPreferences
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
                  percentageCompleted: 50,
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
