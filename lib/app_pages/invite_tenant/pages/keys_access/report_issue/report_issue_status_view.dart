import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/report_issue/report_issue_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

enum ReportIssueStage { submitted, inspect, inProgress, complete }

class ReportIssueStatusView extends StatefulWidget {
  final String label;
  final String subtitle;

  const ReportIssueStatusView({
    super.key,
    required this.type,
    required this.label,
    required this.subtitle,
    this.stage = ReportIssueStage.submitted,
    this.workOrderId,
    this.tenantStayId,
    this.propertyId,
  });

  final ReportIssueType type;
  final ReportIssueStage stage;

  /// The created work order (for status timeline + rating wiring) and the
  /// stay/property it belongs to (so "report another issue" keeps context).
  final String? workOrderId;
  final String? tenantStayId;
  final String? propertyId;

  static const Color _primary = Color(0xFF001D3D);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _blue = Color(0xFF176FEB);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _iconBg = Color(0xFFF6F7F8);
  static const Color _muted = Color(0xFF99A1AF);
  static const Color _activePillBg = Color(0x1A176FEB);

  static const String _submittedIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.0013 18.3327C14.6037 18.3327 18.3346 14.6017 18.3346 9.99935C18.3346 5.39698 14.6037 1.66602 10.0013 1.66602C5.39893 1.66602 1.66797 5.39698 1.66797 9.99935C1.66797 14.6017 5.39893 18.3327 10.0013 18.3327Z" stroke="white" stroke-width="1.33333" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10 6.66602V9.99935" stroke="white" stroke-width="1.33333" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10 13.334H10.0083" stroke="white" stroke-width="1.33333" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _inspectIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.1667 14.1667L17.5 17.5M15.8333 9.16667C15.8333 7.39856 15.131 5.70286 13.8807 4.45262C12.6305 3.20238 10.9348 2.5 9.16667 2.5C7.39856 2.5 5.70286 3.20238 4.45262 4.45262C3.20238 5.70286 2.5 7.39856 2.5 9.16667C2.5 10.9348 3.20238 12.6305 4.45262 13.8807C5.70286 15.131 7.39856 15.8333 9.16667 15.8333C10.9348 15.8333 12.6305 15.131 13.8807 13.8807C15.131 12.6305 15.8333 10.9348 15.8333 9.16667Z" stroke="#99A1AF" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.91 6.25C7.31333 6.28583 6.93333 6.38583 6.66 6.65917C6.385 6.93333 6.28583 7.31333 6.25 7.91M10.4233 6.25C11.02 6.28583 11.4 6.38583 11.6733 6.65917C11.9483 6.93333 12.0475 7.31333 12.0833 7.91M12.0767 10.5183C12.0358 11.0608 11.9325 11.415 11.6742 11.6742C11.4 11.9475 11.02 12.0475 10.4233 12.0833M7.91 12.0833C7.31333 12.0475 6.93333 11.9475 6.66 11.6742C6.40083 11.415 6.2975 11.0608 6.25667 10.5175" stroke="#99A1AF" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _toolIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.99935 4.99935L8.74935 8.74935M4.99935 4.99935H2.49935L1.66602 2.49935L2.49935 1.66602L4.99935 2.49935V4.99935ZM16.0485 2.28353L13.8588 4.47321C13.5288 4.80322 13.3638 4.96823 13.302 5.1585C13.2476 5.32587 13.2476 5.50616 13.302 5.67353C13.3638 5.8638 13.5288 6.02881 13.8588 6.35882L14.0565 6.55654C14.3866 6.88655 14.5516 7.05156 14.7418 7.11338C14.9092 7.16777 15.0895 7.16777 15.2569 7.11338C15.4471 7.05156 15.6121 6.88655 15.9422 6.55654L17.9904 4.50828C18.211 5.04509 18.3327 5.63301 18.3327 6.24935C18.3327 8.78065 16.2807 10.8327 13.7493 10.8327C13.4442 10.8327 13.146 10.8029 12.8575 10.746C12.4524 10.6661 12.2498 10.6261 12.127 10.6384C11.9965 10.6514 11.9321 10.6709 11.8164 10.7328C11.7076 10.7911 11.5985 10.9002 11.3802 11.1185L5.41602 17.0827C4.72566 17.773 3.60637 17.773 2.91602 17.0827C2.22566 16.3923 2.22566 15.273 2.91602 14.5827L8.88021 8.61849C9.09849 8.4002 9.20764 8.29106 9.26586 8.18226C9.32776 8.06658 9.34734 8.00224 9.36035 7.87169C9.37258 7.74889 9.33263 7.54633 9.25274 7.14122C9.19584 6.85273 9.16602 6.55452 9.16602 6.24935C9.16602 3.71804 11.218 1.66602 13.7493 1.66602C14.5873 1.66602 15.3727 1.89087 16.0485 2.28353ZM9.99939 12.4993L14.5827 17.0826C15.273 17.7729 16.3923 17.7729 17.0827 17.0826C17.773 16.3922 17.773 15.2729 17.0827 14.5826L13.3121 10.8121C13.0452 10.7868 12.7849 10.7387 12.5333 10.6696C12.2091 10.5806 11.8535 10.6452 11.6157 10.883L9.99939 12.4993Z" stroke="#99A1AF" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _checkIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6.24935 9.99935L8.74935 12.4993L13.7493 7.49935M18.3327 9.99935C18.3327 14.6017 14.6017 18.3327 9.99935 18.3327C5.39698 18.3327 1.66602 14.6017 1.66602 9.99935C1.66602 5.39698 5.39698 1.66602 9.99935 1.66602C14.6017 1.66602 18.3327 5.39698 18.3327 9.99935Z" stroke="#99A1AF" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _calendarIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.5 7.33268H2.5M17.5 7.33268V14.3327C17.5 15.7328 17.5 16.4329 17.2275 16.9677C16.9878 17.4381 16.6054 17.8205 16.135 18.0602C15.6002 18.3327 14.9001 18.3327 13.5 18.3327H6.5C5.09987 18.3327 4.3998 18.3327 3.86502 18.0602C3.39462 17.8205 3.01217 17.4381 2.77248 16.9677C2.5 16.4329 2.5 15.7328 2.5 14.3327V7.33268M17.5 7.33268C17.5 5.93255 17.5 5.23249 17.2275 4.69771C16.9878 4.2273 16.6054 3.84485 16.135 3.60517C15.6002 3.33268 14.9001 3.33268 13.5 3.33268H6.5C5.09987 3.33268 4.3998 3.33268 3.86502 3.60517C3.39462 3.84485 3.01217 4.2273 2.77248 4.69771C2.5 5.23249 2.5 5.93255 2.5 7.33268M13.3333 1.66602V3.33268M6.66667 1.66602V3.33268" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.83301 10.333C5.98339 10.333 6.09613 10.381 6.19238 10.4766C6.28728 10.5708 6.33407 10.6814 6.33301 10.8311C6.33191 10.984 6.2838 11.0976 6.18945 11.1934C6.09773 11.2864 5.9876 11.3337 5.83496 11.333H5.83301C5.68133 11.3329 5.57026 11.2853 5.47656 11.1914C5.38218 11.0967 5.33346 10.9846 5.33301 10.833C5.33265 10.6825 5.38075 10.5711 5.47559 10.4766C5.57108 10.3814 5.68276 10.3331 5.83301 10.333Z" stroke="#6A7282" stroke-width="0.666667"/>
<path d="M9.99902 10.333C10.1494 10.333 10.2621 10.381 10.3584 10.4766C10.4533 10.5708 10.5001 10.6814 10.499 10.8311C10.4979 10.984 10.4498 11.0976 10.3555 11.1934C10.2637 11.2864 10.1536 11.3337 10.001 11.333H9.99902C9.84734 11.3329 9.73627 11.2853 9.64258 11.1914C9.5482 11.0967 9.49948 10.9846 9.49902 10.833C9.49867 10.6825 9.54676 10.5711 9.6416 10.4766C9.73709 10.3814 9.84877 10.3331 9.99902 10.333Z" stroke="#6A7282" stroke-width="0.666667"/>
<path d="M14.167 10.333C14.3174 10.333 14.4301 10.381 14.5264 10.4766C14.6213 10.5708 14.6681 10.6814 14.667 10.8311C14.6659 10.984 14.6178 11.0976 14.5234 11.1934C14.4317 11.2864 14.3216 11.3337 14.1689 11.333H14.167C14.0153 11.3329 13.9042 11.2853 13.8105 11.1914C13.7162 11.0967 13.6674 10.9846 13.667 10.833C13.6666 10.6825 13.7147 10.5711 13.8096 10.4766C13.9051 10.3814 14.0167 10.3331 14.167 10.333Z" stroke="#6A7282" stroke-width="0.666667"/>
</svg>''';

  static const String _clockIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_31035_83994)">
<path d="M9.99935 4.99935V9.99935L13.3327 11.666M18.3327 9.99935C18.3327 14.6017 14.6017 18.3327 9.99935 18.3327C5.39698 18.3327 1.66602 14.6017 1.66602 9.99935C1.66602 5.39698 5.39698 1.66602 9.99935 1.66602C14.6017 1.66602 18.3327 5.39698 18.3327 9.99935Z" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_31035_83994">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>''';

