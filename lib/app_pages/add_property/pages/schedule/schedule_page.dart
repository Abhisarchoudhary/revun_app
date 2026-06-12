import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/pick_date_time/pick_date_time_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  // 0 = Voice Call, 1 = Video Call, null = none selected
  int? _selectedOption;

  bool get _isFormValid => _selectedOption != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).schedulePageTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double gapOffset =
                    constraints.maxHeight * 0.01; // 1% additional space
                double cardHeight =
                    (constraints.maxHeight - 160.h - gapOffset) / 2;
                if (cardHeight < 232.h) cardHeight = 232.h;

                return SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        24.verticalSpace,
                        _buildTitle(),
                        16.verticalSpace,
                        _buildSubtitle(),
                        24.verticalSpace,

                        Center(
                          child: Column(
                            children: [
                              _buildCallCard(
                                index: 0,
                                imagePath: ImagePath.scheduleVoiceCall,
                                label: AppLocalizations.of(context).scheduleVoiceCall,
                                cardHeight: cardHeight,
                              ),
                              24.verticalSpace,
                              _buildCallCard(
                                index: 1,
                                imagePath: ImagePath.scheduleVideoCall,
                                label: AppLocalizations.of(context).scheduleVideoCall,
                                cardHeight: cardHeight,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    // "Let's meet –" in dark, "your way" in blue
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: AppLocalizations.of(context).scheduleTitlePrefix,
            style: AppTextStyleSU.semiBold24(
              AppColors.primaryColor,
              textHeight: 24 / 24,
            ),
          ),
          TextSpan(
            text: AppLocalizations.of(context).scheduleTitleHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF005CE6),
              textHeight: 24 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      AppLocalizations.of(context).scheduleSubtitle,
      style: AppTextStyleSU.regular16(
        const Color(0xFF6A7282),
        textHeight: 22 / 16,
      ),
    );
  }

  Widget _buildCallCard({
    required int index,
    required String imagePath,
    required String label,
    required double cardHeight,
  }) {
    final isSelected = _selectedOption == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = index;
        });
      },
      child: Container(
        width: 232.w,
        height: cardHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                isSelected ? AppColors.primaryColor : const Color(0xFFF3F4F6),
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 13.5.r : 14.5.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              Image.asset(imagePath, fit: BoxFit.cover),

              // Radio button (top-left) — CSS: 24x24 at left:12, top:12
              Positioned(
                top: 12.h,
                left: 12.w,
                child: _buildRadioButton(isSelected),
              ),

              // Frosted glass label bar (bottom)
              // CSS: 48px height, backdrop-filter blur(6px), border-radius 0 0 8 8
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(isSelected ? 13.5.r : 14.5.r),
                    bottomRight: Radius.circular(isSelected ? 13.5.r : 14.5.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(
                      height: 48.h,
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      // CSS: background rgba(0, 29, 61, 0.3)
                      color: const Color(0xFF001D3D).withValues(alpha: 0.3),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.semiBold18(
                          Colors.white,
                          textHeight: 18 / 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioButton(bool isSelected) {
    // CSS: 24x24, background #FFFFFF, border 1.5px solid #001D3D
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppColors.primaryColor : Colors.white,
        border: Border.all(
          color: isSelected ? Colors.white : AppColors.primaryColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child:
          isSelected
              ? Center(
                child: Icon(Icons.check, color: Colors.white, size: 16.r),
              )
              : null,
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).next,
            height: 50.h,
            onPressed:
                _isFormValid
                    ? () {
                      final meetingPref = _selectedOption == 0 ? "Voice Call" : "Video Call";
                      context.read<AddPropertyCubit>().setMeetingPreference(meetingPref);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => PickDateTimePage(
                                assessmentType: AssessmentType.tenantPlacement,
                                callType:
                                    _selectedOption == 0
                                        ? 'Voice Call'
                                        : 'Video Call',
                                callImagePath:
                                    _selectedOption == 0
                                        ? ImagePath.scheduleVoiceCall
                                        : ImagePath.scheduleVideoCall,
                              ),
                        ),
                      );
                    }
                    : () {},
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
    // CSS: 5 visible segments (6th has display:none), first 4 active
    return Row(
      children: List.generate(5, (index) {
        final isActive = index < 4;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  isActive ? AppColors.primaryColor : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
