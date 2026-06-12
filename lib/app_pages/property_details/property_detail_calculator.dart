import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AlwaysOverlayThumb extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(24, 24);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    final overlayPaint =
        Paint()..color = sliderTheme.thumbColor!.withValues(alpha: 0.2);
    canvas.drawCircle(center, 16, overlayPaint);

    final thumbPaint = Paint()..color = sliderTheme.thumbColor!;
    canvas.drawCircle(center, 10, thumbPaint);
  }
}

class PropertyDetailCalculator extends StatefulWidget {
  const PropertyDetailCalculator({super.key, this.daysOnMarketLabel});

  final String? daysOnMarketLabel;

  @override
  State<PropertyDetailCalculator> createState() =>
      _PropertyDetailCalculatorState();
}

class _PropertyDetailCalculatorState extends State<PropertyDetailCalculator> {
  final _homePriceController = TextEditingController(text: '425000');
  final _interestRateController = TextEditingController(text: '6.5');
  final _downPaymentController = TextEditingController(text: '85000');
  final _downPaymentPercentController = TextEditingController(text: '20.0');
  final _propertyTaxController = TextEditingController(text: '350');
  final _maintenanceController = TextEditingController(text: '200');
  final _rentalIncomeController = TextEditingController(text: '2500');

  final FocusNode _homePriceFocus = FocusNode();
  final FocusNode _interestRateFocus = FocusNode();
  final FocusNode _downPaymentFocus = FocusNode();

  final FocusNode _propertyTaxFocus = FocusNode();
  final FocusNode _maintenanceFocus = FocusNode();
  final FocusNode _rentalIncomeFocus = FocusNode();

  late final List<FocusNode> _mortgageFocusNodes = [
    _homePriceFocus,
    _interestRateFocus,
    _downPaymentFocus,
  ];

  late final List<FocusNode> _cashFlowFocusNodes = [
    _propertyTaxFocus,
    _maintenanceFocus,
    _rentalIncomeFocus,
  ];

  late final List<FocusNode> _focusNodes = [
    ..._mortgageFocusNodes,
    ..._cashFlowFocusNodes,
  ];

  OverlayEntry? _toolbarEntry;
  bool _isKeyboardVisible = false;
  List<FocusNode>? _activeSet;
  FocusNode? _lastFocusedNode;

  void _updateKeyboardVisibility() {
    List<FocusNode>? active;
    FocusNode? focused;
    for (final n in _mortgageFocusNodes) {
      if (n.hasFocus) {
        active = _mortgageFocusNodes;
        focused = n;
        break;
      }
    }
    if (focused == null) {
      for (final n in _cashFlowFocusNodes) {
        if (n.hasFocus) {
          active = _cashFlowFocusNodes;
          focused = n;
          break;
        }
      }
    }

    final hasFocus = active != null;
    final setChanged = !identical(active, _activeSet);

    if (hasFocus) {
      if (setChanged) {
        _activeSet = active;
        if (_toolbarEntry != null) {
          _hideToolbarOverlay();
        }
        _showToolbarOverlay();
      }
      if (focused != _lastFocusedNode) {
        _lastFocusedNode = focused;
        _scrollFocusedIntoView(focused!);
      }
    } else {
      _activeSet = null;
      _lastFocusedNode = null;
      _hideToolbarOverlay();
    }

    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  void _scrollFocusedIntoView(FocusNode node) {
    // Wait for the keyboard to animate so layout reflects final viewInsets.
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted || !node.hasFocus) return;
      final ctx = node.context;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.3,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _showToolbarOverlay() {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null || _activeSet == null) return;
    final nodes = _activeSet!;
    _toolbarEntry = OverlayEntry(
      builder: (overlayContext) {
        final bottomInset = MediaQuery.viewInsetsOf(overlayContext).bottom;
        return Positioned(
          left: 0,
          right: 0,
          bottom: bottomInset,
          child: Material(
            color: Colors.transparent,
            child: KeyboardToolbar(
              focusNodes: nodes,
              onDone: _dismissKeyboard,
              doneLabel: AppLocalizations.of(context).done,
            ),
          ),
        );
      },
    );
    overlay.insert(_toolbarEntry!);
  }

  void _hideToolbarOverlay() {
    _toolbarEntry?.remove();
    _toolbarEntry = null;
  }

