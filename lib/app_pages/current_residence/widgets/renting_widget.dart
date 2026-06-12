part of '../current_residence_view3.dart';

class RentingWidget extends StatefulWidget {
  final ValueChanged<FocusNode>? onFocusNodeReady;
  const RentingWidget({super.key, this.onFocusNodeReady});

  @override
  State<RentingWidget> createState() => _RentingWidgetState();
}

class _RentingWidgetState extends State<RentingWidget> {
  final TextEditingController rentAmountController = TextEditingController();
  final FocusNode rentAmountFocusNode = FocusNode();
  bool _isUserTyping = false;

  // Helper function to format number with commas
  String _formatCurrency(String value) {
    if (value.isEmpty) return '';

    // Remove all non-digit characters
    String digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) return '';

    // Parse to int and format with commas
    int? amount = int.tryParse(digitsOnly);
    if (amount == null) return '';

    // Format with commas using a more reliable method
    String amountStr = amount.toString();
    String formatted = '';
    int count = 0;

    // Add commas from right to left
    for (int i = amountStr.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formatted = ',$formatted';
      }
      formatted = amountStr[i] + formatted;
      count++;
    }

    return '\$$formatted';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onFocusNodeReady?.call(rentAmountFocusNode);
    });
    // Initialize controller with auto-filled value
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<CurrentResidenceCubit>().state;
      print('=== Renting Widget initState ===');
      print('State rentAmount: "${state.rentAmount ?? "empty"}"');
      print('Controller rentAmount: "${rentAmountController.text}"');

      if (state.rentAmount != null && state.rentAmount!.isNotEmpty) {
        // Format the amount properly for display
        String rentAmount = state.rentAmount!;
        print('Raw state rentAmount: "$rentAmount"');

        // Remove any existing formatting
        rentAmount = rentAmount.replaceAll(RegExp(r'[^\d.]'), '');
        print('Cleaned rentAmount: "$rentAmount"');

        // Convert to double and format with currency
        double? amount = double.tryParse(rentAmount);
        print('Parsed amount: $amount');
        if (amount != null && amount > 0) {
          // Format as currency for display with commas
          rentAmountController.text = _formatCurrency(
            amount.toStringAsFixed(0),
          );
          print(
            'Rent amount controller initialized with: ${rentAmountController.text}',
          );
          setState(() {});
        } else {
          print('Invalid rent amount format: $rentAmount');
        }
      } else {
        print('No rent amount data available in initState');
        print('State rentAmount: "${state.rentAmount ?? "null"}"');
      }
    });
  }

  @override
  void dispose() {
    rentAmountController.dispose();
    rentAmountFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CurrentResidenceCubit, CurrentResidenceState>(
      listener: (context, state) {
        print('=== Renting Widget BlocListener ===');
        print('State rentAmount: "${state.rentAmount ?? "empty"}"');
        print('Controller rentAmount: "${rentAmountController.text}"');

        rentAmountController.text = state.rentAmount!;
        // Update rent amount controller when state changes (but not when user is typing)
        if (!_isUserTyping &&
            state.rentAmount != null &&
            state.rentAmount!.isNotEmpty) {
          // Format the amount properly for display
          String rentAmount = state.rentAmount!;

          // Remove any existing formatting
          rentAmount = rentAmount.replaceAll(RegExp(r'[^\d.]'), '');

          // Convert to double and format with currency
          double? amount = double.tryParse(rentAmount);
          if (amount != null && amount > 0) {
            String formattedAmount = _formatCurrency(amount.toStringAsFixed(0));

            // Only update if different from current controller text
            if (formattedAmount != rentAmountController.text) {
              rentAmountController.text = formattedAmount;
              print(
                'Updated Rent Amount Controller: ${rentAmountController.text}',
              );
              setState(() {});
            }
          }
        }
      },
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   "Living Here Since",
            //   style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            // ),
            // 12.verticalSpace,
            BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
              builder: (context, state) {
                return MyAccountTextField(
                  showCalendarIcon: false,
                  hintText:
                      AppLocalizations.of(context).currentResidenceChooseDate,
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(left: 16.w, right: 20.w),
                    child: GestureDetector(
                      onTap: () {
                        context
                            .read<CurrentResidenceCubit>()
                            .selectLivingSinceDate(context);
                      },
                      child: SvgPicture.asset(
                        "assets/svg_icons/rented_calender.svg",
                        fit: BoxFit.scaleDown,
                        height: 20.h,
                        width: 20.w,
                      ),
                    ),
                  ),

                  readOnly: true,
                  labelText:
                      AppLocalizations.of(
                        context,
                      ).currentResidenceLivingHereSince,
                  labelTextSize: 16.sp,
                  initialValue:
                      state.livingSinceDate != null
                          ? DateFormat(
                            'dd/MM/yyyy',
                          ).format(state.livingSinceDate!)
                          : null,
                  onTap: () {
                    context.read<CurrentResidenceCubit>().selectLivingSinceDate(
                      context,
                    );
                  },
                );
              },
            ),
            24.verticalSpace,
            // Text(
            //   "Amount",
            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            // ),
            // 12.verticalSpace,
            MyAccountTextField(
              controller: rentAmountController,
              focusNode: rentAmountFocusNode,
              labelText: AppLocalizations.of(context).currentResidenceCurrentRent,
              labelTextSize: 16.sp,
              keyboardType: TextInputType.number,
              hintText: "\$0",
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,

                TextInputFormatter.withFunction((oldValue, newValue) {
                  if (newValue.text.isEmpty) {
                    return const TextEditingValue(text: '');
                  }

                  // Format with dollar sign and commas
                  String formattedText = _formatCurrency(newValue.text);

                  // Calculate cursor position - keep it after the last digit typed
                  int cursorPosition = formattedText.length;

                  return TextEditingValue(
                    text: formattedText,
                    selection: TextSelection.collapsed(offset: cursorPosition),
                  );
                }),
              ],
              onChanged: (value) {
                _isUserTyping = true;
                context.read<CurrentResidenceCubit>().onRentAmountChanged(
                  value,
                );
                // Reset the flag after a short delay
                Future.delayed(Duration(milliseconds: 100), () {
                  if (mounted) {
                    _isUserTyping = false;
                  }
                });
              },
            ),
            24.verticalSpace,
            // Text(
            //   "Bedroom",
            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            // ),
            // 12.verticalSpace,
            Text(
              AppLocalizations.of(context).currentResidenceBedroom,
              style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            ),
            8.verticalSpace,
            BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
              builder: (context, state) {
                var border = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.backButtonBorderColor,
                    width: 1.5,
                  ),
                );

                var focusedBorder = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.lightText,
                    width: 1.5,
                  ),
                );
                var errorBorder = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.errorColor,
                    width: 1.5,
                  ),
                );
                return DropdownButtonFormField2<String>(
                  isExpanded: true,
                  value: state.selectedBedroomNumber,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: focusedBorder,
                    errorBorder: errorBorder,
                    focusedErrorBorder: errorBorder,
                  ),
                  hint: Text(
                    AppLocalizations.of(context).currentResidenceSelect,
                    style: AppTextStyleSU.regular16(AppColors.lightText),
                  ),
                  selectedItemBuilder: (context) {
                    return context
                        .read<CurrentResidenceCubit>()
                        .state
                        .numbersList!
                        .map((item) {
                          return Text(
                            item,
                            style: AppTextStyleSU.regular18(
                              AppColors.primaryText,
                            ),
                          );
                        })
                        .toList();
                  },
                  items:
                      context
                          .read<CurrentResidenceCubit>()
                          .state
                          .numbersList!
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(
                                item,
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
                      ).currentResidencePleaseSelectBedrooms;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    context.read<CurrentResidenceCubit>().setNumberOfBedrooms(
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
            // Text(
            //   "Bathroom",
            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            // ),
            // 12.verticalSpace,
            Text(
              AppLocalizations.of(context).currentResidenceBathroom,
              style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            ),
            4.verticalSpace,
            BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
              builder: (context, state) {
                var border = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.backButtonBorderColor,
                    width: 1.5,
                  ),
                );
                var focusedBorder = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.lightText,
                    width: 1.5,
                  ),
                );
                var errorBorder = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.errorColor,
                    width: 1.5,
                  ),
                );
                return DropdownButtonFormField2<String>(
                  isExpanded: true,
                  value: state.selectedBathroomNumber,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: focusedBorder,
                    errorBorder: errorBorder,
                    focusedErrorBorder: errorBorder,
                  ),
                  hint: Text(
                    AppLocalizations.of(context).currentResidenceSelect,
                    style: AppTextStyleSU.regular16(AppColors.lightText),
                  ),
                  selectedItemBuilder: (context) {
                    return context
                        .read<CurrentResidenceCubit>()
                        .state
                        .numbersList!
                        .map((item) {
                          return Text(
                            item,
                            style: AppTextStyleSU.regular18(
                              AppColors.primaryText,
                            ),
                          );
                        })
                        .toList();
                  },
                  items:
                      context
                          .read<CurrentResidenceCubit>()
                          .state
                          .numbersList!
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(
                                item,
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
                      ).currentResidencePleaseSelectBathrooms;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    context.read<CurrentResidenceCubit>().setNumberOfBathrooms(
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
        );
      },
    );
  }
}
