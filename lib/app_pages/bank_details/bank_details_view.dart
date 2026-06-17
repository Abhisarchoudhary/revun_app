import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/bank_details/cubit/bank_details_cubit.dart';
import 'package:revun/app_pages/bank_details/cubit/bank_details_state.dart';
import 'package:revun/app_pages/bank_details/widgets/deposit_form_dailog.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/keyboard_scroll.dart';

import '../../../common_widget/loading_indicator.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../../models/account_details/account_information_model.dart';

import 'package:http/http.dart' as http;

class BankDetailsView extends StatefulWidget {
  const BankDetailsView({super.key});

  @override
  State<BankDetailsView> createState() => _BankDetailsViewState();
}

class _BankDetailsViewState extends State<BankDetailsView> {
  final TextEditingController accountHolderNameController =
      TextEditingController();

  final TextEditingController institutionNumberController =
      TextEditingController();

  final TextEditingController transitNumberController = TextEditingController();

  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController accountBranchController = TextEditingController();
  final TextEditingController bankSearchController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode accountHolderNameFocusNode = FocusNode();
  final FocusNode institutionNumberFocusNode = FocusNode();
  final FocusNode transitNumberFocusNode = FocusNode();
  final FocusNode accountNumberFocusNode = FocusNode();

  // Controls the form ListView so a focused field can be scrolled above the
  // keyboard (the Scaffold uses resizeToAvoidBottomInset: false).
  final ScrollController _scrollController = ScrollController();

  bool _isKeyboardVisible = false;

