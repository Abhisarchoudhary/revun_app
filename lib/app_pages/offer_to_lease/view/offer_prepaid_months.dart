import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

import 'offer_additional_notes.dart';

class OfferPrepaidMonths extends StatefulWidget {
  const OfferPrepaidMonths({super.key});

  @override
  State<OfferPrepaidMonths> createState() => _OfferPrepaidMonthsState();
}

class _OfferPrepaidMonthsState extends State<OfferPrepaidMonths> {
  TextEditingController amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _amountFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final visible = _amountFocusNode.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    _amountFocusNode.removeListener(_onFocusChanged);
    _amountFocusNode.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = num.tryParse(
      amountController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
    );
    final hasValue = amount != null && amount > 0;

    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).offerToLeaseTitle,
        iconHeight: 40,
      ),
      bottomNavigationBar: _isKeyboardVisible
          ? KeyboardToolbar(
              focusNodes: [_amountFocusNode],
              inBottomNavigationBar: true,
              doneLabel: 'Next',
              doneEnabled: hasValue,
              onDone: () {
                final reserveCubit = context.read<ReserveCubit>();
                reserveCubit.setAdditionalMonthlyRent(amount ?? 0);
                // Persist the prepaid rent via PUT /my-stays/reserves.
                reserveCubit.submit();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OfferAdditionalNotes(),
                  ),
                );
              },
            )
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: AppCommonButtonContainer(
                        onPressed: () {
                          final reserveCubit = context.read<ReserveCubit>();
                          reserveCubit.setAdditionalMonthlyRent(0);
                          // Persist the prepaid rent via PUT /my-stays/reserves.
                          reserveCubit.submit();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OfferAdditionalNotes(),
                            ),
                          );
                        },
                        text: AppLocalizations.of(context).offerToLeaseSkipAndContinue,
                        height: 50.h,
                        backgroundColor: Colors.transparent,
                        borderColor: Colors.transparent,
                        textColor:
                            hasValue
                                ? AppColors.disableButtonColor
                                : AppColors.newPrimaryColor,
                        fontStyle: AppTextStyleSU.regular18(
                          hasValue
                              ? AppColors.disableButtonColor
                              : AppColors.newPrimaryColor,
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    16.horizontalSpace,
                    SizedBox(
                      width: 173.w,
                      child: AppCommonButtonContainer(
                        onPressed: () {
                          final reserveCubit = context.read<ReserveCubit>();
                          reserveCubit.setAdditionalMonthlyRent(amount ?? 0);
                          // Persist the prepaid rent via PUT /my-stays/reserves.
                          reserveCubit.submit();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OfferAdditionalNotes(),
                            ),
                          );
                        },
                        text: AppLocalizations.of(context).offerToLeaseConfirm,
                        height: 50.h,
                        isDisabled: !hasValue,
                        borderRadius: BorderRadius.circular(16.r),
                        fontStyle: AppTextStyleSU.semiBold18(
                          hasValue ? Colors.white : AppColors.disableButtonTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).offerToLeaseOptionalPrepaid,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).offerToLeaseMonthsSuffix,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Image.asset(
              "assets/images/prepaid_months.png",
              height: 280.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 0),
              child: Text(
                AppLocalizations.of(context).offerToLeasePrepayAdditionalMonths,
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: Text(
                AppLocalizations.of(context).offerToLeasePrepaidMonthsDescription,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                  textHeight: 1.2,
                ).copyWith(letterSpacing: -0.5),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      "CA  ",
                      style: AppTextStyleSU.regular18(AppColors.subTextColor),
                    ),
                    4.horizontalSpace,
                    Expanded(
                      child: TextField(
                        controller: amountController,
                        focusNode: _amountFocusNode,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          DollarThousandFormatter(),
                        ],
                        style: AppTextStyleSU.regular20(AppColors.primaryText),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: "\$0",
                          hintStyle: AppTextStyleSU.regular20(
                            AppColors.activeBorderColor,
                          ),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    // Icon(
                    //   Icons.keyboard_arrow_down,
                    //   size: 20.w,
                    //   color: AppColors.primaryText,
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
