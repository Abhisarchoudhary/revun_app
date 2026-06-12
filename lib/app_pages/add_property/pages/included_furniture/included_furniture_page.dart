import 'package:blur/blur.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class IncludedFurniturePage extends StatefulWidget {
  const IncludedFurniturePage({super.key});

  @override
  State<IncludedFurniturePage> createState() => _IncludedFurniturePageState();
}

class _IncludedFurniturePageState extends State<IncludedFurniturePage> {
  @override
  void initState() {
    super.initState();
    context.read<AddPropertyCubit>().initFurnitureState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyIncludedFurniture,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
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
                          ).addPropertySelectFurnishing,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertyFurnishingItems,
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
              // Image with "Items Selected" overlay
              Stack(
                children: [
                  220.verticalSpace,
                  Image.asset(
                    ImagePath.includedFurnitureImage,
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
                                ).addPropertyItemsSelected,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 24 / 18,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                height: 24.h,
                                width: 24.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Center(
                                  child: Text(
                                    (state.furnitureState?.totalSelectedItems ?? 0)
                                        .addPrefixzero,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                              ),
                              40.horizontalSpace,
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // Scrollable items section
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Furniture items with counter and dropdowns (Seating, Table, Lighting)
                    ListView.separated(
                      itemBuilder: (context, itemIndex) {
                        final item = state
                            .furnitureState!
                            .furnitureWithOptions![itemIndex];
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 16.w),
                          padding: EdgeInsets.fromLTRB(
                            16.w,
                            16.w,
                            16.w,
                            item.selectedOptions.isEmpty ? 16.w : 16.w,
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
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  SvgIcon(
                                    assetPath: item.iconPath,
                                    height: 28.h,
                                    width: 28.w,
                                  ),
                                  12.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: AppTextStyleSU.regular15(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                  // Counter controls
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          if (item.selectedOptions.isNotEmpty) {
                                            context
                                                .read<AddPropertyCubit>()
                                                .removeLastOptionFromFurnitureItemWithOption(
                                                  itemIndex,
                                                );
                                          }
                                        },
                                        child: SvgIcon(
                                          assetPath: ImagePath.minusIcon,
                                          height: 28.h,
                                          width: 28.w,
                                          color: item.selectedOptions.isEmpty
                                              ? const Color(0xFF99A1AF)
                                              : AppColors.primaryColor,
                                        ),
                                      ),
                                      12.horizontalSpace,
                                      Text(
                                        "${item.selectedOptions.length}",
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryColor,
                                          textHeight: 22 / 14,
                                        ),
                                      ),
                                      12.horizontalSpace,
                                      InkWell(
                                        onTap: () {
                                          context
                                              .read<AddPropertyCubit>()
                                              .addOptionToFurnitureItemWithOption(
                                                itemIndex,
                                              );
                                        },
                                        child: SvgIcon(
                                          assetPath: ImagePath.plusIcon,
                                          height: 28.h,
                                          width: 28.w,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              // Dropdown options when count > 0
                              if (item.selectedOptions.isNotEmpty) ...[
                                12.verticalSpace,
                                ListView.separated(
                                  itemBuilder: (context, index) {
                                    if (index >= item.selectedOptions.length) {
                                      return const SizedBox();
                                    }
                                    return Row(
                                      children: [
                                        Expanded(
                                          child: Builder(
                                            builder: (context) {
                                              var border = OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                borderSide: const BorderSide(
                                                  color: Color(0xFFF3F4F6),
                                                  width: 1.5,
                                                ),
                                              );
                                              return SizedBox(
                                                height: 40.h,
                                                child: DropdownButtonFormField2<
                                                    String>(
                                                  isExpanded: true,
                                                  iconStyleData: IconStyleData(
                                                    icon: Container(
                                                      margin: EdgeInsets.only(
                                                        right: 16.w,
                                                      ),
                                                      width: 12.w,
                                                      child: SvgIcon(
                                                        assetPath: ImagePath
                                                            .downArrowIcon,
                                                      ),
                                                    ),
                                                  ),
                                                  decoration: InputDecoration(
                                                    contentPadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                          vertical: 10,
                                                        ),
                                                    border: border,
                                                    enabledBorder: border,
                                                    focusedBorder: border,
                                                    errorBorder: border,
                                                    focusedErrorBorder: border,
                                                  ),
                                                  hint: Text(
                                                    item.selectedOptions[index]
                                                            .isEmpty
                                                        ? AppLocalizations.of(
                                                            context,
                                                          ).addPropertySelectOption
                                                        : item.selectedOptions[
                                                            index],
                                                    style: AppTextStyleSU
                                                        .regular14(
                                                      AppColors.lightText,
                                                    ),
                                                  ),
                                                  items: item.options
                                                      .map(
                                                        (option) =>
                                                            DropdownMenuItem<
                                                                String>(
                                                          value: option,
                                                          child: Text(
                                                            option,
                                                            style: AppTextStyleSU
                                                                .regular14(
                                                              AppColors
                                                                  .primaryText,
                                                            ),
                                                          ),
                                                        ),
                                                      )
                                                      .toList(),
                                                  onChanged: (value) {
                                                    context
                                                        .read<AddPropertyCubit>()
                                                        .furnitureItemWithOptionChanged(
                                                          itemIndex,
                                                          index,
                                                          value!,
                                                        );
                                                  },
                                                  dropdownStyleData:
                                                      DropdownStyleData(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        15,
                                                      ),
                                                    ),
                                                  ),
                                                  menuItemStyleData:
                                                      const MenuItemStyleData(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        12.horizontalSpace,
                                        InkWell(
                                          onTap: () {
                                            context
                                                .read<AddPropertyCubit>()
                                                .removeCurrentOptionFromFurnitureItemWithOption(
                                                  itemIndex,
                                                  index,
                                                );
                                          },
                                          child: SizedBox(
                                            height: 24.h,
                                            width: 24.w,
                                            child: Center(
                                              child: SvgIcon(
                                                assetPath: ImagePath.remove,
                                                height: 18.h,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                      12.verticalSpace,
                                  itemCount: item.selectedOptions.length,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => 16.verticalSpace,
                      itemCount:
                          state.furnitureState?.furnitureWithOptions?.length ??
                              0,
                      shrinkWrap: true,
                      padding: EdgeInsets.only(top: 16.h),
                      physics: const NeverScrollableScrollPhysics(),
                    ),
                    16.verticalSpace,
                    GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 58.h, // Reduced to match compact old design
                        crossAxisSpacing: 16.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemBuilder: (context, index) {
                        final item =
                            state.furnitureState!.furnitureItems![index];
                        return InkWell(
                          onTap: () {
                            context
                                .read<AddPropertyCubit>()
                                .furnitureItemSelected(index);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              // Figma: selected = #F9FAFB, unselected = white
                              color: item.isSelected
                                  ? const Color(0xFFF9FAFB)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                // Figma: selected = #001D3D, unselected = #F3F4F6
                                color: item.isSelected
                                    ? AppColors.primaryColor
                                    : const Color(0xFFF3F4F6),
                                // Figma: selected = 2px, unselected = 1.5px
                                width: item.isSelected ? 2 : 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                12.horizontalSpace,
                                SvgIcon(
                                  assetPath: item.iconPath,
                                  height: 28.h,
                                  width: 28.w,
                                ),
                                12.horizontalSpace,
                                Expanded(
                                  child: Text(
                                    item.name.split('\n').map((line) {
                                      return line.split(' ').map((word) {
                                        if (word.isEmpty) return word;
                                        return word[0].toUpperCase() +
                                            word.substring(1).toLowerCase();
                                      }).join(' ');
                                    }).join('\n'),
                                    style: AppTextStyleSU.regular15(
                                      AppColors.primaryColor,
                                      textHeight: 20 / 15,
                                    ),
                                  ),
                                ),
                                12.horizontalSpace,
                              ],
                            ),
                          ),
                        );
                      },
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          state.furnitureState?.furnitureItems?.length ?? 0,
                    ),
                    24.verticalSpace,
                  ],
                ),
              ),
              // Save button
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    16.verticalSpace,
                    AppCommonButtonContainer(
                      height: 50.h,
                      text: AppLocalizations.of(context).save,
                      isDisabled: state.furnitureState?.totalSelectedItems == 0,
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(16.r),
                    ),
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

extension IntStringExtension on int {
  String get addPrefixzero => this < 10 ? '0$this' : '$this';
}
