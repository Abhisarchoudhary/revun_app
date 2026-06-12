import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Mode for the PIN screen: same flow for setting a new PIN or changing PIN
/// (enter PIN → confirm PIN).
enum AppLockPinMode {
  setNewPin,
  changePin,
}

/// Screen to create or change the app lock PIN (set new PIN + confirm).
/// Does not persist PIN; use [onPinCreated] to save via [SecureStorageService].
class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({
    super.key,
    required this.onPinCreated,
    this.mode = AppLockPinMode.setNewPin,
    this.title,
  });

  final void Function(String pin) onPinCreated;
  final AppLockPinMode mode;
  final String? title;

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  final int _pinLength = 4;
  String _currentPin = '';
  String? _firstPin;
  bool _isConfirming = false;

  String get _screenTitle {
    if (widget.title != null) return widget.title!;
    return widget.mode == AppLockPinMode.changePin
        ? AppLocalizations.of(context).appLockChangePin
        : AppLocalizations.of(context).appLockCreatePin;
  }

  void _onKeyPressed(String val) {
    if (_currentPin.length < _pinLength) {
      setState(() => _currentPin += val);
    }
  }

  void _onBackspace() {
    if (_currentPin.isNotEmpty) {
      setState(() => _currentPin = _currentPin.substring(0, _currentPin.length - 1));
    }
  }

  void _handleMainButton() {
    if (_currentPin.length != _pinLength) return;

    if (!_isConfirming) {
      setState(() {
        _firstPin = _currentPin;
        _currentPin = '';
        _isConfirming = true;
      });
    } else {
      if (_currentPin == _firstPin) {
        widget.onPinCreated(_currentPin);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).appLockPinsDoNotMatch),
            backgroundColor: AppColors.errorColor,
          ),
        );
        setState(() => _currentPin = '');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: _screenTitle),
      body: Column(
        children: [
          60.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pinLength, (index) => _buildPinBox(index)),
          ),
          const SizedBox(height: 16),
          Text(
            _isConfirming
                ? AppLocalizations.of(context).appLockConfirmPin
                : AppLocalizations.of(context).appLockSetFourDigitPin,
            style: AppTextStyleSU.regular16(AppColors.subTextColor2),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 30.h),
            child: Column(
              children: [
                _buildKeypadRow(['1', '2', '3']),
                const SizedBox(height: 24),
                _buildKeypadRow(['4', '5', '6']),
                const SizedBox(height: 24),
                _buildKeypadRow(['7', '8', '9']),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(width: 80.w, height: 80.h),
                    _buildKeypadButton('0'),
                    GestureDetector(
                      onTap: _onBackspace,
                      child: Container(
                        width: 80.w,
                        height: 80.h,
                        decoration: const BoxDecoration(
                          color: AppColors.selectedBGColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.backspace_outlined,
                          color: Color(0xFF718096),
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: _currentPin.length == _pinLength ? _handleMainButton : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.primaryColor, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  disabledBackgroundColor: Colors.white,
                  disabledForegroundColor: AppColors.subTextColor2.withValues(alpha: 0.5),
                ).copyWith(
                  side: WidgetStateProperty.resolveWith<BorderSide>((states) {
                    if (states.contains(WidgetState.disabled)) {
                      return BorderSide(
                        color: AppColors.subTextColor2.withValues(alpha: 0.3),
                        width: 1.5,
                      );
                    }
                    return const BorderSide(color: AppColors.primaryColor, width: 1.5);
                  }),
                ),
                child: Text(
                  AppLocalizations.of(context).appLockConfirmPinButton,
                  style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor).copyWith(
                    color: _currentPin.length == _pinLength
                        ? AppColors.primaryColor
                        : AppColors.subTextColor2.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinBox(int index) {
    final isFilled = index < _currentPin.length;
    final content = isFilled ? _currentPin[index] : '-';

    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isFilled ? AppColors.primaryColor : AppColors.lightGrayBorderColor,
          width: 1.5,
        ),
      ),
      child: Text(
        content,
        style: AppTextStyleSU.semiBold16(AppColors.primaryText).copyWith(
          color: isFilled ? AppColors.primaryColor : AppColors.subTextColor2.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) => _buildKeypadButton(k)).toList(),
    );
  }

  Widget _buildKeypadButton(String val) {
    return GestureDetector(
      onTap: () => _onKeyPressed(val),
      child: Container(
        width: 80.w,
        height: 80.h,
        decoration: const BoxDecoration(
          color: AppColors.selectedBGColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          val,
          style: AppTextStyleSU.regular28(AppColors.primaryText),
        ),
      ),
    );
  }
}
