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

class DetailedInfoPage extends StatefulWidget {
  final bool isEditMode;

  const DetailedInfoPage({super.key, this.isEditMode = false});

  @override
  State<DetailedInfoPage> createState() => _DetailedInfoPageState();
}

class _DetailedInfoPageState extends State<DetailedInfoPage> {
  @override
  void initState() {
    context.read<AddPropertyCubit>().initDetailedInfo(
      isEditMode: widget.isEditMode,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyDetailedInfo,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              // Page step navigator
              PageStepNavigator(
                currentStep: DetailedInfoStep.livingRoom,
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
                    ImagePath.livingroomImage,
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
                            AppLocalizations.of(context).addPropertyLivingRoom,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                              textHeight: 16 / 18,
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
                  padding: EdgeInsets.zero,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 180.w,
                            child: Row(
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
                              ],
                            ),
                          ),
                          Expanded(
                            child: BlocBuilder<
                              AddPropertyCubit,
                              AddPropertyState
                            >(
                              builder: (context, state) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFF3F4F6),
                                    width: 1.5,
                                  ),
                                );
                                return SizedBox(
                                  height: 40.h,
                                  child: DropdownButtonFormField2<FlooringType>(
                                    isExpanded: true,
                                    iconStyleData: IconStyleData(
                                      icon: Container(
                                        margin: EdgeInsets.only(right: 16.w),
                                        width: 12.w,
                                        child: SvgIcon(
                                          assetPath: ImagePath.downArrowIcon,
                                        ),
                                      ),
                                    ),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: border,
                                      errorBorder: border,
                                      focusedErrorBorder: border,
                                    ),
                                    value: state.detailedInfo?.flooringType,
                                    hint: Text(
                                      state
                                              .detailedInfo
                                              ?.flooringType
                                              ?.displayName ??
                                          AppLocalizations.of(
                                            context,
                                          ).addPropertySelect,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.lightText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    selectedItemBuilder: (context) {
                                      return FlooringType.values.map((item) {
                                        return Text(
                                          item.displayName,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        );
                                      }).toList();
                                    },
                                    items:
                                        FlooringType.values
                                            .map(
                                              (item) => DropdownMenuItem<
                                                FlooringType
                                              >(
                                                value: item,
                                                child: Text(
                                                  item.displayName,
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                    validator: (value) {
                                      if (value == null) {
                                        return AppLocalizations.of(
                                          context,
                                        ).addPropertyPleaseSelectFlooringType;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .selectFlooringType(value);
                                    },
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    menuItemStyleData: const MenuItemStyleData(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    18.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 180.w,
                            child: Row(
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
                              ],
                            ),
                          ),
                          Expanded(
                            child: BlocBuilder<
                              AddPropertyCubit,
                              AddPropertyState
                            >(
                              builder: (context, state) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFF3F4F6),
                                    width: 1.5,
                                  ),
                                );
                                return SizedBox(
                                  height: 40.h,
                                  child: DropdownButtonFormField2<
                                    FireplaceType
                                  >(
                                    isExpanded: true,
                                    iconStyleData: IconStyleData(
                                      icon: Container(
                                        margin: EdgeInsets.only(right: 16.w),
                                        width: 12.w,
                                        child: SvgIcon(
                                          assetPath: ImagePath.downArrowIcon,
                                        ),
                                      ),
                                    ),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: border,
                                      errorBorder: border,
                                      focusedErrorBorder: border,
                                    ),
                                    value: state.detailedInfo?.fireplaceType,
                                    hint: Text(
                                      state
                                              .detailedInfo
                                              ?.fireplaceType
                                              ?.displayName ??
                                          AppLocalizations.of(
                                            context,
                                          ).addPropertySelect,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.lightText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    selectedItemBuilder: (context) {
                                      return FireplaceType.values.map((item) {
                                        return Text(
                                          item.displayName,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        );
                                      }).toList();
                                    },
                                    items:
                                        FireplaceType.values
                                            .map(
                                              (item) => DropdownMenuItem<
                                                FireplaceType
                                              >(
                                                value: item,
                                                child: Text(
                                                  item.displayName,
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                    validator: (value) {
                                      if (value == null) {
                                        return AppLocalizations.of(
                                          context,
                                        ).addPropertyPleaseSelectFlooringType;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .selectFireplaceType(value);
                                    },
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    menuItemStyleData: const MenuItemStyleData(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    18.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 180.w,
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.balconyIcon,
                                  height: 24.h,
                                  width: 24.w,
                                ),
                                12.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).addPropertyBalcony,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryColor,
                                    textHeight: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: BlocBuilder<
                              AddPropertyCubit,
                              AddPropertyState
                            >(
                              builder: (context, state) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFF3F4F6),
                                    width: 1.5,
                                  ),
                                );
                                return SizedBox(
                                  height: 40.h,
                                  child: DropdownButtonFormField2<BalconyType>(
                                    isExpanded: true,
                                    iconStyleData: IconStyleData(
                                      icon: Container(
                                        margin: EdgeInsets.only(right: 16.w),
                                        width: 12.w,
                                        child: SvgIcon(
                                          assetPath: ImagePath.downArrowIcon,
                                        ),
                                      ),
                                    ),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: border,
                                      errorBorder: border,
                                      focusedErrorBorder: border,
                                    ),
                                    value: state.detailedInfo?.balconyType,
                                    hint: Text(
                                      state
                                              .detailedInfo
                                              ?.balconyType
                                              ?.displayName ??
                                          AppLocalizations.of(
                                            context,
                                          ).addPropertySelect,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.lightText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    selectedItemBuilder: (context) {
                                      return BalconyType.values.map((item) {
                                        return Text(
                                          item.displayName,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        );
                                      }).toList();
                                    },
                                    items:
                                        BalconyType.values
                                            .map(
                                              (item) => DropdownMenuItem<
                                                BalconyType
                                              >(
                                                value: item,
                                                child: Text(
                                                  item.displayName,
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                    validator: (value) {
                                      if (value == null) {
                                        return AppLocalizations.of(
                                          context,
                                        ).addPropertyPleaseSelectFlooringType;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .selectBalconyType(value);
                                    },
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    menuItemStyleData: const MenuItemStyleData(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    18.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 180.w,
                            child: Row(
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
                              ],
                            ),
                          ),
                          Expanded(
                            child: BlocBuilder<
                              AddPropertyCubit,
                              AddPropertyState
                            >(
                              builder: (context, state) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFF3F4F6),
                                    width: 1.5,
                                  ),
                                );
                                return SizedBox(
                                  height: 40.h,
                                  child: DropdownButtonFormField2<HasWindow>(
                                    isExpanded: true,
                                    iconStyleData: IconStyleData(
                                      icon: Container(
                                        margin: EdgeInsets.only(right: 16.w),
                                        width: 12.w,
                                        child: SvgIcon(
                                          assetPath: ImagePath.downArrowIcon,
                                        ),
                                      ),
                                    ),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: border,
                                      errorBorder: border,
                                      focusedErrorBorder: border,
                                    ),
                                    value: state.detailedInfo?.hasWindow,
                                    hint: Text(
                                      state
                                              .detailedInfo
                                              ?.hasWindow
                                              ?.displayName ??
                                          AppLocalizations.of(
                                            context,
                                          ).addPropertySelect,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.lightText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    selectedItemBuilder: (context) {
                                      return HasWindow.values.map((item) {
                                        return Text(
                                          item.displayName,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        );
                                      }).toList();
                                    },
                                    items:
                                        HasWindow.values
                                            .map(
                                              (
                                                item,
                                              ) => DropdownMenuItem<HasWindow>(
                                                value: item,
                                                child: Text(
                                                  item.displayName,
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                        AppColors.primaryText,
                                                      ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                    validator: (value) {
                                      if (value == null) {
                                        return AppLocalizations.of(
                                          context,
                                        ).addPropertyPleaseSelectFlooringType;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .selectHasWindow(value);
                                    },
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    menuItemStyleData: const MenuItemStyleData(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    18.verticalSpace,
                    if (state.detailedInfo?.hasWindow == HasWindow.yes) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 180.w,
                              child: Row(
                                children: [
                                  SvgIcon(
                                    assetPath: ImagePath.windowCovering,
                                    height: 24.h,
                                    width: 24.w,
                                  ),
                                  12.horizontalSpace,
                                  Text(
                                    AppLocalizations.of(context).addPropertyWindowCovering,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.primaryColor,
                                      textHeight: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: BlocBuilder<
                                AddPropertyCubit,
                                AddPropertyState
                              >(
                                builder: (context, state) {
                                  var border = OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFF3F4F6),
                                      width: 1.5,
                                    ),
                                  );
                                  return SizedBox(
                                    height: 40.h,
                                    child: DropdownButtonFormField2<
                                      WindowCovering
                                    >(
                                      isExpanded: true,
                                      iconStyleData: IconStyleData(
                                        icon: Container(
                                          margin: EdgeInsets.only(right: 16.w),
                                          width: 12.w,
                                          child: SvgIcon(
                                            assetPath: ImagePath.downArrowIcon,
                                          ),
                                        ),
                                      ),
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                        border: border,
                                        enabledBorder: border,
                                        focusedBorder: border,
                                        errorBorder: border,
                                        focusedErrorBorder: border,
                                      ),
                                      value: state.detailedInfo?.windowCovering,
                                      hint: Text(
                                        state
                                                .detailedInfo
                                                ?.windowCovering
                                                ?.displayName ??
                                            AppLocalizations.of(
                                              context,
                                            ).addPropertySelect,
                                        style: AppTextStyleSU.regular14(
                                          AppColors.lightText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      selectedItemBuilder: (context) {
                                        return WindowCovering.values.map((
                                          item,
                                        ) {
                                          return Text(
                                            item.displayName,
                                            style: AppTextStyleSU.regular14(
                                              AppColors.primaryText,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          );
                                        }).toList();
                                      },
                                      items:
                                          WindowCovering.values
                                              .map(
                                                (item) => DropdownMenuItem<
                                                  WindowCovering
                                                >(
                                                  value: item,
                                                  child: Text(
                                                    item.displayName,
                                                    style:
                                                        AppTextStyleSU.regular14(
                                                          AppColors.primaryText,
                                                        ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                      validator: (value) {
                                        if (value == null) {
                                          return AppLocalizations.of(
                                            context,
                                          ).addPropertyPleaseSelectFlooringType;
                                        }
                                        return null;
                                      },
                                      onChanged: (value) {
                                        context
                                            .read<AddPropertyCubit>()
                                            .selectWindowCovering(value);
                                      },
                                      dropdownStyleData: DropdownStyleData(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                      ),
                                      menuItemStyleData:
                                          const MenuItemStyleData(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      16.verticalSpace,
                    ],
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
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
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (state.furnitureState?.totalSelectedItems !=
                                        0 &&
                                    state.furnitureState != null) ...[
                                  Container(
                                    height: 24.h,
                                    width: 24.w,
                                    decoration: BoxDecoration(
                                      color: AppColors.backButtonBorderColor,
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "${state.furnitureState?.totalSelectedItems.addPrefixzero}",
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  16.horizontalSpace,
                                ],
                                InkWell(
                                  onTap: () {
                                    context
                                        .read<AddPropertyCubit>()
                                        .includedFurnitureClicked();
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
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
                            context
                                .read<AddPropertyCubit>()
                                .detailedInfoSkipClicked(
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
                                state.detailedInfo?.flooringType == null ||
                                state.detailedInfo?.fireplaceType == null ||
                                state.detailedInfo?.balconyType == null ||
                                state.detailedInfo?.hasWindow == null,
                            text:
                                widget.isEditMode
                                    ? AppLocalizations.of(context).save
                                    : AppLocalizations.of(context).next,
                            onPressed: () {
                              context
                                  .read<AddPropertyCubit>()
                                  .detailedInfoSaveClicked(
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
}
