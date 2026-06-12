import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class SelectTourSchedulePage extends StatefulWidget {
  const SelectTourSchedulePage({super.key});

  @override
  State<SelectTourSchedulePage> createState() => _SelectTourSchedulePageState();
}

class _SelectTourSchedulePageState extends State<SelectTourSchedulePage> {
  @override
  void initState() {
    super.initState();
    context.read<AddPropertyCubit>().initSelectYourTourSetting();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyListingInfo,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      8.verticalSpace,
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 32 / 24,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(context).addPropertySelectTourPrefix,
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context).addPropertyScheduleHighlight,
                              style: AppTextStyleSU.semiBold24(
                                const Color(0xFF0055FF),
                                textHeight: 32 / 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final dayTime =
                              state.tourSettingState?.tourScheduleDayTimes?[index];
                          final bool isEnabled = dayTime?.isSelected == true;
                          final bool showLabels = index == 0;
                          
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Open Time Column
                              Expanded(
                                flex: 128,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (showLabels) ...[
                                      Text(
                                        AppLocalizations.of(context).addPropertySelectOpenTime,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.lightText,
                                          textHeight: 14 / 16,
                                        ),
                                      ),
                                      8.verticalSpace,
                                    ],
                                    _buildTimeDropdown(
                                      context: context,
                                      value: dayTime?.openTime,
                                      isEnabled: isEnabled,
                                      onChanged: (value) {
                                        context
                                            .read<AddPropertyCubit>()
                                            .onSelectTourScheduleOpenTime(
                                              index: index,
                                              openTime: value,
                                            );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 16.w),
                              // Close Time Column
                              Expanded(
                                flex: 128,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (showLabels) ...[
                                      Text(
                                        AppLocalizations.of(context).addPropertySelectCloseTime,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.lightText,
                                          textHeight: 14 / 16,
                                        ),
                                      ),
                                      8.verticalSpace,
                                    ],
                                    _buildTimeDropdown(
                                      context: context,
                                      value: dayTime?.closeTime,
                                      isEnabled: isEnabled,
                                      onChanged: (value) {
                                        context
                                            .read<AddPropertyCubit>()
                                            .onSelectTourScheduleCloseTime(
                                              index: index,
                                              closeTime: value,
                                            );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 16.w),
                              // Day Label and Toggle Column - height matches dropdown (44h)
                              SizedBox(
                                width: 48.w,
                                height: 44.h, // Increased 10% (40 -> 44)
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      dayTime?.day ?? "",
                                      style: AppTextStyleSU.semiBold14(
                                        AppColors.primaryColor,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        context
                                            .read<AddPropertyCubit>()
                                            .toggleTourSchedule(index: index);
                                      },
                                      child: SvgIcon(
                                        assetPath: isEnabled
                                            ? ImagePath.switchOn
                                            : ImagePath.switchOff,
                                        height: 24.h,
                                        width: 40.w,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                        separatorBuilder: (context, index) => 24.verticalSpace,
                        itemCount:
                            state.tourSettingState?.tourScheduleDayTimes?.length ?? 0,
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                AppCommonButtonContainer(
                  height: 50.h,
                  text: AppLocalizations.of(context).save,
                  onPressed: () {
                    context.read<AddPropertyCubit>().onTapSaveTourSchedule();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                16.verticalSpace,
                PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 4,
                  percentageCompleted: 100,
                ),
                24.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTimeDropdown({
    required BuildContext context,
    required String? value,
    required bool isEnabled,
    required Function(String?) onChanged,
  }) {
    final textColor = isEnabled ? AppColors.primaryColor : AppColors.lightText;
    final iconColor = isEnabled ? AppColors.primaryColor : AppColors.lightText;

    return IgnorePointer(
      ignoring: !isEnabled,
      child: Container(
        height: 44.h, // Increased 10% (40 -> 44)
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.backButtonBorderColor,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: DropdownButton2<String>(
          value: value,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          iconStyleData: IconStyleData(
            icon: SvgIcon(
              assetPath: ImagePath.downArrowIcon,
              color: iconColor,
              height: 10.h,
              width: 10.w,
            ),
            iconSize: 10,
          ),
          buttonStyleData: ButtonStyleData(
            height: 44.h, // Increased 10% (40 -> 44)
            padding: EdgeInsets.symmetric(horizontal: 12.w),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 250.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            ),
          ),
          menuItemStyleData: MenuItemStyleData(
            height: 40.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
          ),
          selectedItemBuilder: (context) {
            return tourTimeSlots.map((item) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item,
                  style: AppTextStyleSU.regular16(
                    textColor,
                  ),
                ),
              );
            }).toList();
          },
          items: tourTimeSlots.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