  static const String _flagIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.02402 21.0001C5.04303 19.2641 5.04303 17.5541 5.03601 15.9201M5.03601 15.9201C5.01201 10.4611 4.91201 5.86209 5.19401 4.04309C5.56001 1.67909 9.39201 3.83009 13.9691 5.59809L16.032 6.48809C17.55 7.14109 19.7181 8.30409 18.7651 9.66109C18.3731 10.2201 17.5591 10.8601 16.0571 11.5671L5.03601 15.9201Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _arrowRight =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 6L15 12L9 18" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  @override
  State<ReportIssueStatusView> createState() => _ReportIssueStatusViewState();
}

class _ReportIssueStatusViewState extends State<ReportIssueStatusView> {
  int get _stageIndex => ReportIssueStage.values.indexOf(widget.stage);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).reportIssueTitle,
          style: AppTextStyleSU.semiBold16(ReportIssueStatusView._primary),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _statusCard(),
            ),
            24.verticalSpace,
            _anotherIssueRow(context),
          ],
        ),
      ),
    );
  }

  Widget _statusCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        border: Border.all(color: ReportIssueStatusView._border, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _timeline(),
          16.verticalSpace,
          _issueHeader(),
          16.verticalSpace,
          _workerRow(),
        ],
      ),
    );
  }

  Widget _timeline() {
    final steps = [
      _Step(
        AppLocalizations.of(context).reportIssueStageSubmitted,
        ReportIssueStatusView._submittedIcon,
      ),
      _Step(
        AppLocalizations.of(context).reportIssueStageInspect,
        ReportIssueStatusView._inspectIcon,
      ),
      _Step(
        AppLocalizations.of(context).reportIssueStageInProgress,
        ReportIssueStatusView._toolIcon,
      ),
      _Step(
        AppLocalizations.of(context).reportIssueStageComplete,
        ReportIssueStatusView._checkIcon,
      ),
    ];
    return SizedBox(
      height: 54.h,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 50.w,
            right: 50.w,
            top: 16.h,
            child: Container(height: 4.h, color: ReportIssueStatusView._iconBg),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (i) {
              final active = i <= _stageIndex;
              return _stepNode(steps[i], active);
            }),
          ),
        ],
      ),
    );
  }

  Widget _stepNode(_Step step, bool active) {
    return SizedBox(
      width: 67.w,
      child: Column(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color:
                  active
                      ? ReportIssueStatusView._blue
                      : ReportIssueStatusView._iconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SvgPicture.string(
              active ? step.activeIcon : step.icon,
              width: 20.w,
              height: 20.w,
            ),
          ),
          4.verticalSpace,
          Text(
            step.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Helvetica',
              fontWeight: FontWeight.w400,
              fontSize: 12.sp,
              height: 14 / 12,
              color:
                  active
                      ? ReportIssueStatusView._blue
                      : ReportIssueStatusView._muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _issueHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: AppTextStyleSU.regular16(
                  ReportIssueStatusView._primary,
                ).copyWith(height: 22 / 16),
              ),
            ),
            8.horizontalSpace,
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: ReportIssueStatusView._activePillBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                AppLocalizations.of(context).reportIssueStatusActive,
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontWeight: FontWeight.w700,
                  fontSize: 12.sp,
                  height: 16 / 12,
                  letterSpacing: 0.42,
                  color: ReportIssueStatusView._blue,
                ),
              ),
            ),
          ],
        ),
        4.verticalSpace,
        Text(
          widget.subtitle,
          style: TextStyle(
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.w400,
            fontSize: 14.sp,
            height: 20 / 14,
            color: ReportIssueStatusView._subtext,
          ),
        ),
      ],
    );
  }

  Widget _workerRow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _avatar(),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Anthony M",
                  style: TextStyle(
                    fontFamily: 'Helvetica',
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    height: 16 / 16,
                    color: ReportIssueStatusView._primary,
                  ),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(context).reportIssueStatusHandyWorker,
                  style: TextStyle(
                    fontFamily: 'Helvetica',
                    fontWeight: FontWeight.w400,
                    fontSize: 14.sp,
                    height: 16 / 14,
                    color: ReportIssueStatusView._subtext,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _iconText(ReportIssueStatusView._calendarIcon, "Thu, May 15"),
              4.verticalSpace,
              _iconText(ReportIssueStatusView._clockIcon, "10:30 PM"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    return SizedBox(
      width: 48.w,
      height: 48.w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: Image.asset(
              ImagePath.profileImageRounded,
              width: 48.w,
              height: 48.w,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 16.w,
              height: 16.w,
              decoration: BoxDecoration(
                color: ReportIssueStatusView._blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.check, color: Colors.white, size: 9.w),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconText(String icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.string(icon, width: 20.w, height: 20.w),
        8.horizontalSpace,
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.w400,
            fontSize: 14.sp,
            height: 20 / 14,
            color: ReportIssueStatusView._primary,
          ),
        ),
      ],
    );
  }

  Widget _anotherIssueRow(BuildContext context) {
    return InkWell(
      onTap: () => _openAnotherIssue(context),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            SizedBox(
              width: 48.w,
              height: 48.w,
              child: Center(
                child: SvgPicture.string(
                  ReportIssueStatusView._flagIcon,
                  width: 24.w,
                  height: 24.w,
                ),
              ),
            ),
            Expanded(
              child: Text(
                AppLocalizations.of(context).reportIssueStatusHaveAnotherIssue,
                style: AppTextStyleSU.regular16(
                  ReportIssueStatusView._primary,
                ).copyWith(height: 22 / 16),
              ),
            ),
            SvgPicture.string(
              ReportIssueStatusView._arrowRight,
              width: 24.w,
              height: 24.w,
            ),
          ],
        ),
      ),
    );
  }

  void _openAnotherIssue(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReportIssueView(
          tenantStayId: widget.tenantStayId,
          propertyId: widget.propertyId,
        ),
      ),
    );
  }
}

class _Step {
  final String label;
  final String icon;
  final String activeIcon;

  const _Step(this.label, this.icon, {String? activeIcon})
    : activeIcon = activeIcon ?? icon;
}
