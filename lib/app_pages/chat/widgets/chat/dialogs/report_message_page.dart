import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ReportMessageResult {
  final String reason;
  final String? additionalInfo;

  const ReportMessageResult({
    required this.reason,
    this.additionalInfo,
  });
}

const _messageReportReasons = [
  'Spam',
  'Phishing or security risk',
  'Inappropriate content or harassment',
  'Nudity or sexual activity',
  'Violence or graphic content',
  'Suicide, self-injury',
  'Something else',
];

class ReportMessagePage extends StatefulWidget {
  final String messageText;

  const ReportMessagePage({super.key, required this.messageText});

  @override
  State<ReportMessagePage> createState() => _ReportMessagePageState();
}

class _ReportMessagePageState extends State<ReportMessagePage> {
  String? _selectedReason;
  final _detailsController = TextEditingController();

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedReason == null) return;

    if (_selectedReason == 'Something else' &&
        _detailsController.text.trim().isEmpty) {
      return;
    }

    final details = _detailsController.text.trim();
    Navigator.pop(
      context,
      ReportMessageResult(
        reason: _selectedReason!,
        additionalInfo: details.isNotEmpty ? details : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = _selectedReason != null;
    final isSomethingElse = _selectedReason == 'Something else';
    final canSubmit =
        hasSelection &&
        (!isSomethingElse || _detailsController.text.trim().isNotEmpty);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.primaryColor,
            size: 20.sp,
          ),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context).chatReportTitle,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),
                  Text(
                    AppLocalizations.of(context).chatReportMessageHeading,
                    style: AppTextStyleSU.bold20(AppColors.primaryText),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppLocalizations.of(context).chatReportConfidentialNotice,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  SizedBox(height: 16.h),
                  // Message preview
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: AppColors.selectedBGColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      widget.messageText,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ..._messageReportReasons.map(_buildReasonTile),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
          // Submit button
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canSubmit ? _submit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    disabledBackgroundColor: AppColors.disableButtonColor,
                    foregroundColor: Colors.white,
                    disabledForegroundColor: AppColors.disableButtonTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    elevation: 0,
                  ),
                  child: Text(
                    AppLocalizations.of(context).chatSubmitReport,
                    style: AppTextStyleSU.semiBold16(
                      canSubmit
                          ? Colors.white
                          : AppColors.disableButtonTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonTile(String reason) {
    final isSelected = _selectedReason == reason;
    final isSomethingElse = reason == 'Something else';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              if (_selectedReason != reason) {
                _selectedReason = reason;
                _detailsController.clear();
              }
            });
          },
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reason,
                        style: AppTextStyleSU.medium16(
                          AppColors.primaryColor,
                        ),
                      ),
                      if (isSomethingElse)
                        Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).chatReportMoreInfoRequired,
                            style: AppTextStyleSU.regular12(
                              AppColors.secondaryText,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          isSelected
                              ? AppColors.primaryColor
                              : AppColors.secondaryText,
                      width: isSelected ? 6.w : 1.5.w,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isSelected)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: TextField(
              controller: _detailsController,
              maxLines: 3,
              minLines: 3,
              onChanged: (_) => setState(() {}),
              style: AppTextStyleSU.regular14(AppColors.primaryText),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).chatReportAddMoreDetails,
                hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.all(12.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.lightGrayBorderColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.lightGrayBorderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
