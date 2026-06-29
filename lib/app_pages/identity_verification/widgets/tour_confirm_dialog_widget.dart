import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class TourConfirmDialogWidget extends StatelessWidget {
  const TourConfirmDialogWidget({super.key, this.tour});

  final Tour? tour;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    24.horizontalSpace,
                    RichText(
                      text: TextSpan(
                        text:
                            AppLocalizations.of(
                              context,
                            ).identityVerificationTourPrefix,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryColor,
                        ),
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).identityVerificationTourConfirmed,
                            style: AppTextStyleSU.semiBold24(
                              AppColors.newPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            color: AppColors.primaryColor,
                            height: 14.h,
                            width: 14.w,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                24.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).identityVerificationTourConfirmedMessage,
                    style: AppTextStyleSU.regular16(
                      AppColors.textBlackColor,
                      textHeight: 20 / 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                24.verticalSpace,
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Image(
                        image:
                            tour?.property?.thumbnailImage == null
                                ? const AssetImage(ImagePath.propertyTempImage2)
                                : NetworkImage(tour!.property!.thumbnailImage!)
                                    as ImageProvider,
                        height: 239.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(8.r),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            height: 68.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.primaryText.withAlpha(76),
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(8.r),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.h,
                                vertical: 12.h,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 5.86683H2M14 5.86683V11.4668C14 12.5869 14 13.147 13.782 13.5748C13.5903 13.9511 13.2843 14.2571 12.908 14.4488C12.4802 14.6668 11.9201 14.6668 10.8 14.6668H5.2C4.0799 14.6668 3.51984 14.6668 3.09202 14.4488C2.71569 14.2571 2.40973 13.9511 2.21799 13.5748C2 13.147 2 12.5869 2 11.4668V5.86683M14 5.86683C14 4.74672 14 4.18667 13.782 3.75885C13.5903 3.38252 13.2843 3.07656 12.908 2.88482C12.4802 2.66683 11.9201 2.66683 10.8 2.66683H5.2C4.0799 2.66683 3.51984 2.66683 3.09202 2.88482C2.71569 3.07656 2.40973 3.38252 2.21799 3.75885C2 4.18667 2 4.74672 2 5.86683M10.6667 1.3335V2.66683M5.33333 1.3335V2.66683" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M4.66699 8.33301C4.77024 8.33308 4.84325 8.36517 4.90723 8.42871C4.96974 8.49087 5.00068 8.5617 5 8.66406C4.99925 8.77001 4.96705 8.84455 4.9043 8.9082C4.84422 8.96912 4.7732 9.00049 4.66797 9H4.66699C4.56224 9 4.48965 8.96839 4.42773 8.90625C4.36523 8.84349 4.33328 8.7706 4.33301 8.66602C4.33276 8.56256 4.36495 8.4903 4.42773 8.42773C4.49108 8.36478 4.5638 8.33301 4.66699 8.33301Z" stroke="white" stroke-width="0.666667"/>
<path d="M7.99902 8.33301C8.10227 8.33308 8.17528 8.36517 8.23926 8.42871C8.30178 8.49087 8.33271 8.5617 8.33203 8.66406C8.33128 8.77001 8.29909 8.84455 8.23633 8.9082C8.17625 8.96912 8.10524 9.00049 8 9H7.99902C7.89427 9 7.82169 8.96839 7.75977 8.90625C7.69726 8.84349 7.66531 8.7706 7.66504 8.66602C7.6648 8.56256 7.69698 8.4903 7.75977 8.42773C7.82311 8.36478 7.89584 8.33301 7.99902 8.33301Z" stroke="white" stroke-width="0.666667"/>
<path d="M11.335 8.33301C11.4382 8.33308 11.5112 8.36517 11.5752 8.42871C11.6377 8.49087 11.6686 8.5617 11.668 8.66406C11.6672 8.77001 11.635 8.84455 11.5723 8.9082C11.5122 8.96912 11.4412 9.00049 11.3359 9H11.335C11.2302 9 11.1576 8.96839 11.0957 8.90625C11.0332 8.84349 11.0013 8.7706 11.001 8.66602C11.0007 8.56256 11.0329 8.4903 11.0957 8.42773C11.1591 8.36478 11.2318 8.33301 11.335 8.33301Z" stroke="white" stroke-width="0.666667"/>
</svg>
''',
                                      ),
                                      4.horizontalSpace,
                                      Text(
                                        DateFormat(
                                          "EEE, MMM d",
                                        ).format(tour?.date ?? DateTime.now()),
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                      Container(
                                        height: 16.h,
                                        width: 1.w,
                                        margin: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        color: AppColors.lightText,
                                      ),
                                      SvgPicture.string(
                                        '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.9987 4.00016V8.00016L10.6654 9.3335M14.6654 8.00016C14.6654 11.6821 11.6806 14.6668 7.9987 14.6668C4.3168 14.6668 1.33203 11.6821 1.33203 8.00016C1.33203 4.31826 4.3168 1.3335 7.9987 1.3335C11.6806 1.3335 14.6654 4.31826 14.6654 8.00016Z" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      4.horizontalSpace,
                                      Text(
                                        DateFormat(
                                          "h:mm a",
                                        ).format(tour?.date ?? DateTime.now()),
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.textWhiteColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  12.verticalSpace,
                                  Row(
                                    children: [
                                      SvgPicture.string(
                                        '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 1.5C5.51562 1.5 3.5 3.41844 3.5 5.78125C3.5 8.5 6.5 12.8084 7.60156 14.2966C7.64729 14.3594 7.70722 14.4105 7.77646 14.4457C7.84571 14.481 7.9223 14.4994 8 14.4994C8.0777 14.4994 8.15429 14.481 8.22354 14.4457C8.29278 14.4105 8.35271 14.3594 8.39844 14.2966C9.5 12.8091 12.5 8.50219 12.5 5.78125C12.5 3.41844 10.4844 1.5 8 1.5Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 7.5C8.82843 7.5 9.5 6.82843 9.5 6C9.5 5.17157 8.82843 4.5 8 4.5C7.17157 4.5 6.5 5.17157 6.5 6C6.5 6.82843 7.17157 7.5 8 7.5Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                      ),
                                      4.horizontalSpace,
                                      Expanded(
                                        child: Text(
                                          tour?.property?.address ??
                                              "1241-123 Main Street Niagara falls, ON.",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.textWhiteColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                  ),
                ),
                24.verticalSpace,
                AppCommonTextButton(
                  text: AppLocalizations.of(context).identityVerificationDone,
                  onPressed: () {
                    final tourId = tour?.id;
                    if (tourId == null) {
                      Navigator.of(context).popUntil(
                        (route) =>
                            route.settings.name == AppRoutes.yourTourView,
                      );
                      return;
                    }
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => TourDetailsView(
                              tourId: tourId,
                              tourStatus: tour!.propertyScheduleStatus.name,
                              propertyId: tour!.propertyId,
                              imagePath: tour?.property?.thumbnailImage,
                            ),
                      ),
                      (route) =>
                          route.settings.name == AppRoutes.yourTourView ||
                          route.settings.name ==
                              AppRoutes.bottomNavigationBarView,
                    );
                  },
                  width: double.infinity,
                  height: 50.h,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
