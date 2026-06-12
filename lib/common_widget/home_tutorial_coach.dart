import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

class HomeTutorialCoach {
  final GlobalKey homesTabKey;
  final GlobalKey toursTabKey;
  final GlobalKey mapButtonKey;
  final GlobalKey filterButtonKey;
  final GlobalKey wishlistButtonKey;
  final GlobalKey calendarButtonKey;

  late TutorialCoachMark _tutorialCoachMark;

  HomeTutorialCoach({
    required this.homesTabKey,
    required this.toursTabKey,
    required this.mapButtonKey,
    required this.filterButtonKey,
    required this.wishlistButtonKey,
    required this.calendarButtonKey,
  });

  bool get shouldShow =>
      !PreferencesManager.getBool(PreferencesKeys.homeOnboardingSeen);

  void show(BuildContext context) {
    if (!shouldShow) return;

    _tutorialCoachMark = TutorialCoachMark(
      targets: _createTargets(context),
      colorShadow: AppColors.primaryColor,
      opacityShadow: 0.85,
      imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      hideSkip: true,
      pulseEnable: false,
      onFinish: () {
        PreferencesManager.setBool(PreferencesKeys.homeOnboardingSeen, true);
      },
      onSkip: () {
        PreferencesManager.setBool(PreferencesKeys.homeOnboardingSeen, true);
        return true;
      },
    );

    _tutorialCoachMark.show(context: context);
  }

  List<TargetFocus> _createTargets(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      _buildTarget(
        key: homesTabKey,
        index: 1,
        titlePrefix: l10n.commonTutorialFindPrefix,
        titleHighlight: l10n.commonTutorialHomesHighlight,
        description: l10n.commonTutorialFindHomesDescription,
        contentAlign: ContentAlign.top,
        shape: ShapeLightFocus.RRect,
        alignment: Alignment.centerLeft,
      ),
      _buildTarget(
        key: toursTabKey,
        index: 2,
        titlePrefix: l10n.commonTutorialWatchPropertyPrefix,
        titleHighlight: l10n.commonTutorialToursHighlight,
        description: l10n.commonTutorialWatchToursDescription,
        contentAlign: ContentAlign.top,
        shape: ShapeLightFocus.RRect,
        alignment: Alignment.bottomCenter,
      ),
      _buildTarget(
        key: mapButtonKey,
        index: 3,
        titlePrefix: l10n.commonTutorialHomesOnPrefix,
        titleHighlight: l10n.commonTutorialMapHighlight,
        description: l10n.commonTutorialMapDescription,
        contentAlign: ContentAlign.bottom,
        shape: ShapeLightFocus.RRect,
        alignment: Alignment.topLeft,
      ),
      _buildTarget(
        key: filterButtonKey,
        index: 4,
        titlePrefix: l10n.commonTutorialRentalPrefix,
        titleHighlight: l10n.commonTutorialPreferencesHighlight,
        description: l10n.commonTutorialPreferencesDescription,
        contentAlign: ContentAlign.bottom,
        shape: ShapeLightFocus.RRect,
        alignment: Alignment.topRight,
      ),
      _buildTarget(
        key: wishlistButtonKey,
        index: 5,
        titlePrefix: l10n.commonTutorialViewPrefix,
        titleHighlight: l10n.commonTutorialSavedHighlight,
        titleSuffix: l10n.commonTutorialSavedHomesSuffix,
        description: l10n.commonTutorialSavedDescription,
        contentAlign: ContentAlign.bottom,
        shape: ShapeLightFocus.RRect,
        alignment: Alignment.topCenter,
      ),
      _buildTarget(
        key: calendarButtonKey,
        index: 6,
        titlePrefix: l10n.commonTutorialYourEventsPrefix,
        titleHighlight: l10n.commonTutorialCalendarHighlight,
        description: l10n.commonTutorialCalendarDescription,
        contentAlign: ContentAlign.bottom,
        isLast: true,
        shape: ShapeLightFocus.RRect,
        alignment: Alignment.topRight,
      ),
    ];
  }

  TargetFocus _buildTarget({
    required GlobalKey key,
    required int index,
    required String titlePrefix,
    required String titleHighlight,
    required String description,
    required ContentAlign contentAlign,
    String? titleSuffix,
    bool isLast = false,
    ShapeLightFocus shape = ShapeLightFocus.RRect,
    required Alignment alignment,
  }) {
    return TargetFocus(
      identify: 'target_$index',
      keyTarget: key,
      shape: shape,
      radius: 12,
      paddingFocus: 8,
      enableOverlayTab: false,
      enableTargetTab: false,
      contents: [
        TargetContent(
          align: contentAlign,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          builder: (context, controller) {
            return _TutorialTooltip(
              index: index,
              total: 6,
              titlePrefix: titlePrefix,
              titleHighlight: titleHighlight,
              titleSuffix: titleSuffix,
              description: description,
              isLast: isLast,
              onSkip: () => controller.skip(),
              onNext: () => controller.next(),
              alignment: alignment,
            );
          },
        ),
      ],
    );
  }
}

class _TutorialTooltip extends StatelessWidget {
  final int index;
  final int total;
  final String titlePrefix;
  final String titleHighlight;
  final String? titleSuffix;
  final String description;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final Alignment alignment;

  const _TutorialTooltip({
    required this.index,
    required this.total,
    required this.titlePrefix,
    required this.titleHighlight,
    this.titleSuffix,
    required this.description,
    required this.isLast,
    required this.onSkip,
    required this.onNext,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 272.w,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: title + counter
            Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: titlePrefix,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryColor,
                          ),
                        ),
                        TextSpan(
                          text: titleHighlight,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                        if (titleSuffix != null)
                          TextSpan(
                            text: titleSuffix,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                8.horizontalSpace,
                Text(
                  '$index / $total',
                  style: AppTextStyleSU.regular16(AppColors.secondaryText),
                ),
              ],
            ),
            16.verticalSpace,
            // Description
            Text(
              description,
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 1.4,
              ),
            ),
            16.verticalSpace,
            // Action buttons
            Row(
              children: [
                if (!isLast) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: onSkip,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).commonSkip,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  8.horizontalSpace,
                  Expanded(
                    child: GestureDetector(
                      onTap: onNext,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).commonNext,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.newPrimaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else
                  Expanded(
                    child: GestureDetector(
                      onTap: onSkip,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).commonDone,
                            style: AppTextStyleSU.bold16(
                              AppColors.newPrimaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
