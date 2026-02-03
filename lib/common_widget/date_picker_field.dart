import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/utils/image_path.dart';

import '../theme/app_colors.dart';
import '../utils/app_textstyle_su.dart';

class DatePickerField extends StatefulWidget {
  final TextEditingController? controller;
  final TextAlign textAlign;
  final ValueChanged<String>? onDateChanged;
  final String? initialValue;
  final TextStyle? textStyle;

  const DatePickerField({
    super.key,
    required this.controller,
    this.textAlign = TextAlign.left,
    this.onDateChanged,
    this.initialValue,
    this.textStyle,
  });

  @override
  State<DatePickerField> createState() => _DatePickerFieldState();
}

class _DatePickerFieldState extends State<DatePickerField> {
  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      lastDate: DateTime(2101),
      firstDate: DateTime.now(),
      builder: (context, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),

          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: AppColors.primaryColor,
                onPrimary: Colors.white,
                onSurface: Colors.black,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryColor,
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      // final formatted = DateFormat('yyyy-MM-dd').format(picked);
      final formatted = DateFormat('dd/MM/yyyy').format(picked);
      widget.controller?.text = formatted;
      if (widget.onDateChanged != null) {
        widget.onDateChanged!(formatted);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      readOnly: true,
      showCursor: false,
      enableInteractiveSelection: false,
      onTap: _selectDate,
      textAlign: widget.textAlign,
      style:
          widget.textStyle ?? AppTextStyleSU.regular16(AppColors.primaryText),
      decoration: InputDecoration(
        hintText: "dd/mm/yyyy",
        prefixIconConstraints: BoxConstraints(maxHeight: 16.h, maxWidth: 80.w),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: 16.w, right: 35.w),
          child: SvgPicture.asset(
            ImagePath.calenderIcon,
            height: 16.h,
            width: 15.w,
          ),
        ) /*Icon(
          Icons.calendar_today_outlined,
          color: AppColors.primaryColor,
        )*/,
        hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.outlineBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color:
                (widget.controller?.text.isNotEmpty ?? false) ||
                        (widget.initialValue?.isNotEmpty ?? false)
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor, // default grey
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color:
                (widget.controller?.text.isNotEmpty ?? false) ||
                        (widget.initialValue?.isNotEmpty ?? false)
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.outlineBorderColor),
        ),
        // suffixIcon: Icon(Icons.calendar_today),
      ),
    );
  }
}
