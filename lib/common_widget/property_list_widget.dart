import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/services/chottu_link_service.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:share_plus/share_plus.dart';

class PropertyListWidget extends StatefulWidget {
  final GestureTapCallback onTap;
  final GestureTapCallback? onHeartTap;
  final GestureTapCallback? onCompareTap;

  final bool myProperty;
  final String? propertyId;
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
    this.propertyId,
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
    //Convert single image to array with two copies
    if (widget.image.isEmpty) {
      images = getShuffledImages();
    } else {
      images = [widget.image];
    }
    //images = [tempImage[getRandomBedUpTo3()], tempImage[getRandomBedUpTo3()],tempImage[getRandomBedUpTo3()]];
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
          SizedBox(
            height: 393.h,
            child: PageView.builder(
              controller: PageController(initialPage: 0),
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                return widget.image.isEmpty
                    ? Image.asset(
                      images[index],
                      height: 393.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                    : AppCacheImage(
                      url: images[index],
                      height: 393.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    );
              },
            ),
          ),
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
          Visibility(
            visible: !widget.myProperty && !widget.showCheckBox,
            child: Positioned(
              right: 64.w,
              top: 16.h,
              child: GestureDetector(
                onTap:
                    widget.onCompareTap ??
                    () async {
                      final link = await ChottuLinkService.generateLink(
                        path: 'property/${widget.propertyId ?? ''}',
                        socialTitle: widget.address,
                        socialImageUrl: widget.image,
                        socialDescription:
                            '\$${widget.price.toStringAsFixed(0)} / month',
                      );
                      await SharePlus.instance.share(
                        ShareParams(text: link),
                      );
                    },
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
                    checkColor: Colors.white,
                    fillColor: WidgetStateProperty.resolveWith<Color>((
                      Set<WidgetState> states,
                    ) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.newPrimaryColor; // filled when checked
                      }
                      return Colors.white;
                    }),
                    side: const BorderSide(
                      color: AppColors.newPrimaryColor,
                      width: 2,
                    ),
                    // border for white box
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
              child: RichText(
                text: TextSpan(
                  text: "\$${NumberFormat('#,###').format(widget.price)}",
                  style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).commonPerMonthSuffix,
                      style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
                    ),
                  ],
                ),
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
      5.verticalSpace,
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
              padding: const EdgeInsets.only(top: 3.0),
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
      child: SvgPicture.asset(iconPath, fit: BoxFit.contain),
    );
  }
}
