// part of '../schedule_tour_view.dart';
//
// typedef MenuEntry = DropdownMenuEntry<String>;
//
// class YourDetailsWidget extends StatefulWidget {
//   const YourDetailsWidget({super.key});
//
//   @override
//   State<YourDetailsWidget> createState() => _YourDetailsWidgetState();
// }
//
// class _YourDetailsWidgetState extends State<YourDetailsWidget> {
//   final TextEditingController moneyIncomeController = TextEditingController();
//   final TextEditingController occupationController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     final state = context.read<ScheduleTourCubit>().state;
//     if (state.tourUserDataResponse?.data?.monthlyIncome != null) {
//       moneyIncomeController.text =
//           "\$${state.tourUserDataResponse!.data!.monthlyIncome!.toString()}";
//     }
//     context.read<ScheduleTourCubit>().yourDetailsInit();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
//       builder: (context, state) {
//         return Column(
//           children: [
//             Expanded(
//               child: ListView(
//                 children: [
//                   40.verticalSpace,
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Monthly income",
//                               style: AppTextStyleSU.semiBold18(
//                                 AppColors.primaryText,
//                               ),
//                             ),
//                             12.verticalSpace,
//                             MyAccountTextField(
//                               controller: moneyIncomeController,
//                               labelText: "Gross income (Before Tax)",
//                               labelTextSize: 14,
//                               inputFormatters: [
//                                 FilteringTextInputFormatter.digitsOnly,
//                                 TextInputFormatter.withFunction((
//                                   oldValue,
//                                   newValue,
//                                 ) {
//                                   if (newValue.text.isEmpty) {
//                                     return const TextEditingValue(text: '');
//                                   }
//                                   String newText = '\$${newValue.text}';
//                                   return TextEditingValue(
//                                     text: newText,
//                                     selection: TextSelection.collapsed(
//                                       offset: newText.length,
//                                     ),
//                                   );
//                                 }),
//                               ],
//                               hasError:
//                                   state.monthlyIncomeError != null &&
//                                   state.monthlyIncomeError!.isError == true,
//                               keyboardType: TextInputType.number,
//                               onChanged: (value) {
//                                 context
//                                     .read<ScheduleTourCubit>()
//                                     .updateMonthlyIncome(value);
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                       16.horizontalSpace,
//                       Expanded(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Move in date",
//                               style: AppTextStyleSU.semiBold18(
//                                 AppColors.primaryText,
//                               ),
//                             ),
//                             12.verticalSpace,
//                             MyAccountTextField(
//                               labelTextSize: 14,
//                               labelText: "Pick Move-In Day",
//                               readOnly: true,
//                               hintText: "Choose date",
//                               hasError:
//                                   state.moveInDateError != null &&
//                                   state.moveInDateError!.isError == true,
//                               prefixIcon: SizedBox(
//                                 height: 16.h,
//                                 width: 16.w,
//                                 child: Center(
//                                   child: SvgIcon(
//                                     assetPath: ImagePath.calenderIcon,
//                                   ),
//                                 ),
//                               ),
//                               onTap: () {
//                                 context
//                                     .read<ScheduleTourCubit>()
//                                     .selectPreferredMoveInDate(context);
//                               },
//                               controller: TextEditingController(
//                                 text:
//                                     state.preferredMoveInDate != null
//                                         ? DateFormat(
//                                           'dd/MM/yyyy',
//                                         ).format(state.preferredMoveInDate!)
//                                         : '',
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   24.verticalSpace,
//                   Text(
//                     "Credit score",
//                     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//                   ),
//                   12.verticalSpace,
//                   Text(
//                     "Enter your current credit score",
//                     style: AppTextStyleSU.regular14(AppColors.lightText),
//                   ),
//                   4.verticalSpace,
//                   Builder(
//                     builder: (context) {
//                       var border = OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8.r),
//                         borderSide: BorderSide(
//                           color:
//                               state.creditScoreError != null &&
//                                       state.creditScoreError!.isError == true
//                                   ? AppColors.errorColor
//                                   : state.selectedCreditScore != null
//                                   ? AppColors.lightText
//                                   : AppColors.lightText,
//                           width: 1.5,
//                         ),
//                       );
//                       return SizedBox(
//                         height: 50.h,
//                         child: DropdownButtonFormField2<String>(
//                           isExpanded: true,
//                           decoration: InputDecoration(
//                             contentPadding: const EdgeInsets.symmetric(
//                               vertical: 16,
//                             ),
//                             border: border,
//                             enabledBorder: border,
//                             focusedBorder: border,
//                             errorBorder: border,
//                             focusedErrorBorder: border,
//                           ),
//                           hint: Text(
//                             state.selectedCreditScore ?? 'Select',
//                             style: AppTextStyleSU.regular14(
//                               state.selectedCreditScore == null
//                                   ? AppColors.lightText
//                                   : AppColors.primaryText,
//                             ),
//                           ),
//                           items:
//                               context
//                                   .read<ScheduleTourCubit>()
//                                   .state
//                                   .availableCreditScores!
//                                   .map(
//                                     (item) => DropdownMenuItem<String>(
//                                       value: item,
//                                       child: Text(
//                                         item,
//                                         style: AppTextStyleSU.regular14(
//                                           AppColors.primaryText,
//                                         ),
//                                       ),
//                                     ),
//                                   )
//                                   .toList(),
//                           validator: (value) {
//                             if (value == null) {
//                               return 'Please select credit score.';
//                             }
//                             return null;
//                           },
//                           onChanged: (value) {
//                             context.read<ScheduleTourCubit>().selectCreditScore(
//                               value,
//                             );
//                           },
//                           buttonStyleData: ButtonStyleData(
//                             padding: EdgeInsets.only(right: 8),
//                           ),
//                           iconStyleData: const IconStyleData(
//                             icon: Icon(
//                               Icons.keyboard_arrow_down,
//                               color: AppColors.primaryText,
//                             ),
//                             iconSize: 24,
//                           ),
//                           dropdownStyleData: DropdownStyleData(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                           ),
//                           menuItemStyleData: const MenuItemStyleData(
//                             padding: EdgeInsets.symmetric(horizontal: 16),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                   24.verticalSpace,
//                   Text(
//                     "Source of income",
//                     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//                   ),
//                   12.verticalSpace,
//                   Text(
//                     "Tell us about your financial source",
//                     style: AppTextStyleSU.regular14(AppColors.lightText),
//                   ),
//                   4.verticalSpace,
//                   Builder(
//                     builder: (context) {
//                       var border = OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8.r),
//                         borderSide: BorderSide(
//                           color:
//                               state.sourceOfIncomeError != null &&
//                                       state.sourceOfIncomeError!.isError == true
//                                   ? AppColors.errorColor
//                                   : state.selectedSourceOfIncome != null
//                                   ? AppColors.lightText
//                                   : AppColors.lightText,
//                           width: 1.5,
//                         ),
//                       );
//                       return SizedBox(
//                         height: 50.h,
//                         child: DropdownButtonFormField2<String>(
//                           isExpanded: true,
//                           decoration: InputDecoration(
//                             contentPadding: const EdgeInsets.symmetric(
//                               vertical: 16,
//                             ),
//                             border: border,
//                             enabledBorder: border,
//                             focusedBorder: border,
//                             errorBorder: border,
//                             focusedErrorBorder: border,
//                           ),
//                           hint: Text(
//                             state.selectedSourceOfIncome ?? 'Select',
//                             style: AppTextStyleSU.regular14(
//                               state.selectedSourceOfIncome == null
//                                   ? AppColors.lightText
//                                   : AppColors.primaryText,
//                             ),
//                           ),
//                           items:
//                               context
//                                   .read<ScheduleTourCubit>()
//                                   .state
//                                   .availableSourcesOfIncome!
//                                   .map(
//                                     (item) => DropdownMenuItem<String>(
//                                       value: item,
//                                       child: Text(
//                                         item,
//                                         style: AppTextStyleSU.regular14(
//                                           AppColors.primaryText,
//                                         ),
//                                       ),
//                                     ),
//                                   )
//                                   .toList(),
//                           validator: (value) {
//                             if (value == null) {
//                               return 'Please select source of income.';
//                             }
//                             return null;
//                           },
//                           onChanged: (value) {
//                             context
//                                 .read<ScheduleTourCubit>()
//                                 .selectSourceOfIncome(value);
//                           },
//                           buttonStyleData: const ButtonStyleData(
//                             padding: EdgeInsets.only(right: 8),
//                           ),
//                           iconStyleData: const IconStyleData(
//                             icon: Icon(
//                               Icons.keyboard_arrow_down,
//                               color: AppColors.primaryText,
//                             ),
//                             iconSize: 24,
//                           ),
//                           dropdownStyleData: DropdownStyleData(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                           ),
//                           menuItemStyleData: const MenuItemStyleData(
//                             padding: EdgeInsets.symmetric(horizontal: 16),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                   if (state.selectedSourceOfIncome == "Employed") ...[
//                     24.verticalSpace,
//                     Text(
//                       "Occupation",
//                       style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//                     ),
//                     12.verticalSpace,
//                     Text(
//                       "Job title or type of work",
//                       style: AppTextStyleSU.regular14(AppColors.lightText),
//                     ),
//                     4.verticalSpace,
//                     Builder(
//                       builder: (context) {
//                         var border = OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8.r),
//                           borderSide: BorderSide(
//                             color:
//                                 state.occupationError != null &&
//                                         state.occupationError!.isError == true
//                                     ? AppColors.errorColor
//                                     : state.selectedOccupation != null
//                                     ? AppColors.lightText
//                                     : AppColors.lightText,
//                             width: 1.5,
//                           ),
//                         );
//                         return SizedBox(
//                           height: 50.h,
//                           child: DropdownButtonFormField2<String>(
//                             isExpanded: true,
//                             dropdownSearchData: DropdownSearchData(
//                               searchController: occupationController,
//                               searchInnerWidgetHeight: 50,
//                               searchInnerWidget: Container(
//                                 height: 50,
//                                 padding: const EdgeInsets.only(
//                                   top: 8,
//                                   bottom: 4,
//                                   right: 8,
//                                   left: 8,
//                                 ),
//                                 child: TextFormField(
//                                   expands: true,
//                                   maxLines: null,
//                                   controller: occupationController,
//                                   decoration: InputDecoration(
//                                     isDense: true,
//                                     contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 10,
//                                       vertical: 8,
//                                     ),
//                                     hintText: 'Search for an item...',
//                                     hintStyle: const TextStyle(fontSize: 12),
//                                     border: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               searchMatchFn: (item, searchValue) {
//                                 return item.value
//                                     .toString()
//                                     .toLowerCase()
//                                     .contains(searchValue.toLowerCase());
//                               },
//                             ),
//                             decoration: InputDecoration(
//                               contentPadding: const EdgeInsets.symmetric(
//                                 vertical: 16,
//                               ),
//                               border: border,
//                               enabledBorder: border,
//                               focusedBorder: border,
//                               errorBorder: border,
//                               focusedErrorBorder: border,
//                             ),
//                             hint: Text(
//                               state.selectedOccupation ?? 'Select',
//                               style: AppTextStyleSU.regular14(
//                                 state.selectedOccupation == null
//                                     ? AppColors.lightText
//                                     : AppColors.primaryText,
//                               ),
//                             ),
//                             items:
//                                 context
//                                     .read<ScheduleTourCubit>()
//                                     .state
//                                     .availableOccupations!
//                                     .map(
//                                       (item) => DropdownMenuItem<String>(
//                                         value: item,
//                                         child: Text(
//                                           item,
//                                           style: AppTextStyleSU.regular14(
//                                             AppColors.primaryText,
//                                           ),
//                                         ),
//                                       ),
//                                     )
//                                     .toList(),
//                             validator: (value) {
//                               if (value == null) {
//                                 return 'Please select gender.';
//                               }
//                               return null;
//                             },
//                             onChanged: (value) {
//                               context
//                                   .read<ScheduleTourCubit>()
//                                   .selectOccupation(value);
//                             },
//                             buttonStyleData: const ButtonStyleData(
//                               padding: EdgeInsets.only(right: 8),
//                             ),
//                             iconStyleData: const IconStyleData(
//                               icon: Icon(
//                                 Icons.keyboard_arrow_down,
//                                 color: AppColors.primaryText,
//                               ),
//                               iconSize: 24,
//                             ),
//                             dropdownStyleData: DropdownStyleData(
//                               isOverButton: true,
//                               offset: const Offset(0, 8),
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(15),
//                               ),
//                             ),
//                             menuItemStyleData: const MenuItemStyleData(
//                               padding: EdgeInsets.symmetric(horizontal: 16),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
//               builder: (context, state) {
//                 final isEnabled = context.read<ScheduleTourCubit>().isFormValid;
//                 return AppCommonButtonContainer(
//                   onPressed: () {
//                     final isEnabled =
//                         context.read<ScheduleTourCubit>().isFormValid;
//                     context.read<ScheduleTourCubit>().validateAndShowError();
//                     if (isEnabled) {
//                       context.read<ScheduleTourCubit>().continueToNextStep3(
//                         false,
//                       );
//                     }
//                   },
//                   text: "Continue",
//                   borderRadius: BorderRadius.circular(16.r),
//                   backgroundColor:
//                       isEnabled
//                           ? AppColors
//                               .primaryColor // enabled color
//                           : AppColors.lightGrayBorderColor, // dim/gray color
//                 );
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

