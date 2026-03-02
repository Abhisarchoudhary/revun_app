import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextStyleSU {
  static const fontFamily = "Helvetica-Neue";

  static TextStyle _regular(
    double size,
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) {
    return TextStyle(
      fontWeight: FontWeight.w400,
      fontStyle: FontStyle.normal,
      fontFamily: fontFamily,
      fontSize: size.sp.toInt().toDouble(),
      height: textHeight ?? 1.sp,
      letterSpacing: 0,
      color: color,
      decoration: isUnderline ? TextDecoration.underline : TextDecoration.none,
    );
  }

  static TextStyle _medium(
    double size,
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w500,
      fontSize: size.sp.toInt().toDouble(),
      height: textHeight ?? 1.sp,
      color: color,
      letterSpacing: 0,
      decoration: isUnderline ? TextDecoration.underline : TextDecoration.none,
    );
  }

  static TextStyle _semiBold(
    double size,
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w700,
      fontSize: size.sp.toInt().toDouble(),
      height: textHeight ?? 1.sp,
      color: color,
      letterSpacing: 0,
      decoration: isUnderline ? TextDecoration.underline : TextDecoration.none,
    );
  }

  static TextStyle _bold(
    double size,
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w700,
      fontSize: size.sp.toInt().toDouble(),
      height: textHeight ?? 1.sp,
      color: color,
      decoration: isUnderline ? TextDecoration.underline : TextDecoration.none,
    );
  }

  static TextStyle bold8(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(8, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold10(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(10, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold11(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(11, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold12(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(12, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold13(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(13, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold14(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(14, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold15(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(15, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold16(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(16, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold17(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(17, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold18(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(18, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold19(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(19, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold20(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(20, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold21(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(21, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold22(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(22, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold23(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(23, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold24(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(24, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold25(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(25, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold26(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(26, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold27(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(27, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold28(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(28, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold29(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(29, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold30(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(30, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold31(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(31, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold32(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(32, color, isUnderline: isUnderline, textHeight: textHeight);

  // ----- semiBold -----
  static TextStyle semiBold10(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(10, color, isUnderline: isUnderline, textHeight: textHeight);
  static TextStyle semiBold9(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(9, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold11(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(11, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold12(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(12, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold13(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(13, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold14(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(14, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold15(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(15, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold16(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(16, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold17(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(17, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold18(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(18, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold19(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(19, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold20(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(20, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold21(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(21, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold22(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(22, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold23(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(23, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold24(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(24, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold25(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(25, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold26(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(26, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold27(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(27, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold28(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(28, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold29(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(29, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold30(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(30, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold31(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(31, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold32(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(32, color, isUnderline: isUnderline, textHeight: textHeight);
  static TextStyle semiBold40(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _semiBold(40, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle semiBold(
    Color color,
    double size, {
    bool isUnderline = false,
    double? textHeight,
  }) =>
      _semiBold(size, color, isUnderline: isUnderline, textHeight: textHeight);

  // ----- regular -----
  static TextStyle regular10(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(10, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular11(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(11, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular12(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(12, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular13(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(13, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular14(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(14, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular15(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(15, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular16(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(16, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular17(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(17, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular18(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(18, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular19(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(19, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular20(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(20, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular21(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(21, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular22(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(22, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular23(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(23, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular24(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(24, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular25(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(25, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular26(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(26, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular27(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(27, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular28(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(28, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular29(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(29, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular30(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(30, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular31(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(31, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular32(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(32, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle regular(
    Color color,
    double size, {
    bool isUnderline = false,
    double? textHeight,
  }) => _regular(size, color, isUnderline: isUnderline, textHeight: textHeight);

  // ----- medium -----
  static TextStyle medium10(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(10, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium11(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(11, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium12(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(12, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium13(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(13, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium14(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(14, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium15(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(15, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium16(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(16, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium17(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(17, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium18(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(18, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium19(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(19, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium20(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(20, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium21(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(21, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium22(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(22, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium23(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(23, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium24(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(24, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium25(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(25, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium26(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(26, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium27(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(27, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium28(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(28, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium29(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(29, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium30(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(30, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium31(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(31, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle medium32(
    Color color, {
    bool isUnderline = false,
    double? textHeight,
  }) => _medium(32, color, isUnderline: isUnderline, textHeight: textHeight);

  static TextStyle bold(
    Color color,
    double size, {
    bool isUnderline = false,
    double? textHeight,
  }) => _bold(size, color, isUnderline: isUnderline, textHeight: textHeight);
}
