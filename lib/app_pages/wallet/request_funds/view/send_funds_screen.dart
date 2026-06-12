import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_svgs.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_fund_payload.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/amount_numpad.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/wallet_user_agreement_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

enum _SendInputMode { idle, numpad, keyboard }

enum _SendPayMethod { applePay, stripe, bankDeposit, billPayment }

typedef SendFundsCallback =
    void Function({
      required double amount,
      required String paymentMethod,
      DateTime? repayDate,
      String? note,
    });

class SendFundsScreen extends StatefulWidget {
  final RequestFundPayload payload;
  final SendFundsCallback? onPaid;

  const SendFundsScreen({super.key, required this.payload, this.onPaid});

  @override
  State<SendFundsScreen> createState() => _SendFundsScreenState();
}

class _SendFundsScreenState extends State<SendFundsScreen> {
  static const int _noteMaxChars = 140;
  static const List<int> _quickDays = [0, 1, 2, 4, 7, 10];

  final TextEditingController _noteController = TextEditingController();
  final FocusNode _noteFocus = FocusNode();

  late String _amountRaw;
  _SendInputMode _mode = _SendInputMode.idle;
  bool _repayEnabled = false;
  DateTime? _repayDate;
  int? _selectedQuickDays;
  _SendPayMethod _selectedMethod = _SendPayMethod.applePay;

