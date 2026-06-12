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
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class ParkingPage extends StatefulWidget {
  final bool isEditMode;
  const ParkingPage({super.key, this.isEditMode = false});

  @override
  State<ParkingPage> createState() => _ParkingPageState();
}

class _ParkingPageState extends State<ParkingPage> {
  @override
  void initState() {
    super.initState();
    context.read<AddPropertyCubit>().initializeParkingInfo(
      isEditMode: widget.isEditMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyFeaturesTitle,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          final items = state.parkingInfoState?.items ?? [];
          return Column(
            children: [
              // Page step navigator
              PageStepNavigator(
                currentStep: DetailedInfoStep.parkingSpace,
                state: state,
                isEditMode: widget.isEditMode,
              ),
              // Fixed Header Section
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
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
                          ).addPropertyFeaturesHeadingPrefix,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertyFeaturesHeadingHighlight,
                          style: AppTextStyleSU.semiBold24(
                            const Color(0xFF0055FF), // Blue highlight
                            textHeight: 32 / 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Fixed Image Section with Blurred Overlay
              Stack(
                children: [
                  Image.asset(
                    ImagePath.parkingTransportation,
                    height: 200.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    bottom: 0,
                    child: SizedBox(
                      height: 60.h, // Increased to 60 to match Laundry
                      width: 1.sw,
                    ).blurred(
                      colorOpacity:
                          0.8, // Increased opacity for better contrast
                      blur: 15,
                      overlay: Row(
                        children: [
                          16.horizontalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).addPropertyParkingTransportation,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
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
                              (state.parkingInfoState?.totalSelectedItems ?? 0)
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
                    ),
                  ),
                ],
              ),

              // Scrollable Content
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.all(16.w),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 12.w,
                    mainAxisExtent:
                        58.h, // Reduced to match compact old designto match Figma
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return InkWell(
                      onTap: () {
                        context.read<AddPropertyCubit>().parkingItemSelected(
                          index,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          // Figma: selected = #F9FAFB, unselected = white
                          color:
                              item.isSelected
                                  ? const Color(0xFFF9FAFB)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color:
                                item.isSelected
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
                              height: 32.h,
                              width: 32.w,
                              // No color to preserve original asset colors
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: Text(
                                // Figma uses Title Case. Handling \n, spaces, and acronyms.
                                item.name
                                    .split('\n')
                                    .map((line) {
                                      return line
                                          .split(' ')
                                          .map((word) {
                                            if (word.isEmpty) return word;
                                            // Handle Acronyms (EV, HVAC, TV, LED, etc.)
                                            final upper = word.toUpperCase();
                                            if ([
                                              'EV',
                                              'HVAC',
                                              'TV',
                                              'LED',
                                              'USB',
                                            ].contains(upper)) {
                                              return upper;
                                            }
                                            return word[0].toUpperCase() +
                                                word.substring(1).toLowerCase();
                                          })
                                          .join(' ');
                                    })
                                    .join('\n'),
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryColor,
                                  textHeight: 1.25,
                                ),
                              ),
                            ),
                            12.horizontalSpace,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Section (Fixed)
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
                            context.read<AddPropertyCubit>().parkingSkipClicked(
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
                            text: widget.isEditMode
                                ? AppLocalizations.of(context).save
                                : AppLocalizations.of(context).next,
                            isDisabled:
                                (state.parkingInfoState?.totalSelectedItems ??
                                    0) ==
                                0,
                            onPressed: () {
                              context
                                  .read<AddPropertyCubit>()
                                  .parkingSaveClicked(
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
                        percentageCompleted: 80,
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
