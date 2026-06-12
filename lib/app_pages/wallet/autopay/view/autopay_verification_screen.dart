import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AutoPayVerificationScreen extends StatefulWidget {
  const AutoPayVerificationScreen({super.key});

  @override
  State<AutoPayVerificationScreen> createState() =>
      _AutoPayVerificationScreenState();
}

class _AutoPayVerificationScreenState extends State<AutoPayVerificationScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _obscure = true;
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
    _controller.addListener(() => setState(() {}));
  }

  void _onFocusChange() {
    final visible = _focus.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _canVerify => _controller.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).autopayVerificationTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppLocalizations.of(context).autopayEnterPassword,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  8.verticalSpace,
                  Container(
                    height: 50.h,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.fieldBorderColor,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focus,
                            obscureText: _obscure,
                            style: AppTextStyleSU.regular(
                              AppColors.primaryText,
                              18,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isCollapsed: true,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14.h,
                              ),
                            ),
                            textInputAction: TextInputAction.done,
                          ),
                        ),
                        InkWell(
                          onTap: () => setState(() => _obscure = !_obscure),
                          child: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20.r,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  6.verticalSpace,
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Text(
                        AppLocalizations.of(context).autopayForgotPassword,
                        style: AppTextStyleSU.semiBold(
                          AppColors.primaryText,
                          14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [_focus],
              onDone: () => FocusScope.of(context).unfocus(),
            )
          else
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              child: AppCommonButton(
                width: double.infinity,
                text: AppLocalizations.of(context).autopayVerify,
                isDisabled: !_canVerify,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
        ],
      ),
    );
  }
}
