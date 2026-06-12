import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/app_pages/my_stays/current_stay_view.dart';
import 'package:revun/app_pages/my_stays/payment/payment_models.dart';
import 'package:revun/app_pages/my_stays/payment/payment_screen.dart';
import 'package:revun/app_pages/my_stays/payment/payment_success_screen.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

import '../../utils/svg_icon.dart';

enum TransactionType { deposit, payment, posted }

class TransactionItem {
  final String title;
  final String subtitle;
  final DateTime time;
  final double amount;
  final TransactionType type;
  final String avatar;
  final bool isAutoPay;

  TransactionItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.amount,
    required this.type,
    required this.avatar,
    this.isAutoPay = false,
  });
}

class TxFilter {
  final TransactionType? type;
  final DateTime? from;
  final DateTime? till;
  final double? min;
  final double? max;
  final bool hideAutoPay;

  const TxFilter({
    this.type,
    this.from,
    this.till,
    this.min,
    this.max,
    this.hideAutoPay = false,
  });

  const TxFilter.empty()
    : type = null,
      from = null,
      till = null,
      min = null,
      max = null,
      hideAutoPay = false;
}

class TransactionView extends StatefulWidget {
  final bool embedded;

  const TransactionView({super.key, this.embedded = false});

  @override
  State<TransactionView> createState() => _TransactionViewState();
}

class _FinancialOverviewInfoDialog extends StatelessWidget {
  const _FinancialOverviewInfoDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).transactionOverviewInfoIntro,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryText,
                    ).copyWith(height: 22.4 / 16),
                  ),
                  16.verticalSpace,
                  _bullet(
                    bold: AppLocalizations.of(context).transactionDeposits,
                    rest:
                        AppLocalizations.of(context).transactionOverviewInfoDepositsDesc,
                  ),
                  16.verticalSpace,
                  _bullet(
                    bold: AppLocalizations.of(context).transactionPayments,
                    rest:
                        AppLocalizations.of(context).transactionOverviewInfoPaymentsDesc,
                  ),
                  16.verticalSpace,
                  _bullet(
                    bold: AppLocalizations.of(context).transactionPostedItems,
                    rest:
                        AppLocalizations.of(context).transactionOverviewInfoPostedDesc,
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).transactionOverviewInfoUnpaidNote,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryText,
                    ).copyWith(height: 22.4 / 16),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                ),
                child: Text(
                  AppLocalizations.of(context).close,
                  style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bullet({required String bold, required String rest}) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8.h, right: 8.w),
            child: Container(
              width: 4.w,
              height: 4.w,
              decoration: BoxDecoration(
                color: AppColors.primaryText,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: bold,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryText,
                    ).copyWith(height: 22.4 / 16),
                  ),
                  TextSpan(
                    text: rest,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 22.4 / 16),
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

class _TransactionViewState extends State<TransactionView> {
  TransactionType? _selectedFilter;
  TxFilter _filter = const TxFilter.empty();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const Color _muted = Color(0xFF99A1AF);
  static const Color _layer1 = Color(0xFFF9FAFB);

