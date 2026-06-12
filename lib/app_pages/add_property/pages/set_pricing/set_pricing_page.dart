import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class SetPricingPage extends StatefulWidget {
  final bool isEditMode;

  const SetPricingPage({super.key, this.isEditMode = false});

  @override
  State<SetPricingPage> createState() => _SetPricingPageState();
}

class _SetPricingPageState extends State<SetPricingPage> {
  final FocusNode _priceFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _priceFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  initState() {
    super.initState();
    _priceFocusNode.addListener(_updateKeyboardVisibility);
    context.read<AddPropertyCubit>().setPricingPageInit();
  }

  @override
  void dispose() {
    _priceFocusNode.removeListener(_updateKeyboardVisibility);
    _priceFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: AppLocalizations.of(context).addPropertySetPricingTitle),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              8.verticalSpace,
              Text(
                AppLocalizations.of(context).addPropertySetPricingHeading,
                style: AppTextStyleSU.semiBold24(
                  AppColors.primaryColor,
                  textHeight: 32 / 24,
                ),
              ),
              8.verticalSpace,
              Text(
                AppLocalizations.of(context).addPropertyChangeAnytime,
                style: AppTextStyleSU.regular14(AppColors.lightText),
              ),
              32.verticalSpace,
              Center(
                child: SizedBox(
                  height: 96.h,
                  width: 208.w,
                  child: TextField(
                    focusNode: _priceFocusNode,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [TextFormatterWithCommaAndDollar()],
                    decoration: InputDecoration(
                      contentPadding:
                          EdgeInsets.zero + EdgeInsets.only(top: 19.h),
                      prefixStyle: AppTextStyleSU.semiBold(
                        AppColors.primaryColor,
                        48,
                        textHeight: 1.2,
                      ),
                      hintText: "\$ 00",
                      hintStyle: AppTextStyleSU.semiBold(
                        AppColors.primaryColor,
                        48,
                        textHeight: 1.2,
                      ),
                      border: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    style: AppTextStyleSU.semiBold(
                      AppColors.primaryColor,
                      48,
                      textHeight: 1.2,
                    ),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    onChanged: (value) {
                      context
                          .read<AddPropertyCubit>()
                          .setPricingPagePriceChanged(value);
                    },
                  ),
                ),
              ),
              Center(
                child: SizedBox(
                  height: 36.h,
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context).addPropertyRecommended,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.blueSegment,
                          textHeight: 1.2,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                      Text(
                        " \$1650",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.blueSegment,
                          textHeight: 1.2,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                      8.horizontalSpace,
                      Text(
                        AppLocalizations.of(context).addPropertyCurrencyCad,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.primaryColor,
                          textHeight: 1.2,
                        ),
                      ),
                      4.horizontalSpace,
                      SvgIcon(assetPath: ImagePath.downArrowIcon, height: 7.h),
                    ],
                  ),
                ),
              ),
              37.verticalSpace,
              Text(
                AppLocalizations.of(context).addPropertyCheckSimilarListings,
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryColor,
                  textHeight: 1.2,
                ),
              ),
              16.verticalSpace,
              SizedBox(
                height: 240.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 10,
                  separatorBuilder: (context, index) => 12.horizontalSpace,
                  itemBuilder: (context, index) {
                    return Image.asset(
                      index.isEven
                          ? ImagePath.tempSetPriceImage1
                          : ImagePath.tempSetPriceImage2,
                    );
                  },
                ),
              ),
              16.verticalSpace,
              Row(
                children: [
                  Text(
                    AppLocalizations.of(context).addPropertyUtilitiesIncluded,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                  ),
                  Spacer(),
                  BlocBuilder<AddPropertyCubit, AddPropertyState>(
                    builder: (context, state) {
                      return InkWell(
                        onTap: () {
                          context
                              .read<AddPropertyCubit>()
                              .setPricingPageUtilityIncludedToggle();
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 4.h,
                          ),
                          child: SvgIcon(
                            assetPath:
                                state.pricingInfoState?.utilityIncluded == false
                                    ? ImagePath.switchOff
                                    : ImagePath.switchOn,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              Spacer(),
              16.verticalSpace,
              BlocBuilder<AddPropertyCubit, AddPropertyState>(
                builder: (context, state) {
                  return AppCommonButtonContainer(
                    height: 50.h,
                    text: AppLocalizations.of(context).save,
                    isDisabled: state.pricingInfoState?.price == null,
                    onPressed: () {
                      context
                          .read<AddPropertyCubit>()
                          .setPricingPageSaveClicked(
                            isEditMode: widget.isEditMode,
                          );
                    },
                    borderRadius: BorderRadius.circular(16.r),
                  );
                },
              ),
              16.verticalSpace,
              PercentageStepIndicator(
                totalSteps: 6,
                currentStep: 5,
                percentageCompleted: 100,
              ),
              24.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_priceFocusNode]),
            ),
        ],
      ),
    );
  }
}

class TextFormatterWithCommaAndDollar extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (newText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    double value = double.parse(newText);
    final formatter = NumberFormat('#,###');
    String formattedText = '\$ ${formatter.format(value)}';

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

class TextFormatterWithComma extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (newText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    double value = double.parse(newText);
    final formatter = NumberFormat('#,###');
    String formattedText = '${formatter.format(value)}';

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
