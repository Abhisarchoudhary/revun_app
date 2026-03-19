import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/config/static_function.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:share_plus/share_plus.dart';

class PropertyListWidget extends StatefulWidget {
  final GestureTapCallback onTap;
  final GestureTapCallback? onHeartTap;
  final GestureTapCallback? onCompareTap;

  final bool myProperty;
  final double price;
  final String image;
  final String address;
  final String bed;
  final String bath;
  final bool isFavourite;
  final bool showCheckBox;
  final bool selectedCheckBox;
  final bool showAnimation;
  final ValueChanged<bool?>? onChangeCheckbox;

  const PropertyListWidget({
    super.key,
    required this.price,
    required this.onTap,
    required this.image,
    required this.address,
    required this.bed,
    required this.bath,
    this.isFavourite = false,
    this.showCheckBox = false,
    this.onChangeCheckbox,
    this.selectedCheckBox = false,
    this.showAnimation = false,
    this.onHeartTap,
    this.onCompareTap,
    this.myProperty = false,
  });

  @override
  State<PropertyListWidget> createState() => _PropertyListWidgetState();
}

class _PropertyListWidgetState extends State<PropertyListWidget> {
  late List<String> images;
  // late PageController _pageController;
  @override
  void initState() {
    super.initState();
    // Convert single image to array with two copies
    // images = [widget.image, widget.image];
    // images = [tempImage[getRandomBedUpTo3()], tempImage[getRandomBedUpTo3()],tempImage[getRandomBedUpTo3()]];
    images = getShuffledImages();
    // _pageController = PageController(initialPage: 0);
    // Auto-scroll timer
    // _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
    //   if (_currentPage < images.length - 1) {
    //     _currentPage++;
    //   } else {
    //     _currentPage = 0;
    //   }
    //
    //   if (_pageController.hasClients) {
    //     _pageController.animateToPage(
    //       _currentPage,
    //       duration: const Duration(milliseconds: 500),
    //       curve: Curves.easeInOut,
    //     );
    //   }
    // });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:
          widget.showCheckBox
              ? () => widget.onChangeCheckbox!(!widget.selectedCheckBox)
              : widget.onTap,
      child: Stack(
        children: [
          // Horizontal scrollable image slider
          // SizedBox(
          //   height: 393.h,
          //   width: double.infinity,
          //   child:
          //       widget.showAnimation
          //           ? ClipRRect(
          //             child: AutoOpacityZoomSlider(
          //               // imagePaths: images,
          //               imagePaths: [
          //                 ImagePath.propertyTempImage,
          //                 ImagePath.propertyTempImage1,
          //                 ImagePath.propertyTempImage2,
          //               ],
          //               // slideDuration: const Duration(milliseconds: 1700),
          //             ),
          //           )
          //           : AppCacheImage(
          //             url: widget.image,
          //             fit: BoxFit.cover,
          //           ),
          // ),
          SizedBox(
            height: 393.h,
            // width: double.infinity,
            child: PageView.builder(
              controller: PageController(initialPage: 0),
              // onPageChanged: (int page) {
              //   setState(() {
              //     _currentPage = page;
              //   });
              // },
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                return Image.asset(
                  images[index],
                  height: 393.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                );
              },
            ) /*: Image.asset(
              images.first,
              height: 393.h,
              width: double.infinity,
              fit: BoxFit.cover,
            )*/,
          ),
          // Page indicator dots
          // Positioned(
          //   top: 16.h,
          //   left: 0,
          //   right: 0,
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.center,
          //     children: List.generate(
          //       images.length,
          //       (index) => Container(
          //         margin: EdgeInsets.symmetric(horizontal: 4.w),
          //         width: 8.w,
          //         height: 8.h,
          //         decoration: BoxDecoration(
          //           shape: BoxShape.circle,
          //           color:
          //               _currentPage == index
          //                   ? AppColors.primaryColor
          //                   : Colors.white.withOpacity(0.5),
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  width: getScreenWidth(),
                  decoration: BoxDecoration(color: AppColors.iconOverlayColor),
                  child:
                      widget.myProperty
                          ? _myPropertyDetail()
                          : _propertyDetail(),
                ),
              ),
            ),
          ),

          //           Positioned(
          //             bottom: 0,
          //             child: ClipRRect(
          //               child: BackdropFilter(
          //                 filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
          //                 child: Container(
          //                   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          //                   width: MediaQuery.of(context).size.width,
          //                   decoration: BoxDecoration(color: AppColors.iconOverlayColor),
          //                   child: Row(
          //                     children: [
          //                       Column(
          //                         children: [
          //                           Text(
          //                             "\$${NumberFormat('#,###').format(widget.price)}",
          //                             style: AppTextStyleSU.semiBold18(
          //                               AppColors.textWhiteColor,
          //                             ),
          //                           ),

          //                           Row(
          //                             children: [
          //                               SvgPicture.asset(
          //                                 ImagePath.mapPinIcon,
          //                                 colorFilter: const ColorFilter.mode(
          //                                   Colors.white,
          //                                   BlendMode.srcIn,
          //                                 ),
          //                                 height: 14.h,
          //                                 width: 11.w,
          //                               ),
          //                               4.horizontalSpace,
          //                               Expanded(
          //                                 child: Text(
          //                                   widget.address,
          //                                   style: AppTextStyleSU.regular14(
          //                                     AppColors.textWhiteColor,
          //                                   ),
          //                                   maxLines: 1,
          //                                   overflow: TextOverflow.ellipsis,
          //                                 ),
          //                               ),
          //                             ],
          //                           ),
          //                         ],
          //                       ),
          //                       Row(children: [

          // ],),
          //                     ],
          //                   ),

          //                 ),
          //               ),
          //             ),
          //           ),
          Visibility(
            visible: !widget.myProperty && !widget.showCheckBox,
            child: Positioned(
              right: 64.w,
              top: 16.h,
              child: GestureDetector(
                onTap:
                    widget.onCompareTap ??
                    () => SharePlus.instance.share(
                      ShareParams(text: "http://google.com"),
                    ),
                child: overlayIcon(iconPath: ImagePath.propertyShareIcon),
              ),
            ),
          ),
          Visibility(
            visible: widget.showCheckBox,
            child: Positioned(
              left: 8.w,
              top: 8.h,
              child: Container(
                padding: EdgeInsets.zero,
                child: Transform.scale(
                  scale: 1.5,
                  child: Checkbox(
                    value: widget.selectedCheckBox,
                    checkColor: Colors.white, // check mark color
                    fillColor: WidgetStateProperty.resolveWith<Color>((
                      Set<WidgetState> states,
                    ) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.newPrimaryColor; // filled when checked
                      }
                      return Colors.white; // white background before selected
                    }),
                    side: const BorderSide(
                      color: Colors.black,
                      width: 2,
                    ), // border for white box
                    onChanged: widget.onChangeCheckbox,
                  ),
                ),
              ),
            ),
          ),
          Visibility(
            visible: !widget.myProperty && !widget.showCheckBox,
            child: Positioned(
              right: 16.w,
              top: 16.h,
              child: InkWell(
                onTap: widget.onHeartTap,
                child: overlayIcon(
                  color:
                      widget.isFavourite
                          ? Color(0xFFEB1C26).withValues(alpha: 0.2)
                          : null,
                  iconPath:
                      widget.isFavourite
                          ? ImagePath.propertyFilledHeartIcon
                          : ImagePath.propertyHeartIcon,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _myPropertyDetail() => Row(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            ImagePath.mapOutlinePinIcon,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            height: 16.h,
            width: 16.w,
          ),
          4.horizontalSpace,
          Container(
            constraints: BoxConstraints(maxWidth: 200.w),
            child: Text(
              widget.address,
              style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      Spacer(),
      SvgPicture.asset(ImagePath.propertyBadIcon, height: 32.h, width: 32.w),
      4.horizontalSpace,
      Text(
        removeTrailingZeros(widget.bed.toString()),
        style: AppTextStyleSU.regular18(AppColors.textWhiteColor),
      ),
      16.horizontalSpace,
      SvgPicture.asset(ImagePath.propertyBathIcon, height: 32.h, width: 32.w),
      4.horizontalSpace,
      Text(
        removeTrailingZeros(widget.bath.toString()),
        style: AppTextStyleSU.regular18(AppColors.textWhiteColor),
      ),
    ],
  );

  Widget _propertyDetail() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: EdgeInsets.only(top: 3.6.h),
              child: Text(
                "\$${NumberFormat('#,###').format(widget.price)}",
                style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              ),
            ),
          ),
          Spacer(),
          SvgPicture.asset(
            ImagePath.propertyBadIcon,
            height: 32.h,
            width: 32.w,
          ),
          4.horizontalSpace,
          Text(
            removeTrailingZeros(widget.bed.toString()),
            style: AppTextStyleSU.regular18(AppColors.textWhiteColor),
          ),
          16.horizontalSpace,
          SvgPicture.asset(
            ImagePath.propertyBathIcon,
            height: 32.h,
            width: 32.w,
          ),
          4.horizontalSpace,
          Text(
            removeTrailingZeros(widget.bath.toString()),
            style: AppTextStyleSU.regular18(AppColors.textWhiteColor),
          ),
        ],
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SvgPicture.asset(
            ImagePath.mapOutlinePinIcon,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            height: 16.h,
            width: 16.w,
          ),
          4.horizontalSpace,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1.0),
              child: Text(
                widget.address,
                style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget overlayIcon({Color? color, required String iconPath}) {
    return Container(
      height: 40,
      width: 40,
      padding: EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: color ?? AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: SvgPicture.asset(iconPath),
    );
  }
}
