import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class QuitFundRequestResult {
  final bool quit;
  final bool saveDraft;

  const QuitFundRequestResult({required this.quit, required this.saveDraft});
}

class QuitFundRequestDialog extends StatefulWidget {
  const QuitFundRequestDialog({super.key});

  static Future<QuitFundRequestResult?> show(BuildContext context) {
    return showDialog<QuitFundRequestResult>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      barrierDismissible: false,
      builder: (_) => const QuitFundRequestDialog(),
    );
  }

  @override
  State<QuitFundRequestDialog> createState() => _QuitFundRequestDialogState();
}

class _QuitFundRequestDialogState extends State<QuitFundRequestDialog> {
  bool _saveDraft = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: const SizedBox.expand(),
            ),
          ),
          Center(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Text(
                      AppLocalizations.of(context).quitFundRequestTitle,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                    ),
                  ),
                  12.verticalSpace,
                  Text(
                    AppLocalizations.of(context).quitFundRequestMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.4,
                    ),
                  ),
                  20.verticalSpace,
                  InkWell(
                    onTap: () => setState(() => _saveDraft = !_saveDraft),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 4.h,
                        horizontal: 6.w,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 22.w,
                            height: 22.w,
                            decoration: BoxDecoration(
                              color:
                                  _saveDraft
                                      ? AppColors.primaryText
                                      : Colors.white,
                              border: Border.all(
                                color:
                                    _saveDraft
                                        ? AppColors.primaryText
                                        : AppColors.primaryColor,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child:
                                _saveDraft
                                    ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16.r,
                                    )
                                    : null,
                          ),
                          12.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).quitFundRequestSaveDraft,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  20.verticalSpace,
                  Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed:
                            () => Navigator.of(context).pop(
                              const QuitFundRequestResult(
                                quit: false,
                                saveDraft: false,
                              ),
                            ),
                        child: Text(
                          AppLocalizations.of(context).cancel,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed:
                            () => Navigator.of(context).pop(
                              QuitFundRequestResult(
                                quit: true,
                                saveDraft: _saveDraft,
                              ),
                            ),
                        child: Text(
                          AppLocalizations.of(context).quitFundRequestQuit,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.errorTextColor,
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
