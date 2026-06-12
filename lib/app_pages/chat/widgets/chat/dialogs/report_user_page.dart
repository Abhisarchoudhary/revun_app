import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ReportUserResult {
  final String reason;
  final String? additionalInfo;
  final bool blockUser;

  const ReportUserResult({
    required this.reason,
    this.additionalInfo,
    required this.blockUser,
  });
}

const _reportReasons = [
  'Scam or fraud',
  'Abusive and disrespectful',
  'Nudity or sexual activity',
  'Hate speech',
  'Violence or graphic content',
  'Selling illegal goods',
  'Pretending to be someone else',
  'Suicide, self-injury',
];

class ReportUserPage extends StatefulWidget {
  final String userName;

  const ReportUserPage({super.key, required this.userName});

  @override
  State<ReportUserPage> createState() => _ReportUserPageState();
}

class _ReportUserPageState extends State<ReportUserPage> {
  String? _selectedReason;
  final _detailsController = TextEditingController();
  bool _blockUser = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedReason == null) return;

    final details = _detailsController.text.trim();
    Navigator.pop(
      context,
      ReportUserResult(
        reason: _selectedReason!,
        additionalInfo: details.isNotEmpty ? details : null,
        blockUser: _blockUser,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = _selectedReason != null;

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
                    'Report ${widget.userName}',
                    style: AppTextStyleSU.bold20(AppColors.primaryText),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppLocalizations.of(context).chatReportConfidentialNotice,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  SizedBox(height: 24.h),
                  ..._reportReasons.map(_buildReasonTile),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
          // Block user checkbox + submit button
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => setState(() => _blockUser = !_blockUser),
                    borderRadius: BorderRadius.circular(8.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24.w,
                            height: 24.w,
                            child: Checkbox(
                              value: _blockUser,
                              onChanged:
                                  (value) => setState(
                                    () => _blockUser = value ?? false,
                                  ),
                              activeColor: AppColors.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              checkColor: AppColors.lightWhiteTextColor,
                              side: BorderSide(
                                color: AppColors.primaryColor,
                                width: 1.5.w,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            AppLocalizations.of(context).chatReportBlockTheUser,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: hasSelection ? _submit : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        disabledBackgroundColor: AppColors.disableButtonColor,
                        foregroundColor: Colors.white,
                        disabledForegroundColor:
                            AppColors.disableButtonTextColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        elevation: 0,
                      ),
                      child: Text(
                        AppLocalizations.of(context).chatSubmitReport,
                        style: AppTextStyleSU.semiBold16(
                          hasSelection
                              ? Colors.white
                              : AppColors.disableButtonTextColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonTile(String reason) {
    final isSelected = _selectedReason == reason;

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
                  child: Text(
                    reason,
                    style: AppTextStyleSU.medium16(AppColors.primaryColor),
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
              style: AppTextStyleSU.regular14(AppColors.primaryText),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).chatReportAddMoreDetails,
                hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.all(12.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.lightGrayBorderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: AppColors.lightGrayBorderColor),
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