  final _sliderValue = ValueNotifier<double>(20);
  final _termYears = ValueNotifier<int>(30);
  final _mortgage = ValueNotifier<double>(0);
  final _cashFlow = ValueNotifier<double>(0);
  final _breakEven = ValueNotifier<double>(0);

  bool _updatingSync = false;

  static const _termOptions = [5, 10, 15, 20, 25, 30];
  final _currencyFormat = intl.NumberFormat('#,##0', 'en_US');

  @override
  void initState() {
    super.initState();
    _homePriceController.addListener(_onHomePriceChanged);
    _downPaymentController.addListener(_onDownPaymentDollarChanged);
    _sliderValue.addListener(_onSliderChanged);
    _interestRateController.addListener(_updateCalculations);
    _propertyTaxController.addListener(_updateCalculations);
    _maintenanceController.addListener(_updateCalculations);
    _rentalIncomeController.addListener(_updateCalculations);
    _termYears.addListener(_updateCalculations);
    for (final node in _focusNodes) {
      node.addListener(_updateKeyboardVisibility);
    }
    _updateCalculations();
  }

  @override
  void dispose() {
    _hideToolbarOverlay();
    _homePriceController.removeListener(_onHomePriceChanged);
    _downPaymentController.removeListener(_onDownPaymentDollarChanged);
    _sliderValue.removeListener(_onSliderChanged);
    _interestRateController.removeListener(_updateCalculations);
    _propertyTaxController.removeListener(_updateCalculations);
    _maintenanceController.removeListener(_updateCalculations);
    _rentalIncomeController.removeListener(_updateCalculations);
    _termYears.removeListener(_updateCalculations);
    _homePriceController.dispose();
    _interestRateController.dispose();
    _downPaymentController.dispose();
    _downPaymentPercentController.dispose();
    _propertyTaxController.dispose();
    _maintenanceController.dispose();
    _rentalIncomeController.dispose();
    for (final node in _focusNodes) {
      node.removeListener(_updateKeyboardVisibility);
      node.dispose();
    }
    _sliderValue.dispose();
    _termYears.dispose();
    _mortgage.dispose();
    _cashFlow.dispose();
    _breakEven.dispose();
    super.dispose();
  }

  double get _homePrice =>
      double.tryParse(_homePriceController.text.replaceAll(',', '')) ?? 0;

  double get _interestRate =>
      double.tryParse(_interestRateController.text) ?? 0;

  double get _downPaymentDollars =>
      double.tryParse(_downPaymentController.text.replaceAll(',', '')) ?? 0;

  double get _propertyTax =>
      double.tryParse(_propertyTaxController.text.replaceAll(',', '')) ?? 0;

  double get _maintenanceCost =>
      double.tryParse(_maintenanceController.text.replaceAll(',', '')) ?? 0;

  double get _rentalIncome =>
      double.tryParse(_rentalIncomeController.text.replaceAll(',', '')) ?? 0;

  double _computeMonthlyMortgage() {
    final principal = _homePrice - _downPaymentDollars;
    if (principal <= 0) return 0;
    final monthlyRate = _interestRate / 100 / 12;
    final n = _termYears.value * 12;
    if (monthlyRate == 0) return principal / n;
    final factor = pow(1 + monthlyRate, n).toDouble();
    return principal * monthlyRate * factor / (factor - 1);
  }

  double _computeBreakEven(double mortgagePayment) {
    final requiredPayment = _rentalIncome - _propertyTax - _maintenanceCost;
    if (requiredPayment <= 0 || _homePrice <= 0) return 100;
    final monthlyRate = _interestRate / 100 / 12;
    final n = _termYears.value * 12;
    final double requiredPrincipal;
    if (monthlyRate == 0) {
      requiredPrincipal = requiredPayment * n;
    } else {
      final factor = pow(1 + monthlyRate, n).toDouble();
      requiredPrincipal =
          requiredPayment * (factor - 1) / (monthlyRate * factor);
    }
    return ((_homePrice - requiredPrincipal) / _homePrice * 100).clamp(
      0.0,
      100.0,
    );
  }

  void _updateCalculations() {
    if (_updatingSync) return;
    final m = _computeMonthlyMortgage();
    _mortgage.value = m;
    _cashFlow.value = _rentalIncome - m - _propertyTax - _maintenanceCost;
    _breakEven.value = _computeBreakEven(m);
  }

