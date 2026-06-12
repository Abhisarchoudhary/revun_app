import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/app_pages/wallet/add_funds/view/add_funds_success_screen.dart';
import 'package:revun/app_pages/wallet/add_funds/widgets/topup_summary_icons.dart';
import 'package:revun/app_pages/wallet/request_funds/view/select_payment_method_screen.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AddFundsAmountScreen extends StatefulWidget {
  const AddFundsAmountScreen({super.key});

  static const List<int> quickAmounts = [200, 500, 1000, 1500];

  @override
  State<AddFundsAmountScreen> createState() => _AddFundsAmountScreenState();
}

class _AddFundsAmountScreenState extends State<AddFundsAmountScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isKeyboardVisible = false;
  int? _selectedPill;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    _controller.addListener(_onTextChanged);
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

  void _onTextChanged() {
    final raw = _rawAmount();
    final matchIndex = AddFundsAmountScreen.quickAmounts.indexWhere(
      (v) => v == raw,
    );
    if (matchIndex != _selectedPill) {
      setState(() => _selectedPill = matchIndex >= 0 ? matchIndex : null);
    } else {
      setState(() {});
    }
  }

  int _rawAmount() {
    final cleaned = _controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  bool get _canContinue => _rawAmount() > 0;

  void _selectPill(int index) {
    final amount = AddFundsAmountScreen.quickAmounts[index];
    _controller.text = amount.toString();
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    _focusNode.unfocus();
  }

  Future<void> _onContinue() async {
    _focusNode.unfocus();
    final amount = _rawAmount().toDouble();
    final l10n = AppLocalizations.of(context);
    final method = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'add_funds_flow'),
        builder: (_) => SelectPaymentMethodScreen(
          appBarTitle: l10n.walletAddFunds,
          heading: l10n.walletPaymentMethod,
          ctaText: l10n.walletAdd,
        ),
      ),
    );
    if (!mounted || method == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'add_funds_flow'),
        builder: (_) =>
            AddFundsSuccessScreen(amount: amount, paymentMethod: method),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => TransactionDetails(
          status: TxnDetailStatus.paid,
          amount: amount,
          badgeLabel: l10n.walletTopUp,
          typeLabel: l10n.walletWalletTopUp,
          paymentMethod: method,
          showLeaseInfo: false,
          showBreakdown: false,
          receivedByWidget: const TopUpReceivedByRevunRow(),
          paidToWidget: const TopUpPaidToWalletRow(),
        ),
      ),
      (route) => route.settings.name != 'add_funds_flow',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).walletAddFunds),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
              children: [
                Text(
                  AppLocalizations.of(context).walletAddFunds,
                  style: AppTextStyleSU.semiBold(
                    AppColors.primaryText,
                    24,
                  ).copyWith(height: 32 / 24, letterSpacing: -0.32),
                ),
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).walletAddFundsSubtitle,
                  style: AppTextStyleSU.regular16(
                    AppColors.secondaryText,
                  ).copyWith(height: 22.4 / 16),
                ),
                16.verticalSpace,
                _amountInput(),
                8.verticalSpace,
                _pillRow(),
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

  Widget _pillRow() {
    return Row(
      children: List.generate(AddFundsAmountScreen.quickAmounts.length, (i) {
        final amount = AddFundsAmountScreen.quickAmounts[i];
        final isSelected = _selectedPill == i;
        return Padding(
          padding: EdgeInsets.only(
            right:
                i == AddFundsAmountScreen.quickAmounts.length - 1 ? 0 : 8.w,
          ),
          child: InkWell(
            onTap: () => _selectPill(i),
            borderRadius: BorderRadius.circular(100.r),
            child: Container(
              constraints: BoxConstraints(minWidth: 64.w),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.backButtonBGColor
                    : Colors.white,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryText
                      : AppColors.fieldBorderColor,
                  width: isSelected ? 2 : 1.5,
                ),
                borderRadius: BorderRadius.circular(100.r),
              ),
              alignment: Alignment.center,
              child: Text(
                '\$$amount',
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
          ),
        );
      }),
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
        text: AppLocalizations.of(context).continueButton,
        isDisabled: !_canContinue,
        onPressed: _onContinue,
      ),
    );
  }
}
