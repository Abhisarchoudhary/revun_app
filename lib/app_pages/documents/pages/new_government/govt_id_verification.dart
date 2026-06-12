import 'dart:ui';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/government/government_camera_view.dart';
import 'package:revun/app_pages/identity_verification/id_verification_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class GovtIdSelectionView extends StatefulWidget {
  const GovtIdSelectionView({super.key});

  @override
  State<GovtIdSelectionView> createState() => _GovtIdSelectionViewState();
}

class _GovtIdSelectionViewState extends State<GovtIdSelectionView> {
  @override
  void initState() {
    super.initState();
    context.read<DocumentsCubit>().resetState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).documentsIdentityVerification,
        fontSize: 16.sp,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<DocumentsCubit, DocumentsState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                Text(
                  AppLocalizations.of(context).documentsIdIssuingCountry,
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
                              ).documentsStartTypingToSearch,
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
                              .updateCountrySelection(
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
                          state.selectedCountryFlag,
                          style: AppTextStyleSU.regular24(
                            AppColors.primaryText,
                          ),
                        ),
                        8.horizontalSpace,
                        Expanded(
                          child: Text(
                            state.selectedCountry.isNotEmpty
                                ? state.selectedCountry
                                : AppLocalizations.of(
                                  context,
                                ).documentsSelectCountry,
                            style: AppTextStyleSU.regular16(
                              state.selectedCountry.isNotEmpty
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
                if (state.selectedCountry.isNotEmpty &&
                    state.selectedCountry == "Canada")
                  24.verticalSpace,
                if (state.selectedCountry.isNotEmpty &&
                    state.selectedCountry == "Canada")
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  // Driver's License
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Image.asset(
                                      ImagePath.sampleIdCardFrontImage,
                                      height: 204.h,
                                      width: 321.w,
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  12.horizontalSpace,
                                  // Passport
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Image.asset(
                                      ImagePath.canadaPassportImage,
                                      height: 204.h,
                                      width: 321.w,
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  12.horizontalSpace,
                                  // National ID Card
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Image.asset(
                                      ImagePath.canadaIdImage,
                                      height: 204.h,
                                      width: 321.w,
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // ClipRRect(
                            //   borderRadius: BorderRadius.circular(16.r),
                            //   child: Image.asset(
                            //     ImagePath.sampleIdCardFrontImage,
                            //     height: 204.h,
                            //     width: 321.w,
                            //     fit: BoxFit.fill,
                            //   ),
                            // ),
                            Positioned(
                              bottom: 0,
                              child: ClipRRect(
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(16.r),
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 10,
                                    sigmaY: 10,
                                  ),
                                  child: Container(
                                    width: 321.w,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor.withOpacity(
                                        .5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      spacing: 10,
                                      children: [
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          ).documentsSampleId,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        12.horizontalSpace,
                        // ClipRRect(
                        //   borderRadius: BorderRadius.circular(8.r),
                        //   child: Image.asset(
                        //     ImagePath.sampleIdCardBackImage,
                        //     height: 204.h,
                        //     width: 321.w,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                if (state.selectedCountry.isNotEmpty) 24.verticalSpace,
                if (state.selectedCountry.isNotEmpty)
                  Text(
                    state.selectedCountry == "Canada"
                        ? AppLocalizations.of(context).documentsSelectIdType
                        : AppLocalizations.of(
                          context,
                        ).documentsSelectDocumentType,
                    style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                  ),
                if (state.selectedCountry.isNotEmpty) 24.verticalSpace,
                if (state.selectedCountry.isNotEmpty)
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: verificationOptionList.length,
                      separatorBuilder: (context, index) => 16.verticalSpace,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap:
                              () => context
                                  .read<DocumentsCubit>()
                                  .updateCarSelectedIndex(index),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 17.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              color:
                                  state.selectedIdCardIndex == index
                                      ? AppColors.dividerColor
                                      : null,
                              border: Border.all(
                                color:
                                    state.selectedIdCardIndex == index
                                        ? AppColors.newPrimaryColor
                                        : AppColors.fieldBorderColor,
                                width:
                                    state.selectedIdCardIndex == index
                                        ? 2
                                        : 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SvgPicture.asset(
                                  verificationOptionList[index]['image'],
                                  height: 24.h,
                                  width: 24.w,
                                  fit: BoxFit.fill,
                                ),
                                12.horizontalSpace,
                                Text(
                                  verificationOptionList[index]['title'],
                                  style:
                                      state.selectedIdCardIndex == index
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
                if (state.selectedCountry.isEmpty) Spacer(),
                24.verticalSpace,
                AppCommonButton(
                  text: AppLocalizations.of(context).continueButton,
                  height: 50.h,
                  isDisabled: state.selectedIdCardIndex == -1,
                  backgroundColor:
                      state.selectedIdCardIndex == -1
                          ? AppColors.buttonDisabledColor
                          : AppColors.newPrimaryColor,
                  fontStyle: AppTextStyleSU.semiBold18(
                    state.selectedIdCardIndex == -1
                        ? AppColors.buttonDisabledColor
                        : AppColors.textWhiteColor,
                  ),
                  onPressed: () {
                    if (state.selectedIdCardIndex == -1) {
                      ShowAppMessage.showToast(
                        AppLocalizations.of(
                          context,
                        ).documentsPleaseSelectIdToUpload,
                        type: ToastType.error,
                      );
                    } else {
                      // Navigate to GovernmentIdCameraView for front side capture
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return IDVerificationView(isFrontSide: true);
                          },
                        ),
                      );
                    }
                  },
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                24.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }
}
