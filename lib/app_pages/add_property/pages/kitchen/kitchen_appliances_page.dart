import 'package:blur/blur.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/included_furniture/included_furniture_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class KitchenAppliancesPage extends StatefulWidget {
  const KitchenAppliancesPage({super.key});

  @override
  State<KitchenAppliancesPage> createState() => _KitchenAppliancesPageState();
}

class _KitchenAppliancesPageState extends State<KitchenAppliancesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyApplianceDetails,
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
                          ).addPropertySelectKitchen,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).addPropertyAppliance,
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
                    ImagePath.kitchenApplianceImage,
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
                                ).addPropertyKitchenAppliances,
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
                                    (state.kitchenInfoState?.totalSelectedItems ??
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
              // Scrollable appliances list
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.only(top: 16.w, bottom: 16.w),
                  itemBuilder: (context, itemIndex) {
                    final item =
                        state.kitchenInfoState!.appliances[itemIndex];
                    return Container(
                      margin: EdgeInsets.symmetric(horizontal: 16.w),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                              10.horizontalSpace,
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 20.w,
                                height: 20.h,
                                child: Checkbox(
                                  value: item.isSelected,
                                  onChanged: (value) {
                                    context
                                        .read<AddPropertyCubit>()
                                        .kitchenApplianceToggled(itemIndex);
                                  },
                                  checkColor: AppColors.textWhiteColor,
                                  activeColor: AppColors.primaryColor,
                                  side: BorderSide(
                                    color: AppColors.primaryColor,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Brand and Color dropdowns when selected
                          if (item.isSelected == true) ...[
                            12.verticalSpace,
                            Row(
                              children: [
                                Expanded(
                                  child: _buildBrandDropdown(item, itemIndex),
                                ),
                                12.horizontalSpace,
                                Expanded(
                                  child: _buildColorDropdown(item, itemIndex),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => 16.verticalSpace,
                  itemCount: state.kitchenInfoState?.appliances.length ?? 0,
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
                          state.kitchenInfoState?.totalSelectedItems == 0,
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

  Widget _buildBrandDropdown(dynamic item, int itemIndex) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(
        color: Color(0xFFF3F4F6),
        width: 1,
      ),
    );
    return SizedBox(
      height: 40.h,
      child: DropdownButtonFormField2<String>(
        isExpanded: true,
        iconStyleData: IconStyleData(
          icon: Container(
            margin: EdgeInsets.only(right: 8.w),
            width: 12.w,
            child: SvgIcon(
              assetPath: ImagePath.downArrowIcon,
            ),
          ),
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.only(left: 16.w, top: 8, bottom: 8),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
        hint: Text(
          item.selectedBrand ?? AppLocalizations.of(context).addPropertyBrand,
          style: AppTextStyleSU.regular14(
            const Color(0xFF99A1AF),
          ),
        ),
        items: item.availableBrands
            .map<DropdownMenuItem<String>>(
              (brand) => DropdownMenuItem<String>(
                value: brand,
                child: Text(
                  brand,
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                ),
              ),
            )
            .toList(),
        onChanged: (value) {
          context
              .read<AddPropertyCubit>()
              .kitchenApplianceBrandSelected(itemIndex, value!);
        },
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildColorDropdown(dynamic item, int itemIndex) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(
        color: Color(0xFFF3F4F6),
        width: 1,
      ),
    );
    return SizedBox(
      height: 40.h,
      child: DropdownButtonFormField2<String>(
        isExpanded: true,
        iconStyleData: IconStyleData(
          icon: Container(
            margin: EdgeInsets.only(right: 8.w),
            width: 12.w,
            child: SvgIcon(
              assetPath: ImagePath.downArrowIcon,
            ),
          ),
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.only(left: 16.w, top: 8, bottom: 8),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
        hint: Text(
          item.selectedColor ?? AppLocalizations.of(context).addPropertyColor,
          style: AppTextStyleSU.regular14(
            const Color(0xFF99A1AF),
          ),
        ),
        items: item.availableColors
            .map<DropdownMenuItem<String>>(
              (color) => DropdownMenuItem<String>(
                value: color,
                child: Text(
                  color,
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                ),
              ),
            )
            .toList(),
        onChanged: (value) {
          context
              .read<AddPropertyCubit>()
              .kitchenApplianceColorSelected(itemIndex, value!);
        },
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }
}
