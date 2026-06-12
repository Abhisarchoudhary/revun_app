import 'dart:ui';

import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_event/cubit/add_event_cubit.dart';
import 'package:revun/app_pages/add_event/cubit/add_event_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/common_dropdown.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

part 'widgets/add_event_dropdown.dart';
part 'widgets/all_set_dialog.dart';
part 'widgets/confirm_dialog.dart';
part 'widgets/date_selector.dart';
part 'widgets/event_type_selector.dart';
part 'widgets/time_slot_selector.dart';

class AddEventView extends StatefulWidget {
  const AddEventView({super.key});

  @override
  State<AddEventView> createState() => _AddEventViewState();
}

class _AddEventViewState extends State<AddEventView> {
  @override
  void initState() {
    context.read<AddEventCubit>().init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addEventTitle,
        leading: InkWell(
          onTap: () {
            NavigationService.goBack;
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 30.h,
            width: 30.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 30.h,
                width: 30.w,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  8.verticalSpace,
                  EventTypeSelector(),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventEventLabel,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  AddEventDropDown(
                    onChanged: (p0) {
                      context.read<AddEventCubit>().selectEvent(p0);
                    },
                    options:
                        context.watch<AddEventCubit>().state.eventList ?? [],
                    selectedValue:
                        context.watch<AddEventCubit>().state.selectedEvent,
                    hintText: AppLocalizations.of(context).addEventSelectEvent,
                  ),
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventLocationLabel,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  AddEventDropDown(
                    onChanged: (p0) {
                      context.read<AddEventCubit>().selectLocation(p0);
                    },
                    options:
                        context.watch<AddEventCubit>().state.locationList ?? [],
                    selectedValue:
                        context.watch<AddEventCubit>().state.selectedLocation,
                    hintText: AppLocalizations.of(context).addEventSelectLocation,
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventDateLabel,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventMonthYear,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  DateSelector(),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventTimeLabel,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  TimeSlotSelector(),
                ],
              ),
            ),
          ),
          BlocConsumer<AddEventCubit, AddEventState>(
            listener: (context, state) {
              // Show dialogs when state becomes true
              if (state.conformationDialogShown == true) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) {
                    return _ConfirmDialog();
                  },
                );
              }
              if (state.allSetDialogShown == true) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) {
                    return _AllSetDialog();
                  },
                );
              }
              if (state.changeOfPlanDialogShown == true) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) {
                    return _ChangeOfPlanDialog();
                  },
                );
              }
            },
            listenWhen: (previous, current) {
              // Listen for state changes in dialog visibility
              bool conformationChanged =
                  previous.conformationDialogShown !=
                  current.conformationDialogShown;
              bool allSetChanged =
                  previous.allSetDialogShown != current.allSetDialogShown;
              bool changeOfPlanChanged =
                  previous.changeOfPlanDialogShown !=
                  current.changeOfPlanDialogShown;

              // Close dialog if it was open and now closed
              if (conformationChanged &&
                  current.conformationDialogShown == false &&
                  previous.conformationDialogShown == true) {
                Navigator.of(context).pop();
              }
              if (allSetChanged &&
                  current.allSetDialogShown == false &&
                  previous.allSetDialogShown == true) {
                Navigator.of(context).pop();
              }
              if (changeOfPlanChanged &&
                  current.changeOfPlanDialogShown == false &&
                  previous.changeOfPlanDialogShown == true) {
                Navigator.of(context).pop();
              }

              return conformationChanged ||
                  allSetChanged ||
                  changeOfPlanChanged;
            },
            builder: (context, state) {
              return Padding(
                padding:
                    EdgeInsets.only(bottom: 38.h) +
                    EdgeInsets.symmetric(horizontal: 16.w),
                child: AppCommonButtonContainer(
                  onPressed: () {
                    if(state.selectedDate == null || state.selectedTimeSlot == null || state.selectedEvent == null || state.selectedLocation == null) {
                      return;
                    }
                    context.read<AddEventCubit>().addEvent();
                  },
                  isDisabled:
                      state.selectedDate == null ||
                      state.selectedTimeSlot == null ||
                      state.selectedEvent == null ||
                      state.selectedLocation == null,
                  text: AppLocalizations.of(context).addEventContinue,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChangeOfPlanDialog extends StatelessWidget {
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
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () {
                        context.read<AddEventCubit>().closeChangeOfPlanDialog();
                      },
                      child: SvgIcon(
                        assetPath: ImagePath.closeGreyIcon,
                        height: 16.h,
                        width: 16.w,
                      ),
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).addEventChangeOfPlansTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  20.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addEventChangeOfPlansMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  40.verticalSpace,
                  Material(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              context.read<AddEventCubit>().cancelAnyway(context);
                            },
                            child: Container(
                              height: 42,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.primaryText,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context).addEventCancelAnyway,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        16.horizontalSpace,
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              context.read<AddEventCubit>().rescheduleEvent();
                            },
                            child: Container(
                              height: 42,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.primaryText,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.primaryText,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: FittedBox(
                                  child: Text(
                                    AppLocalizations.of(context).addEventRescheduleEvent,
                                    style: AppTextStyleSU.semiBold16(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