part of '../schedule_tour_view.dart';

typedef MenuEntry = DropdownMenuEntry<String>;

class YourDetailsWidget extends StatefulWidget {
  const YourDetailsWidget({super.key});

  @override
  State<YourDetailsWidget> createState() => _YourDetailsWidgetState();
}

class _YourDetailsWidgetState extends State<YourDetailsWidget> {
  final TextEditingController moneyIncomeController = TextEditingController();
  final TextEditingController occupationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = context.read<ScheduleTourCubit>().state;
    if (state.tourUserDataResponse?.data?.monthlyIncome != null) {
      moneyIncomeController.text =
          "\$${state.tourUserDataResponse!.data!.monthlyIncome!.toString()}";
    }
    context.read<ScheduleTourCubit>().yourDetailsInit();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            24.verticalSpace,
            Stack(
              children: [
                Image.asset(
                  ImagePath.moveInDateImage,
                  height: 300.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ],
            ),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: MyAccountTextField(
                labelTextSize: 16,
                labelText: "Select a date",
                labelSpace: 16.verticalSpace,
                readOnly: true,
                hintText: "Choose date",
                hasError:
                    state.moveInDateError != null &&
                    state.moveInDateError!.isError == true,
                suffixIcon: SizedBox(
                  height: 24.h,
                  width: 24.w,
                  child: Center(
                    child: SvgIcon(
                      assetPath: ImagePath.calenderIcon,
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                ),
                onTap: () {
                  context.read<ScheduleTourCubit>().selectPreferredMoveInDate(
                    context,
                  );
                },
                controller: TextEditingController(
                  text:
                      state.preferredMoveInDate != null
                          ? DateFormat(
                            'EEE, MMM, d yyyy',
                          ).format(state.preferredMoveInDate!)
                          : '',
                ),
              ),
            ),
            Spacer(),
            12.verticalSpace,
            BlocBuilder<ScheduleTourCubit, ScheduleTourState>(
              builder: (context, state) {
                // final isEnabled = context.read<ScheduleTourCubit>().isFormValid;
                final isEnabled = state.preferredMoveInDate != null;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: AppCommonButtonContainer(
                    onPressed: () async {
                      // final isEnabled = context.read<ScheduleTourCubit>().isFormValid;
                      final isEnabled = state.preferredMoveInDate != null;
                      context.read<ScheduleTourCubit>().validateAndShowError();
                      if (isEnabled) {
                        try {
                          // AppDialogLoader.show();
                          AccountInfoResponse? data =
                              await AccountDetailsService.getAccountInformation();
                          if (data != null) {
                            // AppDialogLoader.hide();

                            if (data.data?.sourceOfIncome?.isNotEmpty == true) {
                              context
                                  .read<ScheduleTourCubit>()
                                  .continueToNextStep3(false);
                            } else {
                              // AppDialogLoader.hide();
                              bool? isShowSuccess =
                                  await NavigationService.navigateTo(
                                    AppRoutes.creditReportWidget,
                                    arguments: {
                                      "isRoommate": false,
                                      "creditReportFor": "tours",
                                    },
                                  );
                              if (isShowSuccess == true) {
                                CreditGeneratingDialog.show(
                                  context,
                                  onDonePressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) =>
                                                const ScheduleSourceOfIncome(),
                                      ),
                                    );
                                  },
                                );
                              }
                            }
                          }
                        } finally {
                          // AppDialogLoader.hide();
                        }
                      } else {
                        ShowAppMessage.showToast(
                          "Please select a move-in date.",
                        );
                      }
                    },
                    text: "Continue",
                    backgroundColor: AppColors.newPrimaryColor,
                    isDisabled: !isEnabled,
                    borderRadius: BorderRadius.circular(16.r),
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
