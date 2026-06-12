import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

class WalletTutorialCoach {
  final GlobalKey duesKey;
  final GlobalKey walletCardKey;
  final GlobalKey bannerKey;

  late TutorialCoachMark _tutorialCoachMark;

  WalletTutorialCoach({
    required this.duesKey,
    required this.walletCardKey,
    required this.bannerKey,
  });

  bool get shouldShow =>
      !PreferencesManager.getBool(PreferencesKeys.walletOnboardingSeen);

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
        PreferencesManager.setBool(PreferencesKeys.walletOnboardingSeen, true);
      },
      onSkip: () {
        PreferencesManager.setBool(PreferencesKeys.walletOnboardingSeen, true);
        return true;
      },
    );

    _tutorialCoachMark.show(context: context);
  }

  List<TargetFocus> _createTargets(BuildContext context) {
    return [
      _buildTarget(
        key: duesKey,
        index: 1,
        title: AppLocalizations.of(context).commonWalletTutorialDuesTitle,
        description:
            AppLocalizations.of(context).commonWalletTutorialDuesDescription,
        contentAlign: ContentAlign.bottom,
        alignment: Alignment.topCenter,
      ),
      _buildTarget(
        key: walletCardKey,
        index: 2,
        title:
            AppLocalizations.of(context).commonWalletTutorialPersonalWalletTitle,
        description: AppLocalizations.of(
          context,
        ).commonWalletTutorialPersonalWalletDescription,
        contentAlign: ContentAlign.top,
        alignment: Alignment.bottomCenter,
      ),
      _buildTarget(
        key: bannerKey,
        index: 3,
        title: AppLocalizations.of(context).commonWalletTutorialLoansTitle,
        description:
            AppLocalizations.of(context).commonWalletTutorialLoansDescription,
        contentAlign: ContentAlign.bottom,
        isLast: true,
        alignment: Alignment.topCenter,
      ),
    ];
  }

  TargetFocus _buildTarget({
    required GlobalKey key,
    required int index,
    required String title,
    required String description,
    required ContentAlign contentAlign,
    bool isLast = false,
    required Alignment alignment,
  }) {
    return TargetFocus(
      identify: 'wallet_target_$index',
      keyTarget: key,
      shape: ShapeLightFocus.RRect,
      radius: 8,
      paddingFocus: 8,
      enableOverlayTab: false,
      enableTargetTab: false,
      contents: [
        TargetContent(
          align: contentAlign,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          builder: (context, controller) {
            return _TutorialTooltip(
              index: index,
              total: 3,
              title: title,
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
  final String title;
  final String description;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final Alignment alignment;

  const _TutorialTooltip({
    required this.index,
    required this.total,
    required this.title,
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
        width: 300.w,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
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
            Text(
              description,
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 1.4,
              ),
            ),
            16.verticalSpace,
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
                              AppColors.primaryColor,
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
                              AppColors.primaryColor,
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
