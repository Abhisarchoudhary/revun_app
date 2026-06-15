import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/notice_terms_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class CounterNoticeView extends StatefulWidget {
  final String tenantStayId;
  final DateTime ownerTerminationDate;
  final void Function(BuildContext) onComplete;

  const CounterNoticeView({
    super.key,
    required this.tenantStayId,
    required this.ownerTerminationDate,
    required this.onComplete,
  });

  @override
  State<CounterNoticeView> createState() => _CounterNoticeViewState();
}

class _CounterNoticeViewState extends State<CounterNoticeView> {
  DateTime? _selectedDate;

  String _formatShort(DateTime date) =>
      DateFormat('EEE, MMM d, yyyy').format(date);

  String _formatLong(DateTime date) =>
      DateFormat('MMMM d, yyyy').format(date);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = now;
    final lastDate = now.add(const Duration(days: 365 * 2));

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? widget.ownerTerminationDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.newPrimaryColor,
              onPrimary: AppColors.textWhiteColor,
              onSurface: AppColors.primaryText,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.newPrimaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).counterNoticeTitle,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 120.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).counterNoticeMutualAgreement,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).counterNoticeFormN11,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            Image.asset(
              "assets/images/give_notice_date.png",
              height: 280.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                child: Container(
                  width: double.infinity,
                  color: Colors.white.withValues(alpha: 0.8),
                  padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).counterNoticeReviewDescription,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                        ).copyWith(height: 22 / 16),
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).counterNoticeYourTerminationDate,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                        ),
                      ),
                      8.verticalSpace,
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          width: double.infinity,
                          height: 50.h,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: AppColors.fieldBorderColor,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedDate != null
                                      ? _formatShort(_selectedDate!)
                                      : AppLocalizations.of(context).counterNoticeSelectDate,
                                  style: AppTextStyleSU.regular18(
                                    _selectedDate != null
                                        ? AppColors.primaryText
                                        : AppColors.subTextColor,
                                  ),
                                ),
                              ),
                              SvgPicture.string(_calendarSvg, width: 20.w, height: 20.w),
                            ],
                          ),
                        ),
                      ),
                      16.verticalSpace,
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          children: [
                            Text(
                              AppLocalizations.of(context).counterNoticeOwnerLeaseTerminationDate,
                              style: AppTextStyleSU.regular14(
                                AppColors.subTextColor,
                              ),
                            ),
                            8.horizontalSpace,
                            Expanded(
                              child: Text(
                                _formatLong(widget.ownerTerminationDate),
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.subTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: AppLocalizations.of(context).next,
            backgroundColor: AppColors.newPrimaryColor,
            isDisabled: _selectedDate == null,
            onPressed: () {
              if (_selectedDate == null) return;
              final newDate = _selectedDate!;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NoticeTermsView(
                    noticeType: NoticeType.n11,
                    terminationDate: newDate,
                    onSign: (ctx) async {
                      // Tenant counter-back: update the notice date + push a
                      // history row, then return to the stay screen.
                      await MyStaysService.respondToLeaveNotice(
                        tenantStayId: widget.tenantStayId,
                        status: 'COUNTERED',
                        moveOutDate: DateFormat('yyyy-MM-dd').format(newDate),
                      );
                      widget.onComplete(ctx);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static const String _calendarSvg = '''
<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.333 1.667V3.36M6.667 1.667V3.36M2.5 8.333H17.5M10.833 3.333H9.167C6.024 3.333 4.453 3.333 3.477 4.31C2.501 5.287 2.5 6.857 2.5 10V11.667C2.5 14.809 2.5 16.381 3.477 17.357C4.453 18.332 6.024 18.333 9.167 18.333H10.833C13.976 18.333 15.547 18.333 16.523 17.357C17.499 16.38 17.5 14.809 17.5 11.667V10C17.5 6.857 17.5 5.286 16.523 4.31C15.547 3.334 13.976 3.333 10.833 3.333Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.997 11.667H10.003M9.997 15H10.003M13.326 11.667H13.333M6.667 11.667H6.674M6.667 15H6.674" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
}
