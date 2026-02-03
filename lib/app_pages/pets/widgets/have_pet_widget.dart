part of '../pets_view.dart';

class HavePetWidget extends StatefulWidget {
  final VoidCallback? onSubmit;
  const HavePetWidget({super.key, this.onSubmit});

  @override
  State<HavePetWidget> createState() => _HavePetWidgetState();
}

class _HavePetWidgetState extends State<HavePetWidget> {
  final TextEditingController petBreedController = TextEditingController();
  final TextEditingController petWeightController = TextEditingController();
  final TextEditingController petOtherTypeController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode petBreedFocusNode = FocusNode();
  final FocusNode petWeightFocusNode = FocusNode();
  final FocusNode petOtherTypeFocusNode = FocusNode();

  @override
  void initState() {
    // context.read<PetsCubit>().init();
    super.initState();
  }

  // Add controller synchronization method
  void _syncControllersWithState(PetsState state) {
    // Sync breed controller
    if (state.petBreed == null || state.petBreed!.isEmpty) {
      if (petBreedController.text.isNotEmpty) {
        petBreedController.clear();
      }
    } else if (state.petBreed != petBreedController.text) {
      petBreedController.text = state.petBreed!;
    }

    // Sync weight controller
    if (state.petWeight == null || state.petWeight!.isEmpty) {
      if (petWeightController.text.isNotEmpty) {
        petWeightController.clear();
      }
    } else if (state.petWeight != petWeightController.text) {
      petWeightController.text = state.petWeight!;
    }

    // Sync other type controller
    if (state.petOtherType == null || state.petOtherType!.isEmpty) {
      if (petOtherTypeController.text.isNotEmpty) {
        petOtherTypeController.clear();
      }
    } else if (state.petOtherType != petOtherTypeController.text) {
      petOtherTypeController.text = state.petOtherType!;
    }
  }

