import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/text_field_storage.dart';

class PropertyPriceWidget extends StatefulWidget {
  final ValueChanged<List<FocusNode>>? onFocusNodesReady;

  const PropertyPriceWidget({super.key, this.onFocusNodesReady});

  @override
  State<PropertyPriceWidget> createState() => _PriceSectionWidgetState();
}

class _PriceSectionWidgetState extends State<PropertyPriceWidget> {
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  final FocusNode _minPriceFocusNode = FocusNode();
  final FocusNode _maxPriceFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onFocusNodesReady?.call([_minPriceFocusNode, _maxPriceFocusNode]);
      }
    });
    // _loadStoredValues();
  }

  @override
  void dispose() {
    // Save current values before disposing
    _saveCurrentValues();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minPriceFocusNode.dispose();
    _maxPriceFocusNode.dispose();
    super.dispose();
  }

  void _saveCurrentValues() {
    if (_minPriceController.text.isNotEmpty) {
      TextFieldStorage.saveMinPrice(_minPriceController.text);
    }
    if (_maxPriceController.text.isNotEmpty) {
      TextFieldStorage.saveMaxPrice(_maxPriceController.text);
    }
  }

  Future<void> _loadStoredValues() async {
    final minPrice = await TextFieldStorage.getMinPrice();
    final maxPrice = await TextFieldStorage.getMaxPrice();

    if (mounted) {
      if (minPrice.isNotEmpty) {
        _minPriceController.text = minPrice;
        // Update the state with the loaded value
        final minValue = double.tryParse(minPrice);
        if (minValue != null && minValue >= 1500 && minValue <= 9999) {
          context.read<RoommateProfileCubit>().updatePriceRange(
            minValue,
            context.read<RoommateProfileCubit>().state.priceRangeEnd,
          );
        }
      }
      if (maxPrice.isNotEmpty) {
        _maxPriceController.text = maxPrice;
        // Update the state with the loaded value
        final maxValue = double.tryParse(maxPrice);
        if (maxValue != null && maxValue >= 1500 && maxValue <= 9999) {
          context.read<RoommateProfileCubit>().updatePriceRange(
            context.read<RoommateProfileCubit>().state.priceRangeStart,
            maxValue,
          );
        }
      }
    }
  }

  void _syncControllersWithState(RoommateProfileState state) {
    // Only update controllers if they don't have focus (to avoid interfering with typing)
    if (!_minPriceFocusNode.hasFocus) {
      final currentMinText = _minPriceController.text;
      final stateMinText = state.priceRangeStart.round().toString();
      if (currentMinText != stateMinText) {
        _minPriceController.text = stateMinText;
      }
    }
    if (!_maxPriceFocusNode.hasFocus) {
      final currentMaxText = _maxPriceController.text;
      final stateMaxText = state.priceRangeEnd.round().toString();
      if (currentMaxText != stateMaxText) {
        _maxPriceController.text = stateMaxText;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        // Sync controllers with state to keep slider and text fields in sync
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncControllersWithState(state);
        });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context).roommatePrice,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    Container(
                      height: 40,
                      width: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(6.r), // only left corners
                          bottomLeft: Radius.circular(6.r),
                        ),
                        border: Border(
                          left: BorderSide(
                            color: Colors.grey[300]!,
                          ), // left border
                          top: BorderSide(
                            color: Colors.grey[300]!,
                          ), // top border
                          bottom: BorderSide(
                            color: Colors.grey[300]!,
                          ), // bottom border
                          // ❌ no right border
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.zero,
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(context).roommateMin,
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
                      ),
                    ),

                    Container(
                      height: 40,
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(6.r), // only left corners
                          bottomRight: Radius.circular(6.r),
                        ),
                        border: Border(
                          right: BorderSide(
                            color: Colors.grey[300]!,
                          ), // left border
                          top: BorderSide(
                            color: Colors.grey[300]!,
                          ), // top border
                          bottom: BorderSide(
                            color: Colors.grey[300]!,
                          ), // bottom border
                          // ❌ no right border
                        ),
                      ),
                      child: BlocBuilder<
                        RoommateProfileCubit,
                        RoommateProfileState
                      >(
                        builder: (context, state) {
                          final isValid =
                              state.priceRangeStart >= 1500 &&
                              state.priceRangeStart <= 9999;
                          return AppTextField(
                            controller: _minPriceController,
                            focusNode: _minPriceFocusNode,
                            borderColor:
                                isValid ? AppColors.textWhiteColor : Colors.red,
                            keyboardType: TextInputType.number,
                            focusedColor:
                                isValid ? AppColors.textWhiteColor : Colors.red,
                            maxLength: 5,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                            hintText: "",
                            hintStyle: AppTextStyleSU.regular14(
                              AppColors.primaryColor,
                            ),
                            onChanged: (value) {
                              // Always save the value as user types
                              TextFieldStorage.saveMinPrice(value);

                              if (value.isNotEmpty) {
                                final minValue = double.tryParse(value);
                                if (minValue != null) {
                                  // Always update the state, even with invalid values
                                  // This allows validation to work properly
                                  context
                                      .read<RoommateProfileCubit>()
                                      .updatePriceRange(
                                        minValue,
                                        state.priceRangeEnd,
                                      );

                                  // Show error for invalid range
                                  if (minValue < 1500 || minValue > 9999) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).roommateMinPriceRangeError,
                                          style: AppTextStyleSU.regular14(
                                            Colors.white,
                                          ),
                                        ),
                                        backgroundColor: Colors.red,
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                          );
                        },
                      ),
                    ),

                    12.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).roommatePriceTo,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                    12.horizontalSpace,
                    Container(
                      height: 40,
                      width: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(6.r), // only left corners
                          bottomLeft: Radius.circular(6.r),
                        ),
                        border: Border(
                          left: BorderSide(
                            color: Colors.grey[300]!,
                          ), // left border
                          top: BorderSide(
                            color: Colors.grey[300]!,
                          ), // top border
                          bottom: BorderSide(
                            color: Colors.grey[300]!,
                          ), // bottom border
                          // ❌ no right border
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.zero,
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(context).roommateMax,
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
                      ),
                    ),

                    Container(
                      height: 40,
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(6.r), // only left corners
                          bottomRight: Radius.circular(6.r),
                        ),
                        border: Border(
                          right: BorderSide(
                            color: Colors.grey[300]!,
                          ), // left border
                          top: BorderSide(
                            color: Colors.grey[300]!,
                          ), // top border
                          bottom: BorderSide(
                            color: Colors.grey[300]!,
                          ), // bottom border
                          // ❌ no right border
                        ),
                      ),
                      child: BlocBuilder<
                        RoommateProfileCubit,
                        RoommateProfileState
                      >(
                        builder: (context, state) {
                          final isValid =
                              state.priceRangeEnd >= 1500 &&
                              state.priceRangeEnd <= 9999;
                          return AppTextField(
                            controller: _maxPriceController,
                            focusNode: _maxPriceFocusNode,
                            borderColor:
                                isValid ? AppColors.textWhiteColor : Colors.red,
                            keyboardType: TextInputType.number,
                            focusedColor:
                                isValid ? AppColors.textWhiteColor : Colors.red,
                            maxLength: 5,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                            ),
                            hintText: "",
                            hintStyle: AppTextStyleSU.regular14(
                              AppColors.primaryColor,
                            ),
                            onChanged: (value) {
                              // Always save the value as user types
                              TextFieldStorage.saveMaxPrice(value);

                              if (value.isNotEmpty) {
                                final maxValue = double.tryParse(value);
                                if (maxValue != null) {
                                  // Always update the state, even with invalid values
                                  // This allows validation to work properly
                                  context
                                      .read<RoommateProfileCubit>()
                                      .updatePriceRange(
                                        state.priceRangeStart,
                                        maxValue,
                                      );

                                  // Show error for invalid range
                                  if (maxValue < 1500 || maxValue > 9999) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).roommateMaxPriceRangeError,
                                          style: AppTextStyleSU.regular14(
                                            Colors.white,
                                          ),
                                        ),
                                        backgroundColor: Colors.red,
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(
              width: double.infinity,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 30,
                      ),
                      activeTrackColor: AppColors.primaryColor,
                      inactiveTrackColor: Colors.grey[400],
                      thumbColor: AppColors.primaryColor,
                    ),
                    child: RangeSlider(
                      values: RangeValues(
                        state.priceRangeStart.clamp(1500.0, 9999.0),
                        state.priceRangeEnd.clamp(1500.0, 9999.0),
                      ),
                      min: 1500,
                      max: 9999,
                      divisions: 100,
                      labels: RangeLabels(
                        state.priceRangeStart
                            .clamp(1500.0, 9999.0)
                            .round()
                            .toString(),
                        state.priceRangeEnd
                            .clamp(1500.0, 9999.0)
                            .round()
                            .toString(),
                      ),
                      onChanged: (RangeValues values) {
                        context.read<RoommateProfileCubit>().updatePriceRange(
                          values.start,
                          values.end,
                        );
                        _minPriceController.text =
                            values.start.round().toString();
                        _maxPriceController.text =
                            values.end.round().toString();
                        TextFieldStorage.saveMinPrice(
                          values.start.round().toString(),
                        );
                        TextFieldStorage.saveMaxPrice(
                          values.end.round().toString(),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            8.verticalSpace,
          ],
        );
      },
    );
  }
}
