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
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class BedroomPage extends StatefulWidget {
  final bool isEditMode;

  const BedroomPage({super.key, this.isEditMode = false});

  @override
  State<BedroomPage> createState() => _BedroomPageState();
}

class _BedroomPageState extends State<BedroomPage> {
  @override
  void initState() {
    context.read<AddPropertyCubit>().initBedroomInfo(
      isEditMode: widget.isEditMode,
    );
    super.initState();
  }

  // Helper method to get bedroom number from state
  int _getBedroomNumber(AddPropertyState state) {
    return state.currentBedroomIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyDetailedInfo,
        onBackPressed: () {
          // Remove last bedroom from list when going back
          context.read<AddPropertyCubit>().bedroomBackPressed();
          Navigator.pop(context);
        },
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              // Page step navigator
              PageStepNavigator(
                currentStep: DetailedInfoStep.bedroom,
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
              Stack(
                children: [
                  220.verticalSpace,
                  Image.asset(
                    ImagePath.bedroomImage2,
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
                            "Bedroom - ${_getBedroomNumber(state)}",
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
                    // Flooring
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.flooring,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).addPropertyFlooring,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildFlooringDropdown(state),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    // Closets
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.closetsNewIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).addPropertyClosets,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildClosetsDropdown(state),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    // Fireplace
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.fireplace,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).addPropertyFireplace,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildFireplaceDropdown(state),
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
                          AppLocalizations.of(context).addPropertyWindows,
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
                    if (state.bedroomInfoState?.hasWindow == HasWindow.yes) ...[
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
                            ).addPropertyWindowCovering,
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
                    // En-suite bath
                    Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.unitBathroomIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).addPropertyEnSuiteBath,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 180.w,
                          height: 40.h,
                          child: _buildEnSuiteBathDropdown(state),
                        ),
                      ],
                    ),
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
                          ).addPropertyIncludedFurniture,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.6,
                          ),
                        ),
                        const Spacer(),
                        if (state
                                    .bedroomInfoState
                                    ?.totalSelectedFurnitureItems !=
                                0 &&
                            state.bedroomInfoState != null) ...[
                          Container(
                            height: 24.h,
                            width: 24.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Center(
                              child: Text(
                                "${state.bedroomInfoState?.totalSelectedFurnitureItems.addPrefixzero}",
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
                                .bedroomIncludedFurnitureClicked();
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
              // Bottom buttons and progress bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    16.verticalSpace,
                    Row(
                      children: [
                        AppCommonButtonContainer(
                          height: 50.h,
                          width: 102.w,
                          text: AppLocalizations.of(context).skip,
                          onPressed: () {
                            context.read<AddPropertyCubit>().bedroomSkipClicked(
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
                                state.bedroomInfoState?.flooringType == null ||
                                state.bedroomInfoState?.closets == null ||
                                state.bedroomInfoState?.fireplaceType == null ||
                                state.bedroomInfoState?.hasWindow == null ||
                                (state.bedroomInfoState?.hasWindow ==
                                        HasWindow.yes &&
                                    state.bedroomInfoState?.windowCovering ==
                                        null) ||
                                state.bedroomInfoState?.hasBathroom == null,
                            text: widget.isEditMode
                                ? AppLocalizations.of(context).save
                                : AppLocalizations.of(context).next,
                            onPressed: () {
                              context
                                  .read<AddPropertyCubit>()
                                  .bedroomSaveClicked(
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

  Widget _buildFlooringDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<FlooringType>(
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
      value: state.bedroomInfoState?.flooringType,
      hint: Text(
        state.bedroomInfoState?.flooringType?.displayName ?? AppLocalizations.of(context).addPropertySelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return FlooringType.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          FlooringType.values
              .map(
                (item) => DropdownMenuItem<FlooringType>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomFlooringType(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildClosetsDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<Closets>(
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
      value: state.bedroomInfoState?.closets,
      hint: Text(
        state.bedroomInfoState?.closets?.displayName ?? AppLocalizations.of(context).addPropertySelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      selectedItemBuilder: (context) {
        return Closets.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          Closets.values
              .map(
                (item) => DropdownMenuItem<Closets>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomClosets(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildFireplaceDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<FireplaceType>(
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
      value: state.bedroomInfoState?.fireplaceType,
      hint: Text(
        state.bedroomInfoState?.fireplaceType?.displayName ?? AppLocalizations.of(context).addPropertySelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return FireplaceType.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          FireplaceType.values
              .map(
                (item) => DropdownMenuItem<FireplaceType>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomFireplaceType(value);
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
      value: state.bedroomInfoState?.hasWindow,
      hint: Text(
        state.bedroomInfoState?.hasWindow?.displayName ?? AppLocalizations.of(context).addPropertySelect,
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
        context.read<AddPropertyCubit>().selectBedroomHasWindow(value);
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
      value: state.bedroomInfoState?.windowCovering,
      hint: Text(
        state.bedroomInfoState?.windowCovering?.displayName ?? AppLocalizations.of(context).addPropertySelect,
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
        context.read<AddPropertyCubit>().selectBedroomWindowCovering(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildEnSuiteBathDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<HasBathroom>(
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
      value: state.bedroomInfoState?.hasBathroom,
      hint: Text(
        state.bedroomInfoState?.hasBathroom?.displayName ?? AppLocalizations.of(context).addPropertySelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return HasBathroom.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          HasBathroom.values
              .map(
                (item) => DropdownMenuItem<HasBathroom>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectBedroomHasBathroom(value);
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
