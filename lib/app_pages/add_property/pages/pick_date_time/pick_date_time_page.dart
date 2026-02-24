import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/add_property/pages/schedule/schedule_confirmation_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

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
  // Selected date index (0-3 for the 4 future days)
  int? _selectedDateIndex;

  // Selected time
  String? _selectedTime;

  // Generate future 4 days starting from today
  late List<DateTime> _futureDates;

  // Available time slots
  final List<String> _timeSlots = [
    '9 AM',
    '9:30 AM',
    '10 AM',
    '10:30 AM',
    '11 AM',
    '11:30 AM',
    '12 PM',
    '12:30 PM',
    '1 PM',
    '1:30 PM',
    '2 PM',
  ];

  @override
  void initState() {
    super.initState();
    _generateFutureDates();
  }

  void _generateFutureDates() {
    final tomorrow = DateTime.now().add(const Duration(days: 1)); // Start from tomorrow
    _futureDates = List.generate(4, (index) => tomorrow.add(Duration(days: index)));
  }

  String get _appBarTitle => 'Schedule';

  String get _monthYear {
    if (_futureDates.isNotEmpty) {
      return DateFormat('MMMM yyyy').format(_futureDates.first);
    }
    return '';
  }

  bool get _isFormValid {
    return _selectedDateIndex != null && _selectedTime != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: _appBarTitle,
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
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: ListView.separated(
                  padding: EdgeInsets.only(bottom: 24.h),
                  itemCount: _timeSlots.length,
                  separatorBuilder: (context, index) => 12.verticalSpace,
                  itemBuilder: (context, index) {
                    final time = _timeSlots[index];
                    final isSelected = _selectedTime == time;
                    return _buildTimeSlotItem(time: time, isSelected: isSelected);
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
          const TextSpan(text: "Ready? Pick a "),
          TextSpan(
            text: "date!",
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
          const TextSpan(
            text: 'Choose a date and time for your call with our specialist. ',
          ),
          TextSpan(
            text: 'All times shown are in your local \ntime zone.',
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(4, (index) {
        final date = _futureDates[index];
        final isSelected = _selectedDateIndex == index;
        return _buildDateCard(
          date: date,
          isSelected: isSelected,
          onTap: () {
            setState(() {
              _selectedDateIndex = index;
              // Reset time selection when date changes
              _selectedTime = null;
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
          const TextSpan(text: "Pick a "),
          TextSpan(
            text: "time",
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5), // Blue color
              textHeight: 1.0,
            ),
          ),
          const TextSpan(text: " for your event."),
        ],
      ),
    );
  }

  Widget _buildTimeSlotItem({
    required String time,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTime = time;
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
            time,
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
            text: "Next",
            height: 50.h,
            onPressed: () {
              if (_isFormValid) {
                // Get selected date and time
                final selectedDate = _futureDates[_selectedDateIndex!];
                final selectedTime = _selectedTime!;
                // Navigate to Schedule Confirmation page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScheduleConfirmationPage(
                      callType: widget.callType,
                      callImagePath: widget.callImagePath,
                      selectedDate: selectedDate,
                      selectedTime: selectedTime,
                    ),
                  ),
                );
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
