import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class DueBreakdownRow {
  final String label;
  final double amount;
  final VoidCallback? onInfoTap;

  const DueBreakdownRow({
    required this.label,
    required this.amount,
    this.onInfoTap,
  });
}

class DueBreakdownDialog extends StatelessWidget {
  final String title;
  final List<DueBreakdownRow> rows;
  final String totalLabel;
  final double totalAmount;

  const DueBreakdownDialog({
    super.key,
    required this.title,
    required this.rows,
    required this.totalLabel,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Center(
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: AppColors.textWhiteColor,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x4D20364D),
                  blurRadius: 20.r,
                  offset: Offset.zero,
                ),
              ],
            ),
            margin: EdgeInsets.all(16.w),
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
                24.verticalSpace,
                ...List.generate(rows.length, (i) {
                  if (i == 0) return _row(rows[i]);
                  return Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: _row(rows[i]),
                  );
                }),
                24.verticalSpace,
                Container(height: 1, color: AppColors.fieldBorderColor),
                24.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      totalLabel,
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                    Text(
                      _formatCurrency(totalAmount),
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                  ],
                ),
                36.verticalSpace,
                AppCommonButton(
                  width: double.infinity,
                  text: AppLocalizations.of(context).close,
                  backgroundColor: Colors.transparent,
                  borderColor: Colors.transparent,
                  fontStyle: AppTextStyleSU.regular16(AppColors.primaryColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(DueBreakdownRow row) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: Row(
          children: [
            Flexible(
              child: Text(
                row.label,
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ),
            if (row.onInfoTap != null) ...[
              6.horizontalSpace,
              GestureDetector(
                onTap: row.onInfoTap,
                behavior: HitTestBehavior.opaque,
                child: SvgPicture.string(_infoSvg),
              ),
            ],
          ],
        ),
      ),
      8.horizontalSpace,
      Text(
        _formatCurrency(row.amount),
        style: AppTextStyleSU.regular16(AppColors.primaryText),
      ),
    ],
  );

  String _formatCurrency(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return '\$$intGrouped.${parts[1]}';
  }
}

const String _infoSvg =
    '''<svg width="16" height="16" viewBox="0 0 19 19" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.08333 12.4167V9.08333M9.08333 5.75H9.09167M17.4167 9.08333C17.4167 13.6857 13.6857 17.4167 9.08333 17.4167C4.48096 17.4167 0.75 13.6857 0.75 9.08333C0.75 4.48096 4.48096 0.75 9.08333 0.75C13.6857 0.75 17.4167 4.48096 17.4167 9.08333Z" stroke="#6B7280" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
