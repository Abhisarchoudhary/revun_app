import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class _Txn {
  const _Txn({
    required this.title,
    required this.category,
    required this.time,
    required this.amount,
    required this.isCredit,
  });

  final String title;
  final String category;
  final String time;
  final double amount;
  final bool isCredit;
}

class _TxnSection {
  const _TxnSection(this.date, this.entries);

  final String date;
  final List<_Txn> entries;
}

class TransactionsHistoryScreen extends StatelessWidget {
  const TransactionsHistoryScreen({super.key});

  static final NumberFormat _money = NumberFormat('#,##0.00');

  // Static data for now — swap for the payment-history API when wired.
  static const List<_TxnSection> _sections = [
    _TxnSection('Today', [
      _Txn(
        title: 'Aiden O',
        category: 'Rent',
        time: '11:12 AM',
        amount: 2200.00,
        isCredit: true,
      ),
      _Txn(
        title: '2191 43rd Avenue',
        category: 'Maintenance',
        time: '11:12 AM',
        amount: 450.52,
        isCredit: false,
      ),
    ]),
    _TxnSection('Yesterday', [
      _Txn(
        title: '105 - 3440 Yonge St.',
        category: 'Management',
        time: '08:26 PM',
        amount: 249.00,
        isCredit: false,
      ),
      _Txn(
        title: '105 - 3440 Yonge St.',
        category: 'Credit',
        time: '08:26 PM',
        amount: 249.00,
        isCredit: true,
      ),
      _Txn(
        title: '2376 Bay Street',
        category: 'Leasing',
        time: '08:26 AM',
        amount: 2550.00,
        isCredit: false,
      ),
    ]),
    _TxnSection('15 Dec 2025', [
      _Txn(
        title: 'Aiden O',
        category: 'Rent',
        time: '07:20 PM',
        amount: 2500.00,
        isCredit: true,
      ),
      _Txn(
        title: 'Amelia W',
        category: 'Rent',
        time: '07:20 PM',
        amount: 1500.00,
        isCredit: true,
      ),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: 'Payments',
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Icon(Icons.more_vert, color: AppColors.primaryText),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _summary(),
          _searchAndFilter(),
          for (final section in _sections) ...[
            _sectionTitle(section.date),
            for (final txn in section.entries) _TransactionTile(txn: txn),
          ],
          _footer(),
        ],
      ),
    );
  }

  Widget _summary() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Row(
        children: [
          Expanded(child: _summaryItem('Received', 15498.00)),
          Expanded(child: _summaryItem('Sent', 3621.98)),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyleSU.regular16(AppColors.subTextColor)),
        8.verticalSpace,
        Text(
          '\$${_money.format(amount)}',
          style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        ),
      ],
    );
  }

  Widget _searchAndFilter() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                  SvgIcon(
                    assetPath: ImagePath.searchGreyIcon,
                    color: AppColors.subTextColor,
                    height: 16.h,
                    width: 16.w,
                  ),
                  8.horizontalSpace,
                  Text(
                    'Search',
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ],
              ),
            ),
          ),
          8.horizontalSpace,
          Container(
            width: 48.w,
            height: 48.h,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.dividerColor,
              shape: BoxShape.circle,
            ),
            child: SvgIcon(
              assetPath: ImagePath.filterIcon,
              color: AppColors.primaryText,
              height: 24.h,
              width: 24.w,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
      ),
    );
  }

  Widget _footer() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: Text(
        'Account linked on 24 Mar 2025',
        textAlign: TextAlign.center,
        style: AppTextStyleSU.regular14(AppColors.subTextColor),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.txn});

  final _Txn txn;

  @override
  Widget build(BuildContext context) {
    final formatted = TransactionsHistoryScreen._money.format(txn.amount);
    final amountText = txn.isCredit ? '\$$formatted' : '- \$$formatted';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                4.verticalSpace,
                Row(
                  children: [
                    Text(
                      txn.category,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    9.horizontalSpace,
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.subTextColor,
                      ),
                    ),
                    9.horizontalSpace,
                    Text(
                      txn.time,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          12.horizontalSpace,
          Text(
            amountText,
            style: AppTextStyleSU.regular18(
              txn.isCredit ? AppColors.newPrimaryColor : AppColors.errorColor,
            ),
          ),
          12.horizontalSpace,
          SvgIcon(
            assetPath: ImagePath.rightArrow,
            color: AppColors.lightText,
            height: 14.h,
            width: 8.w,
          ),
        ],
      ),
    );
  }
}