  late final List<TransactionItem> _allTransactions = [
    TransactionItem(
      title: "Ami T",
      subtitle: "Key deposit",
      time: DateTime.now().copyWith(hour: 11, minute: 12),
      amount: 250,
      type: TransactionType.payment,
      avatar: "assets/my_stays/profile1.png",
    ),
    TransactionItem(
      title: "John D",
      subtitle: "Rent - Dec 2025",
      time: DateTime.now()
          .subtract(const Duration(days: 1))
          .copyWith(hour: 19, minute: 20),
      amount: 1650,
      type: TransactionType.payment,
      avatar: "assets/my_stays/profile1.png",
    ),
    TransactionItem(
      title: "Emily C",
      subtitle: "Last month's rent",
      time: DateTime.now()
          .subtract(const Duration(days: 1))
          .copyWith(hour: 19, minute: 20),
      amount: 1650,
      type: TransactionType.payment,
      avatar: "assets/my_stays/profile2.png",
    ),
    TransactionItem(
      title: "Tony S",
      subtitle: "Security deposit",
      time: DateTime.now()
          .subtract(const Duration(days: 2))
          .copyWith(hour: 9, minute: 30),
      amount: 1900,
      type: TransactionType.deposit,
      avatar: "assets/my_stays/profile2.png",
    ),
    TransactionItem(
      title: "422 Cherry Street",
      subtitle: "Last month's rent",
      time: DateTime(2025, 12, 15, 19, 20),
      amount: 1650,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
    TransactionItem(
      title: "422 Cherry Street",
      subtitle: "First month's rent",
      time: DateTime(2025, 12, 15, 19, 20),
      amount: 2650,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
    TransactionItem(
      title: "422 Cherry Street",
      subtitle: "Rent - Dec 2025",
      time: DateTime(2025, 12, 15, 19, 20),
      amount: 1650,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
    TransactionItem(
      title: "422 Cherry Street",
      subtitle: "Key deposit",
      time: DateTime(2025, 12, 15, 19, 20),
      amount: 250,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
  ];

  double _totalFor(TransactionType type) => _allTransactions
      .where((tx) => tx.type == type)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get _depositsTotal => _totalFor(TransactionType.deposit);

  double get _paymentsTotal => _totalFor(TransactionType.payment);

  double get _postedTotal => _totalFor(TransactionType.posted);

  double get _unpaid {
    final diff = _postedTotal - _paymentsTotal;
    return diff > 0 ? diff : 0;
  }

  String _money(double amount) =>
      NumberFormat.currency(locale: 'en_US', symbol: r'$').format(amount);

  List<TransactionItem> get _filtered {
    Iterable<TransactionItem> list = _allTransactions;
    final effectiveType = _filter.type ?? _selectedFilter;
    if (effectiveType != null) {
      list = list.where((tx) => tx.type == effectiveType);
    }
    if (_filter.from != null) {
      final from = DateTime(
        _filter.from!.year,
        _filter.from!.month,
        _filter.from!.day,
      );
      list = list.where((tx) => !tx.time.isBefore(from));
    }
    if (_filter.till != null) {
      final till = DateTime(
        _filter.till!.year,
        _filter.till!.month,
        _filter.till!.day,
        23,
        59,
        59,
      );
      list = list.where((tx) => !tx.time.isAfter(till));
    }
    if (_filter.min != null) {
      list = list.where((tx) => tx.amount >= _filter.min!);
    }
    if (_filter.max != null) {
      list = list.where((tx) => tx.amount <= _filter.max!);
    }
    if (_filter.hideAutoPay) {
      list = list.where((tx) => !tx.isAutoPay);
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where(
        (tx) =>
            tx.title.toLowerCase().contains(q) ||
            tx.subtitle.toLowerCase().contains(q),
      );
    }
    return list.toList();
  }

  Map<String, List<TransactionItem>> get _grouped {
    final map = <String, List<TransactionItem>>{};
    for (final tx in _filtered) {
      final key = _dateLabel(tx.time);
      map.putIfAbsent(key, () => []).add(tx);
    }
    return map;
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final txDate = DateTime(date.year, date.month, date.day);
    if (txDate == today) return "Today";
    if (txDate == yesterday) return "Yesterday";
    return DateFormat('d MMM y').format(date);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showPayBar = _unpaid > 0 && !widget.embedded;
    final body = Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.embedded) 24.verticalSpace,
                _financialOverview(),
                16.verticalSpace,
                _unpaidItemsRow(),
                16.verticalSpace,
                _searchAndFilter(),
                4.verticalSpace,
                ..._grouped.entries.map(_buildGroup),
              ],
            ),
          ),
        ),
        if (showPayBar) _payNowBar(),
      ],
    );
    if (widget.embedded) return body;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).transactionTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: body,
    );
  }

  Widget _financialOverview() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                AppLocalizations.of(context).transactionFinancialOverview,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              8.horizontalSpace,
              GestureDetector(
                onTap: _showInfoDialog,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(
                    Icons.info_outline,
                    size: 20.w,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _overviewTile(
                label: AppLocalizations.of(context).transactionDeposits,
                amount: _money(_depositsTotal),
                type: TransactionType.deposit,
                activeColor: AppColors.primaryText,
              ),
              16.horizontalSpace,
              _overviewTile(
                label: AppLocalizations.of(context).transactionPayments,
                amount: _money(_paymentsTotal),
                type: TransactionType.payment,
                activeColor: AppColors.newPrimaryColor,
              ),
              16.horizontalSpace,
              _overviewTile(
                label: AppLocalizations.of(context).transactionPostedItems,
                amount: _money(_postedTotal),
                type: TransactionType.posted,
                activeColor: AppColors.errorTextColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewTile({
    required String label,
    required String amount,
    required TransactionType type,
    required Color activeColor,
  }) {
    final hasSelection = _selectedFilter != null;
    final isSelected = _selectedFilter == type;
    final isDimmed = hasSelection && !isSelected;
    final color = isDimmed ? _muted : activeColor;
    final labelColor = isDimmed ? _muted : AppColors.subTextColor;

    final TextStyle labelStyle =
        isSelected
            ? AppTextStyleSU.semiBold14(labelColor)
            : AppTextStyleSU.regular14(labelColor);

    final TextStyle amountStyle =
        isSelected
            ? AppTextStyleSU.semiBold18(color)
            : AppTextStyleSU.regular18(color);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _selectedFilter = isSelected ? null : type;
          });
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: labelStyle),
            8.verticalSpace,
            Text(amount, style: amountStyle),
          ],
        ),
      ),
    );
  }

  Widget _unpaidItemsRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).transactionUnpaidItems,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
              ),
              Text(
                _money(_unpaid),
                style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
              ),
              4.horizontalSpace,
              Icon(
                Icons.chevron_right,
                size: 24.w,
                color: AppColors.primaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchAndFilter() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: _layer1,
                borderRadius: BorderRadius.circular(100.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  SvgIcon(
                    assetPath: ImagePath.searchGreyIcon,
                    height: 16.w,
                    width: 16.w,
                  ),
                  8.horizontalSpace,
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).search,
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                        ),
                        border: InputBorder.none,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          8.horizontalSpace,
          GestureDetector(
            onTap: _showFilterSheet,
            child: Container(
              height: 48.w,
              width: 48.w,
              decoration: BoxDecoration(color: _layer1, shape: BoxShape.circle),
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.filterIcon,
                  height: 24.w,
                  width: 24.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroup(MapEntry<String, List<TransactionItem>> entry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 4.h),
          child: Text(
            entry.key,
            style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
          ),
        ),
        ...entry.value.map(_transactionRow),
      ],
    );
  }

  Widget _transactionRow(TransactionItem tx) {
    final amountColor = switch (tx.type) {
      TransactionType.deposit => AppColors.primaryText,
      TransactionType.payment => AppColors.newPrimaryColor,
      TransactionType.posted => AppColors.errorTextColor,
    };

    return InkWell(
      onTap: () => _onRowTap(tx),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7F8),
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(tx.avatar, fit: BoxFit.cover),
            ),
            8.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.title,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  4.verticalSpace,
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tx.subtitle,
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      9.horizontalSpace,
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          color: AppColors.subTextColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      9.horizontalSpace,
                      Text(
                        DateFormat('hh:mm a').format(tx.time),
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            8.horizontalSpace,
            Text(
              _money(tx.amount),
              style: AppTextStyleSU.regular18(amountColor),
            ),
            4.horizontalSpace,
            Icon(Icons.chevron_right, size: 24.w, color: AppColors.primaryText),
          ],
        ),
      ),
    );
  }

  Widget _payNowBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).transactionAmountDue,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    6.verticalSpace,
                    Text(
                      _money(_unpaid),
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    ),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: _onPayAll,
              child: Container(
                height: 50.h,
                width: 200.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.newPrimaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  AppLocalizations.of(context).transactionPayNow,
                  style: AppTextStyleSU.semiBold18(Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _paymentFlowRoute = 'payment_flow';

  PaymentSuccessCallback get _exitPaymentFlow => ({
    required double paidAmount,
    required List<BreakdownItem> breakdown,
    required String paymentMethod,
  }) {
    Navigator.of(context).popUntil(
      (route) =>
          route.settings.name == OfferReservationView.name ||
          route.settings.name == CurrentStayView.name ||
          route.settings.name == AppRoutes.walletPage,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => TransactionDetails(
              status: TxnDetailStatus.paid,
              amount: paidAmount,
              breakdown: breakdown,
              paymentMethod: paymentMethod,
            ),
      ),
    );
  };

  void _onRowTap(TransactionItem tx) {
    if (tx.type == TransactionType.posted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => TransactionDetails(
                status: TxnDetailStatus.unpaid,
                amount: tx.amount,
                typeLabel: tx.subtitle,
                postedAt: tx.time,
                dueDate: tx.time.add(const Duration(days: 16)),
                breakdown: [
                  BreakdownItem(label: tx.subtitle, amount: tx.amount * 0.72),
                ],
                payNowAmount: tx.amount,
                billImagePath: 'assets/images/water_bill.png',
                showPaymentMethod: false,
                onPay: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: const RouteSettings(name: _paymentFlowRoute),
                      builder:
                          (_) => PaymentScreen(
                            items: [
                              PayableItem(
                                id:
                                    "${tx.title}-${tx.subtitle}-${tx.time.millisecondsSinceEpoch}",
                                label: tx.subtitle,
                                originalAmount: tx.amount,
                              ),
                            ],
                            postedAt: tx.time,
                            onComplete: _exitPaymentFlow,
                          ),
                    ),
                  );
                },
              ),
        ),
      );
      return;
    }
    final status =
        tx.type == TransactionType.payment
            ? TxnDetailStatus.paid
            : TxnDetailStatus.pending;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => TransactionDetails(
              status: status,
              amount: tx.amount,
              paidBy: tx.title,
              paidByAvatar: tx.avatar,
              breakdown: [BreakdownItem(label: tx.subtitle, amount: tx.amount)],
              paymentMethod: tx.type == TransactionType.deposit
                  ? AppLocalizations.of(context).transactionPaymentMethodWallet
                  : AppLocalizations.of(context).transactionPaymentMethodApplePay,
            ),
      ),
    );
  }

  void _onPayAll() {
    final unpaidPosted =
        _allTransactions
            .where((tx) => tx.type == TransactionType.posted)
            .toList();
    if (unpaidPosted.isEmpty) return;
    final items =
        unpaidPosted
            .map(
              (tx) => PayableItem(
                id:
                    "${tx.title}-${tx.subtitle}-${tx.time.millisecondsSinceEpoch}",
                label: tx.subtitle,
                originalAmount: tx.amount,
              ),
            )
            .toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: _paymentFlowRoute),
        builder:
            (_) => PaymentScreen(
              items: [items.first],
              postedAt: unpaidPosted.first.time,
              onComplete: _exitPaymentFlow,
            ),
      ),
    );
  }

  void _showInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => const _FinancialOverviewInfoDialog(),
    );
  }

  Future<void> _showFilterSheet() async {
    final result = await showDialog<TxFilter>(
      context: context,
      builder: (_) => TxFilterDialog(initial: _filter),
    );
    if (!mounted || result == null) return;
    setState(() {
      _filter = result;
      _selectedFilter = result.type;
    });
  }
}

