import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/report_issue/report_issue_status_view.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum ReportIssueType {
  lockboxEmpty,
  lockboxMalfunction,
  keyDamaged,
  lostKeys,
  keysMismatch,
}

class _IssueOption {
  final ReportIssueType type;
  final String title;
  final String subtitle;
  final String icon;

  const _IssueOption({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class ReportIssueView extends StatefulWidget {
  const ReportIssueView({super.key, this.tenantStayId, this.propertyId});

  /// The stay/property this issue is reported against — used to create the
  /// REPORT_ISSUE work order.
  final String? tenantStayId;
  final String? propertyId;

  @override
  State<ReportIssueView> createState() => _ReportIssueViewState();
}

class _ReportIssueViewState extends State<ReportIssueView> {
  final Color _primary = AppColors.primaryColor;

  final Color _subtext = AppColors.subTextColor;

  final Color _offWhite = AppColors.dividerColor;

  final String _lockIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 19.8H17.0071M17.0071 18V16.2M21 18C21 18.5253 20.8965 19.0454 20.6955 19.5307C20.4945 20.016 20.1999 20.457 19.8284 20.8284C19.457 21.1999 19.016 21.4945 18.5307 21.6955C18.0454 21.8965 17.5253 22 17 22C16.4747 22 15.9546 21.8965 15.4693 21.6955C14.984 21.4945 14.543 21.1999 14.1716 20.8284C13.8001 20.457 13.5055 20.016 13.3045 19.5307C13.1035 19.0454 13 18.5253 13 18C13 16.9391 13.4214 15.9217 14.1716 15.1716C14.9217 14.4214 15.9391 14 17 14C18.0609 14 19.0783 14.4214 19.8284 15.1716C20.5786 15.9217 21 16.9391 21 18Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
<path d="M11.5 21.999L11 22C9.415 22 7.976 21.966 6.56 21.9C4.876 21.824 3.493 20.515 3.268 18.845C3.12 17.755 3 16.638 3 15.5C3 14.362 3.121 13.245 3.268 12.155C3.493 10.485 4.876 9.176 6.56 9.099C7.976 9.034 9.415 9 11 9C12.585 9 14.024 9.034 15.44 9.1C16.896 9.166 18.048 10.154 18.5 11.5" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
<path d="M6.5 9V6.5C6.5 5.30653 6.97411 4.16193 7.81802 3.31802C8.66193 2.47411 9.80653 2 11 2C12.1935 2 13.3381 2.47411 14.182 3.31802C15.0259 4.16193 15.5 5.30653 15.5 6.5V9" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  final String _keySnapped =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.7718 7.49653L18.1638 8.20658" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.8369 13.621L9.34116 17.1665L7.62977 17.4638L7.92714 19.1752L6.21575 19.4726L6.51312 21.184L3.94604 21.63L3.5 19.0629L8.82378 11.5" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.6728 8.99109C11.6495 7.86642 11.9908 6.76438 12.6456 5.8497C13.3004 4.93502 14.2337 4.25679 15.3058 3.91638C16.378 3.57596 17.5316 3.59164 18.5941 3.96106C19.6566 4.33049 20.5711 5.03383 21.2008 5.96597C21.8305 6.8981 22.1417 8.00901 22.0879 9.13263C22.034 10.2563 21.618 11.3323 20.902 12.1999C20.186 13.0676 19.2084 13.6802 18.1154 13.9463C17.0225 14.2124 15.8727 14.1177 14.838 13.6763C14.1351 13.3761 13.5321 12.9392 13.0458 12.4105" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.24438 9.74384L3.86328 9.84766M5.94853 6.05067L4.89798 5.14888M9.50025 4.7929L9.39666 3.41479" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  final String _keyIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.4001 4.80078L16.2001 6.08526M15.2907 12.4221C16.4156 12.4218 17.5102 12.0574 18.4109 11.3835C19.3116 10.7095 19.97 9.76221 20.2878 8.68311C20.6055 7.604 20.5656 6.45104 20.1739 5.39652C19.7822 4.342 19.0597 3.44255 18.1145 2.83258C17.1693 2.22262 16.0521 1.93488 14.9299 2.01239C13.8077 2.08989 12.7406 2.52847 11.8882 3.26258C11.0359 3.99668 10.444 4.98691 10.2009 6.08526C9.95789 7.18361 10.0768 8.33112 10.5399 9.3563L4 15.8962V18.5017H6.60554V16.7647H8.34256V15.0277H10.0796L13.1454 11.9618C13.8003 12.2571 14.5264 12.4221 15.2907 12.4221Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.51829 18.6675L7.19265 21.1842L9.7094 20.5099L9.25983 18.832L10.9377 18.3825L10.4881 16.7046L12.1659 16.2551L14.3338 12.5002" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  final String _arrowRight =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9 6L15 12L9 18" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  late List<_IssueOption> _options;
  bool _submitting = false;

  /// Backend `issue_type` value for [type].
  String _issueTypeValue(ReportIssueType type) {
    switch (type) {
      case ReportIssueType.lockboxEmpty:
        return 'LOCKBOX_EMPTY';
      case ReportIssueType.lockboxMalfunction:
        return 'LOCKBOX_MALFUNCTION';
      case ReportIssueType.keyDamaged:
        return 'KEY_SNAPPED';
      case ReportIssueType.lostKeys:
        return 'LOST_KEYS';
      case ReportIssueType.keysMismatch:
        return 'KEYS_MISMATCH';
    }
  }

  String labelFor(ReportIssueType type) =>
      _options.firstWhere((o) => o.type == type).title;

  String subtitleFor(ReportIssueType type) =>
      _options.firstWhere((o) => o.type == type).subtitle;

  List<_IssueOption> _buildOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      _IssueOption(
        type: ReportIssueType.lockboxEmpty,
        title: l10n.reportIssueLockboxEmptyTitle,
        subtitle: l10n.reportIssueLockboxEmptySubtitle,
        icon: _lockIcon,
      ),
      _IssueOption(
        type: ReportIssueType.lockboxMalfunction,
        title: l10n.reportIssueLockboxMalfunctionTitle,
        subtitle: l10n.reportIssueLockboxMalfunctionSubtitle,
        icon: _lockIcon,
      ),
      _IssueOption(
        type: ReportIssueType.keyDamaged,
        title: l10n.reportIssueKeyDamagedTitle,
        subtitle: l10n.reportIssueKeyDamagedSubtitle,
        icon: _keySnapped,
      ),
      _IssueOption(
        type: ReportIssueType.lostKeys,
        title: l10n.reportIssueLostKeysTitle,
        subtitle: l10n.reportIssueLostKeysSubtitle,
        icon: _keyIcon,
      ),
      _IssueOption(
        type: ReportIssueType.keysMismatch,
        title: l10n.reportIssueKeysMismatchTitle,
        subtitle: l10n.reportIssueKeysMismatchSubtitle,
        icon: _keyIcon,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    _options = _buildOptions(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).reportIssueTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).reportIssueSelectAnIssue,
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w700,
                      fontSize: 20.sp,
                      height: 24 / 20,
                      color: _primary,
                    ),
                  ),
                  10.verticalSpace,
                  Text(
                    AppLocalizations.of(context).reportIssueSelectIssueSubtitle,
                    style: AppTextStyleSU.regular16(
                      _subtext,
                    ).copyWith(height: 22.4 / 16),
                  ),
                ],
              ),
            ),
            16.verticalSpace,
                ..._options.map((o) => _row(context, o)),
              ],
            ),
          ),
          if (_submitting)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0x0D000000),
                child: Center(
                  child: SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: AppLoader(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, _IssueOption o) {
    return InkWell(
      onTap: () => _open(context, o.type),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: _offWhite,
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: SvgPicture.string(o.icon, width: 24.w, height: 24.w),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.title,
                    style: AppTextStyleSU.regular16(
                      _primary,
                    ).copyWith(height: 22 / 16),
                  ),
                  4.verticalSpace,
                  Text(
                    o.subtitle,
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w400,
                      fontSize: 14.sp,
                      height: 20 / 14,
                      color: _subtext,
                    ),
                  ),
                ],
              ),
            ),
            8.horizontalSpace,
            SvgPicture.string(_arrowRight, width: 24.w, height: 24.w),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, ReportIssueType type) async {
    if (_submitting) return;

    // Create the REPORT_ISSUE work order (status SUBMITTED) when this stay is
    // backed by real data; otherwise proceed in placeholder mode.
    String? workOrderId;
    final stayId = widget.tenantStayId;
    if (stayId != null && stayId.isNotEmpty) {
      setState(() => _submitting = true);
      final response = await MyStaysService.createKeyWorkOrder(
        tenantStayId: stayId,
        type: 'REPORT_ISSUE',
        issueType: _issueTypeValue(type),
        scopeOfWork: labelFor(type),
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      // On failure BaseService shows an error toast; stay on this screen.
      if (response == null) return;
      final data = response['data'];
      workOrderId = data is Map<String, dynamic>
          ? data['id']?.toString()
          : response['id']?.toString();
    }

    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => ReportIssueStatusView(
              type: type,
              label: labelFor(type),
              subtitle: subtitleFor(type),
              workOrderId: workOrderId,
              tenantStayId: widget.tenantStayId,
              propertyId: widget.propertyId,
            ),
      ),
    );
  }
}
