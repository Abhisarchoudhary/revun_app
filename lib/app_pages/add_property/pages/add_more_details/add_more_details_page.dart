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

class AddMoreDetailsPage extends StatefulWidget {
  const AddMoreDetailsPage({super.key});

  @override
  State<AddMoreDetailsPage> createState() => _AddMoreDetailsPageState();
}

class _AddMoreDetailsPageState extends State<AddMoreDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Add More Details"),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                8.verticalSpace,
                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.semiBold24(
                      AppColors.primaryColor,
                      textHeight: 32 / 24,
                    ),
                    children: [
                      const TextSpan(text: "Add more details of your "),
                      TextSpan(
                        text: "unit",
                        style: AppTextStyleSU.semiBold24(
                          const Color(0xFF2972F5),
                          textHeight: 32 / 24,
                        ),
                      ),
                    ],
                  ),
                ),
                40.verticalSpace,
                InkWell(
                  onTap: () {
                    context.read<AddPropertyCubit>().updateAddMoreDetails(
                      AddMoreDetails.fillNow,
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            state.addMoreDetails == AddMoreDetails.fillNow
                                ? AppColors.primaryColor
                                : const Color(0xFFF3F4F6),
                        width: 1.5.w,
                      ),
                      color:
                          state.addMoreDetails == AddMoreDetails.fillNow
                              ? const Color(0xFFF9FAFB)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 17.5,
                          width: 17.5,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.lightText,
                              width: 1.5.w,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              height: 10.h,
                              width: 10.w,
                              decoration: BoxDecoration(
                                color:
                                    state.addMoreDetails ==
                                            AddMoreDetails.fillNow
                                        ? AppColors.primaryColor
                                        : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Fill in details now",
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryText,
                                  textHeight: 1.2,
                                ),
                              ),
                              14.verticalSpace,
                              Row(
                                children: [
                                  SvgIcon(
                                    assetPath: ImagePath.unitBedIcon,
                                    height: 32.h,
                                    width: 32.w,
                                    color: AppColors.primaryColor,
                                  ),
                                  12.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      "Add room-by-room info (bedrooms, living room, bathrooms, etc.)",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.primaryText,
                                        textHeight: 20 / 14,
                                      ),
                                    ),
                                  ),
                                  30.horizontalSpace,
                                ],
                              ),
                              24.verticalSpace,
                              Row(
                                children: [
                                  SvgIcon(
                                    assetPath:
                                        ImagePath.unitPropertyConditionIcon,
                                    height: 32.h,
                                    width: 32.w,
                                    color: AppColors.primaryColor,
                                  ),
                                  12.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      "Add property features like parking, outdoor amenities, and more",
                                      style: AppTextStyleSU.regular14(
                                        AppColors.primaryText,
                                        textHeight: 20 / 14,
                                      ),
                                    ),
                                  ),
                                  30.horizontalSpace,
                                ],
                              ),
                              16.verticalSpace,
                              Column(
                                children: [
                                  // First row: Bedroom, Bathroom, Kitchen
                                  Row(
                                    spacing: 8.w,
                                    children: [
                                      _buildImageThumbnail(
                                        ImagePath.bedroomImage,
                                        "Bedroom",
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.bathroomImage,
                                        "Bathroom",
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.kitchenImage,
                                        "Kitchen",
                                      ),
                                    ],
                                  ),
                                  8.verticalSpace,
                                  // Second row: HVAC, Features, Amenities
                                  Row(
                                    spacing: 8.w,
                                    children: [
                                      _buildImageThumbnail(
                                        ImagePath.hvacImage,
                                        "HVAC",
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.featuresImage,
                                        "Features",
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.amenitiesImage,
                                        "Amenities",
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                24.verticalSpace,
                InkWell(
                  onTap: () {
                    context.read<AddPropertyCubit>().updateAddMoreDetails(
                      AddMoreDetails.finishLater,
                    );
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  child: Container(
                    height: 116.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      color: Colors.white,
                      border: Border.all(
                        color:
                            state.addMoreDetails == AddMoreDetails.finishLater
                                ? AppColors.primaryColor
                                : const Color(0xFFF3F4F6),
                        width: 1.5.w,
                      ),
                    ),
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 17.5,
                          width: 17.5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.lightText,
                              width: 1.5.w,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              height: 10.h,
                              width: 10.w,
                              decoration: BoxDecoration(
                                color:
                                    state.addMoreDetails ==
                                            AddMoreDetails.finishLater
                                        ? AppColors.primaryColor
                                        : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Skip & finish later",
                                style: AppTextStyleSU.semiBold18(
                                  const Color(0xFF20364D),
                                  textHeight: 1.2,
                                ),
                              ),
                              14.verticalSpace,
                              Text(
                                "You can list your property now and update details anytime",
                                style: AppTextStyleSU.regular16(
                                  const Color(0xFF6A7282),
                                  textHeight: 22 / 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Spacer(),
                16.verticalSpace,
                AppCommonButtonContainer(
                  text: "Save",
                  onPressed: () {
                    context
                        .read<AddPropertyCubit>()
                        .addMoreDetailsSaveClicked();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                16.verticalSpace,
                PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 2,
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

  Widget _buildImageThumbnail(String imagePath, String label) {
    return Container(
      height: 88.h,
      width: 88.w,
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          SizedBox(height: 20.h, width: 88.w).blurred(
            overlay: Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                label,
                style: AppTextStyleSU.regular12(
                  AppColors.textWhiteColor,
                  textHeight: 16 / 12,
                ),
              ),
            ),
            blur: 15,
            colorOpacity: 0.3,
            blurColor: AppColors.primaryText,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8.r),
              topRight: Radius.circular(8.r),
            ),
          ),
        ],
      ),
    );
  }
}
