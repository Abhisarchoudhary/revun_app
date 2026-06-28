import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/pets/cubit/pets_cubit.dart';
import 'package:revun/app_pages/pets/cubit/pets_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/keyboard_scroll.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../routes/app_pages.dart';

part 'widgets/have_pet_widget.dart';

class PetsView extends StatefulWidget {
  const PetsView({super.key});

  @override
  State<PetsView> createState() => _PetsViewState();
}

class _PetsViewState extends State<PetsView> {
  bool _showSecondPage = false;
  bool _isKeyboardVisible = false;
  List<FocusNode> _havePetFocusNodes = const [];

  // Controls the form ListView so a focused field can be scrolled above the
  // keyboard (the Scaffold uses resizeToAvoidBottomInset: false).
  final ScrollController _scrollController = ScrollController();

  /// On focus, wait for the keyboard to animate in, then lift the field above it.
  void _autoScrollOnFocus(FocusNode node) {
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted || !node.hasFocus) return;
      scrollFocusedAboveKeyboard(node, _scrollController);
    });
  }

  @override
  void initState() {
    // context.read<PetsCubit>().init();
    super.initState();
  }

  @override
  void dispose() {
    for (final node in _havePetFocusNodes) {
      node.removeListener(_onFocusChanged);
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _onFocusNodesReady(List<FocusNode> nodes) {
    for (final node in _havePetFocusNodes) {
      node.removeListener(_onFocusChanged);
    }
    _havePetFocusNodes = nodes;
    for (final node in _havePetFocusNodes) {
      node.addListener(_onFocusChanged);
    }
  }

  void _onFocusChanged() {
    final visible = _havePetFocusNodes.any((n) => n.hasFocus);
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
    // Auto-scroll the focused field above the keyboard.
    for (final node in _havePetFocusNodes) {
      if (node.hasFocus) {
        _autoScrollOnFocus(node);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).petsTitle,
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
          return Stack(
            children: [
              SafeArea(
                top: false,
                child: Column(
                  children: [
                    Expanded(
                      flex: 1,
                      child: ListView(
                        controller: _scrollController,
                        // resizeToAvoidBottomInset is false so the list isn't
                        // shrunk by the keyboard. Add just enough of the keyboard
                        // inset so the auto-scroll can lift the lowest field clear
                        // of the keyboard without leaving a large empty gap below.
                        padding: EdgeInsets.only(
                          left: 14.w,
                          right: 14.w,
                          bottom:
                              (MediaQuery.of(context).viewInsets.bottom - 60.h)
                                  .clamp(0.0, double.infinity) +
                              24.h,
                        ),
                        children: [
                          24.verticalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).petsDoYouHaveAPetQuestion,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor2,
                            ),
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
                                  AppLocalizations.of(context).petsSelectHint,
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
                                    return AppLocalizations.of(
                                      context,
                                    ).petsSelectWhetherYouHavePets;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  context.read<PetsCubit>().selectHavePets(
                                    value,
                                  );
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
                          HavePetWidget(onFocusNodesReady: _onFocusNodesReady),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: Column(
                        children: [
                          AppCommonButtonContainer(
                            onPressed: () {
                              if (context.read<PetsCubit>().isPetDetailsValid) {
                                if (state.havePets == HavePets.yes) {
                                  NavigationService.navigateTo(
                                    AppRoutes.petsPhotoView,
                                  );
                                } else {
                                  // "No pets" — persist the selection before exiting.
                                  context.read<PetsCubit>().onNoPets(context);
                                }
                              } else {
                                context.read<PetsCubit>().checkFormValidation();
                              }
                            },
                            backgroundColor:
                                context.read<PetsCubit>().isPetDetailsValid
                                    ? AppColors.newPrimaryColor
                                    : AppColors.lightWhiteTextColor,
                            text: "",
                            borderRadius: BorderRadius.circular(16.r),
                            child: Text(
                              AppLocalizations.of(context).petsNextButton,
                              style: AppTextStyleSU.semiBold16(
                                context.read<PetsCubit>().isPetDetailsValid
                                    ? AppColors.textWhiteColor
                                    : AppColors.buttonDisabledColor,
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
                ),
              ),
              if (_isKeyboardVisible && _havePetFocusNodes.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: KeyboardToolbar(
                    inBottomNavigationBar: true,
                    focusNodes: _havePetFocusNodes,
                    doneLabel: AppLocalizations.of(context).petsNextButton,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