  /// On focus, wait for the keyboard to animate in, then lift the field above it.
  void _autoScrollOnFocus(FocusNode node) {
    if (!node.hasFocus) return;
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted || !node.hasFocus) return;
      scrollFocusedAboveKeyboard(node, _scrollController);
    });
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        accountHolderNameFocusNode.hasFocus ||
        institutionNumberFocusNode.hasFocus ||
        transitNumberFocusNode.hasFocus ||
        accountNumberFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    _loadReferenceData();
    accountHolderNameFocusNode.addListener(_updateKeyboardVisibility);
    institutionNumberFocusNode.addListener(_updateKeyboardVisibility);
    transitNumberFocusNode.addListener(_updateKeyboardVisibility);
    accountNumberFocusNode.addListener(_updateKeyboardVisibility);

    // Auto-scroll a tapped field above the keyboard.
    for (final node in [
      accountHolderNameFocusNode,
      institutionNumberFocusNode,
      transitNumberFocusNode,
      accountNumberFocusNode,
    ]) {
      node.addListener(() => _autoScrollOnFocus(node));
    }

    super.initState();
  }

  Future<void> _loadReferenceData() async {
    try {
      final accountDetailsCubit = context.read<AccountDetailsCubit>();
      final bankData = accountDetailsCubit.getBankDetails();
      final personalInfo = accountDetailsCubit.getPersonalInformation();

      if (bankData != null) {
        // Push to cubit state
        context.read<BankDetailsCubit>().autoFillBankData(bankData);

        // Update UI controllers
        _updateControllersWithData(bankData, personalInfo);

        debugPrint('Auto-filled Reference Data: $bankData');
      } else {
        // If no bank data, try to auto-fill from personal information
        if (personalInfo != null) {
          _autoFillFromPersonalInfo(personalInfo);
        }
      }
    } catch (e) {
      debugPrint('Error loading reference data: $e');
    }
  }

  void _autoFillFromPersonalInfo(PersonalInformation personalInfo) {
    // Construct full name from personal information
    final nameParts = <String>[];
    if (personalInfo.firstName?.isNotEmpty == true) {
      nameParts.add(personalInfo.firstName!);
    }
    if (personalInfo.middleName?.isNotEmpty == true) {
      nameParts.add(personalInfo.middleName!);
    }
    if (personalInfo.surName?.isNotEmpty == true) {
      nameParts.add(personalInfo.surName!);
    }

    if (nameParts.isNotEmpty) {
      final fullName = nameParts.join(' ');
      if (accountHolderNameController.text.isEmpty) {
        setState(() {
          accountHolderNameController.text = fullName;
          // Treat personal-info prefill the same as API prefill: read-only
          isAccountHolderNameFromAPI = true;
        });
        context.read<BankDetailsCubit>().updateAccountHolderName(fullName);
      }
    }
  }

  XFile? depositSleep;
  String? selectedBank;
  String? depositSlipUrl;
  bool isAccountHolderNameFromAPI = false; // Track if name came from API
  bool isInstitutionNumberFromAPI =
      false; // Track if institution # came from API
  Future<void> _updateControllersWithData(
    BankDetails bankDetails,
    PersonalInformation? personalInfo,
  ) async {
    if (bankDetails.accountHolderName?.isNotEmpty == true) {
      // API has account holder name - make it read-only with grey background
      setState(() {
        accountHolderNameController.text = bankDetails.accountHolderName!;
        isAccountHolderNameFromAPI = true;
      });
      context.read<BankDetailsCubit>().updateAccountHolderName(
        bankDetails.accountHolderName!,
      );
    } else if (personalInfo != null) {
      // API doesn't have account holder name, but we have personal info - auto-fill
      _autoFillFromPersonalInfo(personalInfo);
    }

    if (bankDetails.bankName?.isNotEmpty == true) {
      selectedBank = bankDetails.bankName!;
      context.read<BankDetailsCubit>().updateBankName(bankDetails.bankName!);
    }

    if (bankDetails.institutionNumber?.isNotEmpty == true) {
      setState(() {
        institutionNumberController.text = bankDetails.institutionNumber!;
        isInstitutionNumberFromAPI = true;
      });
      context.read<BankDetailsCubit>().updateInstitutionNumber(
        bankDetails.institutionNumber!,
      );
    }

    if (bankDetails.transitNumber?.isNotEmpty == true) {
      transitNumberController.text = bankDetails.transitNumber!;
      context.read<BankDetailsCubit>().updateTransitNumber(
        bankDetails.transitNumber!,
      );
    }

    if (bankDetails.accountNumber?.isNotEmpty == true) {
      accountNumberController.text = bankDetails.accountNumber!;
      context.read<BankDetailsCubit>().updateAccountNumber(
        bankDetails.accountNumber!,
      );
    }

    if (bankDetails.directDepositForm?.isNotEmpty == true) {
      final url = bankDetails.directDepositForm!;

      if (url.startsWith("http")) {
        // Remote image
        setState(() {
          depositSlipUrl = url;
          depositSleep = null;
        });
      } else {
        // Local Base64 / file path
        setState(() {
          depositSleep = XFile(url);
          depositSlipUrl = null;
        });
      }
    }
  }

  @override
  void dispose() {
    // Dispose controllers
    accountHolderNameController.dispose();
    institutionNumberController.dispose();
    transitNumberController.dispose();
    accountNumberController.dispose();
    accountBranchController.dispose();

    // Dispose FocusNodes
    accountHolderNameFocusNode.removeListener(_updateKeyboardVisibility);
    institutionNumberFocusNode.removeListener(_updateKeyboardVisibility);
    transitNumberFocusNode.removeListener(_updateKeyboardVisibility);
    accountNumberFocusNode.removeListener(_updateKeyboardVisibility);
    accountHolderNameFocusNode.dispose();
    institutionNumberFocusNode.dispose();
    transitNumberFocusNode.dispose();
    accountNumberFocusNode.dispose();
    bankSearchController.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BankDetailsCubit, BankDetailsState>(
      listener: (context, state) {
        // Force UI update when deposit slip changes
        if (state.depositSlipBase64 == null ||
            state.depositSlipBase64!.isEmpty) {
          if (mounted) {
            setState(() {
              depositSleep = null;
              depositSlipUrl = null;
            });
          }
        }
      },
      child: BlocBuilder<BankDetailsCubit, BankDetailsState>(
        builder: (context, state) {
          final hasDocument = state.depositSlipBase64 != "";

          print(
            "Button Status:${state.depositSlipBase64}---- ${state.isFormValid}---${hasDocument}",
          ); // Debug here
          return Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: CommonAppbar(
              title: AppLocalizations.of(context).bankDetailsTitle,
            ),
            body: Stack(
              children: [
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ListView(
                            controller: _scrollController,
                            // resizeToAvoidBottomInset is false so the list isn't
                            // shrunk by the keyboard. Add the keyboard inset plus
                            // extra room so the auto-scroll can lift even the
                            // lowest field clear of the keyboard and the toolbar.
                            padding: EdgeInsets.only(
                              bottom:
                                  MediaQuery.of(context).viewInsets.bottom > 0
                                      ? MediaQuery.of(
                                            context,
                                          ).viewInsets.bottom +
                                          80.h
                                      : 0.0,
                            ),
                            children: [
                              20.verticalSpace,
                              // Text(
                              //   "Account holder name",
                              //   style: AppTextStyleSU.semiBold18(
                              //     AppColors.primaryText,
                              //   ),
                              // ),
                              // 12.verticalSpace,
                              Builder(
                                builder: (context) {
                                  final hasApiValue =
                                      isAccountHolderNameFromAPI &&
                                      accountHolderNameController
                                          .text
                                          .isNotEmpty;
                                  print('hasApiValue:$hasApiValue');

                                  return hasApiValue
                                      ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            ).bankDetailsAccountHolderFullName,
                                            style: AppTextStyleSU.regular16(
                                              AppColors.subTextColor2,
                                            ),
                                          ),
                                          8.verticalSpace,
                                          Container(
                                            width: double.infinity,
                                            height: 50.h,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 16.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.dividerColor,
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                            child: Text(
                                              accountHolderNameController.text,
                                              style: AppTextStyleSU.regular18(
                                                AppColors.buttonDisabledColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                      : Container(
                                        // padding: EdgeInsets.all(hasApiValue ? 8.w : 0),
                                        decoration: BoxDecoration(
                                          color:
                                              hasApiValue
                                                  ? Colors.transparent
                                                  : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: MyAccountTextField(
                                          hasError:
                                              state.hasAccountHolderNameError,
                                          controller:
                                              accountHolderNameController,
                                          focusNode: accountHolderNameFocusNode,
                                          labelText:
                                              AppLocalizations.of(
                                                context,
                                              ).bankDetailsAccountHolderFullName,
                                          labelTextSize: 16.sp,
                                          textInputAction: TextInputAction.next,
                                          readOnly: isAccountHolderNameFromAPI,
                                          backgroundColor: Colors.transparent,
                                          onSubmitted: (_) {
                                            // Move focus to institution number after bank selection
                                            FocusScope.of(context).unfocus();
                                          },
                                          onChanged: (value) async {
                                            if (!isAccountHolderNameFromAPI) {
                                              context
                                                  .read<BankDetailsCubit>()
                                                  .updateAccountHolderName(
                                                    value,
                                                  );
                                            }
                                          },
                                        ),
                                      );
                                },
                              ),

                              24.verticalSpace,

                              RichText(
                                text: TextSpan(
                                  text:
                                      AppLocalizations.of(
                                        context,
                                      ).bankDetailsBankName,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.subTextColor2,
                                  ),
                                ),
                              ),
                              8.verticalSpace,
                              Builder(
                                builder: (context) {
                                  var border = OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                      color:
                                          state.hasBankNameError
                                              ? AppColors.errorColor
                                              : AppColors.backButtonBorderColor,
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
                                    value: selectedBank,
                                    isExpanded: true,
                                    dropdownSearchData: DropdownSearchData(
                                      searchController: bankSearchController,
                                      searchInnerWidgetHeight: 50,
                                      searchInnerWidget: Container(
                                        height: 50,
                                        padding: const EdgeInsets.only(
                                          top: 8,
                                          bottom: 4,
                                          right: 8,
                                          left: 8,
                                        ),
                                        child: TextFormField(
                                          expands: true,
                                          maxLines: null,
                                          controller: bankSearchController,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 8,
                                                ),
                                            hintText:
                                                AppLocalizations.of(
                                                  context,
                                                ).bankDetailsSearchHint,
                                            hintStyle: AppTextStyleSU.regular14(
                                              AppColors.lightText,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              borderSide: BorderSide(
                                                color:
                                                    AppColors
                                                        .lightGrayBorderColor,
                                                width: 1,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              borderSide: BorderSide(
                                                color:
                                                    AppColors
                                                        .lightGrayBorderColor,
                                                width: 1,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              borderSide: BorderSide(
                                                color: AppColors.primaryColor,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      searchMatchFn: (item, searchValue) {
                                        return item.value
                                            .toString()
                                            .toLowerCase()
                                            .contains(
                                              searchValue.toLowerCase(),
                                            );
                                      },
                                    ),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: focusedBorder,
                                      errorBorder: errorBorder,
                                      focusedErrorBorder: errorBorder,
                                    ),
                                    hint: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).bankDetailsSelectBankHint,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.lightText,
                                      ),
                                    ),
                                    selectedItemBuilder: (context) {
                                      return canadianBanks.map((item) {
                                        // final bool isSelected = selectedBank == item;

                                        return Text(
                                          item,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyleSU.regular18(
                                            AppColors.primaryColor,
                                          ), // Default before select
                                        );
                                      }).toList();
                                    },

                                    items:
                                        canadianBanks
                                            .map(
                                              (
                                                item,
                                              ) => DropdownMenuItem<String>(
                                                value: item,
                                                child: Text(
                                                  item,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      AppTextStyleSU.regular16(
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
                                        ).bankDetailsSelectBankNameError;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) async {
                                      if (value != null) {
                                        // Institution number is derived from the
                                        // selected bank and shown read-only.
                                        final institutionNumber =
                                            canadianBankInstitutionNumbers[value] ??
                                            '';
                                        setState(() {
                                          selectedBank = value;
                                          institutionNumberController.text =
                                              institutionNumber;
                                          isInstitutionNumberFromAPI =
                                              institutionNumber.isNotEmpty;
                                        });
                                        context
                                            .read<BankDetailsCubit>()
                                            .updateBankName(value);
                                        context
                                            .read<BankDetailsCubit>()
                                            .updateInstitutionNumber(
                                              institutionNumber,
                                            );
                                        // Institution number auto-fills, so skip
                                        // it and move focus to transit number.
                                        FocusScope.of(context).requestFocus(
                                          transitNumberFocusNode,
                                        );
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
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                    ),
                                  );
                                },
                              ),

                              24.verticalSpace,
                              Builder(
                                builder: (context) {
                                  final hasApiInstitution =
                                      isInstitutionNumberFromAPI &&
                                      institutionNumberController
                                          .text
                                          .isNotEmpty;

                                  return hasApiInstitution
                                      ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            ).bankDetailsInstitutionNumberLabel,
                                            style: AppTextStyleSU.regular16(
                                              AppColors.subTextColor2,
                                            ),
                                          ),
                                          8.verticalSpace,
                                          Container(
                                            width: double.infinity,
                                            height: 50.h,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 16.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.dividerColor,
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                            child: Text(
                                              institutionNumberController.text,
                                              style: AppTextStyleSU.regular18(
                                                AppColors.buttonDisabledColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                      : MyAccountTextField(
                                        controller: institutionNumberController,
                                        focusNode: institutionNumberFocusNode,
                                        hintText: '000',
                                        labelText:
                                            AppLocalizations.of(
                                              context,
                                            ).bankDetailsInstitutionNumberLabel,
                                        labelTextSize: 16.sp,
                                        textInputAction: TextInputAction.next,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(3),
                                        ],
                                        onSubmitted: (_) {
                                          FocusScope.of(context).requestFocus(
                                            transitNumberFocusNode,
                                          );
                                        },
                                        onChanged: (value) async {
                                          context
                                              .read<BankDetailsCubit>()
                                              .updateInstitutionNumber(value);
                                        },
                                      );
                                },
                              ),
                              24.verticalSpace,
                              MyAccountTextField(
                                hasError: state.hasTransitNumberError,
                                controller: transitNumberController,
                                focusNode: transitNumberFocusNode,
                                hintText: '000 00',
                                labelText:
                                    AppLocalizations.of(
                                      context,
                                    ).bankDetailsTransitNumberLabel,
                                labelTextSize: 16.sp,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(
                                    5,
                                  ), // 5 digits + 1 space
                                ],
                                onChanged: (value) {
                                  String text = value.replaceAll(" ", "");

                                  if (text.length > 3) {
                                    text =
                                        "${text.substring(0, 3)} ${text.substring(3)}";
                                  }

                                  if (text != value) {
                                    transitNumberController
                                        .value = TextEditingValue(
                                      text: text,
                                      selection: TextSelection.collapsed(
                                        offset: text.length,
                                      ),
                                    );
                                  }

                                  context
                                      .read<BankDetailsCubit>()
                                      .updateTransitNumber(text);
                                },

                                onSubmitted: (_) {
                                  //               // Move focus to account number
                                  FocusScope.of(
                                    context,
                                  ).requestFocus(accountNumberFocusNode);
                                },
                                // inputFormatters: [
                                //   FilteringTextInputFormatter.digitsOnly,
                                //   LengthLimitingTextInputFormatter(5),
                                // ],
                                // onChanged: (value) async {
                                //   context
                                //       .read<BankDetailsCubit>()
                                //       .updateTransitNumber(value);
                                // },
                              ),

                              // Row(
                              //   children: [
                              //     Expanded(
                              //       child: Column(
                              //         crossAxisAlignment: CrossAxisAlignment.start,
                              //         children: [
                              //           RichText(
                              //             text: TextSpan(
                              //               text: "Institution number",
                              //               style: AppTextStyleSU.regular16(
                              //                 AppColors.subTextColor2,
                              //               ),
                              //             ),
                              //           ),
                              //           MyAccountTextField(
                              //             hasError: state.hasInstitutionNumberError,

                              //             controller: institutionNumberController,
                              //             focusNode: institutionNumberFocusNode,
                              //             labelText: "A 3-digit bank number.",
                              //             labelTextSize: 14.sp,
                              //             keyboardType: TextInputType.number,
                              //             textInputAction: TextInputAction.next,
                              //             onSubmitted: (_) {
                              //               // Move focus to transit number
                              //               FocusScope.of(
                              //                 context,
                              //               ).requestFocus(transitNumberFocusNode);
                              //             },
                              //             inputFormatters: [
                              //               FilteringTextInputFormatter.digitsOnly,
                              //               LengthLimitingTextInputFormatter(3),
                              //             ],
                              //             onChanged: (value) async {
                              //               context
                              //                   .read<BankDetailsCubit>()
                              //                   .updateInstitutionNumber(value);
                              //             },
                              //           ),
                              //         ],
                              //       ),
                              //     ),
                              //     12.horizontalSpace,
                              //     Expanded(
                              //       child: Column(
                              //         crossAxisAlignment: CrossAxisAlignment.start,
                              //         children: [
                              //           Text(
                              //             "Transit number",
                              //             style: AppTextStyleSU.semiBold18(
                              //               AppColors.primaryText,
                              //             ),
                              //           ),
                              //           12.verticalSpace,
                              //           MyAccountTextField(
                              //             hasError: state.hasTransitNumberError,
                              //             controller: transitNumberController,
                              //             focusNode: transitNumberFocusNode,
                              //             labelText: "A 5-digit Branch number.",
                              //             labelTextSize: 14.sp,
                              //             keyboardType: TextInputType.number,
                              //             textInputAction: TextInputAction.next,
                              //             onSubmitted: (_) {
                              //               // Move focus to account number
                              //               FocusScope.of(
                              //                 context,
                              //               ).requestFocus(accountNumberFocusNode);
                              //             },
                              //             inputFormatters: [
                              //               FilteringTextInputFormatter.digitsOnly,
                              //               LengthLimitingTextInputFormatter(5),
                              //             ],
                              //             onChanged: (value) async {
                              //               context
                              //                   .read<BankDetailsCubit>()
                              //                   .updateTransitNumber(value);
                              //             },
                              //           ),
                              //         ],
                              //       ),
                              //     ),
                              //   ],
                              // ),
                              24.verticalSpace,

                              MyAccountTextField(
                                hasError: state.hasAccountNumberError,
                                controller: accountNumberController,
                                focusNode: accountNumberFocusNode,
                                keyboardType: TextInputType.number,
                                labelText:
                                    AppLocalizations.of(
                                      context,
                                    ).bankDetailsAccountNumberLabel,
                                labelTextSize: 16.sp,
                                hintText: '000 000 000 000',
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  // Unfocus keyboard when done
                                  FocusScope.of(context).unfocus();
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(
                                    15,
                                  ), // 12 digits + 3 spaces
                                ],
                                onChanged: (value) {
                                  String text = value.replaceAll(
                                    " ",
                                    "",
                                  ); // remove old spaces

                                  // add space every 3 digits
                                  String formatted =
                                      text
                                          .replaceAllMapped(
                                            RegExp(r".{3}"),
                                            (match) => "${match.group(0)} ",
                                          )
                                          .trimRight();

                                  if (formatted != value) {
                                    accountNumberController
                                        .value = TextEditingValue(
                                      text: formatted,
                                      selection: TextSelection.collapsed(
                                        offset: formatted.length,
                                      ),
                                    );
                                  }

                                  context
                                      .read<BankDetailsCubit>()
                                      .updateAccountNumber(formatted);
                                },
                              ),
                              24.verticalSpace,

                              // Text(
                              //   "Direct deposit form",
                              //   style: AppTextStyleSU.semiBold18(
                              //     AppColors.primaryText,
                              //   ),
                              // ),
                              // 12.verticalSpace,
                              // DocRow2(
                              //   totalSteps: 1,
                              //   currentStep: hasDocument ? 1 : 0,
                              //   status:
                              //       hasDocument
                              //           ? DocumentStatus.verified
                              //           : DocumentStatus.required,
                              //   title: "Direct deposit form",
                              //   onTileTap: () => _openDirectDepositDialog(context),

                              //   info: false,
                              // ),
                              // 12.verticalSpace,

                              // Show preview if we have a document
                              // if (hasDocument)
                              //   _buildDocumentPreview(context),
                              // 12.verticalSpace,
                              // _buildDirectDepositSection(context, state),
                              // 12.verticalSpace,
                              // 12.verticalSpace,
                              // (depositSleep != null || depositSlipUrl != null)
                              //     ? Container(
                              //       decoration: BoxDecoration(
                              //         border: Border.all(
                              //           width: 1,
                              //           color: AppColors.primaryColor,
                              //         ),
                              //         borderRadius: BorderRadius.circular(8.r),
                              //       ),
                              //       child: Stack(
                              //         children: [
                              //           ClipRRect(
                              //             borderRadius: BorderRadius.circular(8.r),
                              //             child:
                              //                 depositSleep != null
                              //                     ? Image.file(
                              //                       File(depositSleep!.path),
                              //                       height: 100.h,
                              //                       width: double.infinity,
                              //                       fit: BoxFit.cover,
                              //                     )
                              //                     : Image.network(
                              //                       depositSlipUrl!,
                              //                       height: 100.h,
                              //                       width: double.infinity,
                              //                       fit: BoxFit.cover,
                              //                       errorBuilder:
                              //                           (_, __, ___) =>
                              //                               _buildErrorContainer(),
                              //                     ),
                              //           ),
                              //           Positioned(
                              //             top: 8,
                              //             right: 8,
                              //             child: InkWell(
                              //               onTap: () {
                              //                 setState(() {
                              //                   depositSleep = null;
                              //                   depositSlipUrl = null;
                              //                 });
                              //                 // Update cubit state to reflect image removal
                              //                 context
                              //                     .read<BankDetailsCubit>()
                              //                     .clearDepositSlip();
                              //               },
                              //               child: Container(
                              //                 padding: EdgeInsets.all(4.h),
                              //                 decoration: BoxDecoration(
                              //                   color: Colors.red,
                              //                   shape: BoxShape.circle,
                              //                 ),
                              //                 child: Icon(
                              //                   Icons.close,
                              //                   color: Colors.white,
                              //                   size: 16.sp,
                              //                 ),
                              //               ),
                              //             ),
                              //           ),
                              //         ],
                              //       ),
                              //     )
                              //     : InkWell(
                              //       onTap: () async {
                              //         final ImagePicker picker = ImagePicker();
                              //         try {
                              //           // Pick an image.
                              //           final XFile? image = await picker.pickImage(
                              //             source: ImageSource.gallery,
                              //             maxWidth: 1024,
                              //             maxHeight: 1024,
                              //             imageQuality: 85,
                              //           );
                              //           if (image != null) {
                              //             // Check if file exists and is accessible
                              //             final file = File(image.path);
                              //             if (await file.exists()) {
                              //               setState(() {
                              //                 depositSleep = image;
                              //                 context
                              //                     .read<BankDetailsCubit>()
                              //                     .updateDepositSlip(
                              //                       File(image.path),
                              //                     );
                              //                 depositSlipUrl = null;
                              //               });
                              //             } else {
                              //               ShowAppMessage.showToast(
                              //                 "Selected image file not found",
                              //                 type: ToastType.error,
                              //               );
                              //             }
                              //           }
                              //         } catch (e) {
                              //           ShowAppMessage.showToast(
                              //             "Error selecting image: $e",
                              //             type: ToastType.error,
                              //           );
                              //         }
                              //       },
                              //       child: DottedBorder(
                              //         options: RoundedRectDottedBorderOptions(
                              //           dashPattern: [10, 5],
                              //           strokeWidth: 1,
                              //           radius: Radius.circular(16),
                              //           color: AppColors.lightText,
                              //         ),
                              //         child: Container(
                              //           height: 100.h,
                              //           alignment: Alignment.center,
                              //           decoration: BoxDecoration(
                              //             color: AppColors.lightGrayBorderColor,
                              //             borderRadius: BorderRadius.circular(12.r),
                              //           ),
                              //           child: Row(
                              //             mainAxisAlignment:
                              //                 MainAxisAlignment.center,
                              //             children: [
                              //               20.verticalSpace,
                              //               Container(
                              //                 height: 40.h,
                              //                 width: 40.w,
                              //                 padding: EdgeInsets.all(8.h),
                              //                 decoration: BoxDecoration(
                              //                   shape: BoxShape.circle,
                              //                   color: AppColors.primaryColor,
                              //                 ),
                              //                 child: SvgPicture.asset(
                              //                   ImagePath.cloudUploadIcon,
                              //                 ),
                              //               ),
                              //               10.horizontalSpace,
                              //               Text(
                              //                 "Upload your Photos \nin .jpg or .png",
                              //                 style: AppTextStyleSU.regular14(
                              //                   AppColors.lightText,
                              //                   textHeight: 16 / 14,
                              //                 ),
                              //               ),
                              //               20.verticalSpace,
                              //             ],
                              //           ),
                              //         ),
                              //       ),
                              //     ),
                            ],
                          ),
                        ),
                        16.verticalSpace,
                        BlocBuilder<BankDetailsCubit, BankDetailsState>(
                          builder: (context, state) {
                            final isFormValid = state.isFormValid;
                            final isLoading = state.isLoading;

                            return AppCommonButton(
                              height: 50.h,
                              width: double.infinity,
                              isDisabled: false,
                              backgroundColor:
                                  isFormValid
                                      ? AppColors.newPrimaryColor
                                      : AppColors.disableButtonColor,
                              borderColor:
                                  isFormValid
                                      ? AppColors.primaryColor
                                      : AppColors.disableButtonColor,

                              // textColor:
                              //     isFormValid
                              //         ? AppColors.textWhiteColor
                              //         : AppColors.buttonDisabledColor,
                              onPressed: () {
                                if (!isFormValid) {
                                  ShowAppMessage.showToast(
                                    AppLocalizations.of(
                                      context,
                                    ).bankDetailsFillRequiredFields,
                                    type: ToastType.error,
                                  );
                                  return;
                                }

                                context
                                    .read<BankDetailsCubit>()
                                    .onNextButtonPressed(
                                      context,
                                      accountName:
                                          accountHolderNameController.text
                                              .trim(),
                                      bankName: selectedBank.toString(),
                                      institutionNumber:
                                          institutionNumberController.text
                                              .trim(),
                                      transitNumber:
                                          transitNumberController.text.trim(),
                                      accountNumber:
                                          accountNumberController.text.trim(),
                                    );
                              },
                              text: '',

                              // 👇 TEXT + LOADER handled here
                              child:
                                  isLoading
                                      ? LoadingIndicator() // <-- SHOW LOADER
                                      : Text(
                                        AppLocalizations.of(
                                          context,
                                        ).bankDetailsSave,
                                        style: AppTextStyleSU.semiBold18(
                                          isFormValid
                                              ? AppColors.textWhiteColor
                                              : AppColors.buttonDisabledColor,
                                        ),
                                      ),
                            );
                          },
                        ),

                        16.verticalSpace,
                        // HalfStepIndicator(index: 8, totalSteps: 10),
                        24.verticalSpace,
                      ],
                    ),
                  ),
                ),
                if (_isKeyboardVisible)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                    child: KeyboardToolbar(
                      focusNodes: [
                        accountHolderNameFocusNode,
                        institutionNumberFocusNode,
                        transitNumberFocusNode,
                        accountNumberFocusNode,
                      ],
                      doneLabel: AppLocalizations.of(context).bankDetailsSave,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget bulletPointText(
    String leading, {
    String? boldPart1,
    String? middle,
    String? boldPart2,
    String? end,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          '• ',
          style: AppTextStyleSU.regular12(
            AppColors.primaryText,
            textHeight: 1.3,
          ),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
                textHeight: 1.3,
              ),
              children: [
                TextSpan(text: leading),
                if (boldPart1 != null)
                  TextSpan(
                    text: boldPart1,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryText,
                      textHeight: 1.3,
                    ),
                  ),
                if (middle != null) TextSpan(text: middle),
                if (boldPart2 != null)
                  TextSpan(
                    text: boldPart2,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryText,
                      textHeight: 1.3,
                    ),
                  ),
                if (end != null) TextSpan(text: end),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper method to convert base64 to file

  void openDirectDepositDialog(BuildContext context) async {
    final result = await showDialog<File?>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) {
        return DirectDepositFormDialog(
          existingDocumentUrl: depositSlipUrl,
          existingDocumentFile:
              depositSleep != null ? File(depositSleep!.path) : null,
        );
      },
    );

    if (result != null) {
      // New image picked
      setState(() {
        depositSleep = XFile(result.path);
        depositSlipUrl = result.path;
      });
      context.read<BankDetailsCubit>().updateDepositSlip(result);
    } else {
      // Dialog closed or image deleted
      setState(() {
        depositSleep = null;
        depositSlipUrl = null;
      });
      context.read<BankDetailsCubit>().clearDepositSlip();
    }
  }
}

Future<String?> compressAndConvertToBase64(File? file) async {
  if (file == null) return null;

  final bytes = await FlutterImageCompress.compressWithFile(
    file.path,
    quality: 60, // compression quality
    format: CompressFormat.jpeg,
  );

  if (bytes == null) return null;

  // still return Base64 when needed
  return base64Encode(bytes);
}

String getShortFileName(File? file) {
  if (file == null) return "";
  return file.path.split('/').last; // e.g. deposit_form.png
}

Future<File> urlToFile(String imageUrl, String filename) async {
  final response = await http.get(Uri.parse(imageUrl));
  if (response.statusCode != 200) {
    throw Exception("Failed to download image: $imageUrl");
  }

  final bytes = response.bodyBytes;
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes);
  return file;
}
