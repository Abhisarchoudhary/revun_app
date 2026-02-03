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
            Stack(
              children: [
                Image.asset(
                  ImagePath.moveInDateImage,
                  height: 300.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                // Positioned(
                //   bottom: 0.h,
                //   width: MediaQuery.of(context).size.width,
                //   child: ClipRRect(
                //     child: BackdropFilter(
                //       filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                //       child: Container(
                //         padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 15.h),
                //         height: 48.h,
                //         color: AppColors.primaryText.withOpacity(.3),
                //         child: Text("What’s your expected move-in date?",style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
            32.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text("What’s your expected move-in date?",style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: MyAccountTextField(
                labelTextSize: 16,
                labelText: "Pick move-in date",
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
                    child: SvgIcon(assetPath: ImagePath.calenderIcon,
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                ),
                // suffixIcon: SizedBox(
                //   height: 16.h,
                //   width: 16.w,
                //   child: Icon(Icons.keyboard_arrow_down),
                // ),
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
                        // context.read<ScheduleTourCubit>().continueToNextStep3(
                        //   false,
                        // );
                        try {
                          // AppDialogLoader.show();
                          AccountInfoResponse? data = await AccountDetailsService.getAccountInformation();
                          if(data != null) {
                            if(data.data?.sourceOfIncome?.isNotEmpty == true) {
                              context.read<ScheduleTourCubit>().continueToNextStep3(
                                false,
                              );
                            } else {
                              // AppDialogLoader.hide();
                              bool? isShowSuccess = await NavigationService.navigateTo(
                                AppRoutes.creditReportWidget,
                                arguments: {"isRoommate": false},
                              );
                              if(isShowSuccess == true) {
                                showDialog(context: context, builder: (context) => _CreditGeneratingDialog(),);
                              }
                            }
                          }
                        } finally {
                          // AppDialogLoader.hide();
                        }
                      } else {
                        ShowAppMessage.showToast("Please select a move-in date.");
                      }
                    },
                    text: "Continue",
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

class _CreditGeneratingDialog extends StatelessWidget {
  const _CreditGeneratingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(),
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      24.horizontalSpace,
                      Text("Generating....!",style: AppTextStyleSU.semiBold24(AppColors.primaryText),),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            color: AppColors.primaryText,
                            height: 16.h,
                            width: 16.w,
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  SizedBox(
                    width: 321.w,
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(children: [
                      TextSpan(text: "Your ",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.25)),
                      TextSpan(text: "credit report ",style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 1.25)),
                      TextSpan(text: "is being generated. This may take a few moments. You can proceed, and once ready, it will be available in the ",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.25)),
                      TextSpan(text: "\"My Details\"",style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 1.25)),
                      TextSpan(text: " page",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.25)),
                    ],),),
                  ),
                  24.verticalSpace,
                  Image.asset(ImagePath.fullCreditScoreImage,height: 240.h,width: double.infinity,),
                  24.verticalSpace,
                  AppCommonTextButton(
                    width: double.infinity,
                    text: "Continue", onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ScheduleSourceOfIncome(),
                      ),
                    );
                    // context.read<ScheduleTourCubit>().continueToNextStep3(false);
                  },),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

