import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => TransactionsScreen(),
      settings: RouteSettings(name: "/transactions_screen"),
    );
  }
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  double netIncome = 0.0;
  double income = 0.0;
  double expenses = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Transactions"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [24.verticalSpace, _transactionStats()],
          ),
        ),
      ),
    );
  }

  Widget _transactionStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Financial Overview",
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        24.verticalSpace,
        if (income == 0 && expenses == 0)
          Text(
            "Transactions will appear once rent or expenses are processed.",
            style: AppTextStyleSU.regular14(
              AppColors.subTextColor,
              textHeight: 20 / 16,
            ),
          ),
        16.verticalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Net income",
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
            8.verticalSpace,
            Text(
              "\$${netIncome.toStringAsFixed(2)}",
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
                        "Income",
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                      8.verticalSpace,
                      Text(
                        "\$${income.toStringAsFixed(2)}",
                        style: AppTextStyleSU.regular14(AppColors.blueSegment),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Expenses",
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                      8.verticalSpace,
                      Text(
                        "\$${expenses.toStringAsFixed(2)}",
                        style: AppTextStyleSU.regular14(AppColors.errorColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            40.verticalSpace,
            Row(
              children: [
                Expanded(child: _searchBar()),
                12.horizontalSpace,
                Container(
                  height: 48.h,
                  width: 48.h,

                  decoration: BoxDecoration(
                    color: AppColors.dividerColor,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Center(
                    child: SvgPicture.string(
                      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.25 9.54113L6.895 9.54113M2.534 9.54113H0.75M2.534 9.54113C2.534 10.1193 2.76368 10.6738 3.17251 11.0826C3.58134 11.4914 4.13583 11.7211 4.714 11.7211C5.29217 11.7211 5.84666 11.4914 6.25549 11.0826C6.66432 10.6738 6.894 10.1193 6.894 9.54113C6.894 8.96295 6.66432 8.40846 6.25549 7.99963C5.84666 7.5908 5.29217 7.36112 4.714 7.36112C4.13583 7.36112 3.58134 7.5908 3.17251 7.99963C2.76368 8.40846 2.534 8.96295 2.534 9.54113ZM19.25 2.93412H13.502M13.502 2.93412C13.502 2.35582 13.2718 1.8007 12.8628 1.39178C12.4539 0.982856 11.8993 0.753124 11.321 0.753124C10.7428 0.753124 10.1883 0.983802 9.77951 1.39263C9.37068 1.80146 9.141 2.35595 9.141 2.93412M13.502 2.93412C13.502 3.51243 13.2718 4.06655 12.8628 4.47547C12.4539 4.8844 11.8993 5.11413 11.321 5.11413C10.7428 5.11413 10.1883 4.88445 9.77951 4.47562C9.37068 4.06679 9.141 3.5123 9.141 2.93412M9.141 2.93412L0.75 2.93412M19.25 16.1481L16.145 16.1481M11.784 16.1481H0.75M11.784 16.1481C11.784 16.7263 12.0137 17.2808 12.4225 17.6896C12.8313 18.0984 13.3858 18.3281 13.964 18.3281C14.2503 18.3281 14.5338 18.2717 14.7983 18.1622C15.0627 18.0526 15.3031 17.892 15.5055 17.6896C15.7079 17.4872 15.8685 17.2469 15.9781 16.9824C16.0876 16.7179 16.144 16.4344 16.144 16.1481C16.144 15.8618 16.0876 15.5784 15.9781 15.3139C15.8685 15.0494 15.7079 14.8091 15.5055 14.6066C15.3031 14.4042 15.0627 14.2436 14.7983 14.1341C14.5338 14.0245 14.2503 13.9681 13.964 13.9681C13.3858 13.9681 12.8313 14.1978 12.4225 14.6066C12.0137 15.0155 11.784 15.57 11.784 16.1481Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round"/>
</svg>
''',
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
            40.verticalSpace,

            Center(
              child: Text(
                "No transactions to show",
                style: AppTextStyleSU.semiBold18(AppColors.activeBorderColor),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _searchBar() => Container(
    height: 48.h,
    decoration: BoxDecoration(
      color: AppColors.dividerColor,
      borderRadius: BorderRadius.circular(24.r),
    ),
    child: TextField(
      decoration: InputDecoration(
        hintText: "Search",
        hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 8.0),
          child: Icon(
            Icons.search,
            color: AppColors.secondaryText,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 0,
          minHeight: 0,
        ),
        border: InputBorder.none,

      ),
    ),
  );
}
