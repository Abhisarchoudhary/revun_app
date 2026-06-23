import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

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
        titleText: AppLocalizations.of(context).offerToLeaseTitle,
        iconHeight: 40,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButtonContainer(
            onPressed: () {
              // Combine the picked date + time into a single deadline and
              // store it so it's sent with the reserve payload.
              final deadline = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                selectedTime.hour,
                selectedTime.minute,
              );
              final reserveCubit = context.read<ReserveCubit>();
              reserveCubit.setOfferDeadline(deadline);
              // Persist the offer deadline via PUT /my-stays/reserves.
              reserveCubit.submit();
              NavigationService.navigateTo(AppRoutes.inviteTenantView);
            },
            text: AppLocalizations.of(context).offerToLeaseContinue,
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
                  text: AppLocalizations.of(context).offerToLeaseOfferPrefix,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text:
                          AppLocalizations.of(
                            context,
                          ).offerToLeaseDeadlineHighlight,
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
                    padding: EdgeInsets.all(4.w),
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).offerToLeaseDeadlineHelperText,
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                        textHeight: 20 / 14,
                      ),
                    ),
                  ),
             4.verticalSpace,
                  Padding(
                    padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
                    child: Text(
                      AppLocalizations.of(context).offerToLeaseOfferEndsOn,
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
                 
                  
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
