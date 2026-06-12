import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class MapViewToggle extends StatelessWidget {
  final MapType selectedView;
  final ValueChanged<MapType> onChanged;

  const MapViewToggle({
    super.key,
    required this.selectedView,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (selectedView != MapType.none)
          _MapToggleButton(
            iconPath: ImagePath.threeDMapIcon,
            label: AppLocalizations.of(context).propertiesMapView3D,
            selected: selectedView == MapType.none,
            onTap: () => onChanged(MapType.none),
          ),
        if (selectedView != MapType.normal) 8.verticalSpace,
        if (selectedView != MapType.normal)
          _MapToggleButton(
            iconPath: ImagePath.mapIcon,
            label: AppLocalizations.of(context).propertiesMapViewMap,
            selected: selectedView == MapType.normal,
            onTap: () => onChanged(MapType.normal),
          ),
        if (selectedView != MapType.satellite) 8.verticalSpace,
        if (selectedView != MapType.satellite)
          _MapToggleButton(
            iconPath: ImagePath.satelliteMapIcon,
            label: AppLocalizations.of(context).propertiesMapViewSatellite,
            selected: selectedView == MapType.satellite,
            onTap: () => onChanged(MapType.satellite),
          ),
      ],
    );
  }
}

class _MapToggleButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MapToggleButton({
    required this.iconPath,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            height: 40.h,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color:
                  selected
                      ? AppColors.primaryColor
                      : AppColors.primaryColor.withAlpha(76),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: 98.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(iconPath, height: 20.h, width: 20.w),
                  6.horizontalSpace,
                  Text(
                    label,
                    style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MapControlButtons extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;
  final bool locationEnable;
  final List<String>? buttonItems;
  final GoogleMapController? googleMapController;
  const MapControlButtons({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.googleMapController,
    required this.locationEnable,
    this.buttonItems,
  });

  @override
  Widget build(BuildContext context) {
    final items = buttonItems ?? ['Local Info', 'Satellite', 'Draw'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12.w,
      children: [
        ...items.map(
          (label) => GestureDetector(
            onTap: () => onSelected(label),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  constraints: BoxConstraints(minWidth: 88.w),
                  decoration: ShapeDecoration(
                      color: selected == label
                              ? AppColors.newPrimaryColor
                              : Color(0xFF3D6195).withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 6,
                    children: [
                      SvgPicture.asset(_getIcon(label), height: 20.h, width: 20.w),
                      Text(
                        label,
                        style: AppTextStyleSU.semiBold14(
                            AppColors.textWhiteColor,
                            textHeight: 1.14
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )/*ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
                  constraints: BoxConstraints(
                    minWidth: 88.w
                  ),
                  decoration: BoxDecoration(
                    color: selected == label
                            ? AppColors.primaryColor
                            : AppColors.primaryColor.withOpacity(.3),
                    borderRadius: BorderRadius.all(Radius.circular(16.r)),
                    // border: Border.all(color: selected == label ? AppColors.primaryColor : AppColors.primaryColor.withOpacity(.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SvgPicture.asset(_getIcon(label), height: 20.h, width: 20.w),
                      // Icon(_getIcon(label), color: Colors.white, size: 16),
                      6.horizontalSpace,
                      Text(
                        label,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.textWhiteColor,
                          textHeight: 1.14
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )*/,
          ),
        ),
      ],
    );
  }

  String _getIcon(String label) {
    switch (label) {
      case 'Local Info':
        return ImagePath.localInfoIcon;
      case 'Map':
        return ImagePath.mapIcon;
      case 'Satellite':
        return ImagePath.satelliteMapIcon;
      case '3D':
        return ImagePath.threeDMapIcon;
      case 'Draw':
        return ImagePath.drawIcon;
      default:
        return ImagePath.localInfoIcon;
    }
  }
}
