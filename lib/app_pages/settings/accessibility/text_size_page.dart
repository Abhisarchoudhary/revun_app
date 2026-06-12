import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class TextSizeScreen extends StatefulWidget {
  const TextSizeScreen({super.key});

  @override
  State<TextSizeScreen> createState() => _TextSizeScreenState();
}

class _TextSizeScreenState extends State<TextSizeScreen> {
  // Slider state: 0 to 6 (7 steps)
  double _sliderValue = 1.0;

  // Map slider value to text scale factor (0.8x to 1.4x)
  double get _textScaleFactor {
    // Base scale is 1.0 at index 1 (Default)
    // Index 0: 0.85
    // Index 1: 1.0
    // Index 2: 1.15 ... etc
    return 0.85 + (_sliderValue * 0.15);
  }

  String get _sizeLabel {
    final l10n = AppLocalizations.of(context);
    if (_sliderValue == 0) return l10n.textSizeSmall;
    if (_sliderValue == 1) return l10n.textSizeDefault;
    if (_sliderValue == 2) return l10n.textSizeMedium;
    if (_sliderValue == 3) return l10n.textSizeLarge;
    if (_sliderValue == 4) return l10n.textSizeExtraLarge;
    if (_sliderValue == 5) return l10n.textSizeHuge;
    return l10n.textSizeMaximum;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).textSizeTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- SLIDER SECTION ---
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dynamic Label ("Default")
                Text(
                  _sizeLabel,
                  style: AppTextStyleSU.bold24(AppColors.primaryText),
                ),
                10.verticalSpace,

                // Custom Slider Stack
                SizedBox(
                  height: 80.h,
                  child: Column(
                    // alignment: Alignment.center,
                    children: [
                      // 1. The Dots (Ticks) Row

                      // 2. The Slider
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 2,
                          activeTrackColor: AppColors.primaryColor,
                          inactiveTrackColor: const Color(0xFFE4E9F2),
                          thumbColor: Colors.white,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 14,
                            elevation: 4,
                            pressedElevation: 6,
                          ),
                          overlayColor: AppColors.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          // Hide default ticks because we made custom ones
                          tickMarkShape: SliderTickMarkShape.noTickMark,
                        ),
                        child: Slider(
                          value: _sliderValue,
                          min: 0,
                          max: 4,
                          divisions: 4,
                          onChanged: (val) {
                            setState(() {
                              _sliderValue = val;
                            });
                          },
                        ),
                      ),
                      10.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                        ), // Align with track
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(5, (index) {
                            return Container(
                              width: 8.w,
                              height: 8.h,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE4E9F2), // Light grey dots
                                shape: BoxShape.circle,
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          40.verticalSpace,

          // --- DEMO SECTION ---
          // We wrap this section in MediaQuery to apply the text scale
          MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(_textScaleFactor)),
            child: Expanded(child: ourOwnerWidget()),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Text(value, style: AppTextStyleSU.semiBold16(AppColors.primaryText)),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.subTextColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
          ],
        ),
      ],
    );
  }
}

ourOwnerWidget() {
  return InkWell(
    onTap: () {
      // Navigator.push(context, MaterialPageRoute(builder: (context) => OwnerProfileScreen(),));
    },
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Demo", style: AppTextStyleSU.bold16(AppColors.subTextColor2)),
          24.verticalSpace,
          Row(
            children: [
              Stack(
                children: [
                  // CircleAvatar(
                  //   backgroundImage: AssetImage(ImagePath.profileImage1),
                  //   radius: 60,
                  // ),
                  Container(
                    height: 120.h,
                    width: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(ImagePath.profileImageRounded),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 4,
                    child: SvgIcon(
                      assetPath: ImagePath.verifiedBlueIcon,
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                ],
              ),
              16.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 22.verticalSpace,
                  Text(
                    "Mark A",
                    style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
                  ),
                  8.verticalSpace,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 11.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backButtonBGColor,
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          ImagePath.chatBottomIcon,
                          height: 21.h,
                          width: 21.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primaryColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        11.horizontalSpace,
                        Text(
                          "Chat",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          32.verticalSpace,
          IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Navigator.push(context, MaterialPageRoute(builder: (context) => OwnerProfileScreen(isReviews: true,),));
                    },
                    child: Column(
                      children: [
                        Text(
                          "4.7",
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                        ),
                        8.verticalSpace,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          textBaseline: TextBaseline.ideographic,
                          children: [
                            SvgPicture.asset(
                              ImagePath.starOutLineIcon,
                              height: 14.h,
                              width: 14.w,
                            ),
                            4.horizontalSpace,
                            Padding(
                              padding: const EdgeInsets.only(top: 3.0),
                              child: Text(
                                "Rating",
                                style: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 12),
                  width: 1,
                  color: AppColors.lightGrayBorderColor,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "1358",
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                      8.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            ImagePath.pointIcon,
                            height: 16,
                            width: 16,
                          ),
                          4.horizontalSpace,
                          Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: Text(
                              "Points",
                              style: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 12),
                  width: 1,
                  color: AppColors.lightGrayBorderColor,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Navigator.push(context, MaterialPageRoute(builder: (context) => OwnerPropertiesPage(),));
                    },
                    child: Column(
                      children: [
                        Text(
                          "6",
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                        ),
                        8.verticalSpace,
                        Row(
                          children: [
                            SvgPicture.asset(
                              ImagePath.homeBottomIcon,
                              height: 16,
                              width: 16,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF99A1AF),
                                BlendMode.srcIn,
                              ),
                            ),
                            4.horizontalSpace,
                            Padding(
                              padding: const EdgeInsets.only(top: 3.0),
                              child: Text(
                                "Properties",
                                style: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
