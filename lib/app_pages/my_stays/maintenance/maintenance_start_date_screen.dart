import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

import 'maintenance_property_assess_screen.dart';

class MaintenanceStartDateScreen extends StatefulWidget {
  final String? maintenanceRequestId;
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? buildingId;

  const MaintenanceStartDateScreen({
    super.key,
    this.maintenanceRequestId,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.buildingId,
  });

  @override
  State<MaintenanceStartDateScreen> createState() =>
      _MaintenanceStartDateScreenState();
}

class _MaintenanceStartDateScreenState
    extends State<MaintenanceStartDateScreen> {
  final ValueNotifier<DateTime?> _selectedDate = ValueNotifier<DateTime?>(null);

  @override
  void dispose() {
    _selectedDate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.value ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.newPrimaryColor,
              onPrimary: AppColors.textWhiteColor,
              onSurface: AppColors.primaryText,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.newPrimaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _selectedDate.value = picked;
      if (mounted) {
        final cubit = context.read<EventSchedulingCubit>();
        cubit.selectDate(picked);
        cubit.selectTimeSlot(picked);
      }
    }
  }

  void _onNext() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenancePropertyAssessScreen(
          maintenanceRequestId: widget.maintenanceRequestId,
          tenantId: widget.tenantId,
          propertyId: widget.propertyId,
          ownerId: widget.ownerId,
          buildingId: widget.buildingId,
        ),
      ),
    );
    if (result == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).maintenanceStartDateTitle,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildTitle(),
            ),
            24.verticalSpace,
            _buildHeroImage(),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildDescription(),
            ),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildDateLabel(),
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildDateInput(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomCta(),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        text: AppLocalizations.of(context).maintenanceStartDateTitlePrefix,
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).maintenanceStartDateTitleHighlight,
            style: AppTextStyleSU.semiBold24(const Color(0xFF176FEB)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return Image.asset(
      'assets/images/maintenance2.png',
      width: double.infinity,
      height: 264.h,
      fit: BoxFit.cover,
    );
  }

  Widget _buildDescription() {
    return Text(
      AppLocalizations.of(context).maintenanceStartDateDescription,
      style: AppTextStyleSU.regular16(
        AppColors.secondaryText,
      ).copyWith(height: 1.2),
    );
  }

  Widget _buildDateLabel() {
    return Text(
      AppLocalizations.of(context).maintenanceStartDateLabel,
      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
    );
  }

  Widget _buildDateInput() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: _selectedDate,
      builder: (context, date, _) {
        final String displayText =
            date != null
                ? DateFormat('EEEE, MMMM d, yyyy').format(date)
                : AppLocalizations.of(context).maintenanceStartDateSelectDate;
        return GestureDetector(
          onTap: _pickDate,
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    style: AppTextStyleSU.regular16(
                      date != null
                          ? AppColors.primaryText
                          : AppColors.subTextColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.subTextColor,
                  size: 20.w,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomCta() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: _selectedDate,
      builder: (context, date, _) {
        final bool isEnabled = date != null;
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 42.h),
          child: SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton(
              onPressed: isEnabled ? _onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isEnabled
                        ? const Color(0xFF176FEB)
                        : AppColors.disableButtonColor,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                disabledBackgroundColor: AppColors.disableButtonColor,
              ),
              child: Text(
                AppLocalizations.of(context).next,
                style: AppTextStyleSU.semiBold18(
                  isEnabled
                      ? AppColors.textWhiteColor
                      : AppColors.disableButtonTextColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
