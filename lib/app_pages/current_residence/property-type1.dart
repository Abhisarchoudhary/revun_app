import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class PropertyStepOne extends StatefulWidget {
  const PropertyStepOne({super.key});

  @override
  State<PropertyStepOne> createState() => _PropertyStepOneState();
}

class _PropertyStepOneState extends State<PropertyStepOne> {
  int selectedIndex = -1;

  final List<Map<String, String>> propertyTypes = [
    {"title": "Room", "image": ImagePath.propertytype1Image},
    {"title": "Condominium", "image": ImagePath.propertytype2Image},
    {"title": "Apartment", "image": ImagePath.propertytype3Image},
    {"title": "Detached", "image": ImagePath.propertytype4Image},
    {"title": "Semi-Detached", "image": ImagePath.propertytype5Image},
    {"title": "Townhouse", "image": ImagePath.propertytype6Image},
    {"title": "Triplex / Fourplex", "image": ImagePath.propertytype7Image},
    {"title": "Laneway / Coach", "image": ImagePath.propertytype8Image},
  ];

  @override
  void initState() {
    super.initState();
    // Pre-select the saved property_type (from the API/state) on load.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final residenceCubit = context.read<CurrentResidenceCubit>();

      // When opened directly (e.g. Account Details → Current Residence) the
      // residence cubit hasn't been auto-filled yet, so seed it from the saved
      // account information. This also populates house_type for page 2.
      if (!residenceCubit.startFreshAdd &&
          residenceCubit.state.selectedPropertyType == null) {
        final saved = context.read<AccountDetailsCubit>().getCurrentResidence();
        if (saved != null) {
          residenceCubit.autoFillCurrentResidence(saved);
        }
      }

      final selected = residenceCubit.state.selectedPropertyType;
      if (selected != null && selected.isNotEmpty) {
        final idx = propertyTypes.indexWhere(
          (e) => e["title"]?.trim() == selected.trim(),
        );
        if (idx != -1) {
          setState(() => selectedIndex = idx);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).currentResidenceTitle,
      ),

      // appBar: AppBar(title: const Text("Current Residence"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  AppLocalizations.of(context).currentResidencePropertyWord,
                  style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                ),
                Text(
                  AppLocalizations.of(context).currentResidenceTypeWord,
                  style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                ),
              ],
            ),

            28.verticalSpace,

            /// GRID UI
            Expanded(
              child: GridView.builder(
                itemCount: propertyTypes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final item = propertyTypes[index];
                  final isSelected = selectedIndex == index;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.newPrimaryColor
                                  : Colors.transparent,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          /// IMAGE
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              item["image"]!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),

                          /// RADIO SELECT INDICATOR – TOP LEFT
                          Positioned(
                            top: 8,
                            left: 8,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 8,
                                  sigmaY: 8,
                                ), // blur(8px)
                                child: Container(
                                  height: 24.h,
                                  width: 24.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(
                                      0.24,
                                    ), // #FFFFFF3D
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.newPrimaryColor,
                                      width: 2,
                                    ),
                                  ),
                                  child:
                                      isSelected
                                          ? Center(
                                            child: Container(
                                              height: 12.h,
                                              width: 12.w,
                                              decoration: const BoxDecoration(
                                                color:
                                                    AppColors.newPrimaryColor,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          )
                                          : null,
                                ),
                              ),
                            ),
                          ),

                          /// BLUR CONTAINER LABEL (BOTTOM)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(14),
                                bottomRight: Radius.circular(14),
                              ),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 12,
                                  sigmaY: 12,
                                ),
                                child: Container(
                                  height: 36.h,
                                  // padding: const EdgeInsets.all(12),
                                  alignment: Alignment.center,
                                  color: Colors.black.withOpacity(0.35),
                                  child: Text(
                                    item["title"]!,
                                    style:
                                        isSelected
                                            ? AppTextStyleSU.semiBold16(
                                              AppColors.textWhiteColor,
                                            )
                                            : AppTextStyleSU.regular16(
                                              AppColors.textWhiteColor,
                                            ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            12.verticalSpace,

            /// SAVE BUTTON
            AppCommonButtonContainer(
              height: 50.h,

              onPressed: () {
                if (selectedIndex != -1) {
                  String selectedTitle = propertyTypes[selectedIndex]["title"]!;
                  context
                      .read<CurrentResidenceCubit>()
                      .updateSelectedPropertyType(selectedTitle);

                  // Condition for Condo & Apartment
                  if (selectedTitle == "Condominium" ||
                      selectedTitle == "Apartment") {
                    NavigationService.navigateTo(AppRoutes.addLocationView);
                  } else {
                    NavigationService.navigateTo(
                      AppRoutes.propertyStepTwo,
                      arguments: {"propertyType": selectedTitle},
                    );
                  }
                }
              },

              text: AppLocalizations.of(context).currentResidenceNext,
              textColor:
                  selectedIndex != -1
                      ? AppColors.textWhiteColor
                      : AppColors.buttonDisabledColor,

              backgroundColor:
                  selectedIndex != -1
                      ? AppColors.newPrimaryColor
                      : AppColors.lightWhiteTextColor,
              borderRadius: BorderRadius.circular(16.r),
            ),

            12.verticalSpace,
          ],
        ),
      ),
    );
  }
}