  @override
  void dispose() {
    petBreedController.dispose();
    petWeightController.dispose();
    petOtherTypeController.dispose();

    // Dispose FocusNodes
    petBreedFocusNode.dispose();
    petWeightFocusNode.dispose();
    petOtherTypeFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PetsCubit, PetsState>(
      builder: (context, state) {
        _syncControllersWithState(state);

        if (state.havePets == HavePets.no || state.havePets == null) {
          return SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 8.verticalSpace,
            // Text(
            //   "Pet Type",
            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            // ),
            // 12.verticalSpace,
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: " Pet Type",
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                  TextSpan(
                    text: "",
                    style: AppTextStyleSU.regular14(
                      AppColors.lightText,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            8.verticalSpace,
            Builder(
              builder: (context) {
                var border = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color:
                        state.petTypeError?.isError == true
                            ? AppColors.errorColor
                            : AppColors.backButtonBorderColor,
                    width: 1.5,
                  ),
                );
                return DropdownButtonFormField2<PetType>(
                  isExpanded: true,
                  value: state.petType,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border,
                    errorBorder: border,
                    focusedErrorBorder: border,
                  ),
                  hint: Text(
                    'Select',
                    style: AppTextStyleSU.regular18(AppColors.lightText),
                  ),
                  selectedItemBuilder: (context) {
                    return PetType.values.map((item) {
                      final label =
                          "${item.name[0].toUpperCase()}${item.name.substring(1)}";

                      return Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyleSU.regular18(AppColors.primaryColor),
                      );
                    }).toList();
                  },

                  items:
                      PetType.values
                          .map(
                            (item) => DropdownMenuItem<PetType>(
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
                      return 'Please select gender.';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    context.read<PetsCubit>().selectPetType(value);
                    // After selecting pet type, move focus to appropriate field
                    if (value == PetType.other) {
                      FocusScope.of(
                        context,
                      ).requestFocus(petOtherTypeFocusNode);
                    } else if (value != null) {
                      FocusScope.of(context).requestFocus(petBreedFocusNode);
                    }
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
            if (state.petType == PetType.dog ||
                state.petType == PetType.cat ||
                state.petType == PetType.bird ||
                state.petType == PetType.snake ||
                state.petType == PetType.other) ...[
              if (state.petType != PetType.other) ...[
                24.verticalSpace,
                // Text(
                //   "Breed / Type",
                //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                // ),
                // 12.verticalSpace,
                MyAccountTextField(
                  hasError: state.petBreedError?.isError == true,
                  labelText: "Breed / Type",
                  labelTextSize: 16.sp,
                  controller: petBreedController,
                  focusNode: petBreedFocusNode,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) {
                    // Move focus to weight field
                    FocusScope.of(context).requestFocus(petWeightFocusNode);
                  },
                  onChanged: (value) {
                    context.read<PetsCubit>().updatePetBreed(value);
                  },
                ),
              ],
              if (state.petType == PetType.other) ...[
                24.verticalSpace,
                // Text(
                //   "Animal Description",
                //   style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                // ),
                // 12.verticalSpace,
                MyAccountTextField(
                  labelTextSize: 16.sp,
                  hasError: state.petOtherTypeError?.isError == true,
                  labelText: "Animal Description",
                  controller: petOtherTypeController,
                  focusNode: petOtherTypeFocusNode,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) {
                    // Move focus to weight field
                    FocusScope.of(context).requestFocus(petWeightFocusNode);
                  },
                  onChanged: (value) {
                    context.read<PetsCubit>().updatePetOtherType(value);
                  },
                ),
              ],
              24.verticalSpace,
              // Text(
              // //   "Weight",
              // //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              // // ),
              // 12.verticalSpace,
              MyAccountTextField(
                hasError: state.petWeightError?.isError == true,
                labelText: "Weight (lbs)",
                labelTextSize: 16.sp,
                keyboardType: TextInputType.number,
                controller: petWeightController,
                focusNode: petWeightFocusNode,
                textInputAction:
                    (state.petType == PetType.dog ||
                            state.petType == PetType.cat)
                        ? TextInputAction.done
                        : TextInputAction.done,
                onSubmitted: (_) {
                  // If this is the last field (no gender/neutered dropdowns), submit
                  if (state.petType != PetType.dog &&
                      state.petType != PetType.cat) {
                    if (widget.onSubmit != null) {
                      widget.onSubmit!();
                    }
                  } else {
                    // Otherwise just unfocus to allow dropdown selection
                    FocusScope.of(context).unfocus();
                  }
                },
                onChanged: (value) {
                  context.read<PetsCubit>().updatePetWeight(value);
                },
              ),
            ],
            if (state.petType == PetType.dog ||
                state.petType == PetType.cat) ...[
              24.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text(
                        //   "Gender",
                        //   style: AppTextStyleSU.semiBold18(
                        //     AppColors.primaryText,
                        //   ),
                        // ),
                        // 12.verticalSpace,
                        Text(
                          "Gender",
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                        4.verticalSpace,
                        Builder(
                          builder: (context) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color:
                                    state.petGenderError?.isError == true
                                        ? AppColors.errorColor
                                        : AppColors.backButtonBorderColor,
                                width: 1.5,
                              ),
                            );
                            return DropdownButtonFormField2<PetGender>(
                              isExpanded: true,
                              value: state.petGender,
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
                                return PetGender.values.map((item) {
                                  return Text(
                                    item.label,
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  );
                                }).toList();
                              },
                              items:
                                  PetGender.values
                                      .map(
                                        (item) => DropdownMenuItem<PetGender>(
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
                                  return 'Please select gender.';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                context.read<PetsCubit>().selectPetGender(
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
                      ],
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text(
                        //   "Neutered",
                        //   style: AppTextStyleSU.semiBold18(
                        //     AppColors.primaryText,
                        //   ),
                        // ),
                        // 12.verticalSpace,
                        Text(
                          "Neutered",
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                        4.verticalSpace,
                        Builder(
                          builder: (context) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color:
                                    state.petNurturingError?.isError == true
                                        ? AppColors.errorColor
                                        : AppColors.backButtonBorderColor,
                                width: 1.5,
                              ),
                            );
                            return DropdownButtonFormField2<PetNurturing>(
                              isExpanded: true,
                              value: state.petNurturing,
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
                                return PetNurturing.values.map((item) {
                                  return Text(
                                    item.label,
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  );
                                }).toList();
                              },
                              items:
                                  PetNurturing.values
                                      .map(
                                        (item) =>
                                            DropdownMenuItem<PetNurturing>(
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
                                  return 'Please select gender.';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                context.read<PetsCubit>().selectPetNurturing(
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
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
