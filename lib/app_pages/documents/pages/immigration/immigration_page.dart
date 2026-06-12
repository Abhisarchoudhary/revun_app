import 'dart:ui';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/immigration/immigration_document_detail_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class ImmigrationPage extends StatefulWidget {
  const ImmigrationPage({super.key});

  @override
  State<ImmigrationPage> createState() => _ImmigrationPageState();
}

class _ImmigrationPageState extends State<ImmigrationPage> {
  @override
  void initState() {
    context.read<DocumentsCubit>().resetState();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).immigrationTitle,
        fontSize: 16.sp,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<DocumentsCubit, DocumentsState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                12.verticalSpace,
                Text(
                  AppLocalizations.of(context).immigrationDocumentIssuingCountry,
                  style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                ),
                24.verticalSpace,
                // CommonDropdown(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 14.h),
                //     options: countryList,
                //     onChanged: (value) {
                //       context.read<IdentityCubit>().updateCountrySelection(value);
                //     },
                //     selectedValue: state.selectedCountry,
                //   ),
                InkWell(
                  onTap: () {
                    showCountryPicker(
                      context: context,

                      countryListTheme: CountryListThemeData(
                        flagSize: 25,
                        backgroundColor: Colors.white,
                        textStyle: TextStyle(
                          fontSize: 16,
                          color: Colors.blueGrey,
                        ),
                        bottomSheetHeight:
                            MediaQuery.of(context).size.height / 1.45,
                        //Optional. Sets the border radius for the bottomsheet.
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20.0),
                          topRight: Radius.circular(20.0),
                        ),
                        //Optional. Styles the search field.
                        inputDecoration: InputDecoration(
                          labelText: AppLocalizations.of(context).search,
                          hintText:
                              AppLocalizations.of(
                                context,
                              ).immigrationStartTypingToSearch,
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: const Color(0xFF8C98A8).withOpacity(0.2),
                            ),
                          ),
                        ),
                      ),
                      onSelect:
                          (Country country) => context
                              .read<DocumentsCubit>()
                              .updateImmigrationCountrySelection(
                                country.name,
                                country.flagEmoji,
                              ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 11.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.disableButtonColor),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Text(
                          state.immigrationSelectedCountryFlag,
                          style: AppTextStyleSU.regular24(
                            AppColors.primaryText,
                          ),
                        ),
                        8.horizontalSpace,
                        Expanded(
                          child: Text(
                            state.immigrationSelectedCountry.isNotEmpty
                                ? state.immigrationSelectedCountry
                                : AppLocalizations.of(
                                  context,
                                ).immigrationSelectCountry,
                            style: AppTextStyleSU.regular16(
                              state.immigrationSelectedCountry.isNotEmpty
                                  ? AppColors.primaryText
                                  : AppColors.lightText,
                            ),
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_outlined, size: 24),
                      ],
                    ),
                  ),
                ),
                40.verticalSpace,
                if (state.immigrationSelectedCountry.isNotEmpty)
                  Text(
                    AppLocalizations.of(context).immigrationSelectDocumentType,
                    style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                  ),
                if (state.immigrationSelectedCountry.isNotEmpty)
                  24.verticalSpace,
                if (state.immigrationSelectedCountry.isNotEmpty)
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      // immigrationOptionList
                      itemCount: immigrationOptionList.length,
                      padding: EdgeInsets.zero,
                      separatorBuilder: (context, index) => 13.verticalSpace,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap:
                              () => context
                                  .read<DocumentsCubit>()
                                  .updateImmigrationSelectedIdCardIndex(index),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 13.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              color:
                                  state.immigrationSelectedIdCardIndex == index
                                      ? AppColors.dividerColor
                                      : null,
                              border: Border.all(
                                color:
                                    state.immigrationSelectedIdCardIndex ==
                                            index
                                        ? AppColors.newPrimaryColor
                                        : AppColors.fieldBorderColor,
                                width:
                                    state.immigrationSelectedIdCardIndex ==
                                            index
                                        ? 2
                                        : 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SvgPicture.asset(
                                  immigrationOptionList[index]['image'],
                                  height: 24.h,
                                  width: 24.w,
                                  fit: BoxFit.fill,
                                ),
                                12.horizontalSpace,
                                Text(
                                  immigrationOptionList[index]['title'],
                                  style:
                                      state.immigrationSelectedIdCardIndex ==
                                              index
                                          ? AppTextStyleSU.semiBold16(
                                            AppColors.textBlackColor,
                                          )
                                          : AppTextStyleSU.regular16(
                                            AppColors.textBlackColor,
                                          ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                // 24.verticalSpace,
                // RichText(
                //   text: TextSpan(
                //     children: [
                //       TextSpan(
                //         text: "Your info is handled according to our ",
                //         style: AppTextStyleSU.regular14(
                //           AppColors.textBlackColor,
                //           textHeight: 1.5,
                //         ),
                //       ),
                //       TextSpan(
                //         text: "Privacy Policy.",
                //         style: AppTextStyleSU.semiBold14(
                //           AppColors.textBlackColor,
                //           isUnderline: true,
                //           textHeight: 1.5,
                //         ),
                //       ),
                //       TextSpan(
                //         text: " learn more about ",
                //         style: AppTextStyleSU.regular14(
                //           AppColors.textBlackColor,
                //           textHeight: 1.5,
                //         ),
                //       ),
                //       TextSpan(
                //         text: "identity verification.",
                //         style: AppTextStyleSU.semiBold14(
                //           AppColors.textBlackColor,
                //           isUnderline: true,
                //           textHeight: 1.5,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                if (state.immigrationSelectedCountry.isEmpty) Spacer(),
                12.verticalSpace,
                AppCommonButton(
                  text: AppLocalizations.of(context).continueButton,
                  height: 50.h,
                  isDisabled: state.immigrationSelectedIdCardIndex == -1,
                  backgroundColor: AppColors.newPrimaryColor,
                  fontStyle: AppTextStyleSU.semiBold18(
                    AppColors.textWhiteColor,
                  ),
                  onPressed: () {
                    if (state.immigrationSelectedIdCardIndex == -1) {
                      ShowAppMessage.showToast(
                        AppLocalizations.of(
                          context,
                        ).immigrationSelectIdToUpload,
                        type: ToastType.error,
                      );
                    } else {
                      final selectedDocumentTitle =
                          immigrationOptionList[state
                                  .immigrationSelectedIdCardIndex]['title']
                              as String;

                      final immigrationDocument = ImmigrationDocument(
                        id: state.immigrationSelectedIdCardIndex + 1,
                        title: selectedDocumentTitle,
                      );

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return ImmigrationDocumentDetailPageView(
                              documentTitle: selectedDocumentTitle,
                              immigrationDocument: immigrationDocument,
                            );
                          },
                        ),
                      );
                    }
                  },
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                42.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }
}
