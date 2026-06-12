import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_slots.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PropertyAssessmentPickADatePage extends StatefulWidget {
  const PropertyAssessmentPickADatePage({super.key});

  @override
  State<PropertyAssessmentPickADatePage> createState() =>
      _PropertyAssessmentPickADatePageState();
}

class _PropertyAssessmentPickADatePageState
    extends State<PropertyAssessmentPickADatePage> {
  final TextEditingController lockerCodeController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<AddPropertyCubit>().initPropertyAssessmentPickADate(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyAssessmentTitle,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            8.verticalSpace,
            Text(
              AppLocalizations.of(context).addPropertyAssessmentScheduleEvent,
              style: AppTextStyleSU.semiBold16(
                AppColors.lightText,
                textHeight: 18 / 16,
              ),
            ),
            8.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).addPropertyAssessmentPickA,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).addPropertyAssessmentDateWord,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(
                          context,
                        ).addPropertyAssessmentForYourEvent,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Expanded(
              child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
                builder: (context, state) {
                  AvailableDate? selectedDate;
                  if (state.propertyAssessmentData?.assessmentDate != null) {
                    selectedDate = state
                        .propertyAssessmentData
                        ?.tourSlotsData
                        ?.availableDatesList
                        ?.firstWhere((element) {
                          return element.availableDate ==
                              state.propertyAssessmentData?.assessmentDate;
                        });
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      40.verticalSpace,
                      Center(
                        child: Text(
                          DateFormat('MMMM yyyy').format(DateTime.now()),
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                      30.verticalSpace,
                      if (state
                              .propertyAssessmentData
                              ?.tourSlotsData
                              ?.availableDatesList ==
                          null)
                        Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      SizedBox(
                        height: 68.h,
                        width: double.infinity,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            final AvailableDate? availableDate =
                                state
                                    .propertyAssessmentData
                                    ?.tourSlotsData
                                    ?.availableDatesList?[index];
                            bool isSelected = false;
                            if (state.propertyAssessmentData?.assessmentDate !=
                                    null &&
                                availableDate?.availableDate != null) {
                              isSelected =
                                  state
                                      .propertyAssessmentData
                                      ?.assessmentDate ==
                                  availableDate!.availableDate;
                            }
                            return InkResponse(
                              onTap: () {
                                final date = availableDate?.availableDate;
                                if (date == null) return;
                                context
                                    .read<AddPropertyCubit>()
                                    .selectPropertyAssessmentDate(date);
                              },
                              child: Container(
                                width: 78.w,
                                height: 68.h,
                                padding: EdgeInsets.symmetric(vertical: 7.h),
                                decoration:
                                    isSelected
                                        ? BoxDecoration(
                                          border: Border.all(
                                            color: AppColors.primaryColor,
                                            width: 1.5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                        )
                                        : BoxDecoration(
                                          border: Border.all(
                                            color:
                                                AppColors.backButtonBorderColor,
                                            width: 1.5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                        ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      availableDate?.dayNameOfWeek ?? "",
                                      style: AppTextStyleSU.semiBold16(
                                        isSelected
                                            ? AppColors.primaryColor
                                            : AppColors.primaryColor,
                                      ),
                                    ),
                                    4.verticalSpace,
                                    Text(
                                      availableDate?.formattedDateDisplay
                                              ?.split(" ")
                                              .last ??
                                          "",
                                      style: AppTextStyleSU.semiBold16(
                                        isSelected
                                            ? AppColors.primaryColor
                                            : AppColors.primaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          separatorBuilder:
                              (context, index) => 16.horizontalSpace,
                          itemCount:
                              state
                                  .propertyAssessmentData
                                  ?.tourSlotsData
                                  ?.availableDatesList
                                  ?.length ??
                              0,
                        ),
                      ),
                      48.verticalSpace,
                      if (state.propertyAssessmentData?.assessmentDate != null)
                        RichText(
                          text: TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).addPropertyAssessmentPickA,
                            style: AppTextStyleSU.semiBold24(
                              AppColors.primaryText,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).addPropertyAssessmentTimeWord,
                                style: AppTextStyleSU.semiBold24(
                                  AppColors.blueSegment,
                                ),
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).addPropertyAssessmentForYourTour,
                                style: AppTextStyleSU.semiBold24(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      20.verticalSpace,
                      Expanded(
                        child: ListView.separated(
                          itemBuilder: (context, index) {
                            return InkWell(
                              onTap: () {
                                final AvailableTimeSlot? availableTimeSlot =
                                    selectedDate
                                        ?.availableTimeSlotsList?[index];
                                context
                                    .read<AddPropertyCubit>()
                                    .selectPropertyAssessmentTimeSlot(
                                      availableTimeSlot,
                                    );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color:
                                        state
                                                    .propertyAssessmentData
                                                    ?.assessmentTime
                                                    ?.slotDatetime !=
                                                selectedDate
                                                    ?.availableTimeSlotsList?[index]
                                                    .slotDatetime
                                            ? AppColors.backButtonBorderColor
                                            : AppColors.primaryColor,
                                    width: 1.5,
                                  ),
                                ),
                                height: 50.h,
                                child: Center(
                                  child: Text(
                                    selectedDate
                                                ?.availableTimeSlotsList?[index]
                                                .slotDatetime !=
                                            null
                                        ? DateFormat('h:mm a').format(
                                          selectedDate
                                                  ?.availableTimeSlotsList?[index]
                                                  .slotDatetime ??
                                              DateTime.now(),
                                        )
                                        : "",
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(height: 16.h);
                          },
                          itemCount:
                              selectedDate?.availableTimeSlotsList?.length ?? 0,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            16.verticalSpace,
            BlocBuilder<AddPropertyCubit, AddPropertyState>(
              builder: (context, state) {
                return AppCommonButtonContainer(
                  text: AppLocalizations.of(context).save,
                  onPressed: () {
                    context
                        .read<AddPropertyCubit>()
                        .propertyAssessmentPickADateSaveButtonClicked();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  isDisabled:
                      state.propertyAssessmentData?.assessmentDate == null ||
                      state.propertyAssessmentData?.assessmentTime == null,
                );
              },
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
