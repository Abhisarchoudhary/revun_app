import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_textfield.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/common_dropdown.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/svg_icon.dart';

class OfferToLeaseView extends StatefulWidget {
  const OfferToLeaseView({super.key});

  @override
  State<OfferToLeaseView> createState() => _OfferToLeaseViewState();
}

class _OfferToLeaseViewState extends State<OfferToLeaseView> {
  DateTime? _selectedDate;
  String monthRent = "0";
  final TextEditingController _contingenciesController =
      TextEditingController();

  // Check if all required fields are filled
  bool get _isFormValid {
    return _selectedDate !=
        null; // Only date is required, contingencies is optional
  }

  void _handleConfirmAndNext() {
    _saveAndNavigate();
  }

  Future<void> _saveAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    // Always set flag when coming from offer page
    await prefs.setBool("FromOfferToLease", true);
    print("Set FromOfferToLease to true");
    if(isUserFaceVerified) {
      NavigationService.navigateTo(AppRoutes.termsAndConditionView);
    } else {
      NavigationService.navigateTo(AppRoutes.verificationOnboardView);
    }
  }

  @override
  void dispose() {
    _contingenciesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        titleWidget: Text(
          "Offer to lease",
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: InkWell(
            onTap: () {
              NavigationService.goBack;
            },
            borderRadius: BorderRadius.circular(50),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.backThemeIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              Text(
                'Lease summary',
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
              24.verticalSpace,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.fieldBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You can edit the monthly rent to negotiate or present a better offer, which will strengthen your proposal.',
                      style: AppTextStyleSU.regular16(
                        Color(0xFF001D3D),
                        textHeight: 1.25,
                      ),
                    ),
                    16.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Monthly rent",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        Container(
                          height: 40,
                          width: 141.w,
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          child: Text(
                            "CA \$1,650",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    12.verticalSpace,
                    Container(
                      height: 1,
                      width: double.infinity,
                      color: AppColors.fieldBorderColor,
                    ),
                    12.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Move In Date",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        Container(
                          width: 140,
                          child: GestureDetector(
                            onTap: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate ?? DateTime.now(),
                                firstDate: DateTime(1900),
                                lastDate: DateTime(2100),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: ColorScheme.light(
                                        primary:
                                            AppColors
                                                .primaryColor, // header / selected date bg
                                        onPrimary:
                                            Colors
                                                .white, // text on selected date
                                        onSurface:
                                            AppColors
                                                .primaryText, // default text color
                                      ),
                                      textButtonTheme: TextButtonThemeData(
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppColors
                                                  .primaryColor, // buttons ("OK"/"CANCEL")
                                        ),
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );

                              if (pickedDate != null) {
                                setState(() {
                                  _selectedDate = pickedDate;
                                });
                              }
                            },

                            child: Container(
                              height: 40,
                              width: 140.w,
                              alignment: Alignment.centerRight,
                              padding: EdgeInsets.symmetric(
                                horizontal: 15.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: AppColors.fieldBorderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    ImagePath.calenderIcon,
                                    height: 16.h,
                                    width: 14.w,
                                  ),
                                  8.horizontalSpace,
                                  Text(
                                    _selectedDate != null
                                        ? DateFormat(
                                          'dd/MM/yyyy',
                                        ).format(_selectedDate!)
                                        : "Choose date",
                                    style: AppTextStyleSU.regular16(
                                      _selectedDate != null
                                          ? AppColors.primaryColor
                                          : AppColors.lightText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    12.verticalSpace,
                    Container(
                      height: 1,
                      width: double.infinity,
                      color: AppColors.fieldBorderColor,
                    ),
                    12.verticalSpace,
                    Text(
                      'Want to strengthen your application?',
                      style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    ),
                    16.verticalSpace,

                    Text(
                      'You can prepay additional months of rent, which will be applied at the end of your lease.',
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 1.25,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'This option is separate from your first and last month\'s rent, which must still be paid upfront.',
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 1.25,
                      ),
                    ),
                    16.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Additional Months Rent",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        CommonDropdown(
                          height: 40.h,
                          options: [
                            "\$ 3,300",
                            "\$ 4,950",
                            "\$ 6,600",
                            "\$ 9,900",
                          ],
                          onChanged: (value) {
                            setState(() {
                              monthRent = value;
                            });
                          },
                          selectedValue:
                              monthRent == "0" ? "CA \$0" : "${monthRent}",
                        ),
                        // Container(
                        //   width: 121.w,
                        //   alignment: Alignment.centerRight,
                        //   padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 6.h),
                        //   decoration: BoxDecoration(
                        //       borderRadius: BorderRadius.circular(8.r),
                        //       border: Border.all(color: AppColors.fieldBorderColor)
                        //   ),
                        //   child: Text("CA \$3,000",style: AppTextStyleSU.regular14(AppColors.primaryText),),
                        // )
                      ],
                    ),
                    12.verticalSpace,
                    Container(
                      height: 1,
                      width: double.infinity,
                      color: AppColors.fieldBorderColor,
                    ),
                    12.verticalSpace,
                    Text(
                      "Contingencies",
                      style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    AppTextField(
                      controller: _contingenciesController,
                      minLines: 4,
                      maxLines: 5,
                      hintText: "Write here (optional)",
                      borderColor: AppColors.fieldBorderColor,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                    ),
                  ],
                ),
              ),

              // Spacer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          bottom: 24.h,
          top: 8.h,
        ),
        child: AppCommonButton(
          backgroundColor:
              _isFormValid
                  ? AppColors.primaryColor
                  : AppColors.lightGrayBorderColor,
          text: '',
          borderColor: _isFormValid ? AppColors.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          width: double.infinity,
          onPressed: _isFormValid ? _handleConfirmAndNext : () {},
          child: Text('Confirm & Next'),
        ),
      ),
    );
  }
}
