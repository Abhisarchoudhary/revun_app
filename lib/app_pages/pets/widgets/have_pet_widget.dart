part of '../pets_view.dart';

class HavePetWidget extends StatefulWidget {
  final VoidCallback? onSubmit;
  final ValueChanged<List<FocusNode>>? onFocusNodesReady;
  const HavePetWidget({super.key, this.onSubmit, this.onFocusNodesReady});

  @override
  State<HavePetWidget> createState() => _HavePetWidgetState();
}

class _HavePetWidgetState extends State<HavePetWidget> {
  final TextEditingController petNameController = TextEditingController();
  final TextEditingController petBreedController = TextEditingController();
  final TextEditingController petWeightController = TextEditingController();
  final TextEditingController petOtherTypeController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode petNameFocusNode = FocusNode();
  final FocusNode petBreedFocusNode = FocusNode();
  final FocusNode petWeightFocusNode = FocusNode();
  final FocusNode petOtherTypeFocusNode = FocusNode();

  // Tracks which visible-field set is currently registered with the parent's
  // keyboard toolbar, so we only re-register when it actually changes.
  String? _registeredKey;

  /// The text-field focus nodes actually visible for [state], in tab order.
  /// petBreed and petOtherType are mutually exclusive (breed for normal pets,
  /// other-type description only for "Other"), so registering only the visible
  /// ones lets the toolbar show "Done" correctly on the last field (petWeight).
  List<FocusNode> _visibleFocusNodes(PetsState state) {
    if (state.petType == null) return const [];
    if (state.petType == PetType.other) {
      return [petNameFocusNode, petOtherTypeFocusNode, petWeightFocusNode];
    }
    return [petNameFocusNode, petBreedFocusNode, petWeightFocusNode];
  }

  void _registerVisibleFocusNodes(PetsState state) {
    final key =
        state.petType == null
            ? 'none'
            : (state.petType == PetType.other ? 'other' : 'normal');
    if (_registeredKey == key) return;
    _registeredKey = key;
    widget.onFocusNodesReady?.call(_visibleFocusNodes(state));
  }

  @override
  void initState() {
    // context.read<PetsCubit>().init();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _registerVisibleFocusNodes(context.read<PetsCubit>().state);
    });
  }

  // Add controller synchronization method
  void _syncControllersWithState(PetsState state) {
    // Sync name controller
    if (state.petName == null || state.petName!.isEmpty) {
      if (petNameController.text.isNotEmpty) {
        petNameController.clear();
      }
    } else if (state.petName != petNameController.text) {
      petNameController.text = state.petName!;
    }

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
    petNameController.dispose();
    petBreedController.dispose();
    petWeightController.dispose();
    petOtherTypeController.dispose();

    // Dispose FocusNodes
    petNameFocusNode.dispose();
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

        // Keep the keyboard toolbar wired to the fields actually shown for the
        // current pet type, so its "Done" appears on the last visible field.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _registerVisibleFocusNodes(state);
        });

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
                    text: AppLocalizations.of(context).petsPetTypeLabel,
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
                    AppLocalizations.of(context).petsSelectHint,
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
                      return AppLocalizations.of(context).petsSelectGender;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    context.read<PetsCubit>().selectPetType(value);
                    // After selecting pet type, move focus to the name field
                    if (value != null) {
                      FocusScope.of(context).requestFocus(petNameFocusNode);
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
              24.verticalSpace,
              MyAccountTextField(
                hasError: state.petNameError?.isError == true,
                labelText: AppLocalizations.of(context).petsNameLabel,
                labelTextSize: 16.sp,
                textCapitalization: TextCapitalization.characters,
                controller: petNameController,
                focusNode: petNameFocusNode,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) {
                  if (state.petType == PetType.other) {
                    FocusScope.of(context).requestFocus(petOtherTypeFocusNode);
                  } else {
                    FocusScope.of(context).requestFocus(petBreedFocusNode);
                  }
                },
                onChanged: (value) {
                  context.read<PetsCubit>().updatePetName(value);
                },
              ),
              if (state.petType != PetType.other) ...[
                24.verticalSpace,
                MyAccountTextField(
                  hasError: state.petBreedError?.isError == true,
                  labelText: AppLocalizations.of(context).petsBreedTypeLabel,
                  labelTextSize: 16.sp,
                  textCapitalization: TextCapitalization.words,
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
                MyAccountTextField(
                  labelTextSize: 16.sp,
                  hasError: state.petOtherTypeError?.isError == true,
                  labelText:
                      AppLocalizations.of(context).petsAnimalDescriptionLabel,
                  textCapitalization: TextCapitalization.words,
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
                labelText: AppLocalizations.of(context).petsWeightLbsLabel,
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
          ],
        );
      },
    );
  }
}
