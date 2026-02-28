import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/my_stays/view/transaction_details.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import '../../../utils/svg_icon.dart';

/// ---------------- ENUM ----------------
enum TransactionFilter { all, deposits, payments, charges }

/// ---------------- MODEL ----------------
class TransactionItem {
  final String title;
  final DateTime time;
  final double amount;
  final TransactionFilter type;

  TransactionItem({
    required this.title,
    required this.time,
    required this.amount,
    required this.type,
  });
}

/// ---------------- VIEW ----------------
class TransactionView extends StatefulWidget {
  const TransactionView({super.key});

  @override
  State<TransactionView> createState() => _TransactionViewState();
}

class _TransactionViewState extends State<TransactionView> {
  TransactionFilter _selectedFilter = TransactionFilter.all;

  final List<TransactionItem> _transactions = [
    TransactionItem(
      title: "Pre-Payment",
      time: DateTime.now(),
      amount: 1750,
      type: TransactionFilter.payments,
    ),
    TransactionItem(
      title: "Credit",
      time: DateTime.now(),
      amount: 1750,
      type: TransactionFilter.deposits,
    ),
    TransactionItem(
      title: "Rent",
      time: DateTime.now().subtract(const Duration(days: 1)),
      amount: 1750,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Rent",
      time: DateTime.now().subtract(const Duration(days: 1)),
      amount: 632.88,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Last month rent",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 1750,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Key deposit",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 250,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Water bill",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 345.22,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Gas bill",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 1750,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Electricity bill",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 1750,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Security Alarm",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 1750,
      type: TransactionFilter.charges,
    ),
    TransactionItem(
      title: "Internet",
      time: DateTime.now().subtract(const Duration(days: 3)),
      amount: 22.60,
      type: TransactionFilter.charges,
    ),
  ];

  /// ---------------- FILTER ----------------
  List<TransactionItem> get _filteredTransactions {
    if (_selectedFilter == TransactionFilter.all) {
      return _transactions;
    }
    return _transactions.where((e) => e.type == _selectedFilter).toList();
  }

  /// ---------------- GROUP BY DATE ----------------
  Map<String, List<TransactionItem>> get _groupedTransactions {
    final Map<String, List<TransactionItem>> map = {};

    for (final tx in _filteredTransactions) {
      final key = _dateLabel(tx.time);
      map.putIfAbsent(key, () => []);
      map[key]!.add(tx);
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

    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          "Transactions",
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(
              "Financial overview",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            24.verticalSpace,

            /// -------- FILTER TILES --------
            Row(
              children: [
                _overviewTile(
                  label: "Deposits",
                  amount: "\$1,750.00",
                  filter: TransactionFilter.deposits,
                ),
                _overviewTile(
                  label: "Payments",
                  amount: "\$1,750.00",
                  filter: TransactionFilter.payments,
                ),
                _overviewTile(
                  label: "Charges",
                  amount: "\$00.00",
                  filter: TransactionFilter.charges,
                  amountColor: AppColors.errorTextColor,
                ),
              ],
            ),
            32.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                children: [
                  Text(
                    "Due charges",
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  Spacer(),
                  Text(
                    "\$1,250.00",
                    style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
                  ),
                  8.horizontalSpace,
                  Icon(Icons.arrow_forward_ios_outlined, size: 18),
                ],
              ),
            ),
            24.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(32),
                    child: TextField(
                      decoration: InputDecoration(
                        filled: true,
                        hintText: "Search",
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                        fillColor: AppColors.dividerColor,
                        enabledBorder: InputBorder.none,
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        prefixIconConstraints: BoxConstraints(maxWidth: 120),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
                          child: SvgIcon(
                            assetPath: ImagePath.searchGreyIcon,
                            height: 16,
                            width: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                8.horizontalSpace,
                Container(
                  height: 50.h,
                  width: 48.w,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.dividerColor,
                  ),
                  child: SvgIcon(assetPath: ImagePath.filterIcon),
                ),
              ],
            ),
            32.verticalSpace,

            /// -------- GROUPED LIST --------
            ..._groupedTransactions.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
                  ),
                  16.verticalSpace,
                  ...entry.value.map((tx) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: _paymentHistory(
                        title: tx.title,
                        isCredit: tx.type == TransactionFilter.deposits,
                        amount: tx.amount,
                      ),
                    );
                  }).toList(),
                  16.verticalSpace,
                ],
              );
            }).toList(),

            32.verticalSpace,
          ],
        ),
      ),
    );
  }

  /// ---------------- FILTER TILE ----------------
  Widget _overviewTile({
    required String label,
    required String amount,
    required TransactionFilter filter,
    Color? amountColor,
  }) {
    final isSelected = _selectedFilter == filter;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilter = isSelected ? TransactionFilter.all : filter;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          // decoration: BoxDecoration(
          //   color:
          //   isSelected ? AppColors.dividerColor : Colors.transparent,
          //   borderRadius: BorderRadius.circular(8),
          // ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              ),
              8.verticalSpace,
              Text(
                amount,
                style:
                    isSelected
                        ? AppTextStyleSU.semiBold18(
                          amountColor ?? AppColors.primaryText,
                        )
                        : AppTextStyleSU.regular18(
                          amountColor ?? AppColors.primaryText,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------------- TRANSACTION ROW ----------------
  Widget _paymentHistory({
    required String title,
    required bool isCredit,
    required double amount,
  }) {
    final color = isCredit ? AppColors.greenText : AppColors.errorTextColor;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TransactionDetails()),
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                4.verticalSpace,
                Text(
                  "11:12 AM",
                  style: AppTextStyleSU.regular14(AppColors.secondaryText),
                ),
              ],
            ),
          ),
          Text(
            "${isCredit ? "+" : "-"} \$${amount.toStringAsFixed(2)}",
            style: AppTextStyleSU.regular18(color),
          ),
          16.horizontalSpace,
          SvgIcon(assetPath: ImagePath.arrowRightIcon, height: 10, width: 5),
        ],
      ),
    );
  }
}
