import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_investments/transactions/transactions_graph.dart';
import 'package:revun/app_pages/my_stays/transaction.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class _Portfolio {
  final String name;
  final String number;
  final String avatar;

  const _Portfolio({
    required this.name,
    required this.number,
    required this.avatar,
  });
}

class MyInvestmentsTab extends StatefulWidget {
  const MyInvestmentsTab({super.key});

  @override
  State<MyInvestmentsTab> createState() => _MyInvestmentsTabState();
}

class _MyInvestmentsTabState extends State<MyInvestmentsTab> {
  static const Color _layer1 = Color(0xFFF9FAFB);
  static const Color _pendingFg = Color(0xFFA38904);

  static const List<_Portfolio> _portfolios = [
    _Portfolio(
      name: 'All portfolios',
      number: '',
      avatar: 'assets/my_stays/profile1.png',
    ),
    _Portfolio(
      name: 'London',
      number: '87654321',
      avatar: 'assets/my_stays/profile1.png',
    ),
    _Portfolio(
      name: 'Ottawa',
      number: '09876543',
      avatar: 'assets/my_stays/profile2.png',
    ),
    _Portfolio(
      name: 'Portfolio',
      number: '12345678',
      avatar: 'assets/my_stays/profile1.png',
    ),
  ];

  _Portfolio _selectedPortfolio = _portfolios[2];
  bool _dropdownOpen = false;

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  TxFilter _filter = const TxFilter.empty();

  static const double _netIncome = 62840.50;
  static const double _income = 68900.00;
  static const double _expenses = 6059.50;

  late final List<TransactionItem> _allTransactions = [
    TransactionItem(
      title: 'Aiden O',
      subtitle: 'Rent',
      time: DateTime.now().copyWith(hour: 11, minute: 12),
      amount: 2200,
      type: TransactionType.payment,
      avatar: 'assets/my_stays/profile1.png',
    ),
    TransactionItem(
      title: '2191 43rd Avenue',
      subtitle: 'Maintenance',
      time: DateTime.now().copyWith(hour: 11, minute: 12),
      amount: 450.52,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
    TransactionItem(
      title: '105 - 3440 Yonge St.',
      subtitle: 'Management',
      time: DateTime.now()
          .subtract(const Duration(days: 1))
          .copyWith(hour: 20, minute: 26),
      amount: 249,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
    TransactionItem(
      title: '105 - 3440 Yonge St.',
      subtitle: 'Credit',
      time: DateTime.now()
          .subtract(const Duration(days: 1))
          .copyWith(hour: 20, minute: 26),
      amount: 249,
      type: TransactionType.payment,
      avatar: ImagePath.propertyTempImage2,
    ),
    TransactionItem(
      title: '2376 Bay Street',
      subtitle: 'Management',
      time: DateTime.now()
          .subtract(const Duration(days: 1))
          .copyWith(hour: 20, minute: 26),
      amount: 2550,
      type: TransactionType.posted,
      avatar: ImagePath.propertyTempImage2,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _money(double v) =>
      NumberFormat.currency(locale: 'en_US', symbol: r'$').format(v);

  bool _isInProcess(TransactionItem tx) =>
      tx.title == 'Aiden O' && tx.subtitle == 'Rent';

  List<TransactionItem> get _filtered {
    Iterable<TransactionItem> list = _allTransactions;
    if (_filter.type != null) {
      list = list.where((tx) => tx.type == _filter.type);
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
    if (txDate == today) return AppLocalizations.of(context).myInvestmentsToday;
    if (txDate == yesterday) {
      return AppLocalizations.of(context).myInvestmentsYesterday;
    }
    return DateFormat('d MMM y').format(date);
  }

  Future<void> _openFilter() async {
    final result = await showDialog<TxFilter>(
      context: context,
      builder: (_) => TxFilterDialog(initial: _filter),
    );
    if (!mounted || result == null) return;
    setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          16.verticalSpace,
          _financialOverviewHeading(),
          24.verticalSpace,
          _portfolioDropdown(),
          if (!_dropdownOpen) ...[
            24.verticalSpace,
            _netIncomeBlock(),
            32.verticalSpace,
            Container(
              height: 186.h,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: const TransactionsGraph(),
            ),
          ],
          32.verticalSpace,
          _searchAndFilter(),
          4.verticalSpace,
          ..._grouped.entries.map(_buildGroup),
        ],
      ),
    );
  }

  Widget _financialOverviewHeading() => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w),
    child: Text(
      'Financial overview',
      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
    ),
  );

