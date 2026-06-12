import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class AddPropertyPage extends StatefulWidget {
  const AddPropertyPage({super.key});

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              children: [
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).addPropertyListFastHeadline,
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                    textHeight: 32 / 24,
                  ),
                ),
                24.verticalSpace,
                Container(
                  height: 124.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.backButtonBorderColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            children: [
                              Text(
                                AppLocalizations.of(context).addPropertyStartWithBasicsTitle,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 20 / 18,
                                ),
                              ),
                              Spacer(),
                              Text(
                                AppLocalizations.of(context).addPropertyStartWithBasicsDescription,
                                style: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                  textHeight: 16 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Image.asset(
                              ImagePath.addPropertyImage1,
                              fit: BoxFit.cover,
                              height: double.infinity,
                              width: double.infinity,
                            ),
                            Container(
                              margin: EdgeInsets.all(8.w),
                              height: 20.h,
                              width: 20.w,
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "1",
                                  style: AppTextStyleSU.semiBold12(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Container(
                  height: 124.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.backButtonBorderColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.topLeft,
                          children: [
                            Image.asset(
                              ImagePath.addPropertyImage2,
                              fit: BoxFit.cover,
                              height: double.infinity,
                              width: double.infinity,
                            ),
                            Container(
                              margin: EdgeInsets.all(8.w),
                              height: 20.h,
                              width: 20.w,
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "2",
                                  style: AppTextStyleSU.semiBold12(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            children: [
                              Text(
                                AppLocalizations.of(context).addPropertyScheduleToursTitle,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 20 / 18,
                                ),
                              ),
                              Spacer(),
                              Text(
                                AppLocalizations.of(context).addPropertyScheduleToursDescription,
                                style: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                  textHeight: 16 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Container(
                  height: 124.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.backButtonBorderColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            children: [
                              Text(
                                AppLocalizations.of(context).addPropertyFirstImpressionTitle,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 20 / 18,
                                ),
                              ),
                              Spacer(),
                              Text(
                                AppLocalizations.of(context).addPropertyFirstImpressionDescription,
                                style: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                  textHeight: 16 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Image.asset(
                              ImagePath.addPropertyImage3,
                              fit: BoxFit.cover,
                              height: double.infinity,
                              width: double.infinity,
                            ),
                            Container(
                              margin: EdgeInsets.all(8.w),
                              height: 20.h,
                              width: 20.w,
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "3",
                                  style: AppTextStyleSU.semiBold12(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Container(
                  height: 124.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.backButtonBorderColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.topLeft,
                          children: [
                            Image.asset(
                              ImagePath.addPropertyImage4,
                              fit: BoxFit.cover,
                              height: double.infinity,
                              width: double.infinity,
                            ),
                            Container(
                              margin: EdgeInsets.all(8.w),
                              height: 20.h,
                              width: 20.w,
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "4",
                                  style: AppTextStyleSU.semiBold12(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).addPropertyGoLiveTitle,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 20 / 18,
                                ),
                              ),
                              Spacer(),
                              Text(
                                AppLocalizations.of(context).addPropertyGoLiveDescription,
                                style: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                  textHeight: 16 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: AppCommonButtonContainer(
              text: AppLocalizations.of(context).addPropertyGetStarted,
              onPressed: () {
                context
                    .read<AddPropertyCubit>()
                    .addPropertyPage1ContinueButtonClicked();
              },
              height: 50.h,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        ],
      ),
    );
  }
}
