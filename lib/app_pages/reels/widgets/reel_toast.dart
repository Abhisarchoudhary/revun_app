import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Bottom toast for reel save/unsave (Figma 2055-16813): a blurred navy pill
/// holding a [message] and an optional Undo action ([actionLabel]/[onAction]).
/// Floats above the reel CTA buttons and auto-dismisses after [duration].
void showReelToast(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final overlay = Overlay.of(context);
  final bottomInset = MediaQuery.of(context).viewPadding.bottom;
  late OverlayEntry entry;
  Timer? timer;

  void dismiss() {
    timer?.cancel();
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 0,
      right: 0,
      bottom: bottomInset + 90.h,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 8.w,
                  top: 15.h,
                  bottom: 15.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
                    ),
                    if (actionLabel != null) ...[
                      8.horizontalSpace,
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          dismiss();
                          onAction?.call();
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 8.h,
                          ),
                          child: Text(
                            actionLabel,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  timer = Timer(duration, dismiss);
}
