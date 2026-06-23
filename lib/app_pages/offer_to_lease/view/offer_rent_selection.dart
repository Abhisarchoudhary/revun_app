import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/view/offer_prepaid_months.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_state.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

class OfferRentSelection extends StatefulWidget {
  const OfferRentSelection({super.key});

  @override
  State<OfferRentSelection> createState() => _OfferRentSelectionState();
}

class _OfferRentSelectionState extends State<OfferRentSelection> {
  final TextEditingController priceController = TextEditingController();
  final NumberFormat _moneyFormat = NumberFormat("#,##0.##");
  final FocusNode _priceFocusNode = FocusNode();
  bool _initialized = false;
  bool _isKeyboardVisible = false;

  String _formatMoney(num value) => "\$${_moneyFormat.format(value)}";

  @override
  void initState() {
    super.initState();
    _priceFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final visible = _priceFocusNode.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    _priceFocusNode.removeListener(_onFocusChanged);
    _priceFocusNode.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
      builder: (context, state) {
        final price = state.propertyDetailsModel?.data?.price;
        if (!_initialized && price != null) {
          priceController.text = _formatMoney(price);
          _initialized = true;
        }
        final suggested = price != null ? (price * 0.95).round() : null;
        return Scaffold(
          appBar: AppBarCommon(
            assetPath: ImagePath.backThemeIcon,
            titleText: AppLocalizations.of(context).offerToLeaseTitle,
            iconHeight: 40,
          ),
          bottomNavigationBar: _isKeyboardVisible
              ? Builder(
                  builder: (context) {
                    final rent = num.tryParse(
                      priceController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
                    );
                    final isRentValid = rent != null && rent > 0;
                    return KeyboardToolbar(
                      focusNodes: [_priceFocusNode],
                      inBottomNavigationBar: true,
                      doneLabel: 'Next',
                      doneEnabled: isRentValid,
                      onDone: () {
                        final reserveCubit = context.read<ReserveCubit>();
                        reserveCubit.setMonthlyRent(rent!);
                        // Persist the rent via PUT /my-stays/reserves.
                        reserveCubit.submit();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OfferPrepaidMonths(),
                          ),
                        );
                      },
                    );
                  },
                )
              : SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      12.verticalSpace,
                      Builder(
                        builder: (context) {
                          final rent = num.tryParse(
                            priceController.text
                                .replaceAll(RegExp(r'[^0-9.]'), ''),
                          );
                          final isRentValid = rent != null && rent > 0;
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: AppCommonButtonContainer(
                              onPressed: () async {
                                final reserveCubit =
                                    context.read<ReserveCubit>();
                                reserveCubit.setMonthlyRent(rent!);
                                // Persist the rent via PUT /my-stays/reserves.
                                reserveCubit.submit();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const OfferPrepaidMonths(),
                                  ),
                                );
                              },
                              text:
                                  AppLocalizations.of(context).offerToLeaseConfirm,
                              isDisabled: !isRentValid,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).offerToLeaseMakeYour,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).offerToLeaseOfferSuffix,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Image.asset(
                  "assets/images/make_your_offer.png",
                  height: 280.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                16.verticalSpace,
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    AppLocalizations.of(context).offerToLeaseEnterMonthlyRent,
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryText,
                      textHeight: 22 / 18,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: MyAccountTextField(
                    labelTextSize: 16,
                    labelWidget: Text(
                      "Recent offer range for similar units:\n"
                      "CA ${suggested != null ? _formatMoney(suggested) : "\$1,600"} - ${price != null ? _formatMoney(price + 150) : "\$1,750"}",
                      style: AppTextStyleSU.regular16(
                        AppColors.secondaryText,
                        textHeight: 22 / 16,
                      ),
                    ),
                    labelSpace: 16.verticalSpace,
                    hintText: price != null ? _formatMoney(price) : "\$1,650",
                    focusNode: _priceFocusNode,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => FocusScope.of(context).unfocus(),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      DollarThousandFormatter(),
                    ],
                    prefixIcon: SizedBox(
                      height: 24.h,
                      width: 40.w,
                      child: Center(
                        child: Text(
                          "CA",
                          style: AppTextStyleSU.regular18(
                            AppColors.subTextColor,
                          ),
                        ),
                      ),
                    ),
                    suffixIcon: SizedBox(
                      height: 24.h,
                      width: 120.w,
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context).offerToLeaseAskingPrice,
                          style: AppTextStyleSU.regular16(
                            AppColors.activeBorderColor,
                          ),
                        ),
                      ),
                    ),
                    onChanged: (value) => setState(() {}),
                    controller: priceController,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
