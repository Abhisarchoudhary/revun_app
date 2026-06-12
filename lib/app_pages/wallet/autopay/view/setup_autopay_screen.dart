import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_authorization_screen.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum AutoPayType { instantly, customDate }

class _PayItem {
  final String id;
  final String label;
  final bool varies;

  const _PayItem(this.id, this.label, {this.varies = false});
}

class SetupAutoPayScreen extends StatefulWidget {
  final VoidCallback? onComplete;

  const SetupAutoPayScreen({super.key, this.onComplete});

  @override
  State<SetupAutoPayScreen> createState() => _SetupAutoPayScreenState();
}

class _SetupAutoPayScreenState extends State<SetupAutoPayScreen> {
  AutoPayType _type = AutoPayType.instantly;

  static const _items = [
    _PayItem('rent', 'Rent'),
    _PayItem('water', 'Water', varies: true),
    _PayItem('electricity', 'Electricity', varies: true),
    _PayItem('parking', 'Parking'),
  ];

  final Set<String> _selected = {'rent', 'water', 'electricity', 'parking'};

  bool get _allSelected => _selected.length == _items.length;

  void _toggleItem(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  void _toggleAll() {
    setState(() {
      if (_allSelected) {
        _selected.clear();
      } else {
        _selected.addAll(_items.map((e) => e.id));
      }
    });
  }

  bool get _canContinue => _selected.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).autopayTitle),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 32.h),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).autopaySetUpPrefix,
                          style: AppTextStyleSU.bold(
                            AppColors.newPrimaryColor,
                            24,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).autopaySetUpSuffix,
                          style: AppTextStyleSU.bold(AppColors.primaryText, 24),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    AppLocalizations.of(context).autopayTypeLabel,
                    style: AppTextStyleSU.bold(AppColors.primaryText, 20),
                  ),
                ),
                8.verticalSpace,
                _radio(
                  selected: _type == AutoPayType.instantly,
                  label: AppLocalizations.of(context).autopayInstantly,
                  enabled: true,
                  showInfo: true,
                  onTap: () => setState(() => _type = AutoPayType.instantly),
                ),
                _radio(
                  selected: _type == AutoPayType.customDate,
                  label: AppLocalizations.of(context).autopayCustomDate,
                  trailing: AppLocalizations.of(context).autopayComingSoon,
                  enabled: false,
                  showInfo: false,
                  onTap: null,
                ),
                24.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    AppLocalizations.of(context).autopayItemsToPayFor,
                    style: AppTextStyleSU.bold(AppColors.primaryText, 20),
                  ),
                ),
                8.verticalSpace,
                ..._items.map(_checkboxRow),
                _allItemsCheckbox(),
                Padding(
                  padding: EdgeInsets.fromLTRB(24.w, 10, 16.w, 0),
                  child: Text(
                    AppLocalizations.of(context).autopayItemsValueVaryNote,
                    style: AppTextStyleSU.regular(AppColors.secondaryText, 14),
                  ),
                ),
                32.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context).autopayHowItWorks,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                      8.horizontalSpace,
                      SvgPicture.string(_infoIcon, width: 20.w, height: 20.w),
                    ],
                  ),
                ),
                16.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).autopayPleaseNote,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.secondaryText,
                          ),
                        ),
                        8.verticalSpace,
                        ..._noteLines.asMap().entries.map(
                          (e) => Padding(
                            padding: EdgeInsets.only(bottom: 4.h),
                            child: Text(
                              '${e.key + 1}. ${e.value}',
                              style: AppTextStyleSU.regular(
                                AppColors.secondaryText,
                                14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                24.verticalSpace,
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: AppCommonButton(
              width: double.infinity,
              text: AppLocalizations.of(context).continueButton,
              isDisabled: !_canContinue,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => AutoPayAuthorizationScreen(
                          type: _type,
                          selectedItemIds: _selected.toList(),
                          allSelected: _allSelected,
                          onComplete: widget.onComplete,
                        ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _radio({
    required bool selected,
    required String label,
    String? trailing,
    required bool enabled,
    required bool showInfo,
    VoidCallback? onTap,
  }) {
    final textColor =
        enabled ? AppColors.primaryText : AppColors.buttonDisabledColor;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            _radioCircle(selected: selected, enabled: enabled),
            8.horizontalSpace,
            Text(label, style: AppTextStyleSU.regular16(textColor)),
            if (trailing != null) ...[
              4.horizontalSpace,
              Text(trailing, style: AppTextStyleSU.regular16(textColor)),
            ],
            if (showInfo) ...[
              8.horizontalSpace,
              SvgPicture.string(_infoIcon, width: 20.w, height: 20.w),
            ],
          ],
        ),
      ),
    );
  }

  Widget _radioCircle({required bool selected, required bool enabled}) {
    final color =
        enabled ? AppColors.primaryColor : AppColors.buttonDisabledColor;
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      alignment: Alignment.center,
      child:
          selected
              ? Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              )
              : null,
    );
  }

  Widget _checkboxRow(_PayItem item) {
    final selected = _selected.contains(item.id);
    return InkWell(
      onTap: () => _toggleItem(item.id),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            _checkbox(selected),
            8.horizontalSpace,
            Text(
              '${item.label}${item.varies ? ' *' : ''}',
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _allItemsCheckbox() {
    return InkWell(
      onTap: _toggleAll,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            _checkbox(_allSelected),
            8.horizontalSpace,
            Text(
              AppLocalizations.of(context).autopayAllItems,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _checkbox(bool selected) {
    if (selected) {
      return Container(
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          color: AppColors.primaryText,
          borderRadius: BorderRadius.circular(3.r),
        ),
        alignment: Alignment.center,
        child: SvgPicture.string(
          '''<svg width="14" height="14" viewBox="0 0 14 14" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.9 7.3L5.5 9.9L11.1 4.3" stroke="white" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
        ),
      );
    }
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryText, width: 1.5),
        borderRadius: BorderRadius.circular(3.r),
      ),
    );
  }

  static const _noteLines = [
    'Using AutoPay feature is 100% free.',
    'No additional fee will be applied to your AutoPayments.',
    'AutoPay will be automatically disabled if you take a loan. You cannot re-enable AutoPay until all active loan balances are fully cleared.',
    'Value of some charges may vary every month.',
    'If your wallet lacks the necessary funds and you do not top up the wallet within 24 hours, a \$20 penalty + HST will apply, followed by standard late fees + HST if the charge deadline is missed.',
  ];

  static const _infoIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_567_132109)">
<path d="M10.0003 13.3327V9.99935M10.0003 6.66602H10.0087M18.3337 9.99935C18.3337 14.6017 14.6027 18.3327 10.0003 18.3327C5.39795 18.3327 1.66699 14.6017 1.66699 9.99935C1.66699 5.39698 5.39795 1.66602 10.0003 1.66602C14.6027 1.66602 18.3337 5.39698 18.3337 9.99935Z" stroke="#6B7280" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_567_132109">
<rect width="20" height="20" fill="white"/>
</clipPath>
</defs>
</svg>
''';
}
