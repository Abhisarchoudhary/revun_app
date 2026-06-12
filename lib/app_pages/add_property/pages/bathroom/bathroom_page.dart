import 'package:blur/blur.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/included_furniture/included_furniture_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/page_step_navigator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/common_widget/step_indicator.dart';

class BathroomPage extends StatefulWidget {
  final bool? isFromDenPage;
  final bool isEditMode;

  const BathroomPage({
    super.key,
    this.isFromDenPage = false,
    this.isEditMode = false,
  });

  @override
  State<BathroomPage> createState() => _BathroomPageState();
}

class _BathroomPageState extends State<BathroomPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyBathroomDetailedInfo,
        onBackPressed: () {
          // Handle back press for bathroom page
          context.read<AddPropertyCubit>().bathroomBackPressed();
          Navigator.pop(context);
        },
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              // Page step navigator
              PageStepNavigator(
                currentStep: DetailedInfoStep.bathroom,
                state: state,
                isEditMode: widget.isEditMode,
              ),
              // Fixed header section (title + image)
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
                          ).addPropertyBathroomTellUsMorePrefix,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertyBathroomTellUsMoreDetail,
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
              Stack(
                children: [
                  220.verticalSpace,
                  Image.asset(
                    ImagePath.bathroomIndependentImage,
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
                          Text(
                            "Bathroom - ${state.currentBathroomIndex}",
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                              textHeight: 24 / 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // Scrollable options section
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: [
                    16.verticalSpace,
                    // Shower/bath type
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.unitShowerIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).addPropertyBathroomShowerBathType,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildShowerTypeDropdown(state),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    // Countertops
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.unitCountertopsIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).addPropertyBathroomCountertops,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildCountertopsDropdown(state),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    // Last renovated
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.unitBathroomLastRenovatedIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).addPropertyBathroomLastRenovated,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildLastRenovatedDropdown(state),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    // Windows
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.windowsIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).addPropertyBathroomWindows,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildWindowsDropdown(state),
                        ),
                      ],
                    ),
                    // Window covering (conditional)
                    if (state.bedroomInfoState?.bathroomInfoState?.hasWindow ==
                        HasWindow.yes) ...[
                      16.verticalSpace,
                      Row(
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.windowCovering,
                            height: 24.h,
                            width: 24.w,
                          ),
                          12.horizontalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).addPropertyBathroomWindowCovering,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                              textHeight: 1.6,
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 180.w,
                            height: 40.h,
                            child: _buildWindowCoveringDropdown(state),
                          ),
                        ],
                      ),
                    ],
                    16.verticalSpace,
                    // Included furniture
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.furniture,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).addPropertyBathroomIncludedFurnitureLabel,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        if (state
                                    .bedroomInfoState
                                    ?.bathroomInfoState
                                    ?.totalSelectedFurnitureItems !=
                                0 &&
                            state.bedroomInfoState?.bathroomInfoState !=
                                null) ...[
                          Container(
                            height: 24.h,
                            width: 24.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Center(
                              child: Text(
                                "${state.bedroomInfoState?.bathroomInfoState?.totalSelectedFurnitureItems.addPrefixzero}",
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                        InkWell(
                          onTap: () {
                            context
                                .read<AddPropertyCubit>()
                                .bedroomBathroomIncludedFurnitureClicked();
                          },
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 12.h, 8.w, 12.h),
                            child: SvgIcon(
                              assetPath: ImagePath.rightArrow,
                              height: 12.h,
                              width: 7.w,
                            ),
                          ),
                        ),
                      ],
                    ),
                    24.verticalSpace,
                  ],
                ),
              ),
              // Save button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    16.verticalSpace,
                    16.verticalSpace,
                    Row(
                      children: [
                        // Skip button for independent bathroom flow
                        AppCommonButtonContainer(
                          height: 50.h,
                          width: 102.w,
                          text: AppLocalizations.of(context).skip,
                          onPressed: () {
                            context
                                .read<AddPropertyCubit>()
                                .bathroomSkipClicked(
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
                            isDisabled:
                                state
                                        .bedroomInfoState
                                        ?.bathroomInfoState
                                        ?.showerType ==
                                    null ||
                                state
                                        .bedroomInfoState
                                        ?.bathroomInfoState
                                        ?.counterTop ==
                                    null ||
                                state
                                        .bedroomInfoState
                                        ?.bathroomInfoState
                                        ?.hasWindow ==
                                    null ||
                                (state
                                            .bedroomInfoState
                                            ?.bathroomInfoState
                                            ?.hasWindow ==
                                        HasWindow.yes &&
                                    state
                                            .bedroomInfoState
                                            ?.bathroomInfoState
                                            ?.windowCovering ==
                                        null) ||
                                state
                                        .bedroomInfoState
                                        ?.bathroomInfoState
                                        ?.lastRenovatedYear ==
                                    null,
                            text: widget.isEditMode
                                ? AppLocalizations.of(context).save
                                : AppLocalizations.of(context).next,
                            onPressed: () {
                              if (widget.isFromDenPage == true) {
                                NavigationService.navigateTo(
                                  AppRoutes.laundryPage,
                                );
                              } else {
                                context
                                    .read<AddPropertyCubit>()
                                    .bathroomSaveClicked(
                                      isEditMode: widget.isEditMode,
                                    );
                              }
                            },
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                      ],
                    ),
                    if (!widget.isEditMode) ...[
                      16.verticalSpace,
                      const PercentageStepIndicator(
                        totalSteps: 6,
                        currentStep: 3,
                        percentageCompleted: 50,
                      ),
                    ],
                    24.verticalSpace,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShowerTypeDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<ShowerType>(
      isExpanded: true,
      iconStyleData: IconStyleData(
        icon: Container(
          margin: EdgeInsets.only(right: 16.w),
          width: 12.w,
          child: SvgIcon(assetPath: ImagePath.downArrowIcon),
        ),
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
      ),
      value: state.bedroomInfoState?.bathroomInfoState?.showerType,
      hint: Text(
        state.bedroomInfoState?.bathroomInfoState?.showerType?.displayName ??
            AppLocalizations.of(context).addPropertyBathroomSelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return ShowerType.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          ShowerType.values
              .map(
                (item) => DropdownMenuItem<ShowerType>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomBathroomShowerType(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildCountertopsDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<CounterTop>(
      isExpanded: true,
      iconStyleData: IconStyleData(
        icon: Container(
          margin: EdgeInsets.only(right: 16.w),
          width: 12.w,
          child: SvgIcon(assetPath: ImagePath.downArrowIcon),
        ),
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
      ),
      value: state.bedroomInfoState?.bathroomInfoState?.counterTop,
      hint: Text(
        state.bedroomInfoState?.bathroomInfoState?.counterTop?.displayName ??
            AppLocalizations.of(context).addPropertyBathroomSelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return CounterTop.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          CounterTop.values
              .map(
                (item) => DropdownMenuItem<CounterTop>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomBathroomCounterTop(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildLastRenovatedDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<int>(
      isExpanded: true,
      iconStyleData: IconStyleData(
        icon: Container(
          margin: EdgeInsets.only(right: 16.w),
          width: 12.w,
          child: SvgIcon(assetPath: ImagePath.downArrowIcon),
        ),
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
      ),
      value: state.bedroomInfoState?.bathroomInfoState?.lastRenovatedYear,
      hint: Text(
        "${state.bedroomInfoState?.bathroomInfoState?.lastRenovatedYear ?? AppLocalizations.of(context).addPropertyBathroomSelectYear}",
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return List.generate(100, (index) => DateTime.now().year - index).map((item) {
          return Text(
            "$item",
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          List.generate(100, (index) => DateTime.now().year - index)
              .map(
                (item) => DropdownMenuItem<int>(
                  value: item,
                  child: Text(
                    "$item",
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomBathroomLastRenovatedYear(
          value,
        );
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildWindowsDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<HasWindow>(
      isExpanded: true,
      iconStyleData: IconStyleData(
        icon: Container(
          margin: EdgeInsets.only(right: 16.w),
          width: 12.w,
          child: SvgIcon(assetPath: ImagePath.downArrowIcon),
        ),
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
      ),
      value: state.bedroomInfoState?.bathroomInfoState?.hasWindow,
      hint: Text(
        state.bedroomInfoState?.bathroomInfoState?.hasWindow?.displayName ??
            AppLocalizations.of(context).addPropertyBathroomSelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return HasWindow.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          HasWindow.values
              .map(
                (item) => DropdownMenuItem<HasWindow>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomBathroomHasWindow(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildWindowCoveringDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<WindowCovering>(
      isExpanded: true,
      iconStyleData: IconStyleData(
        icon: Container(
          margin: EdgeInsets.only(right: 16.w),
          width: 12.w,
          child: SvgIcon(assetPath: ImagePath.downArrowIcon),
        ),
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
      ),
      value: state.bedroomInfoState?.bathroomInfoState?.windowCovering,
      hint: Text(
        state
                .bedroomInfoState
                ?.bathroomInfoState
                ?.windowCovering
                ?.displayName ??
            AppLocalizations.of(context).addPropertyBathroomSelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return WindowCovering.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          WindowCovering.values
              .map(
                (item) => DropdownMenuItem<WindowCovering>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomBathroomWindowCovering(
          value,
        );
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
