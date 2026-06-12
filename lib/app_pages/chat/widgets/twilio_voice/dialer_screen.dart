import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/cubit/twilio_voice/twilio_voice_cubit.dart';
import 'package:revun/app_pages/chat/cubit/twilio_voice/twilio_voice_state.dart';
import 'package:revun/app_pages/chat/widgets/twilio_voice/twilio_call_screen.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});

  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String _digits = '';

  static const _dialPadKeys = [
    {'digit': '1', 'letters': ''},
    {'digit': '2', 'letters': 'ABC'},
    {'digit': '3', 'letters': 'DEF'},
    {'digit': '4', 'letters': 'GHI'},
    {'digit': '5', 'letters': 'JKL'},
    {'digit': '6', 'letters': 'MNO'},
    {'digit': '7', 'letters': 'PQRS'},
    {'digit': '8', 'letters': 'TUV'},
    {'digit': '9', 'letters': 'WXYZ'},
    {'digit': '*', 'letters': ''},
    {'digit': '0', 'letters': '+'},
    {'digit': '#', 'letters': ''},
  ];

  void _addDigit(String digit) {
    setState(() {
      _digits += digit;
    });
  }

  void _deleteDigit() {
    if (_digits.isNotEmpty) {
      setState(() {
        _digits = _digits.substring(0, _digits.length - 1);
      });
    }
  }

  void _clearAll() {
    setState(() {
      _digits = '';
    });
  }

  /// Format digits as (XXX) XXX-XXXX for 10-digit numbers
  String get _formattedNumber {
    final clean = _digits.replaceAll(RegExp(r'[^\d]'), '');
    if (clean.length <= 3) {
      return clean.isEmpty ? '' : '($clean';
    } else if (clean.length <= 6) {
      return '(${clean.substring(0, 3)}) ${clean.substring(3)}';
    } else if (clean.length <= 10) {
      return '(${clean.substring(0, 3)}) ${clean.substring(3, 6)}-${clean.substring(6)}';
    } else {
      // For numbers longer than 10 digits, show raw with + prefix
      return '+$clean';
    }
  }

  /// Convert entered digits to E.164 format for calling
  String get _e164Number {
    final clean = _digits.replaceAll(RegExp(r'[^\d]'), '');
    if (clean.length == 10) {
      return '+1$clean'; // Assume North American
    } else if (clean.length == 11 && clean.startsWith('1')) {
      return '+$clean';
    }
    return '+$clean';
  }

  void _makeCall() {
    if (_digits.isEmpty) return;

    final cubit = context.read<TwilioVoiceCubit>();
    cubit
        .makeCall(_e164Number)
        .then((success) {
          if (success && mounted) {
            debugPrint("Make a call");
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: cubit,
                      child: const TwilioCallScreen(),
                    ),
              ),
            );
          }
        })
        .onError((error, stacktracke) {
          debugPrint("$error $stacktracke");
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            const Spacer(),
            _buildNumberDisplay(),
            SizedBox(height: 32.h),
            _buildDialPad(),
            SizedBox(height: 24.h),
            _buildBottomActions(),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(
              Icons.arrow_back_ios,
              size: 22.r,
              color: AppColors.primaryColor,
            ),
          ),
          GestureDetector(
            onTap: () {
              NavigationService.navigateTo(AppRoutes.createContactScreen);
            },
            child: Row(
              children: [
                Icon(
                  Icons.person_add_outlined,
                  size: 22.r,
                  color: AppColors.primaryColor,
                ),
                SizedBox(width: 6.w),
                Text(
                  AppLocalizations.of(context).chatAdd,
                  style: AppTextStyleSU.medium16(AppColors.primaryColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberDisplay() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Text(
        _formattedNumber.isEmpty ? ' ' : _formattedNumber,
        style: AppTextStyleSU.semiBold28(AppColors.primaryColor),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDialPad() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 20.w,
          childAspectRatio: 1.1,
        ),
        itemCount: _dialPadKeys.length,
        itemBuilder: (context, index) {
          final key = _dialPadKeys[index];
          return _buildDialButton(
            digit: key['digit']!,
            letters: key['letters']!,
          );
        },
      ),
    );
  }

  Widget _buildDialButton({required String digit, required String letters}) {
    return GestureDetector(
      onTap: () => _addDigit(digit),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.searchFieldBGColor,
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              digit,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            if (letters.isNotEmpty)
              Text(
                letters,
                style: AppTextStyleSU.regular10(AppColors.primaryColor),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Message button
          GestureDetector(
            onTap: () {
              // TODO: Open SMS/message
            },
            child: SizedBox(
              width: 56.r,
              height: 56.r,
              child: Icon(
                Icons.chat_bubble_outline,
                size: 24.r,
                color: AppColors.primaryColor,
              ),
            ),
          ),

          // Call button
          BlocBuilder<TwilioVoiceCubit, TwilioVoiceState>(
            builder: (context, state) {
              final isDisabled =
                  _digits.isEmpty || state.callStatus != TwilioCallStatus.idle;
              return GestureDetector(
                onTap: isDisabled ? null : _makeCall,
                child: Container(
                  width: 72.r,
                  height: 72.r,
                  decoration: BoxDecoration(
                    color:
                        isDisabled
                            ? AppColors.verifyColor.withValues(alpha: 0.5)
                            : AppColors.verifyColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.phone, size: 32.r, color: Colors.white),
                ),
              );
            },
          ),

          // Backspace button
          GestureDetector(
            onTap: _deleteDigit,
            onLongPress: _clearAll,
            child: SizedBox(
              width: 56.r,
              height: 56.r,
              child: Icon(
                Icons.backspace_outlined,
                size: 24.r,
                color:
                    _digits.isEmpty
                        ? AppColors.secondaryText
                        : AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
