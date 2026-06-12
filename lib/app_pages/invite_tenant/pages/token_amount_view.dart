import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

import '../../../utils/svg_icon.dart';

class TokenAmountView extends StatefulWidget {
  const TokenAmountView({super.key});

  @override
  State<TokenAmountView> createState() => _TokenAmountViewState();
}

class _TokenAmountViewState extends State<TokenAmountView> {
  TextEditingController amountController = TextEditingController(text: "\$500");
  bool toggleAgreement = false;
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
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).inviteTenantPaymentTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        leading: InkWell(
          onTap: () {
            NavigationService.goBack;
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 40.h,
            width: 40.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          36.verticalSpace,
          // Align(
          //   alignment: Alignment.center,
          //   child: Text(
          //     "Pay token amount",
          //     style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          //   ),
          // ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: RichText(text: TextSpan(
              text: AppLocalizations.of(context).inviteTenantRefundable,
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              children: [
                TextSpan(text: AppLocalizations.of(context).inviteTenantPrePayment,
                  style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                )
              ]
            ),),
          ),
          16.verticalSpace,
          
          Container(
            height: 361.h,
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(fit: BoxFit.fill,image: AssetImage(ImagePath.propertyTempImage))
            ),
            child: Align(
              alignment: Alignment.center,
              child: Container(
                height: 88.h,
                alignment: Alignment.center,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.5)
                ),
                child: TextField(
                  textAlign: TextAlign.center,
                  cursorColor: Colors.white,
                  cursorHeight: 46,
                  focusNode: _amountFocusNode,
                  style: TextStyle(
                    color: AppColors.textWhiteColor,
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none
                  ),
                  controller: amountController,
                ),
              ),
            ),
          ),
      
          24.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text:
                        AppLocalizations.of(context).inviteTenantDepositDescription,
                    style: AppTextStyleSU.regular16(
                      AppColors.lightText,
                      textHeight: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Expanded(
                  child: AppCommonOutlineButton(
                    borderRadius: BorderRadius.circular(16),
                    text: AppLocalizations.of(context).inviteTenantSkipAndContinue,
                    onPressed: () {
                      NavigationService.navigateTo(AppRoutes.myStaysDetailsView);
                      // NavigationService.navigateToAndRemoveAll(AppRoutes.bottomNavigationBarView);
                    },
                  ),
                ),
                15.horizontalSpace,
                Expanded(
                  child: AppCommonButton(
                    isDisabled: false,
                    text: AppLocalizations.of(context).inviteTenantPay,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentSuccessScreen(),
                        ),
                      );
                      // NavigationService.navigateToAndRemoveAll(AppRoutes.bottomNavigationBarView);
                    },
                  ),
                ),
              ],
            ),
          ),
          20.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: List.generate(5, (index) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    height: 4.h,
                    decoration: BoxDecoration(
                      color:
                          index < 5
                              ? AppColors.primaryColor
                              : AppColors.lightText.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                );
              }),
            ),
          ),
          24.verticalSpace,
        ],
      ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_amountFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget multiTextWidget(List<String> texts) {
    return RichText(
      text: TextSpan(
        children:
            texts.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              return TextSpan(
                children: [
                  TextSpan(
                    text: '${index + 1}. ', // 1-based index
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: '$text\n', // Add line break after each item
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                ],
              );
            }).toList(),
      ),
    );
  }
}

class PaymentSuccessScreen extends StatefulWidget {
  const PaymentSuccessScreen({super.key});

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        NavigationService.navigateTo(AppRoutes.myStaysDetailsView);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            150.verticalSpace,
            Image(
              image: AssetImage("assets/my_stays/Check.png"),

              height: 245.h,
              width: 247.w,
            ),
            // const SizedBox(height: ),
            Text(
              AppLocalizations.of(context).inviteTenantPaymentSuccessful,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryText,
                textHeight: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
