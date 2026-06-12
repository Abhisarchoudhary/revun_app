import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class AddMoreDetailsPage extends StatefulWidget {
  const AddMoreDetailsPage({super.key});

  @override
  State<AddMoreDetailsPage> createState() => _AddMoreDetailsPageState();
}

class _AddMoreDetailsPageState extends State<AddMoreDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyAddMoreDetailsTitle,
      ),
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
                      TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).addPropertyAddMoreDetailsHeadingPrefix,
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context).addPropertyUnit,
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
                                AppLocalizations.of(
                                  context,
                                ).addPropertyFillInDetailsNow,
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
                                      AppLocalizations.of(
                                        context,
                                      ).addPropertyRoomByRoomInfo,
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
                                      AppLocalizations.of(
                                        context,
                                      ).addPropertyFeaturesLikeParking,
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
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyBedroom,
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.bathroomImage,
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyBathroom,
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.kitchenImage,
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyKitchen,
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
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyHvac,
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.featuresImage,
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyFeatures,
                                      ),
                                      _buildImageThumbnail(
                                        ImagePath.amenitiesImage,
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyAmenities,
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
                                AppLocalizations.of(
                                  context,
                                ).addPropertySkipAndFinishLater,
                                style: AppTextStyleSU.semiBold18(
                                  const Color(0xFF20364D),
                                  textHeight: 1.2,
                                ),
                              ),
                              14.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).addPropertyListNowUpdateLater,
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
                  text: AppLocalizations.of(context).save,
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
