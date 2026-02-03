import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/property_details/widgets/custom_expandable_widget.dart';
import 'package:rypm_app/app_pages/property_details/widgets/features_listtile_widget.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class UnitFeatureWidget extends StatefulWidget {
  final List<SectionItem> sections;
  const UnitFeatureWidget({super.key, required this.sections});

  @override
  State<UnitFeatureWidget> createState() => _UnitFeatureWidgetState();
}

class _UnitFeatureWidgetState extends State<UnitFeatureWidget> {

  int? expandedIndex = 0;
  bool isShowMore = false;

  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _tileKeys = [];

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
    final visibleSections = isShowMore
        ? widget.sections
        : widget.sections.take(3).toList();

    return SingleChildScrollView(
      controller: _scrollController,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor)
        ),
        child: Column(
          spacing: 8.h,
          children: [
            0.verticalSpace,
            ...List.generate(visibleSections.length, (index) {
              final section = visibleSections[index];
              final isExpanded = expandedIndex == index;

              if(section.title == "Bedrooms" || section.title == "Bedroom") {
                return Card(
                  key: _tileKeys[index],
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  shape: isExpanded ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: AppColors.fieldBorderColor,width: 1.5),
                  ) : null,
                  child: CustomExpandable(
                    // enabled: !isExpanded,
                    initiallyExpanded: isExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        expandedIndex = expanded ? index : null;
                        section.features.forEach((e) => e.isExpanded = true,);
                      });
                      if (expanded) {
                        // scroll to center when opened
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _scrollToTile(index);
                        });
                      }
                    },
                    trailing: Container(
                      height: 40.h,
                      width: 40.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          color: isExpanded ? AppColors.fieldBorderColor : null,
                          // border: isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                      ),
                      child: Icon(
                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 28.sp,
                      ),
                    ),
                    // shape: RoundedRectangleBorder(
                    //     borderRadius: BorderRadius.circular(16.r)
                    // ),
                    // tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                    title: section.title,
                    children: !isExpanded ? [] : [
                      ...section.features.map((f) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (f.subFeatures != null && f.subFeatures!.isNotEmpty)
                              ExpansionTile(
                                maintainState: false,
                                initiallyExpanded: false,
                                onExpansionChanged: (value) {
                                  setState(() {
                                    f.isExpanded = !f.isExpanded;
                                  });
                                },
                                collapsedShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide.none,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide.none,
                                ),
                                title: Text(
                                  f.title,
                                  style: !f.isExpanded ? AppTextStyleSU.semiBold16(AppColors.primaryText) : AppTextStyleSU.regular16(AppColors.primaryText),
                                ),
                                trailing: Container(
                                  height: 40.h,
                                  width: 40.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8.r),
                                      color: !f.isExpanded ? AppColors.fieldBorderColor : null,
                                      // border: f.isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                                  ),
                                  child: Icon(
                                    !f.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                    size: 28.sp,
                                  ),
                                ),
                                tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                                children: f.subFeatures!
                                    .map((sf) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if(f.subFeatures!.indexOf(sf) == 0) 8.verticalSpace,
                                      if(f.subFeatures!.indexOf(sf) == 0)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                          child: ClipRRect(
                                            borderRadius: BorderRadiusGeometry.circular(16.r),
                                            child: Image.asset(
                                              ImagePath.tempBedRoomIcon,
                                              height: 124.h,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      if(f.subFeatures!.indexOf(sf) == 0) 16.verticalSpace,
                                      if (sf.subFeatures != null && sf.subFeatures!.isNotEmpty)
                                        ExpansionTile(
                                          maintainState: false,
                                          initiallyExpanded: false,
                                          onExpansionChanged: (value) {
                                            print("f.title ==> ${f.title}");
                                            setState(() {
                                              sf.isExpanded = !sf.isExpanded;
                                            });
                                          },
                                          collapsedShape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            side: BorderSide.none,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            side: BorderSide.none,
                                          ),
                                          leading: (sf.title != 'En-Suite Bathroom') ? Container(
                                            padding: EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              // color: AppColors.backButtonBGColor,
                                              shape: BoxShape.circle,
                                            ),
                                            child: SvgPicture.asset(
                                              sf.iconPath,
                                              height: 32.h,
                                              width: 32.w,
                                              fit: BoxFit.fill,
                                            ),
                                          ) : null,
                                          title: Text(
                                            sf.title,
                                            style: !sf.isExpanded ? AppTextStyleSU.semiBold16(AppColors.primaryText) : AppTextStyleSU.regular16(AppColors.primaryText),
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if(sf.title != 'En-Suite Bathroom')
                                              Container(
                                                height: 24.h,
                                                width: 24.w,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(8.r),
                                                    color: AppColors.fieldBorderColor
                                                ),
                                                child: Text(
                                                  (sf.subFeatures?.length??0).toString(),
                                                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                                                ),
                                              ),
                                              12.horizontalSpace,
                                              Container(
                                                height: 40.h,
                                                width: 40.w,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(8.r),
                                                    color: !sf.isExpanded ? AppColors.fieldBorderColor : null,
                                                    // border: sf.isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                                                ),
                                                child: Icon(
                                                  !sf.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                  size: 28.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                          tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                                          children: sf.subFeatures!
                                              .map((sff) => Column(
                                                children:
                                                (sf.title == 'En-Suite Bathroom')
                                                    ? [
                                                      if(sf.subFeatures!.indexOf(sff) == 0)
                                                    Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                                      child: ClipRRect(
                                                        borderRadius: BorderRadiusGeometry.circular(16.r),
                                                        child: Image.asset(
                                                          ImagePath.tempBathroomIcon,
                                                          height: 124.h,
                                                          width: double.infinity,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    ),
                                                  if(sf.subFeatures!.indexOf(sff) == 0)
                                                    16.verticalSpace,
                                                  // ...List.generate(sff.subFeatures?.length??0, (index) {
                                                  //   return FeaturesListTileWidget(
                                                  //     title: sff.subFeatures![index].title,
                                                  //     subTitle: sff.subFeatures?[index].subTitle ?? '',
                                                  //     iconPath: sff.subFeatures![index].iconPath,
                                                  //   );
                                                  // },),
                                                  if(sff.subFeatures != null && sff.subFeatures!.isNotEmpty)
                                                    ExpansionTile(
                                                      maintainState: false,
                                                      initiallyExpanded: false,
                                                      onExpansionChanged: (value) {
                                                        print("f.title ==> ${f.title}");
                                                        setState(() {
                                                          sff.isExpanded = !sff.isExpanded;
                                                        });
                                                      },
                                                      collapsedShape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        side: BorderSide.none,
                                                      ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                        side: BorderSide.none,
                                                      ),
                                                      leading: Container(
                                                        padding: EdgeInsets.all(4),
                                                        decoration: BoxDecoration(
                                                          // color: AppColors.backButtonBGColor,
                                                          shape: BoxShape.circle,
                                                        ),
                                                        child: SvgPicture.asset(
                                                          sff.iconPath,
                                                          height: 32.h,
                                                          width: 32.w,
                                                          fit: BoxFit.fill,
                                                        ),
                                                      ),
                                                      title: Text(
                                                        sff.title,
                                                        style: !sff.isExpanded ? AppTextStyleSU.semiBold16(AppColors.primaryText) : AppTextStyleSU.regular16(AppColors.primaryText),
                                                      ),
                                                      trailing: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Container(
                                                            height: 24.h,
                                                            width: 24.w,
                                                            alignment: Alignment.center,
                                                            decoration: BoxDecoration(
                                                                borderRadius: BorderRadius.circular(8.r),
                                                                color: AppColors.fieldBorderColor
                                                            ),
                                                            child: Text(
                                                              (sff.subFeatures?.length??0).toString(),
                                                              style: AppTextStyleSU.regular14(AppColors.primaryText),
                                                            ),
                                                          ),
                                                          12.horizontalSpace,
                                                          Container(
                                                            height: 40.h,
                                                            width: 40.w,
                                                            alignment: Alignment.center,
                                                            decoration: BoxDecoration(
                                                                borderRadius: BorderRadius.circular(8.r),
                                                                color: !sff.isExpanded ? AppColors.fieldBorderColor : null,
                                                                // border: sff.isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                                                            ),
                                                            child: Icon(
                                                              !sff.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                              size: 28.sp,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                                                      children: sff.subFeatures?.map((e) => FeaturesListTileWidget(
                                                        title: e.title,
                                                        subTitle: e.subTitle,
                                                        iconPath: e.iconPath,
                                                      ),).toList() ?? [],
                                                    )
                                                    else
                                                      FeaturesListTileWidget(
                                                        title: sff.title,
                                                        subTitle: sff.subTitle,
                                                        iconPath: sff.iconPath,
                                                      ),
                                                ] : [
                                                  FeaturesListTileWidget(
                                                    title: sff.title,
                                                    subTitle: sff.subTitle,
                                                    iconPath: sff.iconPath,
                                                  ),
                                                ],
                                              ))
                                              .toList(),
                                        )
                                      else
                                        FeaturesListTileWidget(
                                          title: sf.title,
                                          subTitle: sf.subTitle,
                                          iconPath: sf.iconPath,
                                        ),
                                      4.verticalSpace,
                                    ],
                                  );
                                })
                                    .toList(),
                              )
                            else
                              FeaturesListTileWidget(
                                title: f.title,
                                subTitle: f.subTitle,
                                iconPath: f.iconPath,
                              ),
                            4.verticalSpace,
                          ],
                        );
                      }),
                    ],
                  ),
                );
              } else {
                return Card(
                  key: _tileKeys[index],
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  shape: isExpanded ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    // side: BorderSide(color: AppColors.fieldBorderColor),
                  ) : null,
                  child: CustomExpandable(
                    // maintainState: true,
                    initiallyExpanded: isExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        expandedIndex = expanded ? index : null;
                        section.features.forEach((e) => e.isExpanded = true,);
                      });
                      if (expanded) {
                        // scroll to center when opened
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _scrollToTile(index);
                        });
                      }
                    },
                    trailing: Container(
                      height: 40.h,
                      width: 40.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          color: isExpanded ? AppColors.fieldBorderColor : null,
                          // border: isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                      ),
                      child: Icon(
                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 28.sp,
                      ),
                    ),
                    // shape: RoundedRectangleBorder(
                    //     borderRadius: BorderRadius.circular(16.r)
                    // ),
                    // tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                    title: section.title,
                    children: !isExpanded ? [] : [
                      if(section.imagePath != null) 8.verticalSpace,
                      if(section.imagePath != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: ClipRRect(
                            borderRadius: BorderRadiusGeometry.circular(16.r),
                            child: Image.asset(
                              section.imagePath!,
                              height: 124.h,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      if(section.imagePath != null) 16.verticalSpace,
                      ...section.features.map((f) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (f.subFeatures != null && f.subFeatures!.isNotEmpty)
                              ExpansionTile(
                                maintainState: false,
                                initiallyExpanded: false,
                                onExpansionChanged: (value) {
                                  setState(() {
                                    f.isExpanded = !f.isExpanded;
                                  });
                                },
                                collapsedShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide.none,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide.none,
                                ),
                                leading: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    // color: AppColors.backButtonBGColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: SvgPicture.asset(
                                    f.iconPath,
                                    height: 32.h,
                                    width: 32.w,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                title: Text(
                                  f.title,
                                  style: !f.isExpanded ? AppTextStyleSU.semiBold16(AppColors.primaryText) : AppTextStyleSU.regular16(AppColors.primaryText),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      height: 24.h,
                                      width: 24.w,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(8.r),
                                          color: AppColors.fieldBorderColor
                                      ),
                                      child: Text(
                                        (f.subFeatures?.length??0).toString(),
                                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                                      ),
                                    ),
                                    12.horizontalSpace,
                                    Container(
                                      height: 40.h,
                                      width: 40.w,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(8.r),
                                          color: !f.isExpanded ? AppColors.fieldBorderColor : null,
                                          // border: f.isExpanded ? Border.all(color: AppColors.fieldBorderColor) : null
                                      ),
                                      child: Icon(
                                        !f.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                        size: 28.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                                children: f.subFeatures!
                                    .map((sf) => FeaturesListTileWidget(
                                  title: sf.title,
                                  subTitle: sf.subTitle,
                                  iconPath: sf.iconPath,
                                ))
                                    .toList(),
                              )
                            else
                              FeaturesListTileWidget(
                                title: f.title,
                                subTitle: f.subTitle,
                                iconPath: f.iconPath,
                              ),
                            4.verticalSpace,
                          ],
                        );
                      }),
                    ],
                  ),
                );
              }
            }),
            AppCommonTextButton(width: double.infinity,fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),text: isShowMore ? "Show Less" : "Show More", onPressed: () => setState(() => isShowMore = !isShowMore)),
            8.verticalSpace,
          ],
        ),
      ),
    );
  }
}


class FeatureItem {
  final String title;
  final String subTitle;
  final String iconPath;
  bool isExpanded;
  final List<FeatureItem>? subFeatures; // 👈 supports sub list

  FeatureItem({
    required this.title,
    required this.subTitle,
    required this.iconPath,
    this.isExpanded = true,
    this.subFeatures,
  });
}

class SectionItem {
  final String title;
  // final bool isShowImage;
  final String? imagePath;
  final List<FeatureItem> features;

  SectionItem({required this.title, required this.features, this.imagePath});
}

