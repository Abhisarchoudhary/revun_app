import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';

enum ToastType { success, error, info }

class ShowAppMessage {
  static void showToast(String message, {ToastType type = ToastType.success}) {
    Color backgroundColor;
    IconData icon;

    switch (type) {
      case ToastType.success:
        backgroundColor = Color(0xFF9BB997);
        icon = Icons.check_circle;
        break;
      case ToastType.error:
        backgroundColor = Color(0xFFF2727F);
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
