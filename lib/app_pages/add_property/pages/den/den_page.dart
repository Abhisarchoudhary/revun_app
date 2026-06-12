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
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class DenPage extends StatefulWidget {
  final bool isEditMode;
  const DenPage({super.key, this.isEditMode = false});

  @override
  State<DenPage> createState() => _DenPageState();
}

class _DenPageState extends State<DenPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    context.read<AddPropertyCubit>().initDenInfo(isEditMode: widget.isEditMode);
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyDetailedInfo,
        onBackPressed: () {
          // Update state when going back from den to the last bedroom
          context.read<AddPropertyCubit>().denBackPressed();
          Navigator.pop(context);
        },
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              // Page step navigator
              PageStepNavigator(
                currentStep: DetailedInfoStep.den,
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
                          text: AppLocalizations.of(context).addPropertyTellUsMoreIn,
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
                    ImagePath.denFurnitureImage,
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
                            AppLocalizations.of(context).addPropertyDen,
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
                child: RawScrollbar(
                  controller: _scrollController,
                  thumbColor: AppColors.primaryColor,
                  radius: Radius.circular(8.r),
                  thickness: 4.w,
                  child: ListView(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    children: [
                      16.verticalSpace,
                      // Den as bedroom
                      Row(
                        children: [
                          SvgIcon(
                            assetPath: ImagePath.denIcon,
                            height: 24.h,
                            width: 24.w,
                          ),
                          12.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).addPropertyDenAsBedroom,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                              textHeight: 1.6,
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 180.w,
                            height: 40.h,
                            child: _buildDenAsBedroomDropdown(state),
                          ),
                        ],
                      ),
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
                            AppLocalizations.of(context).addPropertyIncludedFurniture,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                              textHeight: 1.6,
                            ),
                          ),
                          const Spacer(),
                          if (state.denInfoState?.totalSelectedFurnitureItems !=
                                  0 &&
                              state.denInfoState != null) ...[
                            Container(
                              height: 24.h,
                              width: 24.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child: Text(
                                  "${state.denInfoState?.totalSelectedFurnitureItems.addPrefixzero}",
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
                                  .denIncludedFurnitureClicked();
                            },
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                16.w,
                                12.h,
                                8.w,
                                12.h,
                              ),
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
              ),
              // Bottom section with buttons and progress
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
                            context.read<AddPropertyCubit>().denSkipClicked(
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
                                state.denInfoState?.flooringType == null ||
                                state.denInfoState?.fireplaceType == null ||
                                state.denInfoState?.closets == null ||
                                state.denInfoState?.denAsBedroom == null ||
                                state.denInfoState?.hasWindow == null,
                            text: AppLocalizations.of(context).save,
                            onPressed: () {
                              context.read<AddPropertyCubit>().denSaveClicked(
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

  Widget _buildDenAsBedroomDropdown(AddPropertyState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
    );
    return DropdownButtonFormField2<DenAsBedroom>(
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
      value: state.denInfoState?.denAsBedroom,
      hint: Text(
        state.denInfoState?.denAsBedroom?.displayName ??
            AppLocalizations.of(context).addPropertySelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selectedItemBuilder: (context) {
        return DenAsBedroom.values.map((item) {
          return Text(
            item.displayName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          );
        }).toList();
      },
      items:
          DenAsBedroom.values
              .map(
                (item) => DropdownMenuItem<DenAsBedroom>(
                  value: item,
                  child: Text(
                    item.displayName,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        context.read<AddPropertyCubit>().selectDenDenAsBedroom(value);
      },
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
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
      value: state.denInfoState?.flooringType,
      hint: Text(
        state.denInfoState?.flooringType?.displayName ??
            AppLocalizations.of(context).addPropertySelect,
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
        context.read<AddPropertyCubit>().selectDenFlooringType(value);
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
      value: state.denInfoState?.closets,
      hint: Text(
        state.denInfoState?.closets?.displayName ??
            AppLocalizations.of(context).addPropertySelect,
        style: AppTextStyleSU.regular14(AppColors.lightText),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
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
        context.read<AddPropertyCubit>().selectDenClosets(value);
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
      value: state.denInfoState?.fireplaceType,
      hint: Text(
        state.denInfoState?.fireplaceType?.displayName ??
            AppLocalizations.of(context).addPropertySelect,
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
        context.read<AddPropertyCubit>().selectDenFireplaceType(value);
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
      value: state.denInfoState?.hasWindow,
      hint: Text(
        state.denInfoState?.hasWindow?.displayName ??
            AppLocalizations.of(context).addPropertySelect,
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
        context.read<AddPropertyCubit>().selectDenHasWindow(value);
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
