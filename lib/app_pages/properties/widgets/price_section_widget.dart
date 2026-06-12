import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/app_pages/properties/widgets/custom_range_slider_thumb.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/text_field_storage.dart';

class PriceSectionWidget extends StatefulWidget {
  final ValueChanged<List<FocusNode>>? onFocusNodesReady;
  const PriceSectionWidget({super.key, this.onFocusNodesReady});

  @override
  State<PriceSectionWidget> createState() => _PriceSectionWidgetState();
}

class _PriceSectionWidgetState extends State<PriceSectionWidget> {
  final double minAllowed = 1500;
  final double maxAllowed = 9999;

  late TextEditingController _minController;
  late TextEditingController _maxController;

  final FocusNode _minFocusNode = FocusNode();
  final FocusNode _maxFocusNode = FocusNode();

  Timer? _minDebounce;
  Timer? _maxDebounce;

  @override
  void initState() {
    super.initState();
    _minController = TextEditingController(text: minAllowed.toString());
    _maxController = TextEditingController(text: "9,999+");

    // Initialize Cubit values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onFocusNodesReady?.call([_minFocusNode, _maxFocusNode]);
      context.read<RentalPreferencesCubit>().updatePriceRange(
        minAllowed,
        maxAllowed,
      );
    });
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _minFocusNode.dispose();
    _maxFocusNode.dispose();
    _minDebounce?.cancel();
    _maxDebounce?.cancel();
    super.dispose();
  }

  void _onMinChanged(String value) {
    _minDebounce?.cancel();
    _minDebounce = Timer(const Duration(milliseconds: 4000), () {
      double? typed = double.tryParse(value);
      if (typed == null || typed < minAllowed) typed = minAllowed;

      double currentMax =
          double.tryParse(_maxController.text.replaceAll("+", "")) ??
          maxAllowed;

      // Ensure min <= max
      if (typed > currentMax) typed = currentMax;

      _minController.text = NumberFormat('#,###').format(typed.toInt());
      _minController.selection = TextSelection.fromPosition(
        TextPosition(offset: _minController.text.length),
      );

      TextFieldStorage.saveMinPrice(typed.toString());
      context.read<RentalPreferencesCubit>().updatePriceRange(
        typed,
        currentMax,
      );
      setState(() {});
    });
  }

  void _onMaxChanged(String value) {
    _maxDebounce?.cancel();
    _maxDebounce = Timer(const Duration(milliseconds: 4000), () {
      double? typed = double.tryParse(value);
      if (typed == null || typed < minAllowed) typed = minAllowed;
      if (typed > maxAllowed) typed = maxAllowed;

      double currentMin = double.tryParse(_minController.text) ?? minAllowed;

      // Ensure max >= min
      if (typed < currentMin) typed = currentMin;

      _maxController.text =
          typed.toInt() == maxAllowed ? "9,999+" : typed.toInt().toString();
      _maxController.text = NumberFormat('#,###').format(typed.toInt());
      _maxController.selection = TextSelection.fromPosition(
        TextPosition(offset: _maxController.text.length),
      );

      TextFieldStorage.saveMaxPrice(typed.toString());
      context.read<RentalPreferencesCubit>().updatePriceRange(
        currentMin,
        typed,
      );
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        double minValue = state.data?.priceMin?.toDouble() ?? minAllowed;
        double maxValue = state.data?.priceMax?.toDouble() ?? maxAllowed;

        // Sync controllers with Cubit state
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_minController.text != minValue.toInt().toString()) {
            _minController.text = NumberFormat(
              '#,###',
            ).format(minValue.toInt());
            _minController.selection = TextSelection.fromPosition(
              TextPosition(offset: _minController.text.length),
            );
          }

          String maxText =
              maxValue.toInt() == maxAllowed
                  ? "9,999+"
                  : maxValue.toInt().toString();
          if (_maxController.text != maxText) {
            // _maxController.text = maxText;
            _maxController.text = NumberFormat('#,###').format(maxValue);
            _maxController.selection = TextSelection.fromPosition(
              TextPosition(offset: _maxController.text.length),
            );
          }
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 10.verticalSpace,
            Row(
              children: [
                Text(
                  AppLocalizations.of(context).propertyFilterPrice,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                Spacer(),
                Row(
                  children: [
                    Container(
                      // height: 40,
                      // width: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          17.horizontalSpace,
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      "${AppLocalizations.of(context).propertyFilterMin}   ",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.lightText,
                                  ),
                                ),
                                TextSpan(
                                  text: "\$",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 40,
                            width: 50,
                            child: TextField(
                              controller: _minController,
                              focusNode: _minFocusNode,
                              maxLength: 5,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.start,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.zero,
                                counterText: "",
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                ),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: _onMinChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).propertyFilterPriceTo,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                    12.horizontalSpace,
                    Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppColors.lightGrayBorderColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          17.horizontalSpace,
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      "${AppLocalizations.of(context).propertyFilterMax}   ",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.lightText,
                                  ),
                                ),
                                TextSpan(
                                  text: "\$",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 40,
                            width: 60,
                            child: TextField(
                              controller: _maxController,
                              focusNode: _maxFocusNode,
                              maxLength: 5,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.start,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.zero,
                                counterText: "",
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                ),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: _onMaxChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            16.verticalSpace,
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 8,
                activeTrackColor: AppColors.newPrimaryColor,
                inactiveTrackColor: AppColors.disableButtonColor,
                thumbColor: AppColors.newPrimaryColor,
                overlayColor: AppColors.newPrimaryColor.withValues(alpha: 0.2),
                rangeThumbShape: CustomRangeThumbShape(),
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: RangeSlider(
                values: RangeValues(
                  state.data?.priceMin?.toDouble() ?? 1000,
                  state.data?.priceMax?.toDouble() ?? 9999,
                ),
                min: 1500,
                max: 9999,
                onChanged: (RangeValues values) {
                  context.read<RentalPreferencesCubit>().updatePriceRange(
                    values.start,
                    values.end,
                  );

                  // Always show actual values in text fields
                  _minController.text =
                      NumberFormat(
                        '#,###',
                      ).format(values.start.round()).toString();
                  // Show 9999+ format for maximum value
                  _maxController.text =
                      values.end.round() == 9999
                          ? "9,999+"
                          : NumberFormat(
                            '#,###',
                          ).format(values.end.round()).toString();
                  _maxController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _maxController.text.length),
                  );
                  _minController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _minController.text.length),
                  );

                  // Save to local storage
                  TextFieldStorage.saveMinPrice(
                    values.start.round().toString(),
                  );
                  TextFieldStorage.saveMaxPrice(values.end.round().toString());
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,###');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(',', '');

    if (newText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Parse the input number safely
    final number = int.tryParse(newText);
    if (number == null) {
      return oldValue;
    }

    // Format with commas
    final formatted = _formatter.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
