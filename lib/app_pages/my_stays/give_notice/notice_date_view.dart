import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/move_out_reason_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class NoticeDateView extends StatefulWidget {
  final NoticeType noticeType;
  final Offer offer;

  const NoticeDateView({super.key, required this.noticeType, required this.offer});

  @override
  State<NoticeDateView> createState() => _NoticeDateViewState();
}

class _NoticeDateViewState extends State<NoticeDateView> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.noticeType == NoticeType.n9) {
      _selectedDate = _n9Dates.first;
    } else {

      _selectedDate = DateTime.now().add(const Duration(days: 60));
    }
  }

  List<DateTime> get _n9Dates {
    final now = DateTime.now();
    return List.generate(3, (i) {
      final month = DateTime(now.year, now.month + i + 2, 1);
      return DateTime(month.year, month.month, 0);
    });
  }

  String _formatShort(DateTime date) {
    return DateFormat('EEE, MMM dd, yyyy').format(date);
  }

  DateTime get _oneYearFromNow {
    final now = DateTime.now();
    return DateTime(now.year + 1, now.month, now.day);
  }

  String _formatLong(DateTime date) {
    return DateFormat('EEE, MMMM dd, yyyy').format(date);
  }

  void _showN8BottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).noticeDateSelectTerminationDate,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                ..._n9Dates.map(
                  (date) => InkWell(
                    onTap: () {
                      setState(() {
                        _selectedDate = date;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.fieldBorderColor,
                            width: 1.w,
                          ),
                        ),
                      ),
                      child: Text(
                        _formatLong(date),
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                    ),
                  ),
                ),
                16.verticalSpace,
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showN11DatePicker() async {
    final now = DateTime.now();
    final firstDate = now.add(const Duration(days: 60));
    final lastDate = now.add(const Duration(days: 365));

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? firstDate,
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
                foregroundColor: AppColors.primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _onDateTap() {
    if (widget.noticeType == NoticeType.n9) {
      _showN8BottomSheet();
    } else {
      _showN11DatePicker();
    }
  }

  static const String _calendarSvg = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16 2V4.03519M8 2V4.03498M3 10H21M13 4H11C7.229 4 5.343 4 4.172 5.172C3.001 6.344 3 8.229 3 12V14C3 17.771 3 19.657 4.172 20.828C5.344 21.999 7.229 22 11 22H13C16.771 22 18.657 22 19.828 20.828C20.999 19.656 21 17.771 21 14V12C21 8.229 21 6.343 19.828 5.172C18.656 4.001 16.771 4 13 4Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.996 14H12.004M11.996 18H12.004M15.991 14H16M8 14H8.009M8 18H8.009" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final bool isN9 = widget.noticeType == NoticeType.n9;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).noticeDateGiveNotice),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: AppLocalizations.of(context).continueButton,
            backgroundColor: AppColors.newPrimaryColor,
            isDisabled: _selectedDate == null,
            onPressed: () {
              if (_selectedDate != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => MoveOutReasonView(
                          noticeType: widget.noticeType,
                          terminationDate: _selectedDate!,
                          offer: widget.offer,
                        ),
                  ),
                );
              }
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Padding(
                padding: EdgeInsets.only(top: 24.h),
                child: RichText(
                  text: TextSpan(
                    text: isN9
                        ? AppLocalizations.of(context).noticeDateStandardNotice
                        : AppLocalizations.of(context)
                            .noticeDateMutualAgreement,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text: isN9
                            ? AppLocalizations.of(context).noticeDateFormN9
                            : AppLocalizations.of(context).noticeDateFormN11,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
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
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).noticeDateYourTerminationDate,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                  8.verticalSpace,
                  GestureDetector(
                    onTap: _onDateTap,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.fieldBorderColor,
                          width: 1.5.w,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedDate != null
                                ? _formatShort(_selectedDate!)
                                : AppLocalizations.of(context)
                                    .noticeDateSelectDate,
                            style:
                                _selectedDate != null
                                    ? AppTextStyleSU.regular16(
                                      AppColors.primaryText,
                                    )
                                    : AppTextStyleSU.regular16(
                                      AppColors.subTextColor,
                                    ),
                          ),
                          isN9
                              ? Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.subTextColor,
                                size: 24.w,
                              )
                              : SvgPicture.string(
                                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_32354_140004)">
<path d="M17.5 7.33341H2.5M17.5 7.33341V14.3334C17.5 15.7335 17.5 16.4336 17.2275 16.9684C16.9878 17.4388 16.6054 17.8212 16.135 18.0609C15.6002 18.3334 14.9001 18.3334 13.5 18.3334H6.5C5.09987 18.3334 4.3998 18.3334 3.86502 18.0609C3.39462 17.8212 3.01217 17.4388 2.77248 16.9684C2.5 16.4336 2.5 15.7335 2.5 14.3334V7.33341M17.5 7.33341C17.5 5.93328 17.5 5.23322 17.2275 4.69844C16.9878 4.22803 16.6054 3.84558 16.135 3.6059C15.6002 3.33341 14.9001 3.33341 13.5 3.33341H6.5C5.09987 3.33341 4.3998 3.33341 3.86502 3.6059C3.39462 3.84558 3.01217 4.22803 2.77248 4.69844C2.5 5.23322 2.5 5.93328 2.5 7.33341M13.3333 1.66675V3.33341M6.66667 1.66675V3.33341" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.83301 10.417C5.96213 10.417 6.0538 10.4558 6.13379 10.5352C6.21207 10.6129 6.25084 10.702 6.25 10.8301C6.24906 10.9625 6.20833 11.0552 6.12988 11.1348C6.05479 11.2109 5.96651 11.2506 5.83496 11.25H5.83301C5.70232 11.2499 5.61246 11.2103 5.53516 11.1328C5.45692 11.0543 5.4173 10.9629 5.41699 10.832C5.41675 10.7029 5.45577 10.6133 5.53418 10.5352C5.61342 10.4562 5.70392 10.4171 5.83301 10.417Z" stroke="#001D3D" stroke-width="0.833333"/>
<path d="M9.99902 10.417C10.1282 10.417 10.2198 10.4558 10.2998 10.5352C10.3781 10.6129 10.4169 10.702 10.416 10.8301C10.4151 10.9625 10.3743 11.0552 10.2959 11.1348C10.2208 11.2109 10.1325 11.2506 10.001 11.25H9.99902C9.86834 11.2499 9.77848 11.2103 9.70117 11.1328C9.62294 11.0543 9.58332 10.9629 9.58301 10.832C9.58277 10.7029 9.62178 10.6133 9.7002 10.5352C9.77943 10.4562 9.86994 10.4171 9.99902 10.417Z" stroke="#001D3D" stroke-width="0.833333"/>
<path d="M14.167 10.417C14.2961 10.417 14.3878 10.4558 14.4678 10.5352C14.5461 10.6129 14.5848 10.702 14.584 10.8301C14.583 10.9625 14.5423 11.0552 14.4639 11.1348C14.3888 11.2109 14.3005 11.2506 14.1689 11.25H14.167C14.0363 11.2499 13.9464 11.2103 13.8691 11.1328C13.7909 11.0543 13.7513 10.9629 13.751 10.832C13.7507 10.7029 13.7898 10.6133 13.8682 10.5352C13.9474 10.4562 14.0379 10.4171 14.167 10.417Z" stroke="#001D3D" stroke-width="0.833333"/>
</g>
<defs>
<clipPath id="clip0_32354_140004">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                              ),
                        ],
                      ),
                    ),
                  ),
                  if (isN9 && _selectedDate != null) ...[
                    24.verticalSpace,
                    _buildLegalDateInfoCard(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalDateInfoCard() {
    final bool isN9 = widget.noticeType == NoticeType.n9;
    final descriptionText =
        isN9
            ? AppLocalizations.of(context).noticeDateLegalDescriptionN9
            : AppLocalizations.of(context).noticeDateLegalDescriptionN11;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.errorTextColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.string(_calendarSvg, width: 24.w, height: 24.w),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).noticeDateLegalTerminationDate,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                10.verticalSpace,
                Text(
                  descriptionText,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                  ).copyWith(height: 1.2),
                ),
                10.verticalSpace,
                Text(
                  _formatLong(_oneYearFromNow),
                  style: AppTextStyleSU.regular18(AppColors.errorTextColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
