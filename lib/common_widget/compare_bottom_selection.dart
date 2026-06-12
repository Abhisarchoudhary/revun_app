import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class CompareBottomSelection extends StatefulWidget {
  final List<PropertiesListData> propertiesList;
  const CompareBottomSelection({required this.propertiesList});

  @override
  State<CompareBottomSelection> createState() => _CompareBottomSelectionState();
}

class _CompareBottomSelectionState extends State<CompareBottomSelection> {

  bool isShowDetailsList = false;
  @override
  Widget build(BuildContext context) {
    print("propertiesList.length ==> ${widget.propertiesList.length}");
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: 393.w,
          padding: const EdgeInsets.only(
            top: 16,
            // left: 16,
            // right: 16,
            bottom: 42,
          ),
          decoration: ShapeDecoration(
            color: Color(0xFF3D6195).withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.start,
            runSpacing: 24,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Container(
                  width: 223,
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        isShowDetailsList = !isShowDetailsList;
                      });
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      spacing: 12,
                      children: [
                        // Icon(isShowDetailsList ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,color: Colors.white,size: 40,),
                        IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                          setState(() {
                            isShowDetailsList = !isShowDetailsList;
                          });
                        }, icon: SvgIcon(assetPath: isShowDetailsList ? ImagePath.downArrowIcon : ImagePath.upArrowIcon,color: Colors.white,height: 8,width: 16,fit: BoxFit.fill,),iconSize: 40,),
                        // Padding(
                        //   padding: const EdgeInsets.all(8.0),
                        //   child: ,
                        // ),
                        Container(
                          // width: 170,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              SizedBox(
                                width: 145,
                                child: Text(
                                  AppLocalizations.of(context).commonViewSelected,
                                  style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor,textHeight: 1.22),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: GestureDetector(
                  onTap: () {
                    if (widget.propertiesList.length < 2) {
                      ShowAppMessage.showToast(
                        AppLocalizations.of(context).commonSelectAtLeastTwoItems,
                        type: ToastType.error,
                      );
                      return;
                    } else {
                      NavigationService.navigateTo(
                        AppRoutes.propertyComparisonPage,
                        arguments: widget.propertiesList.map((e) => e.id!).toList(),
                      );
                    }
                  },
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.all(12),
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 1.50,
                          color: const Color(0xFF99A1AF) /* Active-border */,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      spacing: 12,
                      children: [
                        SvgPicture.asset(ImagePath.compareIcon,colorFilter: ColorFilter.mode(widget.propertiesList.isNotEmpty ? Colors.white : AppColors.activeBorderColor, BlendMode.srcIn),height: 24,width: 24,),
                        Text(
                          AppLocalizations.of(context).commonCompare,
                          style: AppTextStyleSU.semiBold16(widget.propertiesList.isNotEmpty ? AppColors.textWhiteColor : AppColors.activeBorderColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Visibility(
                visible: isShowDetailsList,
                child: SizedBox(
                    height: 116.h,child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.propertiesList.length,
                  separatorBuilder: (context, index) => 8.horizontalSpace,
                  itemBuilder: (context, index) {
                    final property = widget.propertiesList[index];
                  return Stack(
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8),child: AppCacheImage(url: property.thumbnailUrl??'',height: 116.h,width: 116.w,)),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              width: MediaQuery.of(context).size.width,
                              decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.mapOutlinePinIcon,
                                        colorFilter: const ColorFilter.mode(
                                          Colors.white,
                                          BlendMode.srcIn,
                                        ),
                                        height: 16.h,
                                        width: 16.w,
                                      ),
                                      4.horizontalSpace,
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(top: 1.0),
                                          child: Text(
                                            property.address??'',
                                            style: AppTextStyleSU.regular16(
                                              AppColors.textWhiteColor,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
