import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/schedule/schedule_confirmation_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/models/tour_and_task/create_tour_model.dart';
import 'package:revun/utils/constants.dart';
import 'dart:developer';
import 'package:revun/models/tour_and_task/tour_slots.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

/// Enum to represent the type of assessment selected
enum AssessmentType {
  tenantPlacement,
  propertyAssessment,
}

class PickDateTimePage extends StatefulWidget {
  final AssessmentType assessmentType;
  final String callType;
  final String callImagePath;

  const PickDateTimePage({
    super.key,
    required this.assessmentType,
    this.callType = 'Voice Call',
    this.callImagePath = '',
  });

  @override
  State<PickDateTimePage> createState() => _PickDateTimePageState();
}

class _PickDateTimePageState extends State<PickDateTimePage> {
  // Selected date index
  int? _selectedDateIndex;

  // Selected time slot
  AvailableTimeSlot? _selectedTimeSlot;

  bool _isLoading = true;
  TourSlotsData? _tourSlotsData;

  @override
  void initState() {
    super.initState();
    _fetchDates();
  }

  Future<void> _fetchDates() async {
    final cubit = context.read<AddPropertyCubit>();
    if (cubit.state.propertyId != null) {
      final response = await TourAndTaskServices.fetchTourSlots(cubit.state.propertyId!);
      if (mounted) {
        setState(() {
          _tourSlotsData = response?.data;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String get _monthYear {
    if (_tourSlotsData?.availableDatesList != null && _tourSlotsData!.availableDatesList!.isNotEmpty) {
      final firstDate = _tourSlotsData!.availableDatesList!.first.availableDate;
      if (firstDate != null) {
        return DateFormat('MMMM yyyy').format(firstDate);
      }
    }
    return '';
  }

  bool get _isFormValid {
    return _selectedDateIndex != null && _selectedTimeSlot != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).pickDateTimeScheduleTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          // Fixed Header Section (Title, Month, Date Cards)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                // Title: "Ready? Pick a date!"
                _buildTitleSection(),
                16.verticalSpace,
                // Subtitle
                _buildSubtitle(),
               
                24.verticalSpace,
                // Month Year Label
                Center(
                  child: Text(
                    _monthYear,
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryColor,
                      textHeight: 1.0,
                    ),
                  ),
                ),
                32.verticalSpace,
                // Date Selection Row
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_tourSlotsData?.availableDatesList == null || _tourSlotsData!.availableDatesList!.isEmpty)
                  Center(child: Text(AppLocalizations.of(context).pickDateTimeNoAvailableDates))
                else
                  _buildDateSelector(),
              ],
            ),
          ),
          // Time Section (scrollable, only visible when date is selected)
          if (_selectedDateIndex != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  32.verticalSpace,
                  // Title: "Pick a time for your event."
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _buildTimeTitle(),
                  ),
                  16.verticalSpace,
                ],
              ),
            ),
            // Scrollable Time Slots
            if (_tourSlotsData?.availableDatesList != null && _tourSlotsData!.availableDatesList!.isNotEmpty)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: ListView.separated(
                    padding: EdgeInsets.only(bottom: 24.h),
                    itemCount: _tourSlotsData!.availableDatesList![_selectedDateIndex!].availableTimeSlotsList?.length ?? 0,
                    separatorBuilder: (context, index) => 12.verticalSpace,
                    itemBuilder: (context, index) {
                      final timeSlot = _tourSlotsData!.availableDatesList![_selectedDateIndex!].availableTimeSlotsList![index];
                      final isSelected = _selectedTimeSlot == timeSlot;
                      return _buildTimeSlotItem(timeSlot: timeSlot, isSelected: isSelected);
                    },
                  ),
                ),
              ),
          ] else ...[
            const Spacer(),
          ],
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    // Figma: font-size: 24px, line-height: 100%
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 1.0,
        ),
        children: [
          TextSpan(text: AppLocalizations.of(context).pickDateTimeReadyPickA),
          TextSpan(
            text: AppLocalizations.of(context).pickDateTimeDateHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5), // Blue color
              textHeight: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    // CSS: font-size 16px, line-height 22px, color #6A7282
    // "All times shown are in your local time zone." is bold
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.regular16(
          const Color(0xFF6A7282),
          textHeight: 22 / 16,
        ),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).pickDateTimeSubtitleChoose,
          ),
          TextSpan(
            text: AppLocalizations.of(context).pickDateTimeSubtitleLocalTimeZone,
            style: AppTextStyleSU.semiBold16(
              const Color(0xFF6A7282),
              textHeight: 22 / 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    final dates = _tourSlotsData!.availableDatesList!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(dates.length > 4 ? 4 : dates.length, (index) {
        final date = dates[index].availableDate!;
        final isSelected = _selectedDateIndex == index;
        return _buildDateCard(
          date: date,
          isSelected: isSelected,
          onTap: () {
            setState(() {
              _selectedDateIndex = index;
              // Reset time selection when date changes
              _selectedTimeSlot = null;
            });
          },
        );
      }),
    );
  }

  Widget _buildDateCard({
    required DateTime date,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final dayName = DateFormat('E').format(date); // Tue, Wed, etc.
    final dayNumber = date.day.toString();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78.w,
        height: 68.h,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF9FAFB)
              : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor
                : const Color(0xFFF3F4F6),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              dayName,
              style: AppTextStyleSU.semiBold16(
                AppColors.primaryColor,
                textHeight: 18 / 16,
              ),
            ),
            2.verticalSpace,
            Text(
              dayNumber,
              style: AppTextStyleSU.semiBold16(
                AppColors.primaryColor,
                textHeight: 18 / 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeTitle() {
    return RichText(
      textAlign: TextAlign.left,
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 1.0,
        ),
        children: [
          TextSpan(text: AppLocalizations.of(context).pickDateTimePickA),
          TextSpan(
            text: AppLocalizations.of(context).pickDateTimeTimeHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5), // Blue color
              textHeight: 1.0,
            ),
          ),
          TextSpan(text: AppLocalizations.of(context).pickDateTimeForYourEvent),
        ],
      ),
    );
  }

  Widget _buildTimeSlotItem({
    required AvailableTimeSlot timeSlot,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTimeSlot = timeSlot;
        });
      },
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF9FAFB)
              : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor
                : const Color(0xFFF3F4F6),
            width: isSelected ? 2.0 : 1.5,
          ),
        ),
        child: Center(
          child: Text(
            timeSlot.formattedTimeDisplay ?? timeSlot.slotStartTime ?? '',
            style: AppTextStyleSU.semiBold16(
              AppColors.primaryColor,
              textHeight: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: () async {
              if (_isFormValid) {
                // Get selected date and time
                final selectedDate = _selectedTimeSlot!.slotDatetime ?? _tourSlotsData!.availableDatesList![_selectedDateIndex!].availableDate!;
                final selectedTime = _selectedTimeSlot!.formattedTimeDisplay ?? _selectedTimeSlot!.slotStartTime ?? '';
                final agentId = _selectedTimeSlot!.assignedAgentId;

                final cubit = context.read<AddPropertyCubit>();
                cubit.showLoadingDialog();

                try {
                  // Make the API Call on Next
                  if (isApiIntegrationDone) {
                    final propertyId = cubit.state.propertyId;
                    
                    if (propertyId != null) {
                      final createTourRequest = CreateTourRequest(
                        propertyId: propertyId,
                        date: selectedDate,
                        typeOfTour: 'virtual', // hardcoded per request
                        agentId: agentId,
                      );
                      await TourAndTaskServices.createTour(createTourRequest);
                    }
                  }

                } catch (e) {
                  log("Error creating tour on next: $e");
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppLocalizations.of(context).pickDateTimeFailedToSchedule)),
                    );
                  }
                } finally {
                  // Close the loading dialog
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).pop();
                  }
                }

                if (context.mounted) {
                  // Navigate to Schedule Confirmation page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ScheduleConfirmationPage(
                        callType: widget.callType,
                        callImagePath: widget.callImagePath,
                        selectedDate: selectedDate,
                        selectedTime: selectedTime,
                        agentId: agentId,
                      ),
                    ),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isFormValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: _isFormValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: 5 segments visible (6th hidden), 4 active, 1 inactive
    return Row(
      children: List.generate(5, (index) {
        final isActive = index < 4;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primaryColor
                  : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
