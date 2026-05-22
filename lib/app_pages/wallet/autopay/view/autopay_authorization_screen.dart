import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wallet/autopay/view/autopay_success_screen.dart';
import 'package:revun/app_pages/wallet/autopay/view/setup_autopay_screen.dart';
import 'package:revun/app_pages/wallet/autopay/widgets/autopay_current_dues_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AutoPayAuthorizationScreen extends StatefulWidget {
  final AutoPayType type;
  final List<String> selectedItemIds;
  final bool allSelected;
  final VoidCallback? onComplete;

  const AutoPayAuthorizationScreen({
    super.key,
    required this.type,
    required this.selectedItemIds,
    required this.allSelected,
    this.onComplete,
  });

  @override
  State<AutoPayAuthorizationScreen> createState() =>
      _AutoPayAuthorizationScreenState();
}

class _AutoPayAuthorizationScreenState
    extends State<AutoPayAuthorizationScreen> {
  bool _authorized = false;

  String get _paymentDateLabel =>
      widget.type == AutoPayType.instantly
          ? 'AutoPay instantly'
          : 'Custom date';

  String get _selectionLabel {
    if (widget.allSelected) return 'All items';
    if (widget.selectedItemIds.length == 1) {
      return widget.selectedItemIds.first[0].toUpperCase() +
          widget.selectedItemIds.first.substring(1);
    }
    return '${widget.selectedItemIds.length} items';
  }

  Future<void> _onContinue() async {
    final shouldPay = await AutoPayCurrentDuesDialog.show(context);
    if (!mounted) return;
    await PreferencesManager.setBool(PreferencesKeys.autoPayEnabled, true);
    if (!mounted) return;
    if (widget.onComplete != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AutoPaySuccessScreen(
            message: 'AutoPay is set up',
            submessage: 'Now sit back, and relax!',
            paidCurrentDues: shouldPay == true,
            onComplete: widget.onComplete,
          ),
        ),
      );
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder:
            (_) => AutoPaySuccessScreen(
              message: 'AutoPay is set up',
              submessage: 'Now sit back, and relax!',
              paidCurrentDues: shouldPay == true,
            ),
      ),
      (route) => route.settings.name == "/wallet_page",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'AutoPay'),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'AutoPay ',
                          style: AppTextStyleSU.bold(AppColors.primaryText, 24),
                        ),
                        TextSpan(
                          text: 'Authorization',
                          style: AppTextStyleSU.bold(
                            AppColors.newPrimaryColor,
                            24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: InkWell(
                    onTap: () => setState(() => _authorized = !_authorized),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _checkbox(_authorized),
                          8.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                2.verticalSpace,
                                Text(
                                  'I authorize',
                                  style: AppTextStyleSU.semiBold(
                                    AppColors.primaryText,
                                    18,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  'By tapping “I authorize,” you provide Revun the ongoing authority to automatically deduct the full amount of your selected charges from your Wallet balance.',
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ).copyWith(height: 1.4),
                                ),
                                16.verticalSpace,
                                Text(
                                  'You understand that:',
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryText,
                                  ),
                                ),
                                ..._authPoints.asMap().entries.map(
                                  (e) => Padding(
                                    padding: EdgeInsets.only(
                                      left: 16.w,
                                      top: 4.h,
                                    ),
                                    child: Text(
                                      '${e.key + 1}. ${e.value}',
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryText,
                                      ).copyWith(height: 1.4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                20.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    'Summary',
                    style: AppTextStyleSU.bold(AppColors.primaryText, 20),
                  ),
                ),
                _summaryRow('Payment date', _paymentDateLabel),
                _summaryRow('Selection', _selectionLabel),
                _summaryRow('Funding Source', 'Wallet'),
                24.verticalSpace,
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: AppCommonButton(
              width: double.infinity,
              text: 'Continue',
              isDisabled: !_authorized,
              onPressed: _onContinue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyleSU.regular(AppColors.secondaryText, 18),
          ),
        ),
        Text(value, style: AppTextStyleSU.regular16(AppColors.primaryText)),
      ],
    ),
  );

  Widget _checkbox(bool selected) {
    if (selected) {
      return Container(
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          color: AppColors.newPrimaryColor,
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
        border: Border.all(color: AppColors.newPrimaryColor, width: 1.5),
        borderRadius: BorderRadius.circular(3.r),
      ),
    );
  }

  static const _authPoints = [
    'Deductions will occur according to your\n    selected method (Bulk or Instant).',
    'If your Wallet balance is insufficient, a\n    24-hour grace period will be granted\n    before a \$20 penalty is applied.',
    'You can revoke this authorization at any\n    time within your Wallet settings.',
  ];
}
