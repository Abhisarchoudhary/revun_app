import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class TourSettings extends StatefulWidget {
  const TourSettings({super.key});

  static Route route() => MaterialPageRoute(
    builder: (context) => const TourSettings(),
    settings: RouteSettings(name: "/tour_settings"),
  );
  @override
  State<TourSettings> createState() => _TourSettingsState();
}

class _TourSettingsState extends State<TourSettings> {
  final List<bool> _dayEnabled = List.generate(7, (_) => true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).tourSettingsTitle,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                12.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: RichText(
                    text: TextSpan(
                      text: "Set your tour ",
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: "availability",
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                12.verticalSpace,
                Image.asset(
                  "assets/images/tour_settings.png",
                  width: getScreenWidth(),
                  height: 200,
                  fit: BoxFit.cover,
                ),
                24.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    "Tell us when your property is available for tours. Tenants can request times within these hours.",
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ),
                36.verticalSpace,
                _availabilityList(),
                110.verticalSpace,
              ],
            ),
          ),
          Column(
            children: [
              const Spacer(),
              Container(
                color: AppColors.textWhiteColor,
                child: SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "Save",
                      style: AppTextStyleSU.semiBold18(
                        AppColors.disableButtonTextColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _availabilityList() {
    final days = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"];

    return ListView.separated(
      itemCount: days.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemBuilder: (context, index) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _timeField(
                      label: index == 0 ? "Open time" : "",
                      time: "10:00 AM",
                      isActive: _dayEnabled[index],
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: _timeField(
                      label: index == 0 ? "Close time" : "",
                      time: "06:30 PM",
                      isActive: _dayEnabled[index],
                    ),
                  ),
                ],
              ),
            ),
            16.horizontalSpace,
            Column(
              children: [
                Text(
                  days[index],
                  style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                ),
                4.verticalSpace,
                Switch(
                  value: _dayEnabled[index],
                  onChanged: (value) {
                    setState(() {
                      _dayEnabled[index] = value;
                    });
                  },
                  activeThumbColor: AppColors.blueSegment,
                  activeTrackColor: Color(0xFFD6E5FB),
                  thumbIcon: MaterialStateProperty.resolveWith<Icon?>((states) {
                    if (states.contains(MaterialState.selected)) {
                      return const Icon(
                        Icons.check,
                        size: 14,
                        color: Colors.white,
                      );
                    }
                    return const Icon(
                      Icons.circle,
                      color: Colors.transparent,
                      size: 16,
                    );
                  }),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.disableButtonColor,
                  trackOutlineColor: MaterialStateProperty.all(
                    Colors.transparent,
                  ),
                  trackOutlineWidth: MaterialStateProperty.all(0),
                ),
              ],
            ),
          ],
        );
      },
      separatorBuilder: (context, index) => 24.verticalSpace,
    );
  }

  Widget _timeField({
    required String label,
    required String time,
    required bool isActive,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.activeBorderColor),
          ),
        if (label.isNotEmpty) 8.verticalSpace,
        Container(
          height: 40.h,
          padding: EdgeInsets.fromLTRB(16, 11, 8, 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: AppColors.backButtonBorderColor,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                time,
                style: AppTextStyleSU.regular16(
                  isActive
                      ? AppColors.primaryText
                      : AppColors.activeBorderColor,
                ),
              ),
              const Spacer(),
              SvgPicture.string(
                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 7.91406L10 12.9141L15 7.91406" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                colorFilter: ColorFilter.mode(
                  isActive
                      ? AppColors.primaryText
                      : AppColors.activeBorderColor,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