  void _onHomePriceChanged() {
    if (_updatingSync) return;
    _updatingSync = true;
    final pct =
        double.tryParse(
          _downPaymentPercentController.text.replaceAll(',', ''),
        ) ??
        0;
    _downPaymentController.text = (_homePrice * pct / 100).toStringAsFixed(0);
    _updatingSync = false;
    _updateCalculations();
  }

  void _onDownPaymentDollarChanged() {
    if (_updatingSync) return;
    _updatingSync = true;
    final homePrice = _homePrice;
    if (homePrice > 0) {
      final dollar =
          double.tryParse(_downPaymentController.text.replaceAll(',', '')) ?? 0;
      final pct = (dollar / homePrice * 100).clamp(0.0, 100.0);
      _downPaymentPercentController.text = pct.toStringAsFixed(1);
      _sliderValue.value = pct;
    }
    _updatingSync = false;
    _updateCalculations();
  }

  void _onSliderChanged() {
    if (_updatingSync) return;
    _updatingSync = true;
    final pct = _sliderValue.value;
    _downPaymentPercentController.text = pct.toStringAsFixed(1);
    _downPaymentController.text = (_homePrice * pct / 100).toStringAsFixed(0);
    _updatingSync = false;
    _updateCalculations();
  }

  void _showTermPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (ctx) => ValueListenableBuilder<int>(
            valueListenable: _termYears,
            builder:
                (ctx, term, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        AppLocalizations.of(context).propertyCalculatorSelectMortgageTerm,
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                    ),
                    ..._termOptions.map(
                      (years) => ListTile(
                        title: Text(
                          '$years years',
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                        ),
                        trailing:
                            term == years
                                ? Icon(
                                  Icons.check,
                                  color: AppColors.newPrimaryColor,
                                )
                                : null,
                        onTap: () {
                          _termYears.value = years;
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
          ),
    );
  }

  String _formatCurrency(double value) {
    if (value.isNaN || value.isInfinite) return '\$0';
    final abs = value.abs();
    final formatted = '\$${_currencyFormat.format(abs)}';
    return value < 0 ? '-$formatted' : formatted;
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 +
            (_isKeyboardVisible
                ? MediaQuery.viewInsetsOf(context).bottom + 64.h
                : 0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).propertyCalculatorMortgageCalculator,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          24.verticalSpace,
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(width: 1.5, color: AppColors.fieldBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEditableField(
                  AppLocalizations.of(context).propertyCalculatorHomePrice,
                  _homePriceController,
                  prefix: '\$',
                  focusNode: _homePriceFocus,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _interestRateFocus.requestFocus(),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: _termYears,
                  builder:
                      (context, term, _) => _buildTapField(
                        AppLocalizations.of(context).propertyCalculatorMortgageTerm,
                        "$term years",
                        _showTermPicker,
                        SvgPicture.string(
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 7.9165L10 12.9165L15 7.9165" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                        ),
                      ),
                ),
                _buildEditableField(
                  AppLocalizations.of(context).propertyCalculatorInterestRate,
                  _interestRateController,
                  suffix: '%',
                  allowDecimal: true,
                  focusNode: _interestRateFocus,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _downPaymentFocus.requestFocus(),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildEditableField(
                        AppLocalizations.of(context).propertyCalculatorDownPayment,
                        _downPaymentController,
                        prefix: '\$',
                        focusNode: _downPaymentFocus,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _dismissKeyboard(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildEditableField(
                        AppLocalizations.of(context).propertyCalculatorPercentage,
                        _downPaymentPercentController,
                        allowDecimal: true,
                        readOnly: true,
                        suffixIcon: SvgPicture.string(
                          '''<svg width="14" height="12" viewBox="0 0 14 12" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10.3906 5.70312C11.1406 5.70312 11.7812 5.96875 12.3125 6.5C12.8438 7.03125 13.1094 7.67188 13.1094 8.42188C13.1094 9.17188 12.8438 9.8125 12.3125 10.3438C11.7812 10.875 11.1406 11.1406 10.3906 11.1406C9.63542 11.1406 8.99219 10.875 8.46094 10.3438C7.92969 9.8125 7.66406 9.17188 7.66406 8.42188C7.66406 7.67188 7.92969 7.03125 8.46094 6.5C8.99219 5.96875 9.63542 5.70312 10.3906 5.70312ZM9.25781 0H10.125L3.86719 11.4375H3L9.25781 0ZM2.71875 4.625C3.16667 4.625 3.54688 4.46875 3.85938 4.15625C4.17708 3.83854 4.33594 3.45833 4.33594 3.01562C4.33594 2.57292 4.17708 2.19531 3.85938 1.88281C3.54688 1.5651 3.16667 1.40625 2.71875 1.40625C2.27604 1.40625 1.89583 1.5625 1.57812 1.875C1.26562 2.1875 1.10938 2.56771 1.10938 3.01562C1.10938 3.45833 1.26562 3.83854 1.57812 4.15625C1.89583 4.46875 2.27604 4.625 2.71875 4.625ZM2.71875 0.289062C3.47396 0.289062 4.11719 0.557292 4.64844 1.09375C5.17969 1.625 5.44531 2.26562 5.44531 3.01562C5.44531 3.76562 5.17969 4.40625 4.64844 4.9375C4.11719 5.46875 3.47396 5.73438 2.71875 5.73438C1.96875 5.73438 1.32812 5.46875 0.796875 4.9375C0.265625 4.40625 0 3.76562 0 3.01562C0 2.26562 0.265625 1.625 0.796875 1.09375C1.32812 0.557292 1.96875 0.289062 2.71875 0.289062ZM10.3906 10.0312C10.8333 10.0312 11.2109 9.875 11.5234 9.5625C11.8411 9.24479 12 8.86458 12 8.42188C12 7.97917 11.8411 7.60156 11.5234 7.28906C11.2109 6.97135 10.3906 6.8125 10.3906 6.8125C9.94271 6.8125 9.5599 6.97135 9.24219 7.28906C8.92969 7.60156 8.77344 7.97917 8.77344 8.42188C8.77344 8.86458 8.92969 9.24479 9.24219 9.5625C9.5599 9.875 9.94271 10.0312 10.3906 10.0312Z" fill="#9AA2B0"/>
</svg>''',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 8,
                    activeTrackColor: AppColors.newPrimaryColor,
                    inactiveTrackColor: AppColors.disableButtonColor,
                    thumbColor: AppColors.newPrimaryColor,
                    overlayColor: AppColors.newPrimaryColor.withValues(
                      alpha: 0.2,
                    ),
                    thumbShape: AlwaysOverlayThumb(),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: ValueListenableBuilder<double>(
                    valueListenable: _sliderValue,
                    builder: (context, sliderVal, child) {
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final percent = sliderVal / 100;
                          final thumbCenter = percent * constraints.maxWidth;
                          const labelWidth = 15.0;
                          final adjustedLeft = (thumbCenter - (labelWidth / 2))
                              .clamp(0.0, constraints.maxWidth - labelWidth);

                          return SizedBox(
                            height: 50,
                            child: Stack(
                              children: [
                                Positioned(
                                  bottom: 0,
                                  left: adjustedLeft,
                                  child: Text(
                                    "${sliderVal.toInt()}%",
                                    style: AppTextStyleSU.regular12(
                                      AppColors.blueSegment,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  child: SizedBox(
                                    width: constraints.maxWidth,
                                    child: Slider(
                                      padding: const EdgeInsets.all(0),
                                      value: sliderVal,
                                      min: 0,
                                      max: 100,
                                      onChanged: (v) => _sliderValue.value = v,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  child: SizedBox(
                                    width: constraints.maxWidth,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "0%",
                                          style: AppTextStyleSU.semiBold12(
                                            AppColors.disableButtonTextColor,
                                          ),
                                        ),
                                        Text(
                                          "100%",
                                          style: AppTextStyleSU.semiBold12(
                                            AppColors.disableButtonTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder<double>(
                  valueListenable: _mortgage,
                  builder:
                      (context, mortgageVal, _) => Container(
                        width: double.infinity,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.blueSegment.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              AppLocalizations.of(context).propertyCalculatorEstimatedMonthlyMortgage,
                              style: AppTextStyleSU.regular14(
                                AppColors.subTextColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${_formatCurrency(mortgageVal)} / month",
                              style: AppTextStyleSU.regular28(
                                AppColors.blueSegment,
                              ),
                            ),
                          ],
                        ),
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context).propertyCalculatorEstimatesDisclaimer,
                  style: AppTextStyleSU.regular16(
                    const Color(0xFF8e8e93),
                  ).copyWith(height: 1.3),
                ),
              ],
            ),
          ),

          40.verticalSpace,

          Text(
            AppLocalizations.of(context).propertyCalculatorCashFlowAnalysis,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(width: 1.5, color: AppColors.fieldBorderColor),
            ),
            child: Column(
              children: [
                _buildEditableField(
                  AppLocalizations.of(context).propertyCalculatorPropertyTaxMonthly,
                  _propertyTaxController,
                  prefix: '\$',
                  focusNode: _propertyTaxFocus,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _maintenanceFocus.requestFocus(),
                ),
                _buildEditableField(
                  AppLocalizations.of(context).propertyCalculatorMaintenanceCost,
                  _maintenanceController,
                  prefix: '\$',
                  focusNode: _maintenanceFocus,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _rentalIncomeFocus.requestFocus(),
                ),
                _buildEditableField(
                  AppLocalizations.of(context).propertyCalculatorRentalIncome,
                  _rentalIncomeController,
                  prefix: '\$',
                  focusNode: _rentalIncomeFocus,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _dismissKeyboard(),
                ),
                6.verticalSpace,
                ListenableBuilder(
                  listenable: Listenable.merge([
                    _mortgage,
                    _cashFlow,
                    _breakEven,
                  ]),
                  builder:
                      (context, _) => Column(
                        children: [
                          _buildRow(
                            AppLocalizations.of(context).propertyCalculatorMortgagePayment,
                            _formatCurrency(_mortgage.value),
                          ),
                          _buildRow(
                            AppLocalizations.of(context).propertyCalculatorDaysOnMarket,
                            widget.daysOnMarketLabel ?? '-',
                          ),
                          _buildRow(
                            AppLocalizations.of(context).propertyCalculatorBreakEvenDownPayment,
                            "${_breakEven.value.toStringAsFixed(1)}%",
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: (_cashFlow.value >= 0
                                      ? AppColors.blueSegment
                                      : const Color(0xFFFF7B43))
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  AppLocalizations.of(context).propertyCalculatorMonthlyCashFlow,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.subTextColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _formatCurrency(_cashFlow.value),
                                  style: AppTextStyleSU.regular28(
                                    _cashFlow.value >= 0
                                        ? AppColors.blueSegment
                                        : AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppLocalizations.of(context).propertyCalculatorBasedOnCurrentInputs,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.subTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.dividerColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.string(
                  '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30822_93760)">
<path d="M7.99916 14.6646C11.6805 14.6646 14.6648 11.6803 14.6648 7.99891C14.6648 4.31757 11.6805 1.33325 7.99916 1.33325C4.31781 1.33325 1.3335 4.31757 1.3335 7.99891C1.3335 11.6803 4.31781 14.6646 7.99916 14.6646Z" stroke="#6A7282" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.99902 5.33252V7.99919" stroke="#6A7282" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.99902 10.665H8.00569" stroke="#6A7282" stroke-width="1.33313" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30822_93760">
<rect width="15.9976" height="15.9976" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).propertyCalculatorNote,
                            style: AppTextStyleSU.regular18(
                              AppColors.subTextColor,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context).propertyCalculatorLearnMore,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.blueSegment,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context).propertyCalculatorCalculationsNote,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                          textHeight: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField(
    String label,
    TextEditingController controller, {
    String? prefix,
    String? suffix,
    bool allowDecimal = false,
    bool readOnly = false,
    Widget? suffixIcon,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyleSU.regular16(AppColors.subTextColor)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    textInputAction: textInputAction,
                    onSubmitted: onSubmitted,
                    readOnly: readOnly,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                    keyboardType:
                        allowDecimal
                            ? const TextInputType.numberWithOptions(
                              decimal: true,
                            )
                            : TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        allowDecimal ? RegExp(r'[\d.]') : RegExp(r'\d'),
                      ),
                    ],
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      prefixText: prefix,
                      prefixStyle: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ),
                      suffixText: suffix,
                      suffixStyle: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                      ),
                    ),
                  ),
                ),
                if (suffixIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: suffixIcon,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTapField(
    String label,
    String value,
    VoidCallback onTap,
    Widget? suffixIcon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyleSU.regular16(AppColors.subTextColor)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.fieldBorderColor,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ),
                  if (suffixIcon != null) suffixIcon,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyleSU.regular18(AppColors.subTextColor)),
          Text(value, style: AppTextStyleSU.regular16(AppColors.primaryText)),
        ],
      ),
    );
  }
}
