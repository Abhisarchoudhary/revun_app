import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/my_stays/give_notice/legal_notice_detail_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/my_stays/leave_notice.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LegalNoticesView extends StatefulWidget {
  /// Property the notices belong to. Required to query the leave-notices API.
  final String? propertyId;

  /// Tenant whose notices to load. Falls back to the logged-in user when null.
  final String? tenantId;

  const LegalNoticesView({
    super.key,
    this.propertyId,
    this.tenantId,
  });

  @override
  State<LegalNoticesView> createState() => _LegalNoticesViewState();
}

class _LegalNoticesViewState extends State<LegalNoticesView> {
  /// Maps a notice type to the bundled form PDF shown in the detail view.
  static const Map<String, String> _formPdfPaths = {
    'N9': 'assets/legal/form_400.pdf',
    'N11': 'assets/legal/form_410.pdf',
  };

  List<LeaveNotice> _notices = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotices();
  }

  Future<void> _fetchNotices() async {
    final tenantId = widget.tenantId?.isNotEmpty == true
        ? widget.tenantId!
        : (context.read<AuthCubit>().state.userData?.id ?? '');
    final propertyId = widget.propertyId ?? '';

    if (tenantId.isEmpty || propertyId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    final notices = await MyStaysService.getLeaveNotices(
      tenantId: tenantId,
      propertyId: propertyId,
    );
    if (!mounted) return;
    setState(() {
      _notices = notices;
      _isLoading = false;
    });
  }

  String _pdfPathFor(LeaveNotice notice) =>
      _formPdfPaths[notice.noticeType] ?? 'assets/legal/form_400.pdf';

  String _statusLabel(LeaveNotice notice) {
    final status = notice.status;
    if (status == null || status.isEmpty) {
      return AppLocalizations.of(context).legalNoticesStatusSent;
    }
    if (status.toUpperCase() == 'PENDING') {
      return AppLocalizations.of(context).legalNoticesStatusSent;
    }
    // Humanize e.g. "COUNTERED" → "Countered".
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  String _titleFor(LeaveNotice notice) {
    if (notice.noticeType == 'N9') {
      return AppLocalizations.of(context).legalNoticesN9Title;
    }
    return notice.noticeTypeLabel;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).legalNoticesTitle),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.newPrimaryColor,
              ),
            )
          : _notices.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: EdgeInsets.only(top: 4.h),
                  itemCount: _notices.length,
                  itemBuilder: (context, index) {
                    final notice = _notices[index];
                    return _buildNoticeItem(
                      context,
                      formCode: notice.noticeType ?? 'N9',
                      title: _titleFor(notice),
                      status: _statusLabel(notice),
                      date: notice.moveOutDateFormatted,
                      pdfPath: _pdfPathFor(notice),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Text(
          AppLocalizations.of(context).legalNoticesTitle,
          textAlign: TextAlign.center,
          style: AppTextStyleSU.regular16(AppColors.subTextColor),
        ),
      ),
    );
  }

  Widget _buildNoticeItem(
    BuildContext context, {
    required String formCode,
    required String title,
    required String status,
    required String date,
    required String pdfPath,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LegalNoticeDetailView(
              formCode: formCode,
              pdfPath: pdfPath,
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8.5.r),
              ),
              alignment: Alignment.center,
              child: Text(
                formCode,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText).copyWith(
                  letterSpacing: 0.32,
                ),
              ),
            ),
            16.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      Text(
                        status,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor,
                        ).copyWith(letterSpacing: 0.384),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Container(
                          width: 6.w,
                          height: 6.h,
                          decoration: BoxDecoration(
                            color: AppColors.subTextColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Text(
                        date,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor,
                        ).copyWith(letterSpacing: 0.384),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryText,
            ),
          ],
        ),
      ),
    );
  }
}
