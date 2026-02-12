import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  // Logic State
  String _currentPin = "";
  String? _firstPin; // To store the first entry for confirmation
  bool _isConfirming = false;

  // Constants
  final int _pinLength = 4;

  void _onKeyPressed(String val) {
    if (_currentPin.length < _pinLength) {
      setState(() {
        _currentPin += val;
      });
    }
  }

  void _onBackspace() {
    if (_currentPin.isNotEmpty) {
      setState(() {
        _currentPin = _currentPin.substring(0, _currentPin.length - 1);
      });
    }
  }

  void _handleMainButton() {
    if (_currentPin.length != _pinLength) return;

    if (!_isConfirming) {
      // Step 1: Save first PIN and move to confirmation
      setState(() {
        _firstPin = _currentPin;
        _currentPin = "";
        _isConfirming = true;
      });
    } else {
      // Step 2: Validate
      if (_currentPin == _firstPin) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("PIN Created Successfully!"),
            backgroundColor: Color(0xFF27AE60),
          ),
        );
        // Navigate away or Reset
        setState(() {
          _isConfirming = false;
          _currentPin = "";
          _firstPin = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("PINs do not match. Try again."),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _currentPin = ""; // Clear for retry
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Create a PIN"),
      body: Column(
        children: [
          60.verticalSpace,

          // --- PIN DISPLAY ---
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pinLength, (index) {
              return _buildPinBox(index);
            }),
          ),

          const SizedBox(height: 16),

          // --- HELPER TEXT ---
          Text(
            _isConfirming ? "Confirm PIN" : "Set a 4-digit PIN",
            style: AppTextStyleSU.regular16(AppColors.subTextColor2),
          ),

          // const Spacer(),

          // --- KEYPAD ---
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 30.h),
            child: Column(
              children: [
                _buildKeypadRow(["1", "2", "3"]),
                const SizedBox(height: 24),
                _buildKeypadRow(["4", "5", "6"]),
                const SizedBox(height: 24),
                _buildKeypadRow(["7", "8", "9"]),
                const SizedBox(height: 24),
                // Bottom Row (0 and Backspace)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(width: 80.w, height: 80.h),
                    _buildKeypadButton("0"),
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
                          color: Color(0xFF718096), // Icon grey
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Spacer(),

          // --- BOTTOM BUTTON ---
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 30.0,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed:
                    _currentPin.length == _pinLength ? _handleMainButton : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(
                    color: AppColors.primaryColor,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  // Grey out if disabled
                  disabledBackgroundColor: Colors.white,
                  disabledForegroundColor: AppColors.subTextColor2.withValues(
                    alpha: 0.5,
                  ),
                ).copyWith(
                  side: WidgetStateProperty.resolveWith<BorderSide>((states) {
                    if (states.contains(WidgetState.disabled)) {
                      return BorderSide(
                        color: AppColors.subTextColor2.withValues(alpha: 0.3),
                        width: 1.5,
                      );
                    }
                    return const BorderSide(
                      color: AppColors.primaryColor,
                      width: 1.5,
                    );
                  }),
                ),
                child: Text(
                  _isConfirming
                      ? "Confirm PIN"
                      : "Confirm PIN", // Text stays "Confirm PIN" per image
                  style: AppTextStyleSU.semiBold16(
                    AppColors.textWhiteColor,
                  ).copyWith(
                    color:
                        _currentPin.length == _pinLength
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

  // --- WIDGET HELPERS ---

  Widget _buildPinBox(int index) {
    bool isFilled = index < _currentPin.length;
    String content = isFilled ? _currentPin[index] : "-";

    // In password screens, usually we hide the actual number,
    // BUT the reference image clearly shows the number "1".
    // So we show the number.

    return Container(
      width: 50,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          // Active/Filled = Navy, Empty = Light Grey
          color:
              isFilled
                  ? AppColors.primaryColor
                  : AppColors.lightGrayBorderColor,
          width: 1.5,
        ),
      ),
      child: Text(
        content,
        style: AppTextStyleSU.semiBold16(AppColors.primaryText).copyWith(
          // Grey dash, Navy number
          color:
              isFilled
                  ? AppColors.primaryColor
                  : AppColors.subTextColor2.withValues(alpha: 0.5),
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
          color: AppColors.selectedBGColor, // Light grey background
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
