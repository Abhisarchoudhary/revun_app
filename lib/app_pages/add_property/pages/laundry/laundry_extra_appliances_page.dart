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

class LaundryExtraAppliancesPage extends StatefulWidget {
  const LaundryExtraAppliancesPage({super.key});

  @override
  State<LaundryExtraAppliancesPage> createState() =>
      _LaundryExtraAppliancesPageState();
}

class _LaundryExtraAppliancesPageState
    extends State<LaundryExtraAppliancesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyApplianceDetails,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    24.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertySelectPrefix,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 32 / 24,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).addPropertyKitchenAppliance,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment, // #2972F5
                                textHeight: 32 / 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    24.verticalSpace,
                    Container(
                      margin: EdgeInsets.only(bottom: 24.h),
                      height: 200.h,
                      width: double.infinity,
                      child: Image.asset(
                        ImagePath.extraAppliancesImage,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).addPropertyExtraAppliances,
                            style: AppTextStyleSU.bold18(
                              AppColors.primaryColor,
                              textHeight: 24 / 18,
                            ),
                          ),
                          if ((state.laundryInfoState?.totalSelectedItems ??
                                  0) >
                              0)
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
                        ],
                      ),
                    ),
                    12.verticalSpace,
                    ListView.separated(
                      itemBuilder: (context, itemIndex) {
                        final item =
                            state.laundryInfoState!.appliances![itemIndex];
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 16.w),
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 0, 8.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: const Color(0xFFF3F4F6),
                              width: 1.5.w,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    height: 40.h,
                                    width: 40.w,
                                    alignment: Alignment.center,
                                    child: SvgIcon(
                                      assetPath: item.iconPath,
                                      height: 24.h,
                                      width: 24.w,
                                    ),
                                  ),
                                  8.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                  Checkbox(
                                    value: item.isSelected,
                                    activeColor: AppColors.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    side: const BorderSide(
                                      color: Color(0xFFD1D5DB),
                                      width: 1.5,
                                    ),
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .extraApplianceToggled(itemIndex);
                                    },
                                  ),
                                  8.horizontalSpace,
                                ],
                              ),
                              if (item.isSelected == true) ...[
                                12.verticalSpace,
                                Padding(
                                  padding: EdgeInsets.only(right: 16.w),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: BlocBuilder<AddPropertyCubit,
                                            AddPropertyState>(
                                          builder: (context, state) {
                                            var border = OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              borderSide: BorderSide(
                                                color: const Color(0xFFF3F4F6),
                                                width: 1.5,
                                              ),
                                            );
                                            return SizedBox(
                                              height: 48.h,
                                              child: DropdownButtonFormField2<
                                                  String>(
                                                isExpanded: true,
                                                iconStyleData: IconStyleData(
                                                  icon: Container(
                                                    margin: EdgeInsets.only(
                                                        right: 16.w),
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
                                                    vertical: 12,
                                                  ),
                                                  border: border,
                                                  enabledBorder: border,
                                                  focusedBorder: border,
                                                  errorBorder: border,
                                                  focusedErrorBorder: border,
                                                ),
                                                hint: Text(
                                                  item.selectedBrand ??
                                                      AppLocalizations.of(
                                                        context,
                                                      ).addPropertySelect,
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                    AppColors.lightText,
                                                  ),
                                                ),
                                                items: item.availableBrands
                                                    .map(
                                                      (item) =>
                                                          DropdownMenuItem<
                                                              String>(
                                                        value: item,
                                                        child: Text(
                                                          item,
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
                                                      .extraApplianceBrandSelected(
                                                        itemIndex,
                                                        value!,
                                                      );
                                                },
                                                dropdownStyleData:
                                                    DropdownStyleData(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            15),
                                                  ),
                                                ),
                                                menuItemStyleData:
                                                    const MenuItemStyleData(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 16),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      12.horizontalSpace,
                                      Expanded(
                                        child: BlocBuilder<AddPropertyCubit,
                                            AddPropertyState>(
                                          builder: (context, state) {
                                            var border = OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              borderSide: BorderSide(
                                                color: const Color(0xFFF3F4F6),
                                                width: 1.5,
                                              ),
                                            );
                                            return SizedBox(
                                              height: 48.h,
                                              child: DropdownButtonFormField2<
                                                  String>(
                                                isExpanded: true,
                                                iconStyleData: IconStyleData(
                                                  icon: Container(
                                                    margin: EdgeInsets.only(
                                                        right: 16.w),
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
                                                    vertical: 12,
                                                  ),
                                                  border: border,
                                                  enabledBorder: border,
                                                  focusedBorder: border,
                                                  errorBorder: border,
                                                  focusedErrorBorder: border,
                                                ),
                                                hint: Text(
                                                  item.selectedBrand ??
                                                      AppLocalizations.of(
                                                        context,
                                                      ).addPropertySelect,
                                                  style:
                                                      AppTextStyleSU.regular14(
                                                    AppColors.lightText,
                                                  ),
                                                ),
                                                items: item.availableColors
                                                    .map(
                                                      (item) =>
                                                          DropdownMenuItem<
                                                              String>(
                                                        value: item,
                                                        child: Text(
                                                          item,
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
                                                      .extraApplianceColorSelected(
                                                        itemIndex,
                                                        value!,
                                                      );
                                                },
                                                dropdownStyleData:
                                                    DropdownStyleData(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            15),
                                                  ),
                                                ),
                                                menuItemStyleData:
                                                    const MenuItemStyleData(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 16),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => 12.verticalSpace,
                      itemCount:
                          state.laundryInfoState?.appliances!.length ?? 0,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: AppCommonButtonContainer(
                  height: 50.h,
                  text: AppLocalizations.of(context).save,
                  isDisabled:
                      state.laundryInfoState?.totalSelectedItems == 0,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  backgroundColor: AppColors.primaryColor,
                  textColor: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
