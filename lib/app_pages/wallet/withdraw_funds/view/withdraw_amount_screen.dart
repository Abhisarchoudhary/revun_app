import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/app_pages/wallet/add_funds/widgets/topup_summary_icons.dart';
import 'package:revun/app_pages/wallet/withdraw_funds/view/bank_details_screen.dart';
import 'package:revun/app_pages/wallet/withdraw_funds/view/pin_verification_screen.dart';
import 'package:revun/app_pages/wallet/withdraw_funds/view/withdraw_success_screen.dart';
import 'package:revun/app_pages/wallet/withdraw_funds/widgets/withdraw_paid_by_wallet_row.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class WithdrawAmountScreen extends StatefulWidget {
  final double walletBalance;

  const WithdrawAmountScreen({super.key, required this.walletBalance});

  @override
  State<WithdrawAmountScreen> createState() => _WithdrawAmountScreenState();
}

class _WithdrawAmountScreenState extends State<WithdrawAmountScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    final visible = _focusNode.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  int _rawAmount() {
    final cleaned = _controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  bool get _canWithdraw {
    final amt = _rawAmount();
    return amt > 0 && amt <= widget.walletBalance;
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

  void _openBankDetails() {
    _focusNode.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'withdraw_flow'),
        builder: (_) => const BankDetailsScreen(),
      ),
    );
  }

  Future<void> _onWithdraw() async {
    _focusNode.unfocus();
    final amount = _rawAmount().toDouble();
    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'withdraw_flow'),
        builder: (_) => const PinVerificationScreen(),
      ),
    );
    if (!mounted || verified != true) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'withdraw_flow'),
        builder: (_) => const WithdrawSuccessScreen(),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => TransactionDetails(
          status: TxnDetailStatus.paid,
          amount: amount,
          badgeLabel: AppLocalizations.of(context).withdrawAmountTopUpBadge,
          typeLabel: AppLocalizations.of(context).withdrawAmountWithdrawalType,
          showLeaseInfo: false,
          showBreakdown: false,
          showPaymentMethod: false,
          paidByWidget: const WithdrawPaidByWalletRow(),
          receivedByWidget: const TopUpReceivedByRevunRow(),
        ),
      ),
      (route) => route.settings.name != 'withdraw_flow',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).withdrawAmountTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).withdrawAmountWalletBalance,
                        style: AppTextStyleSU.regular(
                          AppColors.secondaryText,
                          18,
                        ),
                      ),
                    ),
                    Text(
                      _formatMoney(widget.walletBalance),
                      style: AppTextStyleSU.regular(
                        AppColors.primaryText,
                        24,
                      ).copyWith(height: 28 / 24, letterSpacing: -0.32),
                    ),
                  ],
                ),
                39.verticalSpace,
                Text(
                  AppLocalizations.of(context).withdrawAmountHeading,
                  style: AppTextStyleSU.semiBold(
                    AppColors.primaryText,
                    24,
                  ).copyWith(height: 32 / 24, letterSpacing: -0.32),
                ),
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).withdrawAmountNoCharge,
                  style: AppTextStyleSU.regular16(
                    AppColors.secondaryText,
                  ).copyWith(height: 22.4 / 16),
                ),
                16.verticalSpace,
                _amountInput(),
                32.verticalSpace,
                _directDepositRow(),
                Image.asset(
                  'assets/images/withdraw_card.png',
                  fit: BoxFit.cover,
                ),
              ],
            ),
          ),
          _bottomArea(),
        ],
      ),
    );
  }

  Widget _amountInput() {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Text(
            '\$',
            style: AppTextStyleSU.regular(
              _controller.text.isEmpty
                  ? AppColors.textPlaceholder
                  : AppColors.primaryText,
              18,
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
              style: AppTextStyleSU.regular18(AppColors.primaryText),
              cursorColor: AppColors.primaryText,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _focusNode.unfocus(),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: AppTextStyleSU.regular18(AppColors.textPlaceholder),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _directDepositRow() {
    return InkWell(
      onTap: _openBankDetails,
      borderRadius: BorderRadius.circular(24.r),
      child: Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Row(
          children: [
            SizedBox(
              width: 50.w,
              height: 50.w,
              child: Center(
                child: SvgPicture.string(
                  '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16 2.667L4 8.667h24l-12-6Z" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M6 14v10M11.333 14v10M16 14v10M20.667 14v10M26 14v10M3 24h26M3 28h26" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''',
                  width: 32.w,
                  height: 32.w,
                ),
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                AppLocalizations.of(context).withdrawAmountDirectDepositForm,
                style: AppTextStyleSU.regular(
                  AppColors.primaryText,
                  18,
                ).copyWith(height: 24 / 18),
              ),
            ),
            SvgPicture.string(
              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 22C17.523 22 22 17.523 22 12C22 6.477 17.523 2 12 2C6.477 2 2 6.477 2 12C2 17.523 6.477 22 12 22Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M8.5 12.5L10.5 14.5L15.5 9.5" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              width: 24.w,
              height: 24.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomArea() {
    if (_isKeyboardVisible) {
      return KeyboardToolbar(
        focusNodes: [_focusNode],
        onDone: () => _focusNode.unfocus(),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      child: AppCommonButton(
        width: double.infinity,
        text: AppLocalizations.of(context).withdrawAmountWithdrawButton,
        isDisabled: !_canWithdraw,
        onPressed: _onWithdraw,
      ),
    );
  }
}
