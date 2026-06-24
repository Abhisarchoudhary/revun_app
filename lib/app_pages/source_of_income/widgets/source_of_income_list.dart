import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_income_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../common_widget/app_common_button.dart';
import '../../../common_widget/app_loader.dart';
import '../../../utils/app_textstyle_su.dart';
import '../../../utils/image_path.dart';
import '../cubit/source_of_icome_cubit.dart';
import '../source_of_income_view.dart';

class SourceOfIncomeListView extends StatefulWidget {
  const SourceOfIncomeListView({super.key});

  @override
  State<SourceOfIncomeListView> createState() => _SourceOfIncomeListViewState();
}

class _SourceOfIncomeListViewState extends State<SourceOfIncomeListView> {
  List<int> selectedIndices = [];
  bool isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    // Load existing income data when page opens
    context.read<SourceOfIncomeCubit>().loadAllIncomeData();
  }

  void toggleSelection(int index) {
    setState(() {
      if (selectedIndices.contains(index)) {
        selectedIndices.remove(index);
      } else {
        selectedIndices.add(index);
      }
      isSelectionMode = selectedIndices.isNotEmpty;
    });
  }

  void clearSelection() {
    setState(() {
      selectedIndices.clear();
      isSelectionMode = false;
    });
  }

  void showDeleteConfirmation() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2), // semi-transparent layer
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // 10% blur approx
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).sourceIncomeDeleteSelectedTitle,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    20.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).sourceIncomeDeleteSelectedConfirm,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 1.25,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text:
                                AppLocalizations.of(context).sourceIncomeCancel,
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            fontStyle: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                            borderWidth: 1.5,
                            // borderWidth: 1.5,
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text:
                                AppLocalizations.of(context).sourceIncomeDelete,
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                            onPressed: () {
                              Navigator.pop(context);
                              deleteSelectedItems();
                            },
                            fontStyle: AppTextStyleSU.semiBold18(
                              AppColors.errorColor,
                            ),
                            // backgroundColor: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void deleteSelectedItems() {
    // Delete selected items from the cubit
    context.read<SourceOfIncomeCubit>().deleteSelectedIncomes(
      context,
      selectedIndices,
    );
    clearSelection();
  }

  String getIncomeTypeLabel(SourceOfIncomeType type) {
    switch (type) {
      case SourceOfIncomeType.employed:
        return AppLocalizations.of(context).sourceIncomeTypeEmployed;
      case SourceOfIncomeType.selfEmployed:
        return AppLocalizations.of(context).sourceIncomeTypeSelfEmployed;
      case SourceOfIncomeType.governmentAssistance:
        return AppLocalizations.of(
          context,
        ).sourceIncomeTypeGovernmentAssistance;
      case SourceOfIncomeType.studentNoIncome:
        return AppLocalizations.of(context).sourceIncomeTypeStudentNoIncome;
      case SourceOfIncomeType.studentSupported:
        return AppLocalizations.of(context).sourceIncomeTypeStudentSupported;
    }
  }

  String getIncomeDisplayName(SourceOfIncomeData income) {
    switch (income.sourceOfIncomeType) {
      case SourceOfIncomeType.employed:
        return income.occupation ??
            AppLocalizations.of(context).sourceIncomeUnknownEmployer;
      case SourceOfIncomeType.selfEmployed:
        return income.serviceProvider ??
            AppLocalizations.of(context).sourceIncomeSelfEmployedBusiness;
      case SourceOfIncomeType.governmentAssistance:
        return income.governmentProgram ??
            AppLocalizations.of(context).sourceIncomeGovernmentProgram;
      case SourceOfIncomeType.studentNoIncome:
      case SourceOfIncomeType.studentSupported:
        return income.schoolName ??
            AppLocalizations.of(context).sourceIncomeEducationalInstitution;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textWhiteColor,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        backgroundColor: AppColors.textWhiteColor,
        elevation: 0,
        leading:
            isSelectionMode
                ? IconButton(icon: Icon(Icons.clear), onPressed: clearSelection)
                : IconButton(
                  icon: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
        title: Text(
          isSelectionMode ? '' : AppLocalizations.of(context).sourceIncomeTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        centerTitle: isSelectionMode ? false : true,
        actions:
            isSelectionMode
                ? [
                  IconButton(
                    onPressed: () {
                      // showDeleteConfirmation();
                    },
                    // onPressed:
                    //     selectedIndices.isEmpty ? null : showDeleteConfirmation,
                    icon: Container(
                      height: 40,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),

                      child: Text(
                        '${selectedIndices.length} Selected',
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  16.horizontalSpace,
                ]
                : [
                  Padding(
                    padding: const EdgeInsets.only(right: 24.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isSelectionMode = true;
                        });
                      },
                      child: SizedBox(
                        height: 24.h,
                        width: 24.w,
                        child: SvgIcon(assetPath: ImagePath.deleteIcon2),
                      ),
                    ),
                  ),
                ],
      ),

      //   appBar: AppBar(
      //     surfaceTintColor: Colors.white,
      //     backgroundColor: AppColors.textWhiteColor,
      //     elevation: 0,
      //     leading: IconButton(
      //     icon: Padding(
      //     padding: EdgeInsets.only(left: 4.0),
      // child: SvgPicture.asset(
      //   isSelectionMode?ImagePath.closecircleIcon:ImagePath.backThemeIcon,
      // height: 40.h,
      // width: 40.w,

      // ),
      // ),

      //       onPressed: () {
      //         if (isSelectionMode) {
      //           clearSelection();
      //         } else {
      //           Navigator.pop(context);
      //         }
      //       },

      //     ),
      //     title: Text(
      //       isSelectionMode
      //           ? '${selectedIndices.length} Income${selectedIndices.length > 1 ? 's' : ''} Selected'
      //           : 'Source of Income',
      //       style: AppTextStyleSU.semiBold16(AppColors.primaryText),
      //     ),
      //     centerTitle:isSelectionMode?false: true,
      //     actions: isSelectionMode
      //         ? [
      //       IconButton(
      //         onPressed:selectedIndices.isEmpty?null: showDeleteConfirmation,
      //         icon: Container(
      //           height: 40,
      //           // width: 93,
      //           padding: EdgeInsets.symmetric(horizontal:12.w,vertical: 10.h),
      //           decoration: BoxDecoration(
      //             color: AppColors.primaryColor,
      //             borderRadius: BorderRadius.circular(20.r),
      //           ),
      //           child: Row(
      //             children: [
      //               Text(
      //                 'Delete',
      //                 style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
      //               ),
      //               8.horizontalSpace,
      //               Icon(
      //                 Icons.delete_outline,
      //                 color: AppColors.textWhiteColor,
      //                 size: 20.sp,
      //               ),
      //             ],
      //           ),
      //         ),
      //       ),
      //       16.horizontalSpace,
      //     ]
      //         : [
      //       Padding(
      //         padding: const EdgeInsets.only(right: 16.0),
      //         child: Container(
      //           height: 40,
      //           width: 40,
      //           decoration: BoxDecoration(
      //             color: Color(0xFFF6F7F8),
      //             shape: BoxShape.circle,
      //             border: Border.all(color: Color(0xFFF3F4F6),width: 2)
      //           ),
      //           child: IconButton(

      //             onPressed: () {
      //               // Show delete icon to enter selection mode
      //               setState(() {
      //                 isSelectionMode = true;
      //               });
      //             },
      //             padding: EdgeInsetsDirectional.all(0),
      //             icon: Icon(
      //               Icons.delete_outline,
      //               color: AppColors.primaryText,
      //               size: 24.sp,
      //             ),
      //           ),
      //         ),
      //       ),
      //     ],
      //   ),
      body: BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
        builder: (context, state) {
          final incomeList = state.sourceOfIncomeList ?? [];

          if (state.isListLoading == true) {
            return Center(child: AppLoader());
          }

          return Column(
            children: [
              Expanded(
                child:
                    incomeList.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 64.sp,
                                color: AppColors.lightText,
                              ),
                              16.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).sourceIncomeNoSourcesAddedYet,
                                style: AppTextStyleSU.medium16(
                                  AppColors.lightText,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).sourceIncomeTapToGetStarted,
                                style: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                ),
                              ),
                            ],
                          ),
                        )
                        : ListView.builder(
                          padding: EdgeInsets.all(16.w),
                          itemCount: incomeList.length,
                          itemBuilder: (context, index) {
                            final income = incomeList[index];
                            final isSelected = selectedIndices.contains(index);

                            return Row(
                              children: [
                                Container(
                                  child:
                                      isSelectionMode
                                          ? Checkbox(
                                            value: isSelected,
                                            onChanged:
                                                (value) =>
                                                    toggleSelection(index),
                                            activeColor:
                                                AppColors.newPrimaryColor,

                                            checkColor: Colors.white,
                                            side:
                                                MaterialStateBorderSide.resolveWith(
                                                  (states) => BorderSide(
                                                    color:
                                                        AppColors
                                                            .newPrimaryColor,
                                                    width: 2,
                                                  ),
                                                ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(2.r),
                                            ),
                                          )
                                          : null,
                                ),
                                Expanded(
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 12.h),
                                    // decoration: BoxDecoration(
                                    //   color: AppColors.textWhiteColor,
                                    //   borderRadius: BorderRadius.circular(24.r),
                                    //   border: Border.all(
                                    //     color: Color(0xFFF3F4F6),
                                    //     width: 1.5,
                                    //   ),
                                    // ),
                                    child: ListTile(
                                      visualDensity: const VisualDensity(
                                        vertical: 1.0,
                                      ),
                                      contentPadding: EdgeInsets.only(
                                        left: 16.w,
                                        right: 16.h,
                                      ),

                                      title: Text(
                                        getIncomeDisplayName(income),
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),

                                      subtitle: Text(
                                        getIncomeTypeLabel(
                                          income.sourceOfIncomeType,
                                        ),
                                        style: AppTextStyleSU.regular16(
                                          AppColors.lightText,
                                        ),
                                      ),
                                      trailing:
                                          isSelectionMode
                                              ? null
                                              : Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 0.0,
                                                ),
                                                child: Container(
                                                  height: 40,
                                                  width: 40,
                                                  // decoration: BoxDecoration(
                                                  //   color: Color(0xFFF6F7F8),
                                                  //   shape: BoxShape.circle,
                                                  //   border: Border.all(
                                                  //     color: Color(0xFFF3F4F6),
                                                  //     width: 2,
                                                  //   ),
                                                  // ),
                                                  child: Icon(
                                                    Icons.chevron_right,
                                                    color:
                                                        AppColors.primaryColor,
                                                    size: 30.sp,
                                                  ),
                                                ),
                                              ),
                                      onTap: () async {
                                        if (isSelectionMode) {
                                          toggleSelection(index);
                                        } else {
                                          // Add a small delay to ensure state is cleaned up
                                          await Future.delayed(
                                            Duration(milliseconds: 100),
                                          );

                                          if (mounted) {
                                            context
                                                .read<SourceOfIncomeCubit>()
                                                .editIncomeSource(
                                                  income,
                                                  index,
                                                );

                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (_) => SourceOfIncomeView(
                                                      showStepIndicator: true,
                                                    ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      onLongPress: () {
                                        if (!isSelectionMode) {
                                          setState(() {
                                            isSelectionMode = true;
                                            selectedIndices.add(index);
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
              ),

              // Add Additional Income Button
              isSelectionMode && selectedIndices.isEmpty
                  ? SizedBox.shrink()
                  : selectedIndices.isNotEmpty
                  ? Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 36.h,
                    ),
                    child: AppCommonButtonContainer(
                      height: 48.h,
                      width: 152.w,
                      onPressed: () {
                        showDeleteConfirmation();
                        // context.read<PetsCubit>().clearPetFormForNewEntry();
                        // NavigationService.navigateToReplacement(
                        //   AppRoutes.petsView,
                        // );
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      text:
                          AppLocalizations.of(context).sourceIncomeDeleteIncome,
                      borderWidth: 1.5,
                      fontStyle: AppTextStyleSU.semiBold14(
                        AppColors.errorColor,
                      ),
                      borderColor: AppColors.errorColor,
                      textColor: AppColors.errorColor,
                      backgroundColor: AppColors.textWhiteColor,
                      prefixIcon: SvgIcon(
                        assetPath: ImagePath.deleteIcon2,
                        height: 19.h,
                        width: 19.w,
                        color: AppColors.errorColor,
                      ),
                    ),
                  )
                  : Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 36.h,
                    ),
                    child: AppCommonButtonContainer(
                      onPressed: () {
                        // Clear any existing form data and open the add-income
                        // FORM directly (startInForm) — without it the view would
                        // show the summary again because incomes already exist.
                        context
                            .read<SourceOfIncomeCubit>()
                            .clearSelectedSource();
                        NavigationService.navigateTo(
                          AppRoutes.sourceOfIncomeView,
                          arguments: {
                            'showStepIndicator': true,
                            'startInForm': true,
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      text:
                          AppLocalizations.of(
                            context,
                          ).sourceIncomeAdditionalIncome,
                      height: 40.h,
                      width: 188.w,
                      // width: 211.w,
                      // height: 32.h,
                      borderWidth: 1.5,
                      fontStyle: AppTextStyleSU.semiBold14(
                        AppColors.newPrimaryColor,
                      ),
                      borderColor: AppColors.newPrimaryColor,
                      textColor: AppColors.newPrimaryColor,
                      backgroundColor: AppColors.textWhiteColor,
                      prefixIcon: SvgPicture.asset(
                        ImagePath.additionalIcon,
                        height: 16.h,
                        width: 16.h,
                        color: AppColors.newPrimaryColor,
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
