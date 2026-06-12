import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/page_step_navigator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class LaundryPage extends StatefulWidget {
  final bool isEditMode;
  const LaundryPage({super.key, this.isEditMode = false});

  @override
  State<LaundryPage> createState() => _LaundryPageState();
}

class _LaundryPageState extends State<LaundryPage> {
  @override
  void initState() {
    context.read<AddPropertyCubit>().initLaundryInfoState(
      isEditMode: widget.isEditMode,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyDetailedInfo,
        onBackPressed: () {
          context.read<AddPropertyCubit>().laundryBackPressed();
          Navigator.pop(context);
        },
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              // Page step navigator
              PageStepNavigator(
                currentStep: DetailedInfoStep.laundry,
                state: state,
                isEditMode: widget.isEditMode,
              ),
              // Fixed header section (title + image with overlay)
              8.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(
                        AppColors.primaryColor,
                        textHeight: 32 / 24,
                      ),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertyTellUsMoreIn,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).addPropertyDetail,
                          style: AppTextStyleSU.semiBold24(
                            const Color(0xFF2972F5),
                            textHeight: 32 / 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              12.verticalSpace,
              // Image Section with Overlay
              Stack(
                children: [
                  220.verticalSpace,
                  Image.asset(
                    ImagePath.laundryImage,
                    height: 200.h,
                    width: MediaQuery.sizeOf(context).width,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    bottom: 0,
                    child: SizedBox(
                      height: 60.h,
                      width: MediaQuery.sizeOf(context).width,
                    ).blurred(
                      blur: 15,
                      colorOpacity: 0.8,
                      overlay: Column(
                        children: [
                          16.verticalSpace,
                          Row(
                            children: [
                              32.horizontalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).addPropertyLaundryHvac,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 24 / 18,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  (state.laundryInfoState?.totalSelectedItems ??
                                          0)
                                      .toString()
                                      .padLeft(2, '0'),
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                              32.horizontalSpace,
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // Scrollable Content
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: [
                    24.verticalSpace,
                    // Appliance Checklist
                    if (state.laundryInfoState?.appliances != null)
                      ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.laundryInfoState!.appliances!.length,
                        separatorBuilder: (context, index) => 8.verticalSpace,
                        itemBuilder: (context, index) {
                          final item =
                              state.laundryInfoState!.appliances![index];
                          return InkWell(
                            onTap: () {
                              context
                                  .read<AddPropertyCubit>()
                                  .extraApplianceToggled(index);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: const Color(0xFFF3F4F6),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      // Icon
                                      Container(
                                        width: 40.w,
                                        height: 40.h,
                                        alignment: Alignment.center,
                                        child: SvgIcon(
                                          assetPath: item.iconPath,
                                          width: 24.w,
                                          height: 24.h,
                                        ),
                                      ),
                                      8.horizontalSpace,
                                      // Name
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.primaryColor,
                                          ),
                                        ),
                                      ),
                                      // Custom Checkbox
                                      Container(
                                        width: 20.w, // Reduced size
                                        height: 20.h, // Reduced size
                                        decoration: BoxDecoration(
                                          color:
                                              item.isSelected
                                                  ? AppColors.primaryColor
                                                  : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            4.r,
                                          ),
                                          border: Border.all(
                                            color:
                                                item.isSelected
                                                    ? AppColors.primaryColor
                                                    : const Color(
                                                      0xFF4B5563,
                                                    ), // Darker Gray (600)
                                            width: 1.7,
                                          ),
                                        ),
                                        child:
                                            item.isSelected
                                                ? Icon(
                                                  Icons.check,
                                                  size:
                                                      14.w, // Reduced icon size
                                                  color: Colors.white,
                                                )
                                                : null,
                                      ),
                                    ],
                                  ),
                                  // Space if dropdowns are shown
                                  if (item.isSelected &&
                                      (item.availableBrands.isNotEmpty ||
                                          item.availableColors.isNotEmpty))
                                    8.verticalSpace,
                                  // Dropdowns for Brand and Options if selected
                                  if (item.isSelected &&
                                      (item.availableBrands.isNotEmpty ||
                                          item.availableColors.isNotEmpty))
                                    Row(
                                      children: [
                                        if (item.availableBrands.isNotEmpty)
                                          Expanded(
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                              ),
                                              height: 44.h,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFF3F4F6,
                                                  ),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: DropdownButtonHideUnderline(
                                                child: DropdownButton<String>(
                                                  isExpanded: true,
                                                  hint: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    ).addPropertyBrand,
                                                    style:
                                                        AppTextStyleSU.regular14(
                                                          const Color(
                                                            0xFF9CA3AF,
                                                          ),
                                                        ),
                                                  ),
                                                  value: item.selectedBrand,
                                                  icon: const Icon(
                                                    Icons.keyboard_arrow_down,
                                                    color: Color(0xFF111827),
                                                  ),
                                                  onChanged: (value) {
                                                    context
                                                        .read<
                                                          AddPropertyCubit
                                                        >()
                                                        .updateExtraApplianceBrand(
                                                          index,
                                                          value,
                                                        );
                                                  },
                                                  items:
                                                      item.availableBrands
                                                          .map(
                                                            (
                                                              brand,
                                                            ) => DropdownMenuItem(
                                                              value: brand,
                                                              child: Text(
                                                                brand,
                                                                style: AppTextStyleSU.regular14(
                                                                  AppColors
                                                                      .primaryColor,
                                                                ),
                                                              ),
                                                            ),
                                                          )
                                                          .toList(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (item.availableBrands.isNotEmpty &&
                                            item.availableColors.isNotEmpty)
                                          12.horizontalSpace,
                                        if (item.availableColors.isNotEmpty)
                                          Expanded(
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                              ),
                                              height: 44.h,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFF3F4F6,
                                                  ),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: DropdownButtonHideUnderline(
                                                child: DropdownButton<String>(
                                                  isExpanded: true,
                                                  hint: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    ).addPropertyOption,
                                                    style:
                                                        AppTextStyleSU.regular14(
                                                          const Color(
                                                            0xFF9CA3AF,
                                                          ),
                                                        ),
                                                  ),
                                                  value: item.selectedColor,
                                                  icon: const Icon(
                                                    Icons.keyboard_arrow_down,
                                                    color: Color(0xFF111827),
                                                  ),
                                                  onChanged: (value) {
                                                    context
                                                        .read<
                                                          AddPropertyCubit
                                                        >()
                                                        .updateExtraApplianceColor(
                                                          index,
                                                          value,
                                                        );
                                                  },
                                                  items:
                                                      item.availableColors
                                                          .map(
                                                            (
                                                              color,
                                                            ) => DropdownMenuItem(
                                                              value: color,
                                                              child: Text(
                                                                color,
                                                                style: AppTextStyleSU.regular14(
                                                                  AppColors
                                                                      .primaryColor,
                                                                ),
                                                              ),
                                                            ),
                                                          )
                                                          .toList(),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    24.verticalSpace,
                  ],
                ),
              ),
              // Bottom Section
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        AppCommonButtonContainer(
                          height: 50.h,
                          width: 102.w,
                          text: AppLocalizations.of(context).skip,
                          onPressed: () {
                            context.read<AddPropertyCubit>().laundrySkipClicked(
                              isEditMode: widget.isEditMode,
                            );
                          },
                          borderRadius: BorderRadius.circular(16.r),
                          backgroundColor: AppColors.textWhiteColor,
                          borderColor: AppColors.primaryColor,
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.primaryColor,
                            textHeight: 18 / 16,
                          ),
                        ),
                        16.horizontalSpace,
                        Expanded(
                          child: AppCommonButtonContainer(
                            height: 50.h,
                            text:
                                widget.isEditMode
                                    ? AppLocalizations.of(context).save
                                    : AppLocalizations.of(context).next,
                            // Enabled if any item is selected
                            isDisabled:
                                (state.laundryInfoState?.totalSelectedItems ??
                                    0) ==
                                0,
                            onPressed: () {
                              context
                                  .read<AddPropertyCubit>()
                                  .laundrySaveClicked(
                                    isEditMode: widget.isEditMode,
                                  );
                            },
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                      ],
                    ),
                    if (!widget.isEditMode) ...[
                      16.verticalSpace,
                      PercentageStepIndicator(
                        totalSteps: 6,
                        currentStep: 3,
                        percentageCompleted: 50,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
