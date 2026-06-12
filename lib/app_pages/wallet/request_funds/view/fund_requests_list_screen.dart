import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wallet/request_funds/models/fund_request_item.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_recipient.dart';
import 'package:revun/app_pages/wallet/request_funds/view/request_funds_screen.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class FundRequestsListScreen extends StatefulWidget {
  const FundRequestsListScreen({super.key});

  @override
  State<FundRequestsListScreen> createState() => _FundRequestsListScreenState();
}

class _FundRequestsListScreenState extends State<FundRequestsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  late final List<FundRequestItem> _all;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    _all = [
      FundRequestItem(
        id: 'fr_1',
        counterparty: const RequestRecipient(
          id: 'u_john',
          name: 'John D',
          avatarUrl: ImagePath.profileImage1,
        ),
        amount: 1200.50,
        reason: 'Monthly rent share',
        timestamp: today.add(const Duration(hours: 10, minutes: 22)),
        status: FundRequestStatus.unfinished,
        direction: FundRequestDirection.outgoing,
      ),
      FundRequestItem(
        id: 'fr_2',
        counterparty: const RequestRecipient(
          id: 'u_amelia',
          name: 'Amelia W',
          avatarUrl: ImagePath.profileImage2,
        ),
        amount: 500.00,
        timestamp: yesterday.add(const Duration(hours: 9, minutes: 41)),
        status: FundRequestStatus.received,
        direction: FundRequestDirection.incoming,
      ),
      FundRequestItem(
        id: 'fr_3',
        counterparty: const RequestRecipient(
          id: 'u_amelia',
          name: 'Amelia W',
          avatarUrl: ImagePath.profileImage2,
        ),
        amount: 500.00,
        reason: 'Utilities',
        timestamp: yesterday.add(const Duration(hours: 9, minutes: 12)),
        status: FundRequestStatus.unpaid,
        direction: FundRequestDirection.outgoing,
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<FundRequestItem> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all
        .where((i) => i.counterparty.name.toLowerCase().contains(q))
        .toList();
  }

  Map<String, List<FundRequestItem>> get _sectioned {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final out = <String, List<FundRequestItem>>{};
    for (final item in _filtered) {
      final d = DateTime(
        item.timestamp.year,
        item.timestamp.month,
        item.timestamp.day,
      );
      final label =
          d == today
              ? AppLocalizations.of(context).fundRequestsToday
              : d == yesterday
              ? AppLocalizations.of(context).fundRequestsYesterday
              : _formatDate(d);
      out.putIfAbsent(label, () => []).add(item);
    }
    return out;
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }

  String _formatTime(DateTime d) {
    final h = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    final m = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '${h.toString().padLeft(2, '0')}:$m $period';
  }

  String _formatMoney(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '\$$whole.${parts[1]}';
  }

  void _openRequest(FundRequestItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => RequestFundsScreen(
              recipient: item.counterparty,
              initialAmount: item.amount,
              initialReason: item.reason,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = _sectioned;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).fundRequestsTitle),
      body: Column(
        children: [
          _searchAndFilter(),
          Expanded(
            child:
                sections.isEmpty
                    ? Center(
                      child: Text(
                        AppLocalizations.of(context).fundRequestsEmpty,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                    )
                    : ListView(
                      padding: EdgeInsets.only(bottom: 24.h),
                      children: [
                        for (final entry in sections.entries) ...[
                          _sectionTitle(entry.key),
                          ...entry.value.map(_row),
                        ],
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  Widget _searchAndFilter() => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 4.h),
    child: Row(
      children: [
        Expanded(
          child: Container(
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.dividerColor,
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: Row(
              children: [
                SvgPicture.string(
                  '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 17L11.6667 11.6667M1 7.22222C1 8.03934 1.16094 8.84845 1.47364 9.60336C1.78633 10.3583 2.24466 11.0442 2.82245 11.622C3.40023 12.1998 4.08617 12.6581 4.84108 12.9708C5.596 13.2835 6.40511 13.4444 7.22222 13.4444C8.03934 13.4444 8.84845 13.2835 9.60336 12.9708C10.3583 12.6581 11.0442 12.1998 11.622 11.622C12.1998 11.0442 12.6581 10.3583 12.9708 9.60336C13.2835 8.84845 13.4444 8.03934 13.4444 7.22222C13.4444 6.40511 13.2835 5.596 12.9708 4.84108C12.6581 4.08617 12.1998 3.40023 11.622 2.82245C11.0442 2.24466 10.3583 1.78633 9.60336 1.47364C8.84845 1.16094 8.03934 1 7.22222 1C6.40511 1 5.596 1.16094 4.84108 1.47364C4.08617 1.78633 3.40023 2.24466 2.82245 2.82245C2.24466 3.40023 1.78633 4.08617 1.47364 4.84108C1.16094 5.596 1 6.40511 1 7.22222Z" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                8.horizontalSpace,
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context).search,
                      hintStyle: AppTextStyleSU.regular16(
                        AppColors.secondaryText,
                      ),
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        8.horizontalSpace,
        Container(
          width: 48.w,
          height: 48.h,
          decoration: BoxDecoration(
            color: AppColors.dividerColor,
            borderRadius: BorderRadius.circular(40.r),
          ),
          child: Center(
            child: Transform.flip(
              flipY: true,
              child: SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.25 12.0001L8.895 12.0001M4.534 12.0001H2.75M4.534 12.0001C4.534 12.5783 4.76368 13.1328 5.17251 13.5416C5.58134 13.9504 6.13583 14.1801 6.714 14.1801C7.29217 14.1801 7.84666 13.9504 8.25549 13.5416C8.66432 13.1328 8.894 12.5783 8.894 12.0001C8.894 11.4219 8.66432 10.8674 8.25549 10.4586C7.84666 10.0498 7.29217 9.82011 6.714 9.82011C6.13583 9.82011 5.58134 10.0498 5.17251 10.4586C4.76368 10.8674 4.534 11.4219 4.534 12.0001ZM21.25 5.39311H15.502M15.502 5.39311C15.502 4.8148 15.2718 4.25969 14.8628 3.85076C14.4539 3.44184 13.8993 3.21211 13.321 3.21211C12.7428 3.21211 12.1883 3.44279 11.7795 3.85162C11.3707 4.26045 11.141 4.81494 11.141 5.39311M15.502 5.39311C15.502 5.97141 15.2718 6.52553 14.8628 6.93446C14.4539 7.34338 13.8993 7.57311 13.321 7.57311C12.7428 7.57311 12.1883 7.34343 11.7795 6.9346C11.3707 6.52577 11.141 5.97128 11.141 5.39311M11.141 5.39311L2.75 5.39311M21.25 18.6071L18.145 18.6071M13.784 18.6071H2.75M13.784 18.6071C13.784 19.1853 14.0137 19.7398 14.4225 20.1486C14.8313 20.5574 15.3858 20.7871 15.964 20.7871C16.2503 20.7871 16.5338 20.7307 16.7983 20.6212C17.0627 20.5116 17.3031 20.351 17.5055 20.1486C17.7079 19.9462 17.8685 19.7058 17.9781 19.4414C18.0876 19.1769 18.144 18.8934 18.144 18.6071C18.144 18.3208 18.0876 18.0373 17.9781 17.7729C17.8685 17.5084 17.7079 17.268 17.5055 17.0656C17.3031 16.8632 17.0627 16.7026 16.7983 16.5931C16.5338 16.4835 16.2503 16.4271 15.964 16.4271C15.3858 16.4271 14.8313 16.6568 14.4225 17.0656C14.0137 17.4744 13.784 18.0289 13.784 18.6071Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round"/>
</svg>''',
                width: 22.w,
                height: 22.w,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String label) => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 4.h),
    child: Text(label, style: AppTextStyleSU.bold16(AppColors.secondaryText)),
  );

  Widget _row(FundRequestItem item) {
    return InkWell(
      onTap: () => _openRequest(item),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(item.counterparty),
            8.horizontalSpace,
            Expanded(
              child: Text(
                _headline(item),
                style: AppTextStyleSU.regular18(
                  AppColors.primaryText,
                ).copyWith(height: 1.3),
              ),
            ),
            16.horizontalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(item.timestamp),
                  style: AppTextStyleSU.regular12(AppColors.secondaryText),
                ),
                13.verticalSpace,
                Text(
                  _statusLabel(item.status),
                  style: AppTextStyleSU.regular14(_statusColor(item.status)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _headline(FundRequestItem item) {
    final amount = _formatMoney(item.amount);
    final name = item.counterparty.name;
    if (item.direction == FundRequestDirection.incoming) {
      switch (item.status) {
        case FundRequestStatus.received:
          return '$name sent $amount';
        default:
          return '$name requested $amount';
      }
    }
    switch (item.status) {
      case FundRequestStatus.unfinished:
        return 'Requesting $amount from $name';
      case FundRequestStatus.sent:
        return 'Sent $amount to $name';
      default:
        return 'Requested $amount from $name';
    }
  }

  String _statusLabel(FundRequestStatus s) {
    switch (s) {
      case FundRequestStatus.unfinished:
        return AppLocalizations.of(context).fundRequestsStatusUnfinished;
      case FundRequestStatus.received:
        return AppLocalizations.of(context).fundRequestsStatusReceived;
      case FundRequestStatus.unpaid:
        return AppLocalizations.of(context).fundRequestsStatusUnpaid;
      case FundRequestStatus.sent:
        return AppLocalizations.of(context).fundRequestsStatusSent;
    }
  }

  Color _statusColor(FundRequestStatus s) {
    switch (s) {
      case FundRequestStatus.received:
        return AppColors.verifyColor;
      case FundRequestStatus.unpaid:
        return AppColors.errorTextColor;
      case FundRequestStatus.unfinished:
      case FundRequestStatus.sent:
        return AppColors.secondaryText;
    }
  }

  Widget _avatar(RequestRecipient r) => Container(
    width: 44.w,
    height: 44.w,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.backButtonBGColor,
    ),
    clipBehavior: Clip.antiAlias,
    child:
        r.avatarUrl != null
            ? (r.avatarUrl!.startsWith('http')
                ? Image.network(
                  r.avatarUrl!,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Icon(
                        Icons.person,
                        color: AppColors.secondaryText,
                        size: 22.r,
                      ),
                )
                : Image.asset(r.avatarUrl!, fit: BoxFit.cover))
            : Icon(Icons.person, color: AppColors.secondaryText, size: 22.r),
  );
}
