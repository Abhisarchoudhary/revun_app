import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_stays/payment/payment_method_screen.dart';
import 'package:revun/app_pages/my_stays/payment/payment_models.dart';
import 'package:revun/app_pages/my_stays/payment/payment_success_screen.dart';
import 'package:revun/app_pages/my_stays/view/transaction_details.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PaymentScreen extends StatefulWidget {
  final List<PayableItem> items;
  final String dueDate;
  final double walletBalance;
  final String referenceId;
  final String leaseNo;
  final DateTime postedAt;
  final PaymentSuccessCallback onComplete;

  const PaymentScreen({
    super.key,
    required this.items,
    required this.onComplete,
    this.dueDate = "Dec 31, 2025",
    this.walletBalance = 2400,
    this.referenceId = "#71d99721f54a",
    this.leaseNo = "87654321",
    required this.postedAt,
  });

  bool get isSingle => items.length == 1;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final List<PayableItem> _items;
  final Map<String, FocusNode> _focusNodes = {};
  final Map<String, TextEditingController> _controllers = {};
  String? _editingId;
  bool _includeWallet = false;
  bool _showAmountUpdatedToast = false;

  static const Color _bgPaymentDue = Color(0xFFF7F9FC);

  @override
  void initState() {
    super.initState();
    _items = widget.items;
    for (final item in _items) {
      final node = FocusNode();
      node.addListener(() {
        if (!node.hasFocus && _editingId == item.id) {
          setState(() => _editingId = null);
        }
      });
      _focusNodes[item.id] = node;
      _controllers[item.id] = TextEditingController(
        text: _formatRaw(item.amount),
      );
    }
    _recomputeTax();
  }

  static const double _taxRate = 0.13;

  /// Recalculates every auto (non-selectable) item — e.g. HST tax — as 13% of
  /// the currently selected, user-selectable charges. Keeps the row always
  /// included and its controller text in sync.
  void _recomputeTax() {
    final base = _items
        .where((i) => i.selectable && i.selected)
        .fold<double>(0, (sum, i) => sum + i.amount);
    final tax = double.parse((base * _taxRate).toStringAsFixed(2));
    for (final item in _items.where((i) => !i.selectable)) {
      item.amount = tax;
      item.selected = true;
      _controllers[item.id]?.text = _formatRaw(item.amount);
    }
  }

  @override
  void dispose() {
    for (final n in _focusNodes.values) {
      n.dispose();
    }
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _formatRaw(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(2) : v.toStringAsFixed(2);

  String _money(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return "\$$whole.${parts[1]}";
  }

  double get _selectedTotal =>
      _items.where((i) => i.selected).fold(0.0, (sum, i) => sum + i.amount);

  double get _walletApplied =>
      _includeWallet
          ? (_selectedTotal < widget.walletBalance
              ? _selectedTotal
              : widget.walletBalance)
          : 0;

  double get _payable {
    final v = _selectedTotal - _walletApplied;
    return v < 0 ? 0 : v;
  }

  void _startEdit(PayableItem item) {
    if (!item.selectable) return;
    setState(() {
      _editingId = item.id;
      _controllers[item.id]!.text = _formatRaw(item.amount);
    });
    Future.delayed(const Duration(milliseconds: 50), () {
      _focusNodes[item.id]?.requestFocus();
    });
  }

  void _confirmEdit(PayableItem item) {
    final raw = _controllers[item.id]!.text.replaceAll(',', '').trim();
    final parsed = double.tryParse(raw);
    if (parsed != null && parsed >= 0) {
      final coerced = parsed == 0 ? 1.0 : parsed;
      setState(() {
        item.amount = coerced;
        _controllers[item.id]!.text = _formatRaw(coerced);
        _recomputeTax();
        _editingId = null;
        _showAmountUpdatedToast = true;
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showAmountUpdatedToast = false);
      });
    } else {
      setState(() => _editingId = null);
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _toggleSelected(PayableItem item) {
    if (!item.selectable) return;
    if (item.selected) {
      final selectedCount =
          _items.where((i) => i.selectable && i.selected).length;
      if (selectedCount <= 1) {
        ShowAppMessage.showToast(
          AppLocalizations.of(context).paymentAtLeastOneCharge,
        );
        return;
      }
    }
    setState(() {
      item.selected = !item.selected;
      _recomputeTax();
    });
  }

  void _resetAmounts() {
    setState(() {
      for (final item in _items) {
        if (!item.selectable) continue;
        item.amount = item.originalAmount;
        _controllers[item.id]!.text = _formatRaw(item.amount);
      }
      _recomputeTax();
      _editingId = null;
    });
  }

  void _onPay() {
    final breakdown =
        _items
            .where((i) => i.selected)
            .map((i) => BreakdownItem(label: i.label, amount: i.amount))
            .toList();
    if (_payable <= 0 && _includeWallet) {
      Navigator.push(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(name: 'payment_flow'),
          builder:
              (_) => PaymentSuccessScreen(
                paidAmount: _selectedTotal,
                breakdown: breakdown,
                paymentMethod: "Wallet",
                onDone: widget.onComplete,
              ),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'payment_flow'),
        builder:
            (_) => PaymentMethodScreen(
              payableAmount: _payable,
              breakdown: breakdown,
              onComplete: widget.onComplete,
            ),
      ),
    );
  }

  bool get _anyAmountEdited =>
      _items.any((i) => i.selectable && i.amount != i.originalAmount);

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).paymentTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _topBlock(),
                        if (widget.isSingle) _singleSummary() else _multiList(),
                      ],
                    ),
                  ),
                ),
                _bottomCta(),
              ],
            ),
          ),
          if (_showAmountUpdatedToast)
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom:
                  keyboardOpen
                      ? MediaQuery.of(context).viewInsets.bottom + 60.h
                      : 108.h,
              child: _toast(AppLocalizations.of(context).paymentAmountUpdated),
            ),
          if (keyboardOpen)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: _keyboardNextBar(),
            ),
        ],
      ),
    );
  }

  Widget _topBlock() {
    return Container(
      width: double.infinity,
      color: _bgPaymentDue,
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
      child: Column(
        children: [if (widget.isSingle) ..._singleHero() else ..._multiHero()],
      ),
    );
  }

  List<Widget> _singleHero() {
    final item = _items.first;
    final isEditing = _editingId == item.id;
    final modified = item.amount != item.originalAmount;
    return [
      Text(
        item.label,
        style: AppTextStyleSU.semiBold18(AppColors.subTextColor),
      ),
      12.verticalSpace,
      if (isEditing)
        _heroAmountField(item)
      else
        Text(
          _money(item.amount),
          style: TextStyle(
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.w400,
            fontSize: 38.sp,
            color: AppColors.primaryText,
            letterSpacing: -0.32,
            height: 1.2,
          ),
        ),
      16.verticalSpace,
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (modified && !isEditing) ...[_refreshButton(), 8.horizontalSpace],
          GestureDetector(
            onTap: () {
              if (isEditing) {
                _confirmEdit(item);
              } else {
                _startEdit(item);
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Text(
                isEditing
                    ? AppLocalizations.of(context).confirm
                    : AppLocalizations.of(context).paymentEditAmount,
                style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
              ),
            ),
          ),
        ],
      ),
      8.verticalSpace,
      Text(
        "Due by ${widget.dueDate}",
        style: AppTextStyleSU.regular14(AppColors.subTextColor),
      ),
    ];
  }

  Widget _heroAmountField(PayableItem item) {
    return Center(
      child: Container(
        height: 56.h,
        width: 220.w,
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFF9AA2B0), width: 1.5),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Text(
              "\$",
              style: TextStyle(
                fontSize: 38.sp,
                color: AppColors.primaryText,
                height: 1.2,
              ),
            ),
            4.horizontalSpace,
            Expanded(
              child: TextField(
                controller: _controllers[item.id],
                focusNode: _focusNodes[item.id],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.left,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontSize: 38.sp,
                  color: AppColors.primaryText,
                  height: 1.2,
                ),
                cursorColor: AppColors.primaryText,
                cursorWidth: 1,
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (_) => _confirmEdit(item),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _refreshButton() {
    return GestureDetector(
      onTap: _resetAmounts,
      behavior: HitTestBehavior.opaque,
      child: SvgPicture.string('''
<svg width="40" height="36" viewBox="0 0 40 36" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="40" height="36" rx="8" fill="white"/>
<path d="M11.667 16.3333C11.667 16.3333 13.3378 14.0568 14.6952 12.6985C16.0526 11.3402 17.9283 10.5 20.0003 10.5C24.1425 10.5 27.5003 13.8579 27.5003 18C27.5003 22.1421 24.1425 25.5 20.0003 25.5C16.5811 25.5 13.6963 23.2119 12.7935 20.0833M11.667 16.3333V11.3333M11.667 16.3333H16.667" stroke="#6E7787" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
    );
  }

  List<Widget> _multiHero() {
    return [
      Text(
        AppLocalizations.of(context).paymentTotalDue,
        style: AppTextStyleSU.semiBold18(AppColors.subTextColor),
      ),
      16.verticalSpace,
      Text(
        _money(_items.fold<double>(0, (s, i) => s + i.originalAmount)),
        style: TextStyle(
          fontFamily: 'Helvetica',
          fontWeight: FontWeight.w400,
          fontSize: 38.sp,
          color: AppColors.primaryText,
          letterSpacing: -0.32,
          height: 1.2,
        ),
      ),
      16.verticalSpace,
      Text(
        "Due by ${widget.dueDate}",
        style: AppTextStyleSU.regular14(AppColors.subTextColor),
      ),
    ];
  }

  Widget _singleSummary() {
    final item = _items.first;
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              AppLocalizations.of(context).paymentSummary,
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
          ),
          _summaryRow(
            label: AppLocalizations.of(context).paymentType,
            valueWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                8.horizontalSpace,
                SvgPicture.string(
                  '''<svg width="19" height="19" viewBox="0 0 19 19" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.08333 12.4167V9.08333M9.08333 5.75H9.09167M17.4167 9.08333C17.4167 13.6857 13.6857 17.4167 9.08333 17.4167C4.48096 17.4167 0.75 13.6857 0.75 9.08333C0.75 4.48096 4.48096 0.75 9.08333 0.75C13.6857 0.75 17.4167 4.48096 17.4167 9.08333Z" stroke="#6E7787" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
              ],
            ),
          ),
          _summaryRow(
            label: AppLocalizations.of(context).paymentLeaseNo,
            value: widget.leaseNo,
          ),
          _summaryRow(
            label: AppLocalizations.of(context).paymentReferenceId,
            valueWidget: GestureDetector(
              onTap: () async {
                await Clipboard.setData(
                  ClipboardData(text: widget.referenceId),
                );
                ShowAppMessage.showToast(
                  AppLocalizations.of(context).paymentCopiedToClipboard,
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.referenceId,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  8.horizontalSpace,
                  SvgPicture.string(
                    '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.125 11.4583C2.34843 11.4583 1.96015 11.4583 1.65386 11.3315C1.24548 11.1623 0.921024 10.8379 0.751867 10.4295C0.625 10.1232 0.625 9.7349 0.625 8.95833V3.29167C0.625 2.35825 0.625 1.89154 0.806656 1.53502C0.966445 1.22141 1.22141 0.966445 1.53502 0.806656C1.89154 0.625 2.35825 0.625 3.29167 0.625H8.95833C9.7349 0.625 10.1232 0.625 10.4295 0.751867C10.8379 0.921024 11.1623 1.24548 11.3315 1.65386C11.4583 1.96015 11.4583 2.34843 11.4583 3.125M9.125 17.2917H14.625C15.5584 17.2917 16.0251 17.2917 16.3817 17.11C16.6953 16.9502 16.9502 16.6953 17.11 16.3817C17.2917 16.0251 17.2917 15.5584 17.2917 14.625V9.125C17.2917 8.19158 17.2917 7.72487 17.11 7.36835C16.9502 7.05475 16.6953 6.79978 16.3817 6.63999C16.0251 6.45833 15.5584 6.45833 14.625 6.45833H9.125C8.19158 6.45833 7.72487 6.45833 7.36835 6.63999C7.05475 6.79978 6.79978 7.05475 6.63999 7.36835C6.45833 7.72487 6.45833 8.19158 6.45833 9.125V14.625C6.45833 15.5584 6.45833 16.0251 6.63999 16.3817C6.79978 16.6953 7.05475 16.9502 7.36835 17.11C7.72487 17.2917 8.19158 17.2917 9.125 17.2917Z" stroke="#6E7787" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  ),
                ],
              ),
            ),
          ),
          _summaryRow(
            label: AppLocalizations.of(context).paymentPosted,
            value: _formatPostedDate(widget.postedAt),
          ),
        ],
      ),
    );
  }

  String _formatPostedDate(DateTime d) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final hour = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    final ap = d.hour >= 12 ? "PM" : "AM";
    final mm = d.minute.toString().padLeft(2, '0');
    return "${months[d.month - 1]} ${d.day}, ${d.year} | "
        "${hour.toString().padLeft(2, '0')}:$mm $ap";
  }

  Widget _summaryRow({
    required String label,
    String? value,
    Widget? valueWidget,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular18(AppColors.subTextColor),
            ),
          ),
          if (valueWidget != null)
            valueWidget
          else
            Text(
              value ?? "",
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
        ],
      ),
    );
  }

  Widget _multiList() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Column(
        children: [
          ..._items.map(_multiItemRow),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            child: Container(height: 1, color: AppColors.fieldBorderColor),
          ),
          _walletInlineRow(
            AppLocalizations.of(context).paymentTotal,
            _money(_selectedTotal),
            valueColor: AppColors.primaryText,
          ),
          if (_includeWallet)
            _walletInlineRow(
              AppLocalizations.of(context).paymentWalletBalance,
              "- ${_money(_walletApplied)}",
              valueColor: const Color(0xFF5EA500),
            ),
          _multiActionButtons(),
        ],
      ),
    );
  }

  Widget _walletInlineRow(
    String label,
    String value, {
    required Color valueColor,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(52.w, 10.h, 16.w, 10.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
          ),
          Text(value, style: AppTextStyleSU.regular16(valueColor)),
        ],
      ),
    );
  }

  Widget _multiActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (_anyAmountEdited) ...[
            GestureDetector(
              onTap: _resetAmounts,
              behavior: HitTestBehavior.opaque,
              child: SvgPicture.string('''
<svg width="40" height="36" viewBox="0 0 40 36" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="40" height="36" rx="8" fill="#F6F7F8"/>
<path d="M11.6665 16.3333C11.6665 16.3333 13.3373 14.0568 14.6947 12.6985C16.0521 11.3402 17.9278 10.5 19.9998 10.5C24.142 10.5 27.4998 13.8579 27.4998 18C27.4998 22.1421 24.142 25.5 19.9998 25.5C16.5806 25.5 13.6958 23.2119 12.793 20.0833M11.6665 16.3333V11.3333M11.6665 16.3333H16.6665" stroke="#6E7787" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
            ),
            8.horizontalSpace,
          ],
          GestureDetector(
            onTap: () {
              final first = _items.firstWhere(
                (i) => i.selected,
                orElse: () => _items.first,
              );
              _startEdit(first);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Text(
                AppLocalizations.of(context).paymentEditAmount,
                style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _multiItemRow(PayableItem item) {
    if (!item.selectable) return _autoItemRow(item);
    final isEditing = _editingId == item.id;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => _toggleSelected(item),
            child: _checkbox(item.selected),
          ),
          16.horizontalSpace,
          Expanded(
            child: Text(
              item.label,
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
          ),
          if (isEditing)
            _inlineAmountField(item)
          else
            GestureDetector(
              onTap: () => _startEdit(item),
              behavior: HitTestBehavior.opaque,
              child: Text(
                _money(item.amount),
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
        ],
      ),
    );
  }

  /// Row for an auto-calculated, non-selectable charge (e.g. HST tax). Shows an
  /// info icon in place of the checkbox and is not tappable/editable.
  Widget _autoItemRow(PayableItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Empty space to keep the label aligned with the checkbox column.
          SizedBox(width: 20.w),
          16.horizontalSpace,
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    item.label,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ),
                6.horizontalSpace,
                Tooltip(
                  message: AppLocalizations.of(context).paymentHstTooltip,
                  triggerMode: TooltipTriggerMode.tap,
                  showDuration: const Duration(seconds: 3),
                  preferBelow: false,
                  child: Icon(
                    Icons.info_outline,
                    size: 16.w,
                    color: AppColors.subTextColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _money(item.amount),
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Widget _inlineAmountField(PayableItem item) {
    return Container(
      width: 96.w,
      padding: EdgeInsets.only(left: 4.w, right: 4.w, bottom: 2.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF9AA2B0), width: 1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("\$", style: AppTextStyleSU.regular16(AppColors.primaryText)),
          2.horizontalSpace,
          Expanded(
            child: TextField(
              controller: _controllers[item.id],
              focusNode: _focusNodes[item.id],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.right,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: AppTextStyleSU.regular16(AppColors.primaryText),
              cursorColor: AppColors.primaryText,
              cursorWidth: 1,
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => _confirmEdit(item),
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkbox(bool selected) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryText : Colors.white,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: selected ? AppColors.primaryText : AppColors.subTextColor,
          width: 1.5,
        ),
      ),
      child:
          selected ? Icon(Icons.check, size: 14.w, color: Colors.white) : null,
    );
  }

  Widget _bottomCta() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _includeWallet = !_includeWallet),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 8.h,
                    ),
                    child: _checkbox(_includeWallet),
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).paymentIncludeWalletBalance,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
                Text(
                  _money(widget.walletBalance),
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                AppLocalizations.of(context).paymentWalletCoversWholeAmount,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor,
                ).copyWith(height: 19.6 / 14),
              ),
            ),
            16.verticalSpace,
            GestureDetector(
              onTap: _onPay,
              child: Container(
                height: 50.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.newPrimaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  "Pay ${_money(_payable)}",
                  style: AppTextStyleSU.semiBold18(Colors.white),
                ),
              ),
            ),
            12.verticalSpace,
          ],
        ),
      ),
    );
  }

  void _saveEdit(PayableItem item) {
    final raw = _controllers[item.id]!.text.replaceAll(',', '').trim();
    final parsed = double.tryParse(raw);
    if (parsed != null && parsed >= 0) {
      final coerced = parsed == 0 ? 1.0 : parsed;
      item.amount = coerced;
      _controllers[item.id]!.text = _formatRaw(coerced);
      _recomputeTax();
      _showAmountUpdatedToast = true;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showAmountUpdatedToast = false);
      });
    }
  }

  Widget _keyboardNextBar() {
    // Only user-editable charges take part in keyboard navigation; auto items
    // (e.g. tax) have no editable field.
    final editableItems = _items.where((i) => i.selectable).toList();
    final orderedNodes = <FocusNode>[
      for (final item in editableItems)
        if (_focusNodes[item.id] != null) _focusNodes[item.id]!,
    ];
    final editingIdx =
        _editingId == null
            ? null
            : editableItems.indexWhere((i) => i.id == _editingId);
    return KeyboardToolbar(
      focusNodes: orderedNodes,
      currentIndex: (editingIdx != null && editingIdx >= 0) ? editingIdx : null,
      onAdvance: (_) {
        final currentId = _editingId;
        if (currentId == null) return;
        final currentIdx = editableItems.indexWhere((i) => i.id == currentId);
        if (currentIdx < 0 || currentIdx >= editableItems.length - 1) return;
        final current = editableItems[currentIdx];
        final next = editableItems[currentIdx + 1];
        _saveEdit(current);
        _controllers[next.id]!.text = _formatRaw(next.amount);
        setState(() {
          _editingId = next.id;
        });
        Future.delayed(const Duration(milliseconds: 50), () {
          if (!mounted) return;
          final nextNode = _focusNodes[next.id];
          if (nextNode != null) {
            FocusScope.of(context).requestFocus(nextNode);
            _controllers[next.id]!.selection = TextSelection.fromPosition(
              TextPosition(offset: _controllers[next.id]!.text.length),
            );
          }
        });
      },
      onDone: () {
        final id = _editingId;
        if (id != null) {
          final current = _items.firstWhere((i) => i.id == id);
          _saveEdit(current);
        }
        setState(() => _editingId = null);
      },
    );
  }

  Widget _toast(String text) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(text, style: AppTextStyleSU.regular14(Colors.white)),
      ),
    );
  }
}
