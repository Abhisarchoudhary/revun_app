import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class PropertyStepTwo extends StatefulWidget {
  final Map<String, dynamic>? arguments;
  const PropertyStepTwo({super.key, this.arguments});

  @override
  State<PropertyStepTwo> createState() => _PropertyStepTwoState();
}

class _PropertyStepTwoState extends State<PropertyStepTwo> {
  int selectedIndex = -1;

  final List<Map<String, String>> propertyTypes = [
    {"title": "Full House", "image": ImagePath.propertytype9Image},
    {"title": "Above Ground", "image": ImagePath.propertytype10Image},
    {"title": "Basement ", "image": ImagePath.propertytype11Image},
  ];

  final List<Map<String, String>> propertyTypes2 = [
    {"title": "Condominium", "image": ImagePath.propertytype2Image},
    {"title": "Apartment", "image": ImagePath.propertytype3Image},
    {"title": "Detached", "image": ImagePath.propertytype4Image},
    {"title": "Semi-Detached", "image": ImagePath.propertytype5Image},
    {"title": "Townhouse", "image": ImagePath.propertytype6Image},
    {"title": "Triplex / Fourplex", "image": ImagePath.propertytype7Image},
  ];

  @override
  void initState() {
    super.initState();
    print("widget.arguments ==> ${widget.arguments}");
    // Restore the saved house_type (page-2 selection) from state if available.
    // Match against whichever list is actually shown for this property type.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<CurrentResidenceCubit>();
      final houseType = cubit.state.selectedPropertyType2;

      if (houseType != null && houseType.isNotEmpty) {
        final list =
            widget.arguments?["propertyType"] == "Room"
                ? propertyTypes2
                : propertyTypes;
        // Trim whitespace for comparison (Basement has a trailing space).
        final idx = list.indexWhere(
          (e) => e["title"]?.trim() == houseType.trim(),
        );
        if (idx != -1 && mounted) {
          setState(() {
            selectedIndex = idx;
          });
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

            const SizedBox(height: 16),
            if (widget.arguments?["propertyType"] == "Room")
              Expanded(
                child: GridView.builder(
                  itemCount: propertyTypes2.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final item = propertyTypes2[index];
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
                                      style: AppTextStyleSU.semiBold16(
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
            if (widget.arguments?["propertyType"] != "Room")
              Expanded(
                child: ListView.builder(
                  itemCount: propertyTypes.length,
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
                        height: 164, // 👈 your height
                        width: 361, // 👈 your width (will auto fit)
                        margin: const EdgeInsets.only(bottom: 24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color:
                                isSelected
                                    ? AppColors.newPrimaryColor
                                    : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.asset(
                                item["image"]!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),

                            /// SELECT RADIO
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                height: 24.h,
                                width: 24.w,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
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
                                              color: AppColors.newPrimaryColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        )
                                        : null,
                              ),
                            ),

                            /// LABEL (BLUR)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(13),
                                  bottomRight: Radius.circular(13),
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 12,
                                    sigmaY: 12,
                                  ),
                                  child: Container(
                                    height: 40,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                    ),
                                    alignment: Alignment.centerLeft,
                                    color: Colors.black.withOpacity(0.35),
                                    child: Text(
                                      item["title"]!,
                                      style:
                                          isSelected
                                              ? AppTextStyleSU.semiBold18(
                                                AppColors.textWhiteColor,
                                              )
                                              : AppTextStyleSU.regular18(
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

            /// SAVE BUTTON
            AppCommonButtonContainer(
              height: 50.h,
              borderRadius: BorderRadius.circular(16.r),
              onPressed: () {
                if (selectedIndex != -1) {
                  // Save selected house_type — read from whichever list is shown.
                  final list =
                      widget.arguments?["propertyType"] == "Room"
                          ? propertyTypes2
                          : propertyTypes;
                  String selectedTitle = list[selectedIndex]["title"]!;
                  context
                      .read<CurrentResidenceCubit>()
                      .updateSelectedPropertyType2(selectedTitle);

                  NavigationService.navigateTo(AppRoutes.addLocationView);
                  // NavigationService.navigateTo(AppRoutes.propertyStepThree);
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
            ),

            35.verticalSpace,
          ],
        ),
      ),
    );
  }
}
