import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class SelectYourTourSettingPage extends StatefulWidget {
  const SelectYourTourSettingPage({super.key});

  @override
  State<SelectYourTourSettingPage> createState() =>
      _SelectYourTourSettingPageState();
}

class _SelectYourTourSettingPageState extends State<SelectYourTourSettingPage> {
  @override
  void initState() {
    context.read<AddPropertyCubit>().initSelectYourTourSetting();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Listing Info"),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                8.verticalSpace,
                Text(
                  "Select your Tour option",
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                    textHeight: 32 / 24,
                  ),
                ),
                24.verticalSpace,
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    context
                        .read<AddPropertyCubit>()
                        .selectTourSettingPropertyAssessmentType(
                          PropertyAssessmentType.hireAPro,
                        );
                  },
                  child: Container(
                    height: 368.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.textWhiteColor,
                      border: Border.all(
                        color:
                            state.tourSettingState?.propertyAssessmentType ==
                                    PropertyAssessmentType.hireAPro
                                ? AppColors.primaryColor
                                : Colors.transparent,
                        width: 1.5.w,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 368.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            image: DecorationImage(
                              opacity:
                                  state
                                              .tourSettingState
                                              ?.propertyAssessmentType ==
                                          PropertyAssessmentType.hireAPro
                                      ? 1
                                      : 0.5,
                              image: AssetImage(ImagePath.hireAPro1),
                              fit: BoxFit.cover,
                              colorFilter:
                                  state
                                              .tourSettingState
                                              ?.propertyAssessmentType ==
                                          PropertyAssessmentType.hireAPro
                                      ? null
                                      : ColorFilter.mode(
                                        const Color(0xFF99A1AF),
                                        BlendMode.color,
                                      ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    height: 20.h,
                                    width: 20.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                    ),
                                  ).blurred(
                                    blurColor: AppColors.primaryText,
                                    colorOpacity: 0.24,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  Container(
                                    height: 17.5.h,
                                    width: 17.5.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.textWhiteColor,
                                        width: 1.5.w,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 10.h,
                                    width: 10.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          state
                                                      .tourSettingState
                                                      ?.propertyAssessmentType ==
                                                  PropertyAssessmentType
                                                      .hireAPro
                                              ? AppColors.primaryColor
                                              : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 112.h,
                              width: double.infinity,
                            ).blurred(
                              blurColor: AppColors.primaryText,
                              colorOpacity: 0.32,
                              borderRadius: BorderRadius.circular(13),
                              overlay: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 10.h,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          children: [
                                            Text(
                                              "Hire A Pro",
                                              style: AppTextStyleSU.semiBold18(
                                                AppColors.textWhiteColor,
                                                textHeight: 1.2,
                                              ),
                                            ),
                                            2.verticalSpace,
                                            Text(
                                              "Recommended",
                                              style: AppTextStyleSU.semiBold12(
                                                AppColors.warningColor,
                                                textHeight: 1.2,
                                              ).copyWith(
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          "1 Month's rent",
                                          style: AppTextStyleSU.semiBold16(
                                            AppColors.textWhiteColor,
                                            textHeight: 22 / 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    16.verticalSpace,
                                    Row(
                                      children: [
                                        Row(
                                          children: [
                                            SvgIcon(
                                              assetPath: ImagePath.camera,
                                              height: 24.h,
                                              width: 24.w,
                                            ),
                                            12.horizontalSpace,
                                            Text(
                                              "Photos, Virtual\ntours & CMA",
                                              style: AppTextStyleSU.regular14(
                                                AppColors.textWhiteColor,
                                                textHeight: 16 / 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Spacer(),
                                        Row(
                                          children: [
                                            SvgIcon(
                                              assetPath: ImagePath.payOnce,
                                              height: 24.h,
                                              width: 24.w,
                                            ),
                                            12.horizontalSpace,
                                            RichText(
                                              text: TextSpan(
                                                text: "PAY ONLY ",
                                                style:
                                                    AppTextStyleSU.semiBold14(
                                                      AppColors.textWhiteColor,
                                                      textHeight: 16 / 14,
                                                    ),
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        "once\na tenant moves in",
                                                    style:
                                                        AppTextStyleSU.semiBold14(
                                                          AppColors
                                                              .textWhiteColor,
                                                          textHeight: 16 / 14,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                24.verticalSpace,
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    context
                        .read<AddPropertyCubit>()
                        .selectTourSettingPropertyAssessmentType(
                          PropertyAssessmentType.doItYourSelf,
                        );
                  },
                  child: Container(
                    height: 160.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.textWhiteColor,
                      border: Border.all(
                        color:
                            state.tourSettingState?.propertyAssessmentType ==
                                    PropertyAssessmentType.doItYourSelf
                                ? AppColors.primaryColor
                                : Colors.transparent,
                        width: 1.5.w,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 160.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            image: DecorationImage(
                              opacity:
                                  state
                                              .tourSettingState
                                              ?.propertyAssessmentType ==
                                          PropertyAssessmentType.doItYourSelf
                                      ? 1
                                      : 0.5,
                              image: AssetImage(ImagePath.doItYourself1),
                              fit: BoxFit.cover,
                              colorFilter:
                                  state
                                              .tourSettingState
                                              ?.propertyAssessmentType ==
                                          PropertyAssessmentType.doItYourSelf
                                      ? null
                                      : ColorFilter.mode(
                                        const Color(0xFF99A1AF),
                                        BlendMode.color,
                                      ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    height: 20.h,
                                    width: 20.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                    ),
                                  ).blurred(
                                    blurColor: AppColors.primaryText,
                                    colorOpacity: 0.24,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  Container(
                                    height: 17.5.h,
                                    width: 17.5.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.textWhiteColor,
                                        width: 1.5.w,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 10.h,
                                    width: 10.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          state
                                                      .tourSettingState
                                                      ?.propertyAssessmentType ==
                                                  PropertyAssessmentType
                                                      .doItYourSelf
                                              ? AppColors.primaryColor
                                              : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                SizedBox(height: 50, width: 144.w).blurred(
                                  blurColor: AppColors.primaryText,
                                  colorOpacity: 0.32,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(12.r),
                                    bottomRight: Radius.circular(16.r),
                                  ),
                                  overlay: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      12,
                                      12,
                                      16,
                                      16,
                                    ),
                                    child: Text(
                                      "Do it yourself",
                                      style: AppTextStyleSU.semiBold18(
                                        AppColors.textWhiteColor,
                                        textHeight: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Spacer(),
                BlocBuilder<AddPropertyCubit, AddPropertyState>(
                  builder: (context, state) {
                    bool isDisabled() {
                      return state.tourSettingState?.propertyAssessmentType ==
                          null;
                    }

                    return AppCommonButtonContainer(
                      text: "Save",
                      isDisabled: isDisabled(),
                      onPressed: () {
                        if (!isDisabled()) {
                          context
                              .read<AddPropertyCubit>()
                              .onTapSaveTourSetting();
                        }
                      },
                      borderRadius: BorderRadius.circular(16.r),
                    );
                  },
                ),
                16.verticalSpace,
                PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 4,
                  percentageCompleted: 100,
                ),
                24.verticalSpace,
              ],
            ),
          );
        },
      ),
    );
  }
}