class TxFilterDialog extends StatefulWidget {
  final TxFilter initial;

  const TxFilterDialog({super.key, required this.initial});

  @override
  State<TxFilterDialog> createState() => TxFilterDialogState();
}

class TxFilterDialogState extends State<TxFilterDialog> {
  TransactionType? _type;
  DateTime? _from;
  DateTime? _till;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  bool _hideAutoPay = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initial.type;
    _from = widget.initial.from;
    _till = widget.initial.till;
    _minController = TextEditingController(
      text:
          widget.initial.min == null ? '' : _formatAmount(widget.initial.min!),
    );
    _maxController = TextEditingController(
      text:
          widget.initial.max == null ? '' : _formatAmount(widget.initial.max!),
    );
    _hideAutoPay = widget.initial.hideAutoPay;
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  String _formatAmount(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }

  String _formatDate(DateTime? date) =>
      date == null ? "--/--/----" : DateFormat('dd/MM/yyyy').format(date);

  Future<void> _pick({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _from : _till) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.newPrimaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _till = picked;
      }
    });
  }

  double? _parseAmount(TextEditingController c) {
    final cleaned = c.text.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  bool get _hasAnyFilter =>
      _type != null ||
      _from != null ||
      _till != null ||
      _minController.text.isNotEmpty ||
      _maxController.text.isNotEmpty ||
      _hideAutoPay;

  void _onReset() {
    setState(() {
      _type = null;
      _from = null;
      _till = null;
      _minController.clear();
      _maxController.clear();
      _hideAutoPay = false;
    });
  }

  void _onApply() {
    Navigator.pop(
      context,
      TxFilter(
        type: _type,
        from: _from,
        till: _till,
        min: _parseAmount(_minController),
        max: _parseAmount(_maxController),
        hideAutoPay: _hideAutoPay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                AppLocalizations.of(context).transactionFilterTitle,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
            ),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: _dateField(
                      label: AppLocalizations.of(context).transactionSelectFromDate,
                      value: _formatDate(_from),
                      isEmpty: _from == null,
                      onTap: () => _pick(isFrom: true),
                    ),
                  ),
                  15.horizontalSpace,
                  Expanded(
                    child: _dateField(
                      label: AppLocalizations.of(context).transactionSelectTillDate,
                      value: _formatDate(_till),
                      isEmpty: _till == null,
                      onTap: () => _pick(isFrom: false),
                    ),
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: _amountField(
                      label: AppLocalizations.of(context).transactionMin,
                      controller: _minController,
                    ),
                  ),
                  15.horizontalSpace,
                  Expanded(
                    child: _amountField(
                      label: AppLocalizations.of(context).transactionMax,
                      controller: _maxController,
                    ),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 4.h),
                child: Text(
                  AppLocalizations.of(context).transactionFilterToday,
                  style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
                ),
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Wrap(
                spacing: 16.w,
                runSpacing: 16.h,
                children: [
                  _typeChip(AppLocalizations.of(context).transactionFilterAllType, null),
                  _typeChip(AppLocalizations.of(context).transactionFilterCredits, null, decoy: true),
                  _typeChip(AppLocalizations.of(context).transactionDeposits, TransactionType.deposit),
                  _typeChip(AppLocalizations.of(context).transactionFilterExpenses, TransactionType.payment),
                  _typeChip(AppLocalizations.of(context).transactionFilterCharges, TransactionType.posted),
                ],
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: InkWell(
                onTap: () => setState(() => _hideAutoPay = !_hideAutoPay),
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          color:
                              _hideAutoPay
                                  ? AppColors.primaryText
                                  : Colors.white,
                          border: Border.all(
                            color:
                                _hideAutoPay
                                    ? AppColors.primaryText
                                    : AppColors.fieldBorderColor,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                        child:
                            _hideAutoPay
                                ? Icon(
                                  Icons.check,
                                  size: 14.w,
                                  color: Colors.white,
                                )
                                : null,
                      ),
                      8.horizontalSpace,
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).transactionHideAutoPayments,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _hasAnyFilter ? _onReset : null,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      child: Text(
                        AppLocalizations.of(context).transactionFilterReset,
                        style: AppTextStyleSU.regular16(
                          _hasAnyFilter
                              ? AppColors.primaryText
                              : const Color(0xFF9AA2B0),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _onApply,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      child: Text(
                        AppLocalizations.of(context).transactionFilterShowResults,
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 4.h),
          child: Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.subTextColor),
          ),
        ),
        Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          ),
          child: Row(
            children: [
              Text(
                '\$',
                style: AppTextStyleSU.regular16(AppColors.subTextColor),
              ),
              8.horizontalSpace,
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                  cursorColor: AppColors.primaryText,
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: AppTextStyleSU.regular18(
                      AppColors.textPlaceholder,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dateField({
    required String label,
    required String value,
    required bool isEmpty,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 4.h),
          child: Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.subTextColor),
          ),
        ),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: AppTextStyleSU.regular18(
                      isEmpty ? const Color(0xFF9AA2B0) : AppColors.primaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 20.w,
                  color: AppColors.primaryText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _typeChip(String label, TransactionType? type, {bool decoy = false}) {
    final isSelected = !decoy && _type == type;
    return GestureDetector(
      onTap: () {
        if (decoy) return;
        setState(() => _type = type);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FAFB) : Colors.white,
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.primaryColor
                    : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Text(
          label,
          style:
              isSelected
                  ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                  : AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ),
    );
  }
}