  Widget _portfolioDropdown() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          borderRadius: BorderRadius.circular(12.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _dropdownOpen = !_dropdownOpen),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    _avatar(_selectedPortfolio.avatar),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        _selectedPortfolio.name,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                    Text(
                      _selectedPortfolio.number,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor),
                    ),
                    8.horizontalSpace,
                    Icon(
                      _dropdownOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20.w,
                      color: AppColors.primaryText,
                    ),
                  ],
                ),
              ),
            ),
            if (_dropdownOpen)
              ..._portfolios.map((p) {
                final isSelected = p.number == _selectedPortfolio.number;
                return InkWell(
                  onTap:
                      () => setState(() {
                        _selectedPortfolio = p;
                        _dropdownOpen = false;
                      }),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    child: Row(
                      children: [
                        _avatar(p.avatar),
                        12.horizontalSpace,
                        Expanded(
                          child: Text(
                            p.name,
                            style:
                                isSelected
                                    ? AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    )
                                    : AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                          ),
                        ),
                        if (p.number.isNotEmpty)
                          Text(
                            p.number,
                            style:
                                isSelected
                                    ? AppTextStyleSU.semiBold16(
                                      AppColors.primaryText,
                                    )
                                    : AppTextStyleSU.regular16(
                                      AppColors.subTextColor,
                                    ),
                          ),
                        if (isSelected) ...[
                          8.horizontalSpace,
                          Icon(
                            Icons.check,
                            size: 18.w,
                            color: AppColors.newPrimaryColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String path) => Container(
    width: 28.w,
    height: 28.w,
    decoration: const BoxDecoration(
      color: Color(0xFFF6F7F8),
      shape: BoxShape.circle,
    ),
    clipBehavior: Clip.antiAlias,
    child: Image.asset(path, fit: BoxFit.cover),
  );

  Widget _netIncomeBlock() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Net income',
            style: AppTextStyleSU.regular14(AppColors.subTextColor),
          ),
          8.verticalSpace,
          Text(
            _money(_netIncome),
            style: AppTextStyleSU.regular24(AppColors.primaryText),
          ),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Income',
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    8.verticalSpace,
                    Text(
                      _money(_income),
                      style: AppTextStyleSU.regular18(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expenses',
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    8.verticalSpace,
                    Text(
                      _money(_expenses),
                      style: AppTextStyleSU.regular18(AppColors.errorTextColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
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
                        hintText: 'Search',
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
            onTap: _openFilter,
            child: Container(
              height: 48.w,
              width: 48.w,
              decoration: const BoxDecoration(
                color: _layer1,
                shape: BoxShape.circle,
              ),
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
    final isExpense = tx.type == TransactionType.posted;
    final amountColor =
        isExpense ? AppColors.errorTextColor : AppColors.newPrimaryColor;
    final amountText = isExpense ? '-${_money(tx.amount)}' : _money(tx.amount);
    final inProcess = _isInProcess(tx);

    return InkWell(
      onTap: () {},
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: const BoxDecoration(
                color: Color(0xFFF6F7F8),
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
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tx.title,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (inProcess) ...[
                        8.horizontalSpace,
                        Text(
                          'In process',
                          style: AppTextStyleSU.semiBold14(_pendingFg),
                        ),
                      ],
                    ],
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
            Text(amountText, style: AppTextStyleSU.regular18(amountColor)),
            4.horizontalSpace,
            Icon(Icons.chevron_right, size: 24.w, color: AppColors.primaryText),
          ],
        ),
      ),
    );
  }
}
