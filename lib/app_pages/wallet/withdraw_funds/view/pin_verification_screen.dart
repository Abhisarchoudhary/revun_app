import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum _PinStage { setPin, confirmPin }

class PinVerificationScreen extends StatefulWidget {
  const PinVerificationScreen({super.key});

  @override
  State<PinVerificationScreen> createState() => _PinVerificationScreenState();
}

class _PinVerificationScreenState extends State<PinVerificationScreen> {
  static const int _pinLength = 4;

  String _entered = '';
  String _firstPin = '';
  _PinStage _stage = _PinStage.setPin;

  bool get _isComplete => _entered.length == _pinLength;

  void _onKey(String digit) {
    if (_entered.length >= _pinLength) return;
    setState(() => _entered = '$_entered$digit');
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  void _onVerify() {
    if (!_isComplete) return;
    if (_stage == _PinStage.setPin) {
      setState(() {
        _firstPin = _entered;
        _entered = '';
        _stage = _PinStage.confirmPin;
      });
      return;
    }
    if (_entered == _firstPin) {
      Navigator.of(context).pop(true);
    } else {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).pinVerificationPinsDoNotMatch,
      );
      setState(() {
        _entered = '';
        _firstPin = '';
        _stage = _PinStage.setPin;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final caption = _stage == _PinStage.setPin
        ? AppLocalizations.of(context).pinVerificationSetPin
        : AppLocalizations.of(context).pinVerificationConfirmPin;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).pinVerificationTitle),
      body: SafeArea(
        child: Column(
          children: [
            48.verticalSpace,
            _pinBoxes(),
            12.verticalSpace,
            Text(
              caption,
              style: AppTextStyleSU.regular16(AppColors.secondaryText),
            ),
            const Spacer(),
            _numpad(),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
              child: AppCommonButton(
                width: double.infinity,
                text: AppLocalizations.of(context).pinVerificationVerify,
                isDisabled: !_isComplete,
                onPressed: _onVerify,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pinBoxes() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pinLength, (i) {
        final filled = i < _entered.length;
        final isActive = i == _entered.length;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              border: Border.all(
                color: isActive
                    ? AppColors.primaryText
                    : AppColors.fieldBorderColor,
                width: isActive ? 2 : 1.5,
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            alignment: Alignment.center,
            child: Text(
              filled ? _entered[i] : '-',
              style: AppTextStyleSU.regular(
                filled ? AppColors.primaryText : AppColors.textPlaceholder,
                20,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _numpad() {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '<'],
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Column(
        children: rows.map((row) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: row.map(_numpadKey).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _numpadKey(String key) {
    if (key.isEmpty) {
      return SizedBox(width: 72.w, height: 72.w);
    }
    final isBackspace = key == '<';
    return InkWell(
      onTap: isBackspace ? _onBackspace : () => _onKey(key),
      customBorder: const CircleBorder(),
      child: Container(
        width: 72.w,
        height: 72.w,
        decoration: const BoxDecoration(
          color: Color(0xFFF6F7F8),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: isBackspace
            ? Icon(
                Icons.backspace_outlined,
                color: AppColors.primaryText,
                size: 22.w,
              )
            : Text(
                key,
                style: AppTextStyleSU.regular(AppColors.primaryText, 24),
              ),
      ),
    );
  }
}
