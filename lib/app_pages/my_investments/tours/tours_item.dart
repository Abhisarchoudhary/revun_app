import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';

class ToursItem extends StatefulWidget {
  final GestureTapCallback onTap;
  final Tour tour;

  const ToursItem({super.key, required this.tour, required this.onTap});

  @override
  State<ToursItem> createState() => _ToursItemState();
}

class _ToursItemState extends State<ToursItem> {
  late List<String> images;

  @override
  void initState() {
    super.initState();
    images = getShuffledImages();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              "Wednesday, 24 May",
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
          ),
          12.verticalSpace,
          Stack(
            children: [
              SizedBox(
                height: 393.h,
                child: PageView.builder(
                  controller: PageController(initialPage: 0),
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
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      height: 70.h,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      width: getScreenWidth(),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                      ),
                      child: _propertyDetail(),
                    ),
                  ),
                ),
              ),
              Positioned(top: 16, left: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        width: 180.w,
                        height: 56.h,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 40.h,
                              width: 40.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: AssetImage(ImagePath.profileImageRounded),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            8.horizontalSpace,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Tony S",
                                  style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
                                ),
                                8.verticalSpace,
                                Text(
                                  "Tenant Agent",
                                  style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),)
            ],
          ),
        ],
      ),
    );
  }

  Widget _propertyDetail() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      10.verticalSpace,
      Row(
        children: [
          SvgPicture.string('''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 5.86927H2M14 5.86927V11.4693C14 12.5894 14 13.1494 13.782 13.5773C13.5903 13.9536 13.2843 14.2595 12.908 14.4513C12.4802 14.6693 11.9201 14.6693 10.8 14.6693H5.2C4.0799 14.6693 3.51984 14.6693 3.09202 14.4513C2.71569 14.2595 2.40973 13.9536 2.21799 13.5773C2 13.1494 2 12.5894 2 11.4693V5.86927M14 5.86927C14 4.74917 14 4.18911 13.782 3.76129C13.5903 3.38497 13.2843 3.079 12.908 2.88726C12.4802 2.66927 11.9201 2.66927 10.8 2.66927H5.2C4.0799 2.66927 3.51984 2.66927 3.09202 2.88726C2.71569 3.079 2.40973 3.38497 2.21799 3.76129C2 4.18911 2 4.74917 2 5.86927M10.6667 1.33594V2.66927M5.33333 1.33594V2.66927" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M4.66699 8.33301C4.77024 8.33308 4.84325 8.36517 4.90723 8.42871C4.96974 8.49087 5.00068 8.5617 5 8.66406C4.99925 8.77001 4.96705 8.84455 4.9043 8.9082C4.84422 8.96912 4.7732 9.00049 4.66797 9H4.66699C4.56224 9 4.48965 8.96839 4.42773 8.90625C4.36523 8.84349 4.33328 8.7706 4.33301 8.66602C4.33276 8.56256 4.36495 8.4903 4.42773 8.42773C4.49108 8.36478 4.5638 8.33301 4.66699 8.33301Z" stroke="white" stroke-width="0.666667"/>
<path d="M8.00098 8.33301C8.10422 8.33308 8.17723 8.36517 8.24121 8.42871C8.30373 8.49087 8.33466 8.5617 8.33398 8.66406C8.33323 8.77001 8.30104 8.84455 8.23828 8.9082C8.17821 8.96912 8.10719 9.00049 8.00195 9H8.00098C7.89623 9 7.82364 8.96839 7.76172 8.90625C7.69921 8.84349 7.66727 8.7706 7.66699 8.66602C7.66675 8.56256 7.69894 8.4903 7.76172 8.42773C7.82507 8.36478 7.89779 8.33301 8.00098 8.33301Z" stroke="white" stroke-width="0.666667"/>
<path d="M11.333 8.33301C11.4363 8.33308 11.5093 8.36517 11.5732 8.42871C11.6358 8.49087 11.6667 8.5617 11.666 8.66406C11.6653 8.77001 11.6331 8.84455 11.5703 8.9082C11.5102 8.96912 11.4392 9.00049 11.334 9H11.333C11.2283 9 11.1557 8.96839 11.0938 8.90625C11.0312 8.84349 10.9993 8.7706 10.999 8.66602C10.9988 8.56256 11.031 8.4903 11.0938 8.42773C11.1571 8.36478 11.2298 8.33301 11.333 8.33301Z" stroke="white" stroke-width="0.666667"/>
</svg>
'''),
          8.horizontalSpace,
          Text(
            "Thu, May 15",
            style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
          ),
          8.horizontalSpace,
          Container(
            height: 16,
            width: 1,
            color: AppColors.disableButtonTextColor,
          ),
          8.horizontalSpace,
          SvgPicture.string('''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8.00065 4.0026V8.0026L10.6673 9.33594M14.6673 8.0026C14.6673 11.6845 11.6825 14.6693 8.00065 14.6693C4.31875 14.6693 1.33398 11.6845 1.33398 8.0026C1.33398 4.32071 4.31875 1.33594 8.00065 1.33594C11.6825 1.33594 14.6673 4.32071 14.6673 8.0026Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
          8.horizontalSpace,
          Text(
            "10:30 AM",
            style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
          ),
          Spacer(),
        ],
      ),
      12.verticalSpace,
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SvgPicture.string('''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2 7.99854V9.67188C2 11.8719 2 12.9719 2.68333 13.6552C3.36667 14.3385 4.46667 14.3385 6.66667 14.3385H9.33333C11.5333 14.3385 12.6333 14.3385 13.3167 13.6552C14 12.9719 14 11.8719 14 9.67188V7.99854C14 6.87721 14 6.31721 13.7627 5.83187C13.5253 5.34654 13.0827 5.00254 12.1987 4.31454L10.8653 3.27787C9.48867 2.20721 8.8 1.67188 8 1.67188C7.2 1.67188 6.51133 2.20721 5.13467 3.27787L3.80133 4.31454C2.91667 5.00254 2.47467 5.34654 2.23733 5.83187C2 6.31721 2 6.87721 2 7.99854Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.33464 10.0052C9.33464 9.65159 9.19416 9.31245 8.94411 9.0624C8.69406 8.81235 8.35492 8.67188 8.0013 8.67188C7.64768 8.67188 7.30854 8.81235 7.05849 9.0624C6.80844 9.31245 6.66797 9.65159 6.66797 10.0052C6.66797 10.3588 6.80844 10.698 7.05849 10.948C7.30854 11.1981 7.64768 11.3385 8.0013 11.3385C8.35492 11.3385 8.69406 11.1981 8.94411 10.948C9.19416 10.698 9.33464 10.3588 9.33464 10.0052Z" stroke="white" stroke-width="1.5" stroke-linejoin="round"/>
</svg>
'''),
          4.horizontalSpace,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1.0),
              child: Text(
                "Unit 176 - ${widget.tour.property?.name}",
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

  Widget overlayIcon({required String iconPath}) {
    return Container(
      height: 40,
      width: 40,
      padding: EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: SvgPicture.asset(iconPath),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
