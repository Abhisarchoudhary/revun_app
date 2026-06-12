import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/services/secure_storage_service.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Common authentication screen: enter PIN to verify identity.
/// Used when enabling app lock, changing PIN, disabling app lock, and when app resumes.
class AppLockVerifyScreen extends StatefulWidget {
  const AppLockVerifyScreen({
    super.key,
    required this.onSuccess,
    this.canCancel = true,
    this.title = 'Enter PIN',
    this.subtitle = 'Enter your PIN to continue',
  });

  final VoidCallback onSuccess;
  final bool canCancel;
  final String title;
  final String subtitle;

  @override
  State<AppLockVerifyScreen> createState() => _AppLockVerifyScreenState();
}

class _AppLockVerifyScreenState extends State<AppLockVerifyScreen> {
  final int _pinLength = 4;
  String _currentPin = '';
  bool _isWrongPin = false;

  void _onKeyPressed(String val) {
    if (_currentPin.length < _pinLength) {
      setState(() {
        _currentPin += val;
        _isWrongPin = false;
      });
      if (_currentPin.length == _pinLength) _verify();
    }
  }

  void _onBackspace() {
    if (_currentPin.isNotEmpty) {
      setState(() {
        _currentPin = _currentPin.substring(0, _currentPin.length - 1);
        _isWrongPin = false;
      });
    }
  }

  Future<void> _verify() async {
    final isValid = await SecureStorageService.verifyPin(_currentPin);
    if (!mounted) return;
    if (isValid) {
      widget.onSuccess();
    } else {
      setState(() {
        _currentPin = '';
        _isWrongPin = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).appLockIncorrectPinTryAgain),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.canCancel,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: widget.canCancel
            ? AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: AppColors.primaryColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: Text(
                  widget.title,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
                ),
              )
            : null,
        body: SafeArea(
          child: Column(
            children: [
              60.verticalSpace,
              Text(
                widget.subtitle,
                style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                textAlign: TextAlign.center,
              ),
              24.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pinLength, (index) => _buildPinBox(index)),
              ),
              if (_isWrongPin) ...[
                12.verticalSpace,
                Text(
                  AppLocalizations.of(context).appLockIncorrectPin,
                  style: AppTextStyleSU.regular14(AppColors.errorColor),
                ),
              ],
              const Spacer(),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPinBox(int index) {
    final isFilled = index < _currentPin.length;
    final content = isFilled ? _currentPin[index] : '-';
    final isError = _isWrongPin;

    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isError
              ? AppColors.errorColor
              : isFilled
                  ? AppColors.primaryColor
                  : AppColors.lightGrayBorderColor,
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