  @override
  void initState() {
    super.initState();
    _amountRaw = _initialAmountRaw(widget.payload.amount);
    if ((widget.payload.reason ?? '').isNotEmpty) {
      _noteController.text = widget.payload.reason!;
    }
    _noteFocus.addListener(_onNoteFocusChanged);
    _noteController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _noteFocus.removeListener(_onNoteFocusChanged);
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  String _initialAmountRaw(double v) {
    if (v <= 0) return '';
    final fixed = v.toStringAsFixed(2);
    if (fixed.endsWith('.00')) return fixed.substring(0, fixed.length - 3);
    return fixed;
  }

  void _onNoteFocusChanged() {
    if (_noteFocus.hasFocus && _mode != _SendInputMode.keyboard) {
      setState(() => _mode = _SendInputMode.keyboard);
    } else if (!_noteFocus.hasFocus && _mode == _SendInputMode.keyboard) {
      setState(() => _mode = _SendInputMode.idle);
    }
  }

  double get _amount => double.tryParse(_amountRaw) ?? 0;

  bool get _canPay => _amount > 0;

  void _openNumpad() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _mode = _SendInputMode.numpad);
  }

  void _dismissAll() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _mode = _SendInputMode.idle);
  }

  void _onKey(String key) {
    setState(() {
      if (key == '.') {
        if (_amountRaw.contains('.')) return;
        _amountRaw = _amountRaw.isEmpty ? '0.' : '$_amountRaw.';
        return;
      }
      if (_amountRaw.contains('.')) {
        final decimals = _amountRaw.split('.')[1];
        if (decimals.length >= 2) return;
      }
      if (_amountRaw == '0' || _amountRaw.isEmpty) {
        _amountRaw = key;
      } else {
        _amountRaw = '$_amountRaw$key';
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amountRaw.isEmpty) return;
      _amountRaw = _amountRaw.substring(0, _amountRaw.length - 1);
    });
  }

  String _formatAmount() {
    if (_amountRaw.isEmpty) return '0';
    final parts = _amountRaw.split('.');
    final intPart = parts[0];
    final reversed = intPart.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(reversed[i]);
    }
    final intGrouped = buf.toString().split('').reversed.join('');
    return parts.length > 1 ? '$intGrouped.${parts[1]}' : intGrouped;
  }

  void _toggleRepay(bool value) {
    setState(() {
      _repayEnabled = value;
      if (!value) {
        _repayDate = null;
        _selectedQuickDays = null;
      }
    });
  }

  void _pickQuickDays(int days) {
    setState(() {
      _selectedQuickDays = days;
      _repayDate = DateTime.now().add(Duration(days: days));
    });
  }

  Future<void> _pickRepayDate() async {
    _dismissAll();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _repayDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      _repayDate = picked;
      _selectedQuickDays = null;
    });
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _methodLabel(_SendPayMethod m) {
    switch (m) {
      case _SendPayMethod.applePay:
        return 'Apple Pay';
      case _SendPayMethod.stripe:
        return 'Stripe';
      case _SendPayMethod.bankDeposit:
        return 'Bank deposit';
      case _SendPayMethod.billPayment:
        return 'Bill payment';
    }
  }

  Future<void> _onPay() async {
    if (!_canPay) return;
    _dismissAll();
    final agreed = await WalletUserAgreementDialog.show(context);
    if (agreed != true || !mounted) return;
    widget.onPaid?.call(
      amount: _amount,
      paymentMethod: _methodLabel(_selectedMethod),
      repayDate: _repayEnabled ? _repayDate : null,
      note:
          _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: CommonAppbar(title: AppLocalizations.of(context).sendFundsTitle),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _dismissAll,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
                children: [
                  _recipientRow(),
                  24.verticalSpace,
                  _amountSection(),
                  16.verticalSpace,
                  _noteSection(),
                  _repayDateSection(),
                  32.verticalSpace,
                  _paymentMethodsSection(),
                  24.verticalSpace,
                ],
              ),
            ),
            _bottomArea(),
          ],
        ),
      ),
    );
  }

  Widget _recipientRow() => Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      children: [
        Text(
          AppLocalizations.of(context).sendFundsTitle,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        const Spacer(),
        _avatar(),
        8.horizontalSpace,
        Text(
          widget.payload.recipientName.isEmpty
              ? AppLocalizations.of(context).sendFundsRecipient
              : widget.payload.recipientName,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    ),
  );

  Widget _amountSection() => Column(
    children: [
      GestureDetector(
        onTap: _openNumpad,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 16, 30, 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('\$', style: AppTextStyleSU.regular24(AppColors.lightText)),
              8.horizontalSpace,
              Text(
                _formatAmount(),
                style: AppTextStyleSU.semiBold(AppColors.newPrimaryColor, 40),
              ),
              if (_mode == _SendInputMode.numpad)
                Container(
                  margin: EdgeInsets.only(left: 2.w),
                  width: 2.w,
                  height: 32.h,
                  color: AppColors.primaryColor,
                ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _noteSection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: TextField(
        controller: _noteController,
        focusNode: _noteFocus,
        maxLines: 2,
        maxLength: _noteMaxChars,
        style: AppTextStyleSU.regular16(AppColors.primaryText),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).sendFundsAddNote,
          hintStyle: AppTextStyleSU.regular16(AppColors.textPlaceholder),
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          isCollapsed: true,
          counterText: '',
        ),
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _dismissAll(),
      ),
    );
  }

  Widget _repayDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 16.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).sendFundsRepayDate,
                  style: AppTextStyleSU.regular(AppColors.primaryText, 18),
                ),
              ),
              Switch.adaptive(
                value: _repayEnabled,
                onChanged: _toggleRepay,
                activeTrackColor: AppColors.newPrimaryColor,
              ),
            ],
          ),
        ),
        if (_repayEnabled) ...[
          SizedBox(
            height: 40.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _quickDays.length,
              separatorBuilder: (_, __) => 8.horizontalSpace,
              itemBuilder: (_, i) => _quickPill(_quickDays[i]),
            ),
          ),
          12.verticalSpace,
          InkWell(
            onTap: _pickRepayDate,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              height: 50.h,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.fieldBorderColor,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _repayDate == null
                          ? AppLocalizations.of(context).sendFundsDatePlaceholder
                          : _formatDate(_repayDate!),
                      style: AppTextStyleSU.regular(
                        _repayDate == null
                            ? AppColors.textPlaceholder
                            : AppColors.primaryText,
                        18,
                      ),
                    ),
                  ),
                  SvgPicture.string(
                    '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 8.8H3M21 8.8V17.2C21 18.8802 21 19.7202 20.673 20.362C20.3854 20.9265 19.9265 21.3854 19.362 21.673C18.7202 22 17.8802 22 16.2 22H7.8C6.11984 22 5.27976 22 4.63803 21.673C4.07354 21.3854 3.6146 20.9265 3.32698 20.362C3 19.7202 3 18.8802 3 17.2V8.8M21 8.8C21 7.11984 21 6.27976 20.673 5.63803C20.3854 5.07354 19.9265 4.6146 19.362 4.32698C18.7202 4 17.8802 4 16.2 4H7.8C6.11984 4 5.27976 4 4.63803 4.32698C4.07354 4.6146 3.6146 5.07354 3.32698 5.63803C3 6.27976 3 7.11984 3 8.8M16 2V4M8 2V4" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7 12.5C7.155 12.5 7.26434 12.5473 7.36035 12.6426C7.45429 12.7359 7.50101 12.8424 7.5 12.9961C7.49888 13.155 7.45058 13.2668 7.35645 13.3623C7.26633 13.4537 7.15981 13.5007 7.00195 13.5H7C6.84308 13.5 6.73538 13.4523 6.64258 13.3594C6.54874 13.2652 6.50041 13.156 6.5 12.999C6.49963 12.844 6.5467 12.7363 6.64062 12.6426C6.73579 12.5477 6.84489 12.5 7 12.5Z" stroke="#001D3D"/>
<path d="M12 12.5C12.155 12.5 12.2643 12.5473 12.3604 12.6426C12.4543 12.7359 12.501 12.8424 12.5 12.9961C12.4989 13.155 12.4506 13.2668 12.3564 13.3623C12.2663 13.4537 12.1598 13.5007 12.002 13.5H12C11.8431 13.5 11.7354 13.4523 11.6426 13.3594C11.5487 13.2652 11.5004 13.156 11.5 12.999C11.4996 12.844 11.5467 12.7363 11.6406 12.6426C11.7358 12.5477 11.8449 12.5 12 12.5Z" stroke="#001D3D"/>
<path d="M17 12.5C17.155 12.5 17.2643 12.5473 17.3604 12.6426C17.4543 12.7359 17.501 12.8424 17.5 12.9961C17.4989 13.155 17.4506 13.2668 17.3564 13.3623C17.2663 13.4537 17.1598 13.5007 17.002 13.5H17C16.8431 13.5 16.7354 13.4523 16.6426 13.3594C16.5487 13.2652 16.5004 13.156 16.5 12.999C16.4996 12.844 16.5467 12.7363 16.6406 12.6426C16.7358 12.5477 16.8449 12.5 17 12.5Z" stroke="#001D3D"/>
</svg>
''',
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _quickPill(int days) {
    final isSelected = _selectedQuickDays == days;
    final label =
        days == 0
            ? AppLocalizations.of(context).sendFundsToday
            : '$days day${days == 1 ? '' : 's'}';
    return InkWell(
      onTap: () => _pickQuickDays(days),
      borderRadius: BorderRadius.circular(100.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                isSelected
                    ? AppColors.primaryColor
                    : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
          color:
              isSelected
                  ? AppColors.primaryColor.withValues(alpha: 0.08)
                  : Colors.white,
          borderRadius: BorderRadius.circular(100.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ),
    );
  }

  Widget _paymentMethodsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).sendFundsPaymentMethods,
          style: AppTextStyleSU.semiBold(AppColors.primaryText, 20),
        ),
        12.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(16.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _methodOption(
                type: _SendPayMethod.applePay,
                svg: PaymentMethodSvgs.applePay,
                highlight: true,
              ),
              _methodDivider(),
              _methodOption(
                type: _SendPayMethod.stripe,
                svg: PaymentMethodSvgs.stripe,
              ),
              _methodDivider(),
              _methodOption(
                type: _SendPayMethod.bankDeposit,
                svg: PaymentMethodSvgs.bankDeposit,
              ),
              _methodDivider(),
              _methodOption(
                type: _SendPayMethod.billPayment,
                svg: PaymentMethodSvgs.billPayment,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _methodOption({
    required _SendPayMethod type,
    required String svg,
    bool highlight = false,
  }) {
    final isSelected = _selectedMethod == type;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = type),
      child: Container(
        height: 74.h,
        color: isSelected ? const Color(0xFFF6F7F8) : Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            _radio(isSelected),
            12.horizontalSpace,
            Expanded(
              child: SvgPicture.string(
                svg,
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radio(bool selected) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryText, width: 1.5),
        color: Colors.white,
      ),
      child:
          selected
              ? Center(
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              )
              : null,
    );
  }

  Widget _methodDivider() =>
      Container(height: 1, color: AppColors.fieldBorderColor);

  Widget _bottomArea() {
    switch (_mode) {
      case _SendInputMode.numpad:
        return AmountNumpad(onKey: _onKey, onBackspace: _onBackspace);
      case _SendInputMode.keyboard:
        return KeyboardToolbar(focusNodes: [_noteFocus], onDone: _dismissAll);
      case _SendInputMode.idle:
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
          child: AppCommonButton(
            width: double.infinity,
            text: AppLocalizations.of(context).sendFundsPay,
            isDisabled: !_canPay,
            onPressed: _onPay,
          ),
        );
    }
  }

  Widget _avatar() {
    final url = widget.payload.recipientAvatarUrl;
    return Container(
      width: 32.w,
      height: 32.w,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.backButtonBGColor,
      ),
      clipBehavior: Clip.antiAlias,
      child:
          url != null && url.contains('http')
              ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Icon(
                      Icons.person,
                      color: AppColors.subTextColor,
                      size: 18.r,
                    ),
              )
              : url != null
              ? Image.asset(ImagePath.profileImage1, fit: BoxFit.cover)
              : Icon(Icons.person, color: AppColors.subTextColor, size: 18.r),
    );
  }
}
