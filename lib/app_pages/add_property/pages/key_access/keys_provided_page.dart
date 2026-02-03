import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';
import 'package:rypm_app/app_pages/add_property/pages/included_furniture/included_furniture_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class KeysProvidedPage extends StatefulWidget {
  const KeysProvidedPage({super.key});

  @override
  State<KeysProvidedPage> createState() => _KeysProvidedPageState();
}

class _KeysProvidedPageState extends State<KeysProvidedPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Keys Provided"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      8.verticalSpace,
                      Text(
                        "Keys you will provide",
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryColor,
                          textHeight: 32 / 24,
                        ),
                      ),
                      28.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Selected",
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryColor,
                                textHeight: 16 / 18,
                              ),
                            ),
                            Container(
                              height: 24.h,
                              width: 24.w,
                              decoration: BoxDecoration(
                                color: AppColors.backButtonBorderColor,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child: Text(
                                  (state.keyAccessState?.totalKeysProvided ?? 0)
                                      .addPrefixzero,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.only(top: 16.h),
                          itemBuilder: (context, itemIndex) {
                            final item =
                                state.keyAccessState!.keysProvided![itemIndex]!;
                            return Container(
                              padding: EdgeInsets.all(16.h),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: AppColors.backButtonBorderColor,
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
                                        decoration: BoxDecoration(
                                          color: AppColors.backButtonBGColor,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: SvgIcon(
                                            assetPath: item.image,
                                            height: 30.h,
                                            width: 30.w,
                                          ),
                                        ),
                                      ),
                                      11.horizontalSpace,
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: AppTextStyleSU.medium16(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 40.h,
                                        width: 148.w,
                                        child: Row(
                                          children: [
                                            12.horizontalSpace,
                                            InkWell(
                                              onTap: () {
                                                context
                                                    .read<AddPropertyCubit>()
                                                    .removeKeyLocation(
                                                      itemIndex,
                                                    );
                                              },
                                              child: SvgIcon(
                                                assetPath: ImagePath.minusIcon,
                                                height: 24.h,
                                                width: 24.w,
                                              ),
                                            ),
                                            Spacer(),
                                            Text(
                                              "${item.locations?.length ?? 0}",
                                              style: AppTextStyleSU.regular14(
                                                AppColors.primaryText,
                                                textHeight: 1.6,
                                              ),
                                            ),
                                            Spacer(),
                                            InkWell(
                                              onTap: () {
                                                context
                                                    .read<AddPropertyCubit>()
                                                    .addKeyLocation(itemIndex);
                                              },
                                              child: SvgIcon(
                                                assetPath: ImagePath.plusIcon,
                                                height: 24.h,
                                                width: 24.w,
                                              ),
                                            ),
                                            12.horizontalSpace,
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if ((item.locations?.length ?? 0) > 0) ...[
                                    12.verticalSpace,
                                    ListView.separated(
                                      itemBuilder: (context, index) {
                                        return Row(
                                          children: [
                                            Expanded(
                                              child: Builder(
                                                builder: (context) {
                                                  var border = OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                    borderSide: BorderSide(
                                                      color:
                                                          item.locations?[index] ==
                                                                  null
                                                              ? AppColors
                                                                  .backButtonBorderColor
                                                              : AppColors
                                                                  .lightText,
                                                      width: 1.5,
                                                    ),
                                                  );
                                                  return SizedBox(
                                                    height: 40.h,
                                                    child: DropdownButtonFormField2<
                                                      String
                                                    >(
                                                      isExpanded: true,
                                                      iconStyleData: IconStyleData(
                                                        icon: Container(
                                                          margin:
                                                              EdgeInsets.only(
                                                                right: 16.w,
                                                              ),
                                                          width: 12.w,
                                                          child: SvgIcon(
                                                            assetPath:
                                                                ImagePath
                                                                    .downArrowIcon,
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
                                                        focusedErrorBorder:
                                                            border,
                                                      ),
                                                      hint: Text(
                                                        item
                                                                    .locations?[index]
                                                                    .isEmpty ==
                                                                true
                                                            ? "Select Location"
                                                            : item.locations?[index] ??
                                                                "",
                                                        style:
                                                            AppTextStyleSU.regular14(
                                                              AppColors
                                                                  .lightText,
                                                            ),
                                                      ),
                                                      items:
                                                          (item.availableLocations)
                                                              .map(
                                                                (
                                                                  item,
                                                                ) => DropdownMenuItem<
                                                                  String
                                                                >(
                                                                  value: item,
                                                                  child: Text(
                                                                    item,
                                                                    style: AppTextStyleSU.regular14(
                                                                      AppColors
                                                                          .primaryText,
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                              .toList(),
                                                      onChanged: (value) {
                                                        context
                                                            .read<
                                                              AddPropertyCubit
                                                            >()
                                                            .updateKeyLocation(
                                                              itemIndex,
                                                              index,
                                                              value!,
                                                            );
                                                      },
                                                      dropdownStyleData:
                                                          DropdownStyleData(
                                                            decoration:
                                                                BoxDecoration(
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
                                                                  horizontal:
                                                                      16,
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
                                                    .removeKeyLocationOption(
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
                                            12.horizontalSpace,
                                          ],
                                        );
                                      },
                                      separatorBuilder:
                                          (context, index) => 12.verticalSpace,
                                      itemCount: item.locations?.length ?? 0,
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                          separatorBuilder:
                              (context, index) => 16.verticalSpace,
                          itemCount:
                              state.keyAccessState?.keysProvided?.length ?? 0,
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                AppCommonButtonContainer(
                  text: "Save",
                  isDisabled: state.keyAccessState?.totalKeysProvided == 0,
                  onPressed: () {
                    context.read<AddPropertyCubit>().keysProvidedSaveClicked();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                16.verticalSpace,
                PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 5,
                  percentageCompleted: 50,
                ),
                24.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }
}
