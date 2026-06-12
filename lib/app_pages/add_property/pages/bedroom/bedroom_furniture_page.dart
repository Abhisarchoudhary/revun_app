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
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class BedroomFurniturePage extends StatefulWidget {
  const BedroomFurniturePage({super.key});

  @override
  State<BedroomFurniturePage> createState() => _BedroomFurniturePageState();
}

class _BedroomFurniturePageState extends State<BedroomFurniturePage> {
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
                          ).addPropertySelectFurnishing,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).addPropertyItems,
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
                    ImagePath.bedroomFurnitureImage,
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
                                    (state.bedroomInfoState
                                                ?.totalSelectedFurnitureItems ??
                                            0)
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
              // Scrollable options section
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Furniture items with options (counter type)
                    ListView.separated(
                      itemBuilder: (context, itemIndex) {
                        final item = state
                            .bedroomInfoState!
                            .furnitureWithOptionsList![itemIndex];
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 16.w),
                          padding: EdgeInsets.all(16.w),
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
                                  // Counter controls (always visible)
                                  InkWell(
                                    onTap: () {
                                      context
                                          .read<AddPropertyCubit>()
                                          .removeLastOptionFromBedroomFurnitureItemWithOption(
                                            itemIndex,
                                          );
                                    },
                                    child: SvgIcon(
                                      assetPath: ImagePath.minusIcon,
                                      height: 28.h,
                                      width: 28.w,
                                      color: item.selectedOptions.isEmpty
                                          ? const Color(0xFF99A1AF)
                                          : null,
                                    ),
                                  ),
                                  12.horizontalSpace,
                                  Text(
                                    "${item.selectedOptions.length}",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryColor,
                                      textHeight: 1.6,
                                    ),
                                  ),
                                  12.horizontalSpace,
                                  InkWell(
                                    onTap: () {
                                      context
                                          .read<AddPropertyCubit>()
                                          .addOptionToBedroomFurnitureItemWithOption(
                                            itemIndex,
                                          );
                                    },
                                    child: SvgIcon(
                                      assetPath: ImagePath.plusIcon,
                                      height: 28.h,
                                      width: 28.w,
                                    ),
                                  ),
                                ],
                              ),
                              // Show dropdowns when count > 0
                              if (item.selectedOptions.isNotEmpty) ...[
                                12.verticalSpace,
                                ListView.separated(
                                  itemBuilder: (context, index) {
                                    return Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 40.h,
                                            child:
                                                DropdownButtonFormField2<String>(
                                              isExpanded: true,
                                              iconStyleData: IconStyleData(
                                                icon: Container(
                                                  margin: EdgeInsets.only(
                                                      right: 16.w),
                                                  width: 12.w,
                                                  child: SvgIcon(
                                                    assetPath:
                                                        ImagePath.downArrowIcon,
                                                  ),
                                                ),
                                              ),
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFFF3F4F6),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                enabledBorder: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFFF3F4F6),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFFF3F4F6),
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                              hint: Text(
                                                item.selectedOptions[index]
                                                        .isEmpty
                                                    ? AppLocalizations.of(
                                                        context,
                                                      ).addPropertySelectOption
                                                    : item
                                                        .selectedOptions[index],
                                                style: AppTextStyleSU.regular14(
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
                                                          AppColors.primaryText,
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                              onChanged: (value) {
                                                context
                                                    .read<AddPropertyCubit>()
                                                    .bedroomFurnitureItemWithOptionChanged(
                                                      itemIndex,
                                                      index,
                                                      value!,
                                                    );
                                              },
                                              dropdownStyleData:
                                                  DropdownStyleData(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(15),
                                                ),
                                              ),
                                              menuItemStyleData:
                                                  const MenuItemStyleData(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 16),
                                              ),
                                            ),
                                          ),
                                        ),
                                        12.horizontalSpace,
                                        InkWell(
                                          onTap: () {
                                            context
                                                .read<AddPropertyCubit>()
                                                .removeCurrentOptionFromBedroomFurnitureItemWithOption(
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
                          state.bedroomInfoState?.furnitureWithOptionsList
                                  ?.length ??
                              0,
                      shrinkWrap: true,
                      padding: EdgeInsets.only(top: 16.w),
                      physics: const NeverScrollableScrollPhysics(),
                    ),
                    // Nightstand item (counter type)
                    if (state.bedroomInfoState?.nightstand != null) ...[
                      16.verticalSpace,
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 16.w),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: const Color(0xFFF3F4F6),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            SvgIcon(
                              assetPath:
                                  state.bedroomInfoState!.nightstand!.iconPath,
                              height: 28.h,
                              width: 28.w,
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: Text(
                                state.bedroomInfoState!.nightstand!.name,
                                style: AppTextStyleSU.regular15(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                            // Counter controls
                            InkWell(
                              onTap: () {
                                context
                                    .read<AddPropertyCubit>()
                                    .removeLastNightstand();
                              },
                              child: SvgIcon(
                                assetPath: ImagePath.minusIcon,
                                height: 28.h,
                                width: 28.w,
                                color: state.bedroomInfoState!.nightstand!
                                            .count ==
                                        0
                                    ? const Color(0xFF99A1AF)
                                    : null,
                              ),
                            ),
                            12.horizontalSpace,
                            Text(
                              "${state.bedroomInfoState!.nightstand!.count}",
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryColor,
                                textHeight: 1.6,
                              ),
                            ),
                            12.horizontalSpace,
                            InkWell(
                              onTap: () {
                                context.read<AddPropertyCubit>().addNightstand();
                              },
                              child: SvgIcon(
                                assetPath: ImagePath.plusIcon,
                                height: 28.h,
                                width: 28.w,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    GridView.builder(
                      padding: EdgeInsets.all(16.w),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 58.h, // Reduced to match compact old design
                        crossAxisSpacing: 16.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemBuilder: (context, index) {
                        final item =
                            state.bedroomInfoState!.furnitureList![index];
                        return InkWell(
                          onTap: () {
                            context
                                .read<AddPropertyCubit>()
                                .bedroomFurnitureItemSelected(index);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              // Figma: selected = #F9FAFB, unselected = white
                              color: item.isSelected
                                  ? const Color(0xFFF9FAFB)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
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
                          state.bedroomInfoState?.furnitureList?.length ?? 0,
                    ),
                  ],
                ),
              ),
              // Save button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    16.verticalSpace,
                    AppCommonButtonContainer(
                      height: 50.h,
                      text: AppLocalizations.of(context).save,
                      isDisabled:
                          state.bedroomInfoState?.totalSelectedFurnitureItems ==
                              0,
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
