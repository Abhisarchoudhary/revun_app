import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';

enum ToastType { success, error, info }

class ToastUtil {
  static void showToast(String message, {ToastType type = ToastType.success}) {
    Color backgroundColor;
    IconData icon;

    switch (type) {
      case ToastType.success:
        backgroundColor = AppColors.primaryColor;
        icon = Icons.check_circle;
        break;
      case ToastType.error:
        backgroundColor = AppColors.errorTextColor;
        icon = Icons.error;
        break;
      case ToastType.info:
        backgroundColor = Colors.blue;
        icon = Icons.info;
        break;
      default:
        backgroundColor = Colors.grey;
        icon = Icons.info;
    }

    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
