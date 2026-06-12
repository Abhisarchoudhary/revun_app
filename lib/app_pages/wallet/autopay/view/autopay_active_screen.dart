import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_success_screen.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_verification_screen.dart';
import 'package:revun/app_pages/wallet/autopay/widgets/disable_autopay_dialog.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AutoPayActiveScreen extends StatelessWidget {
  const AutoPayActiveScreen({super.key});

  static const _charges = [
    _Charge('Rent - Dec 2025', 2000.00),
    _Charge('Parking - Dec 2025', 130.00),
    _Charge('Electricity bill', 150.00),
  ];

  static const _history = [
    _HistoryGroup('Today', [
      _HistoryItem(
        title: 'John D',
        subtitle: 'Rent',
        time: '11:12 AM',
        amount: 2200.00,
        avatarUrl: 'https://i.pravatar.cc/100?u=johnd',
      ),
      _HistoryItem(
        title: '2191 43rd Avenue',
        subtitle: 'Maintenance',
        time: '11:12 AM',
        amount: -450.52,
        isProperty: true,
      ),
    ]),
    _HistoryGroup('Yesterday', [
      _HistoryItem(
        title: '105 - 3440 Yonge St.',
        subtitle: 'Management',
        time: '08:26 PM',
        amount: -249.00,
        isProperty: true,
      ),
    ]),
  ];

  Future<void> _onDisable(BuildContext context) async {
    final confirmed = await DisableAutoPayDialog.show(context);
    if (confirmed != true || !context.mounted) return;
    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AutoPayVerificationScreen()),
    );
    if (verified != true || !context.mounted) return;
    await PreferencesManager.setBool(PreferencesKeys.autoPayEnabled, false);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder:
            (_) => AutoPaySuccessScreen(
              message: l10n.autoPayDisabledTitle,
              submessage: l10n.autoPayDisabledSubmessage,
            ),
      ),
    );
  }

  double get _total => _charges.fold(0, (s, c) => s + c.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).autoPayTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          Text(
            AppLocalizations.of(context).autoPayIsActive,
            style: AppTextStyleSU.bold(AppColors.primaryText, 24),
          ),
          24.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).autoPayNextInDays,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
              Text(
                'Feb 01, Sunday',
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ],
          ),
          36.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).autoPayPayableCharges,
                style: AppTextStyleSU.bold(AppColors.primaryText, 18),
              ),
              Text(
                _formatCurrency(_total),
                style: AppTextStyleSU.bold(AppColors.primaryText, 18),
              ),
            ],
          ),
          12.verticalSpace,
          ..._charges.map(_chargeRow),
          16.verticalSpace,
          InkWell(
            onTap: () => _onDisable(context),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                AppLocalizations.of(context).autoPayDisable,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
          ),
          36.verticalSpace,
          Text(
            AppLocalizations.of(context).autoPayHistory,
            style: AppTextStyleSU.bold(AppColors.primaryText, 18),
          ),
          12.verticalSpace,
          ..._history.expand(_groupWidgets),
        ],
      ),
    );
  }

  Iterable<Widget> _groupWidgets(_HistoryGroup g) sync* {
    yield Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
      child: Text(
        g.label,
        style: AppTextStyleSU.regular16(AppColors.secondaryText),
      ),
    );
    for (final item in g.items) {
      yield _historyTile(item);
    }
  }

  Widget _chargeRow(_Charge c) => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            c.label,
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
        ),
        Text(
          _formatCurrency(c.amount),
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    ),
  );

  Widget _historyTile(_HistoryItem item) => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: Row(
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.selectedBGColor,
          ),
          clipBehavior: Clip.antiAlias,
          child:
              item.avatarUrl != null
                  ? Image.network(
                    item.avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Icon(
                          item.isProperty ? Icons.home_outlined : Icons.person,
                          color: AppColors.subTextColor,
                          size: 20.r,
                        ),
                  )
                  : Icon(
                    item.isProperty ? Icons.home_outlined : Icons.person,
                    color: AppColors.subTextColor,
                    size: 20.r,
                  ),
        ),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
              2.verticalSpace,
              Row(
                children: [
                  Text(
                    item.subtitle,
                    style: AppTextStyleSU.regular(AppColors.secondaryText, 14),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBEC2CC),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(
                    item.time,
                    style: AppTextStyleSU.regular(AppColors.secondaryText, 14),
                  ),
                ],
              ),
            ],
          ),
        ),
        8.horizontalSpace,
        Text(
          _formatSigned(item.amount),
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
        4.horizontalSpace,
        Icon(Icons.chevron_right, size: 18.r, color: AppColors.primaryText),
      ],
    ),
  );

  String _formatCurrency(double v) {
    final s = v.abs().toStringAsFixed(2);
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

  String _formatSigned(double v) {
    final f = _formatCurrency(v);
    return v < 0 ? '-$f' : f;
  }
}

class _Charge {
  final String label;
  final double amount;

  const _Charge(this.label, this.amount);
}

class _HistoryGroup {
  final String label;
  final List<_HistoryItem> items;

  const _HistoryGroup(this.label, this.items);
}

class _HistoryItem {
  final String title;
  final String subtitle;
  final String time;
  final double amount;
  final String? avatarUrl;
  final bool isProperty;

  const _HistoryItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.amount,
    this.avatarUrl,
    this.isProperty = false,
  });
}
