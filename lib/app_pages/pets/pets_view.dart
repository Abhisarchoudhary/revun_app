import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/app_pages/pets/cubit/pets_cubit.dart';
import 'package:rypm_app/app_pages/pets/cubit/pets_state.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../common_widget/loading_indicator.dart';
import '../../routes/app_pages.dart';

part 'widgets/have_pet_widget.dart';

class PetsView extends StatefulWidget {
  const PetsView({super.key});

  @override
  State<PetsView> createState() => _PetsViewState();
}

class _PetsViewState extends State<PetsView> {
  bool _showSecondPage = false;

  @override
  void initState() {
    // context.read<PetsCubit>().init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Pets",
        leading: InkWell(
          onTap: () {
            if (_showSecondPage) {
              setState(() {
                _showSecondPage = false;
              });
            } else {
              NavigationService.goBack;
            }
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 40.h,
            width: 40.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<PetsCubit, PetsState>(
        builder: (context, state) {
          // First page: Show only the question and dropdown
          // if (!_showSecondPage) {
          //   return Column(
          //     children: [
          //       Padding(
          //         padding: EdgeInsets.only(top: 20.h, left: 14.w, right: 14.w),
          //         child: Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             Text(
          //               "Do you have a pet ?",
          //               style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          //             ),
          //             12.verticalSpace,
          //             Builder(
          //               builder: (context) {
          //                 var border = OutlineInputBorder(
          //                   borderRadius: BorderRadius.circular(8.r),
          //                   borderSide: BorderSide(
          //                     color:
          //                         state.havePetsError?.isError == true
          //                             ? AppColors.errorColor
          //                             : state.havePets != null
          //                             ? AppColors.lightText
          //                             : AppColors.backButtonBorderColor,
          //                     width: 1.5,
          //                   ),
          //                   // borderSide: BorderSide(
          //                   //   color:
          //                   //       state.havePetsError?.isError == true
          //                   //           ? AppColors.errorColor
          //                   //           : AppColors.backButtonBorderColor,
          //                   //   width: 1.5,
          //                   // ),
          //                 );
          //                 return DropdownButtonFormField2<HavePets>(
          //                   isExpanded: true,
          //                   value: state.havePets,
          //                   decoration: InputDecoration(
          //                     contentPadding: const EdgeInsets.symmetric(
          //                       vertical: 16,
          //                     ),
          //                     border: border,
          //                     enabledBorder: border,
          //                     focusedBorder: border,
          //                     errorBorder: border,
          //                     focusedErrorBorder: border,
          //                   ),
          //                   hint: Text(
          //                     'Select',
          //                     style: AppTextStyleSU.regular16(
          //                       AppColors.lightText,
          //                     ),
          //                   ),
          //                   items:
          //                       HavePets.values
          //                           .map(
          //                             (item) => DropdownMenuItem<HavePets>(
          //                               value: item,
          //                               child: Text(
          //                                 item.label,
          //                                 style: AppTextStyleSU.regular14(
          //                                   AppColors.primaryText,
          //                                 ),
          //                               ),
          //                             ),
          //                           )
          //                           .toList(),
          //                   validator: (value) {
          //                     if (value == null) {
          //                       return 'Please select whether you have pets.';
          //                     }
          //                     return null;
          //                   },
          //                   onChanged: (value) {
          //                     context.read<PetsCubit>().selectHavePets(value);
          //                   },
          //                   buttonStyleData: const ButtonStyleData(
          //                     padding: EdgeInsets.only(right: 8),
          //                   ),
          //                   iconStyleData: const IconStyleData(
          //                     icon: Icon(
          //                       Icons.keyboard_arrow_down,
          //                       color: AppColors.primaryColor,
          //                     ),
          //                     iconSize: 24,
          //                   ),
          //                   dropdownStyleData: DropdownStyleData(
          //                     decoration: BoxDecoration(
          //                       borderRadius: BorderRadius.circular(15),
          //                     ),
          //                   ),
          //                   menuItemStyleData: const MenuItemStyleData(
          //                     padding: EdgeInsets.symmetric(horizontal: 16),
          //                   ),
          //                 );
          //               },
          //             ),
          //           ],
          //         ),
          //       ),
          //       Spacer(),
          //       Padding(
          //         padding: EdgeInsets.symmetric(
          //           horizontal: 16.w,
          //           vertical: 8.h,
          //         ),
          //         child: Column(
          //           children: [
          //             AppCommonButtonContainer(
          //               onPressed: () {
          //                 if (state.havePets != null) {
          //                   setState(() {
          //                     _showSecondPage = true;
          //                   });
          //                 } else {
          //                   ScaffoldMessenger.of(context).showSnackBar(
          //                     SnackBar(
          //                       content: Text(
          //                         "Please select whether you have pets.",
          //                       ),
          //                       duration: Duration(seconds: 2),
          //                     ),
          //                   );
          //                 }
          //               },
          //               backgroundColor:
          //                   state.havePets != null
          //                       ? AppColors.primaryColor
          //                       : Colors.grey[300],
          //               text: "Save & Next",
          //               borderRadius: BorderRadius.circular(16.r),
          //             ),
          //             16.verticalSpace,
          //             HalfStepIndicator(index: 7, totalSteps: 10),
          //             16.verticalSpace,
          //           ],
          //         ),
          //       ),
          //     ],
          //   );
          // }

          // Second page: Show the complete page with selected value and pet details
          return Column(
            children: [
              Expanded(
                flex: 1,
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    // vertical: 20.h,
                  ),
                  children: [
                    24.verticalSpace,
                    Text(
                      "Do you have a pet ?",
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    8.verticalSpace,
                    Builder(
                      builder: (context) {
                        var border = OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color:
                                state.havePetsError?.isError == true
                                    ? AppColors.errorColor
                                    : AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        );
                        return DropdownButtonFormField2<HavePets>(
                          isExpanded: true,
                          value: state.havePets,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            border: border,
                            enabledBorder: border,
                            focusedBorder: border,
                            errorBorder: border,
                            focusedErrorBorder: border,
                          ),
                          hint: Text(
                            'Select',
                            style: AppTextStyleSU.regular18(
                              AppColors.lightText,
                            ),
                          ),
                          selectedItemBuilder: (context) {
                            return HavePets.values.map((item) {
                              final label =
                                  "${item.name[0].toUpperCase()}${item.name.substring(1)}";

                              return Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryColor,
                                ),
                              );
                            }).toList();
                          },

                          items:
                              HavePets.values
                                  .map(
                                    (item) => DropdownMenuItem<HavePets>(
                                      value: item,
                                      child: Text(
                                        item.label,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          validator: (value) {
                            if (value == null) {
                              return 'Please select whether you have pets.';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            context.read<PetsCubit>().selectHavePets(value);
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
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          menuItemStyleData: const MenuItemStyleData(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                          ),
                        );
                      },
                    ),

                    24.verticalSpace,
                    // Show the existing pet details form
                    HavePetWidget(),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Column(
                  children: [
                    if (state.havePets == HavePets.yes)
                      Center(
                        child: InkWell(
                          onTap: () async {
                            if (context.read<PetsCubit>().isFormValid) {
                              // Save current pet and prepare for next one
                              await context
                                  .read<PetsCubit>()
                                  .addCurrentPetAndPrepareNext(context);

                              // Show success message
                              // ScaffoldMessenger.of(context).showSnackBar(
                              //   SnackBar(
                              //     content: Text("Pet added successfully! You can now add another pet."),
                              //     backgroundColor: Colors.green,
                              //   ),
                              // );
                            } else {
                              // Trigger validation to show errors
                              context.read<PetsCubit>().checkFormValidation();

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Please fill all required fields before adding another pet.",
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(25.r),
                          child: Container(
                            height: 40.h,
                            width: 160.w,
                            // padding: EdgeInsets.symmetric(
                            //   horizontal: 14.w,
                            //   vertical: 10.h,
                            // ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: AppColors.blackColor,
                                width: 1.5.w,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.additionalIcon,
                                  height: 14.h,
                                  width: 14.w,
                                ),
                                10.horizontalSpace,
                                Text(
                                  "Additional Pet",
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    30.verticalSpace,
                    AppCommonButtonContainer(
                      onPressed: () {
                        if (context.read<PetsCubit>().isFormValid) {
                          if (state.havePets == HavePets.yes) {
                            context.read<PetsCubit>().onNextStep(context);
                          } else {
                            Navigator.of(context).pop();
                            // NavigationService.navigateTo(
                            //   AppRoutes.bankDetailsView,
                            // );
                          }
                        } else {
                          context.read<PetsCubit>().checkFormValidation();
                        }
                      },
                      backgroundColor:
                          context.read<PetsCubit>().isFormValid
                              ? AppColors.primaryColor
                              : AppColors.lightWhiteTextColor,
                      text: "",
                      borderRadius: BorderRadius.circular(16.r),
                      child:
                          state.isLoading
                              ? const LoadingIndicator()
                              : Text(
                                "Save",
                                style: AppTextStyleSU.semiBold16(
                                  context.read<PetsCubit>().isFormValid
                                      ? AppColors.textWhiteColor
                                      : AppColors.buttonDisabledColor,
                                  // ? AppColors.textWhiteColor
                                  // : AppColors.primaryColor,
                                ),
                              ),
                    ),
                    16.verticalSpace,
                    // HalfStepIndicator(index: 7, totalSteps: 10),
                    16.verticalSpace,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
