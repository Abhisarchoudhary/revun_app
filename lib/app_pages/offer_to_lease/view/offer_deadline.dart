import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class OfferDeadline extends StatefulWidget {
  const OfferDeadline({super.key});

  @override
  State<OfferDeadline> createState() => _OfferDeadlineState();
}

class _OfferDeadlineState extends State<OfferDeadline> {
  late DateTime selectedDate;
  late TimeOfDay selectedTime;

  @override
  void initState() {
    super.initState();
    // Default to 2 days from now at 9:00 PM
    selectedDate = DateTime.now().add(const Duration(days: 2));
    selectedTime = const TimeOfDay(hour: 21, minute: 0);
  }

  String get formattedDate =>
      DateFormat('EEE, MMM, dd, yyyy').format(selectedDate);

  String get formattedTime {
    final hour =
        selectedTime.hourOfPeriod == 0 ? 12 : selectedTime.hourOfPeriod;
    final minute = selectedTime.minute.toString().padLeft(2, '0');
    final period = selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: "Offer to Lease",
        iconHeight: 40,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButtonContainer(
            onPressed: () async {
              // AccountInfoResponse? data;
              // try {
              //   AppDialogLoader.show();
              //   data = await AccountDetailsService.getAccountInformation();
              // } finally {
              //   AppDialogLoader.hide();
              // }
              // if (data != null &&
              //     data.data?.sourceOfIncome?.isNotEmpty == true) {
              //   Navigator.push(
              //     context,
              //     MaterialPageRoute(
              //       builder:
              //           (context) => SourceOfIncomeSelectionPage(
              //             sourceOfIncomeList: data?.data?.sourceOfIncome ?? [],
              //           ),
              //     ),
              //   );
              // } else {
              //   NavigationService.navigateTo(AppRoutes.sourceOfIncomeView);
              // }

              NavigationService.navigateTo(AppRoutes.inviteTenantView);
            },
            text: "Continue",
            height: 50.h,
            borderRadius: BorderRadius.circular(16.r),
            fontStyle: AppTextStyleSU.semiBold18(Colors.white),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
              child: RichText(
                text: TextSpan(
                  text: "Offer ",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: "Deadline",
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            32.verticalSpace,
            Image.asset(
              "assets/images/offer_deadline.png",
              height: 280.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
                    child: Text(
                      "Offer Ends On",
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                  ),
                  Row(
                    children: [
                      // Time picker
                      Container(
                        height: 50.h,
                        constraints: BoxConstraints(maxWidth: 120.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: AppColors.fieldBorderColor,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: selectedTime,
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: Theme.of(
                                      context,
                                    ).colorScheme.copyWith(
                                      primary: AppColors.newPrimaryColor,
                                      primaryContainer:
                                          AppColors.newPrimaryColor,
                                      tertiaryContainer:
                                          AppColors.newPrimaryColor,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() => selectedTime = picked);
                            }
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Center(
                              child: Text(
                                formattedTime,
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      8.horizontalSpace,
                      // Date picker
                      Expanded(
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: AppColors.fieldBorderColor,
                              width: 1.5,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8.r),
                            onTap: () async {
                              final picked = await showCustomDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                              );
                              if (picked != null) {
                                setState(() => selectedDate = picked);
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formattedDate,
                                      style: AppTextStyleSU.regular18(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                  SvgPicture.asset(
                                    ImagePath.calenderIcon,
                                    height: 24.h,
                                    width: 24.w,
                                    colorFilter: ColorFilter.mode(
                                      AppColors.primaryText,
                                      BlendMode.srcIn,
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
                  4.verticalSpace,
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Text(
                      "Pick the date and time your offer ends. The landlord must accept it before then, or your offer will expire.",
                      style: AppTextStyleSU.regular14(
                        AppColors.subTextColor,
                        textHeight: 20 / 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
