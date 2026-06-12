part of '../current_residence_view3.dart';

class LivingWithFamilyFriendsWidget extends StatefulWidget {
  final ValueChanged<FocusNode>? onFocusNodeReady;
  const LivingWithFamilyFriendsWidget({super.key, this.onFocusNodeReady});

  @override
  State<LivingWithFamilyFriendsWidget> createState() =>
      _LivingWithFamilyFriendsWidgetState();
}

class _LivingWithFamilyFriendsWidgetState
    extends State<LivingWithFamilyFriendsWidget> {
  final TextEditingController rentAmountController = TextEditingController();
  final FocusNode rentAmountFocusNode = FocusNode();
  bool _isUserTyping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onFocusNodeReady?.call(rentAmountFocusNode);
    });
    // Initialize controller with auto-filled value
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<CurrentResidenceCubit>().state;
      print('=== Living With Family Friends Widget initState ===');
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
          rentAmountController.text = '\$${amount.toStringAsFixed(0)}';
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
        print('=== Living With Family Friends Widget BlocListener ===');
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
              labelWidget: RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).currentResidenceCurrentRent,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
              ),
              // labelText: "Current monthly rent (if applicable)",
              labelTextSize: 14.sp,
              keyboardType: TextInputType.number,
              hintText: "\$0",
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                TextInputFormatter.withFunction((oldValue, newValue) {
                  if (newValue.text.isEmpty) {
                    return const TextEditingValue(text: '');
                  }

                  // Format with dollar sign
                  String newText = '\$${newValue.text}';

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
          ],
        );
      },
    );
  }
}
