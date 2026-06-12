import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class DeleteChatResult {
  final bool deleteDocumentsAndMedia;
  const DeleteChatResult({required this.deleteDocumentsAndMedia});
}

class DeleteChatDialog extends StatefulWidget {
  const DeleteChatDialog({super.key});

  @override
  State<DeleteChatDialog> createState() => _DeleteChatDialogState();
}

class _DeleteChatDialogState extends State<DeleteChatDialog> {
  bool _deleteDocumentsAndMedia = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                AppLocalizations.of(context).chatDeleteChatTitle,
                style: AppTextStyleSU.bold18(AppColors.primaryText),
              ),
            ),
            SizedBox(height: 8.h),
            Center(
              child: Text(
                AppLocalizations.of(context).chatDeleteChatMessage,
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 20.h),
            InkWell(
              onTap: () => setState(
                () => _deleteDocumentsAndMedia = !_deleteDocumentsAndMedia,
              ),
              borderRadius: BorderRadius.circular(8.r),
              child: Row(
                children: [
                  SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: Checkbox(
                      value: _deleteDocumentsAndMedia,
                      onChanged: (value) => setState(
                        () => _deleteDocumentsAndMedia = value ?? false,
                      ),
                      activeColor: AppColors.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      side: BorderSide(
                        color: AppColors.secondaryText,
                        width: 1.5.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    AppLocalizations.of(context).chatDeleteDocumentsAndMedia,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context).cancel,
                    style: AppTextStyleSU.medium14(AppColors.primaryText),
                  ),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  onPressed: () => Navigator.pop(
                    context,
                    DeleteChatResult(
                      deleteDocumentsAndMedia: _deleteDocumentsAndMedia,
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).chatDelete,
                    style: AppTextStyleSU.medium14(AppColors.errorColor),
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
