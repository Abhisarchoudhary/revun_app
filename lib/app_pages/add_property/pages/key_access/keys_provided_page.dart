import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';
import 'package:rypm_app/app_pages/add_property/pages/included_furniture/included_furniture_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:rypm_app/app_pages/add_property/pages/property_dashboard/property_dashboard_page.dart';
import 'package:rypm_app/app_pages/bottom_navigation_bar_view.dart';
import 'package:rypm_app/app_pages/chat/chat_view.dart';
import 'package:rypm_app/app_pages/properties/properties_view.dart';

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
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      8.verticalSpace,
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Keys you will ",
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryColor,
                                textHeight: 32 / 24,
                              ),
                            ),
                            TextSpan(
                              text: "provide",
                              style: AppTextStyleSU.semiBold24(
                                const Color(0xFF005CE6),
                                textHeight: 32 / 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,
                      Text(
                        "Select which keys you are providing and how many copies for each access point.",
                        style: AppTextStyleSU.regular14(
                          const Color(0xFF6A7282),
                          textHeight: 20 / 14,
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
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: AppColors.backButtonBorderColor,
                                  width: 1.5.w,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Icon without background
                                  SizedBox(
                                    height: 40.h,
                                    width: 40.w,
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
                                    width: 110.w,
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
                ),
                // Bottom section matching KeyAccessPage
                Container(
                  height: 110.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      12.verticalSpace,
                      AppCommonButtonContainer(
                        text: "Next",
                        height: 50.h,
                        isDisabled: false,
                        onPressed: () {
                          _showCongratulationsDialog();
                        },
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      12.verticalSpace,
                      _buildProgressBar(),
                      16.verticalSpace,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
  }

  void _showCongratulationsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,

      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            width: 361.w,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Text(
                  "Congratulations!",
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                  ),
                ),
                24.verticalSpace,
                // Subtitle
                Text(
                  "Your property has been listed!",
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold18(
                    AppColors.primaryColor,
                  ),
                ),
                24.verticalSpace,
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.asset(
                    ImagePath.livingSpaceImage,
                    width: 321.w,
                    height: 248.h,
                    fit: BoxFit.cover,
                  ),
                ),
                24.verticalSpace,
                // Body Text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Next step: Fill your ",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.5,
                          ),
                        ),
                        TextSpan(
                          text: "unit details & add photos",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryColor,
                            textHeight: 1.5,
                          ),
                        ),
                        TextSpan(
                          text:
                              " to attract the right tenants and reduce follow-up questions.",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            textHeight: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                24.verticalSpace,
                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Later button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          // Replace the Dialog Route with the Dashboard Route
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BottomNavigationBarView(
                                initialIndex: 4,
                                pages: [
                                  PropertiesView(),
                                  const Center(child: Text("Page in under build...")),
                                  const Center(child: Text("Page in under build...")),
                                  ChatView(),
                                  const PropertyDashboardPage(),
                                ],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Center(
                            child: Text(
                              "Later",
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    10.horizontalSpace,
                    // Fill Now! button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          // Replace the Dialog Route with the Dashboard Route
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BottomNavigationBarView(
                                initialIndex: 4,
                                pages: [
                                  PropertiesView(),
                                  const Center(child: Text("Page in under build...")),
                                  const Center(child: Text("Page in under build...")),
                                  ChatView(),
                                  const PropertyDashboardPage(),
                                ],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Center(
                            child: Text(
                              "Fill Now!",
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, all 5 active
    return Row(
      children: List.generate(5, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
