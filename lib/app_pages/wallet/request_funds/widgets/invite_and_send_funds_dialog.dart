import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class InviteAndSendFundsResult {
  final bool autoPay;

  const InviteAndSendFundsResult({required this.autoPay});
}

class InviteAndSendFundsDialog extends StatefulWidget {
  final String contactName;

  const InviteAndSendFundsDialog({super.key, required this.contactName});

  static Future<InviteAndSendFundsResult?> show(
    BuildContext context, {
    required String contactName,
  }) {
    return showGeneralDialog<InviteAndSendFundsResult>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).inviteAndSendFundsBarrierLabel,
      barrierColor: AppColors.primaryColor.withOpacity(0.5),
      pageBuilder:
          (_, __, ___) => InviteAndSendFundsDialog(contactName: contactName),
      transitionBuilder: (_, animation, __, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 4 * animation.value,
            sigmaY: 4 * animation.value,
          ),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  @override
  State<InviteAndSendFundsDialog> createState() =>
      _InviteAndSendFundsDialogState();
}

class _InviteAndSendFundsDialogState extends State<InviteAndSendFundsDialog> {
  bool _autoPay = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  Text(
                    'Invite ${widget.contactName} and send funds?',
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.bold20(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  Text(
                    'Automatically send funds to ${widget.contactName}\nupon signup, or opt out. We’ll remind you\nwhen they join.',
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.3),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: InkWell(
                onTap: () => setState(() => _autoPay = !_autoPay),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      _checkbox(_autoPay),
                      8.horizontalSpace,
                      Expanded(
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).inviteAndSendFundsSendOnSignup,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            8.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Text(
                          AppLocalizations.of(context).cancel,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap:
                          () => Navigator.of(
                            context,
                          ).pop(InviteAndSendFundsResult(autoPay: _autoPay)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Text(
                          AppLocalizations.of(context).inviteAndSendFundsProceed,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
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

  Widget _checkbox(bool selected) {
    if (selected) {
      return Container(
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          color: AppColors.primaryText,
          borderRadius: BorderRadius.circular(3.r),
        ),
        alignment: Alignment.center,
        child: SvgPicture.string(
          '''<svg width="14" height="14" viewBox="0 0 14 14" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.9 7.3L5.5 9.9L11.1 4.3" stroke="white" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
        ),
      );
    }
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryText, width: 1.5),
        borderRadius: BorderRadius.circular(3.r),
      ),
    );
  }
}
