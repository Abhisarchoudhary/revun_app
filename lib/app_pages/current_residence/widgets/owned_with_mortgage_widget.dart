part of '../current_residence_view3.dart';

class OwnedWithMortgageWidget extends StatefulWidget {
  final ValueChanged<FocusNode>? onFocusNodeReady;
  const OwnedWithMortgageWidget({super.key, this.onFocusNodeReady});

  @override
  State<OwnedWithMortgageWidget> createState() =>
      _OwnedWithMortgageWidgetState();
}

class _OwnedWithMortgageWidgetState extends State<OwnedWithMortgageWidget> {
  final TextEditingController rentAmountController = TextEditingController();
  final FocusNode rentAmountFocusNode = FocusNode();
  bool _isUserTyping = false;

  /// Adds thousands separators to a digits-only string, e.g. "2000" -> "2,000".
  static String _formatWithCommas(String digits) {
    if (digits.isEmpty) return '';
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i != 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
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
      print('=== Owned With Mortgage Widget initState ===');
      print('State rentAmount: "${state.rentAmount ?? "empty"}"');
      print('Controller rentAmount: "${rentAmountController.text}"');

      if (state.rentAmount != null && state.rentAmount!.isNotEmpty) {
        // Format the amount properly for display
        String rentAmount = state.rentAmount!;

        // Remove any existing formatting
        rentAmount = rentAmount.replaceAll(RegExp(r'[^\d.]'), '');

        // Convert to double and format with currency
        double? amount = double.tryParse(rentAmount);
        if (amount != null && amount > 0) {
          // Format as currency for display
          rentAmountController.text =
              '\$${_formatWithCommas(amount.toStringAsFixed(0))}';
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
        print('=== Owned With Mortgage Widget BlocListener ===');
        print('State rentAmount: "${state.rentAmount ?? "empty"}"');
        print('Controller rentAmount: "${rentAmountController.text}"');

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
            String formattedAmount = '\$${amount.toStringAsFixed(0)}';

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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Text(
            //   "Living here since",
            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            // ),
            // 12.verticalSpace,
            BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
              builder: (context, state) {
                return MyAccountTextField(
                  readOnly: true,
                  showCalendarIcon: false,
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
                  hintText:
                      AppLocalizations.of(context).currentResidenceChooseDate,
                  labelTextSize: 16.sp,
                  labelText:
                      AppLocalizations.of(
                        context,
                      ).currentResidenceLivingHereSince,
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
              labelText:
                  AppLocalizations.of(
                    context,
                  ).currentResidenceCurrentMortgagePayment,
              hintText: '\$0',
              labelTextSize: 16.sp,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                TextInputFormatter.withFunction((oldValue, newValue) {
                  if (newValue.text.isEmpty) {
                    return const TextEditingValue(text: '');
                  }

                  // Group digits with thousands separators, e.g. $2,000
                  final digits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
                  final newText = '\$${_formatWithCommas(digits)}';

                  return TextEditingValue(
                    text: newText,
                    selection: TextSelection.collapsed(offset: newText.length),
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
            //   "Payment obligation",
            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            // ),
            // 12.verticalSpace,
            Text(
              AppLocalizations.of(context).currentResidencePaymentObligation,

              style: AppTextStyleSU.regular16(
                AppColors.subTextColor2,
                textHeight: 16 / 14,
              ),
            ),
            4.verticalSpace,
            BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
              builder: (context, state) {
                var border = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.backButtonBorderColor,
                    // : AppColors.lightText,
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
                String? data =
                    state.selectedPaymentObligation == true
                        ? "Yes"
                        : state.selectedPaymentObligation == false
                        ? "No"
                        : null;
                return DropdownButtonFormField2<String>(
                  isExpanded: true,

                  value: data,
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
                    // style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  selectedItemBuilder: (context) {
                    return ["Yes", "No"].map((item) {
                      return Text(
                        item,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      );
                    }).toList();
                  },
                  items:
                      ["Yes", "No"]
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
                      ).currentResidencePleaseSelectOption;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    context
                        .read<CurrentResidenceCubit>()
                        .selectPaymentObligation(value);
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
            6.verticalSpace,

            Text(
              AppLocalizations.of(
                context,
              ).currentResidenceMortgageAfterTenancyQuestion,

              style: AppTextStyleSU.regular14(
                AppColors.textSecondary,
                textHeight: 20 / 14,
              ),
            ),
          ],
        );
      },
    );
  }
}
