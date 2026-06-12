import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/flutter_percent_indicator.dart';
import 'package:revun/app_pages/property_details/widgets/custom_expandable_widget.dart';
import 'package:revun/app_pages/property_details/widgets/features_listtile_widget.dart';
import 'package:revun/app_pages/property_details/widgets/unit_feature_widget.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class BuildingFeatureWidget extends StatefulWidget {
  final List<SectionItem> sections;
  const BuildingFeatureWidget({super.key,required this.sections});

  @override
  State<BuildingFeatureWidget> createState() => _BuildingFeatureWidgetState();
}

class _BuildingFeatureWidgetState extends State<BuildingFeatureWidget> {
  int? expandedIndex;

  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _tileKeys = [];
  bool includedUtilities = false;
  @override
  void initState() {
    super.initState();
    _tileKeys.addAll(List.generate(widget.sections.length, (_) => GlobalKey()));
  }

  void _scrollToTile(int index) {
    final context = _tileKeys[index].currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.0, // <-- 0.5 means center of the screen
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Container(
        padding: EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor)
        ),
        child: Column(
          spacing: 8.h,
          children: List.generate(widget.sections.length, (index) {
          final section = widget.sections[index];
          final isExpanded = expandedIndex == index;
          return Card(
            key: _tileKeys[index],
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              // side: isExpanded ? BorderSide(color: AppColors.fieldBorderColor,width: 1.5) : BorderSide.none,
            ),
            child: CustomExpandable(
              title: section.title,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // if (section.title != "Property Info")
                  //   Container(
                  //     height: 24.h,
                  //     width: 24.w,
                  //     alignment: Alignment.center,
                  //     decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(8.r),
                  //         color: AppColors.fieldBorderColor),
                  //     child: Text(
                  //       (section.features.where((element) => element.subTitle == "true",).length).toString(),
                  //       style: AppTextStyleSU.regular14(AppColors.primaryText),
                  //     ),
                  //   ),
                  12.horizontalSpace,
                  Container(
                    height: 40.h,
                    width: 40.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        color: isExpanded ? AppColors.fieldBorderColor : null,
                        // border: isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                    ),
                    child: Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,size: 28.sp,),
                  ),
                ],
              ),
              initiallyExpanded: expandedIndex == index,
              onExpansionChanged: (expanded) {
                setState(() {
                  expandedIndex = expanded ? index : null;
                });
                // if (expanded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToTile(index);
                  });
                // }
              },
              children: isExpanded ? [
                if (section.imagePath != null) 8.verticalSpace,
                if (section.imagePath != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.asset(
                        section.imagePath!,
                        height: 124.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                if (section.imagePath != null) 16.verticalSpace,
                ...section.features.map((f) => FeaturesListTileWidget(
                  title: f.title,
                  subTitle: f.subTitle,
                  iconPath: f.iconPath,
                )),
                if(section.title == "Property Info")
                  CustomExpandable(
                    initiallyExpanded: includedUtilities,
                    // collapsedShape: RoundedRectangleBorder(
                    //   borderRadius: BorderRadius.circular(16),
                    //   side: BorderSide.none,
                    // ),
                    // shape: RoundedRectangleBorder(
                    //   borderRadius: BorderRadius.circular(16),
                    //   side: BorderSide.none,
                    // ),
                    onExpansionChanged: (value) {
                      setState(() {
                        includedUtilities = value;
                      });
                    },
                    title: AppLocalizations.of(context).propertyDetailsIncludedUtilities,
                    trailing: Container(
                      height: 40.h,
                      width: 40.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          color: includedUtilities ? AppColors.fieldBorderColor : null,
                          // border: Border.all(color: AppColors.fieldBorderColor)
                      ),
                      child: Icon(
                        includedUtilities ? Icons.keyboard_arrow_up : Icons
                            .keyboard_arrow_down, size: 28.sp,
                      ),
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: FeaturesListTileWidget(
                              title: AppLocalizations.of(context).propertyDetailsElectricity,
                              subTitle: AppLocalizations.of(context).propertyDetailsProviderName,
                              iconPath: ImagePath.unitElectricityIcon,
                            ),
                          ),
                          CircularPercentIndicator(
                            radius: 18.0,
                            lineWidth: 3.5,
                            percent: .85,
                            center: Text(
                              "${(.85 * 100).toInt()}%",
                              style: AppTextStyleSU.semiBold12(AppColors.primaryText),
                            ),
                            progressColor: AppColors.primaryColor,
                            backgroundColor: AppColors.disableButtonColor,
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          16.horizontalSpace,
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: FeaturesListTileWidget(
                              title: AppLocalizations.of(context).propertyDetailsWater,
                              subTitle: AppLocalizations.of(context).propertyDetailsProviderName,
                              iconPath: ImagePath.unitWaterIcon,
                            ),
                          ),
                          CircularPercentIndicator(
                            radius: 18.0,
                            lineWidth: 3.5,
                            percent: .5,
                            center: Text(
                              "${(.5 * 100).toInt()}%",
                              style: AppTextStyleSU.semiBold12(AppColors.primaryText),
                            ),
                            progressColor: AppColors.primaryColor,
                            backgroundColor: AppColors.disableButtonColor,
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          16.horizontalSpace,
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: FeaturesListTileWidget(
                              title: AppLocalizations.of(context).propertyDetailsGas,
                              subTitle: AppLocalizations.of(context).propertyDetailsProviderName,
                              iconPath: ImagePath.unitGasIcon,
                            ),
                          ),
                          CircularPercentIndicator(
                            radius: 18.0,
                            lineWidth: 3.5,
                            percent: .6,
                            center: Text(
                              "${(.6 * 100).toInt()}%",
                              style: AppTextStyleSU.semiBold12(AppColors.primaryText),
                            ),
                            progressColor: AppColors.primaryColor,
                            backgroundColor: AppColors.disableButtonColor,
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          16.horizontalSpace,
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: FeaturesListTileWidget(
                              title: AppLocalizations.of(context).propertyDetailsHotWaterTank,
                              subTitle: AppLocalizations.of(context).propertyDetailsProviderName,
                              iconPath: ImagePath.unitHotWaterTankIcon,
                            ),
                          ),
                          CircularPercentIndicator(
                            radius: 18.0,
                            lineWidth: 3.5,
                            percent: .8,
                            center: Text(
                              "${(.8 * 100).toInt()}%",
                              style: AppTextStyleSU.semiBold12(AppColors.primaryText),
                            ),
                            progressColor: AppColors.primaryColor,
                            backgroundColor: AppColors.disableButtonColor,
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          16.horizontalSpace,
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: FeaturesListTileWidget(
                              title: AppLocalizations.of(context).propertyDetailsInternet,
                              subTitle: AppLocalizations.of(context).propertyDetailsProviderName,
                              iconPath: ImagePath.unitInternetIcon,
                            ),
                          ),
                          CircularPercentIndicator(
                            radius: 18.0,
                            lineWidth: 3.5,
                            percent: 1,
                            center: Text(
                              "${(1 * 100).toInt()}%",
                              style: AppTextStyleSU.semiBold11(AppColors.primaryText),
                            ),
                            progressColor: AppColors.primaryColor,
                            backgroundColor: AppColors.disableButtonColor,
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          16.horizontalSpace,
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: FeaturesListTileWidget(
                              title: AppLocalizations.of(context).propertyDetailsCableTv,
                              subTitle: AppLocalizations.of(context).propertyDetailsProviderName,
                              iconPath: ImagePath.unitCableTVIcon,
                            ),
                          ),
                          CircularPercentIndicator(
                            radius: 18.0,
                            lineWidth: 3.5,
                            percent: 0.01,
                            center: Text(
                              "${(.0 * 100).toInt()}0%",
                              style: AppTextStyleSU.semiBold12(AppColors.primaryText),
                            ),
                            progressColor: AppColors.primaryColor,
                            backgroundColor: AppColors.disableButtonColor,
                            circularStrokeCap: CircularStrokeCap.round,
                          ),
                          16.horizontalSpace,
                        ],
                      ),
                    ],
                  )
              ] : [],
            ),
          );
        },)
        ),
      ),
    );
  }
}
